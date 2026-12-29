import 'dart:async';

import 'package:meta/meta.dart';
import 'package:stream_core/stream_core.dart';
import 'package:synchronized/synchronized.dart';

import '../../globals.dart' show videoEnvironmentManager;
import '../coordinator/coordinator_client.dart';
import '../coordinator/models/coordinator_events.dart';
import '../errors/stream_video_exception.dart';
import '../errors/stream_video_exception_composer.dart';
import '../logger/impl/tagged_logger.dart';
import '../models/stream_video_event.dart';
import '../models/user.dart';
import '../push_notification/push_notification_manager.dart';
import '../token/token_source.dart';
import '../utils/none.dart';
import '../utils/result.dart';
import 'client_state.dart';
import 'connection_state.dart';

/// Connects the user to the coordinator and disconnects them again, and is
/// the one writer of [MutableClientState.connection].
///
/// Connects and disconnects run one at a time, in the order they were asked
/// for, so the last one asked for decides where the connection ends up.
@internal
class CoordinatorConnection {
  CoordinatorConnection({
    required this._client,
    required this._state,
    required this._tokens,
    required this._pushNotificationManager,
    required this._onConnected,
    required this._onDisconnected,
  });

  final CoordinatorClient _client;
  final MutableClientState _state;
  final TokenSource _tokens;
  final PushNotificationManager? Function() _pushNotificationManager;

  /// Runs once the socket is up, from the connect that opened it.
  final void Function() _onConnected;

  /// Runs on every disconnect, to drop what the connection held.
  final Future<void> Function() _onDisconnected;

  final _logger = taggedLogger(tag: 'SV:CoordinatorConnection');
  final _lock = Lock();

  /// Whether a disconnect ran, with no connect started since.
  bool _disconnected = false;

  /// Whether a disconnect unregistered the push device, with no connect
  /// started since.
  bool _pushDeviceUnregistered = false;
  bool _disposed = false;

  /// Whether a connect succeeded, with no disconnect since. The socket's own
  /// events leave it alone, so a closed or dropped socket keeps it set.
  bool _userConnected = false;

  /// Paces the retries of a connect that failed on the network.
  final _retryStrategy = RetryStrategy();
  Timer? _retryTimer;

  /// Whether a failed connect asked to register the push device, which its
  /// retry then does.
  bool _retryRegistersPushDevice = false;

  ConnectionState get _connection => _state.connection.value;

  set _connection(ConnectionState newState) {
    final curState = _connection;
    if (curState != newState) {
      _logger.i(() => '[setConnectionState] #client; $newState <= $curState');
      _state.connection.value = newState;
    }
  }

  /// Connects the user.
  ///
  /// A connect while the user is connected opens no second socket and
  /// answers with the current token. One queued behind a connect that failed
  /// tries again itself, with its own [includeUserDetails], which otherwise
  /// only applies to the connect that opens the socket. [registerPushDevice]
  /// registers the push device, also while the user is connected; the push
  /// notification manager skips a token it already registered.
  ///
  /// One that fails on the network returns the failure and is tried again in
  /// the background, until the user is connected or disconnected.
  Future<Result<UserToken>> connect({
    required bool includeUserDetails,
    required bool registerPushDevice,
  }) {
    return _lock.synchronized(
      () => _connectOrRetry(
        includeUserDetails: includeUserDetails,
        registerPushDevice: registerPushDevice,
      ),
    );
  }

  Future<Result<UserToken>> _connectOrRetry({
    required bool includeUserDetails,
    required bool registerPushDevice,
  }) async {
    final result = await _connect(
      includeUserDetails: includeUserDetails,
      registerPushDevice: registerPushDevice,
    );
    if (result case Failure() when _isNetworkFailure(result.videoError)) {
      _retryRegistersPushDevice |= registerPushDevice;
      _scheduleRetry(includeUserDetails: includeUserDetails);
    } else {
      _retryStrategy.resetConsecutiveFailures();
    }
    return result;
  }

  bool _isNetworkFailure(StreamVideoException error) =>
      switch (error.rawCause) {
        TimeoutException() => true,
        StreamNetworkException(:final isCancelled) => !isCancelled,
        _ => false,
      };

  void _scheduleRetry({required bool includeUserDetails}) {
    final delay = _retryStrategy.getDelayAfterTheFailure();
    _logger.d(() => '[connect] trying again in ${delay.inMilliseconds}ms');

    _retryTimer?.cancel();
    late final Timer timer;
    timer = _retryTimer = Timer(delay, () {
      unawaited(
        _lock.synchronized(() async {
          // A disconnect that ran first has called it off.
          if (!identical(timer, _retryTimer)) return;
          final registerPushDevice = _retryRegistersPushDevice;
          _retryRegistersPushDevice = false;
          await _connectOrRetry(
            includeUserDetails: includeUserDetails,
            registerPushDevice: registerPushDevice,
          );
        }),
      );
    });
  }

  void _cancelRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryRegistersPushDevice = false;
    _retryStrategy.resetConsecutiveFailures();
  }

  Future<Result<UserToken>> _connect({
    required bool includeUserDetails,
    required bool registerPushDevice,
  }) async {
    _logger.i(() => '[connect] currentUser.id: ${_state.currentUser.id}');

    if (_disposed) {
      _logger.w(() => '[connect] rejected (disposed)');
      return failureWithError('The client was disposed');
    }

    if (_state.currentUser.type == UserType.anonymous) {
      _logger.w(() => '[connect] rejected (anonymous user)');
      return failureWithError(
        'Cannot connect anonymous user to the WS due to Missing Permissions',
      );
    }

    if (_connection.isConnected) {
      _logger.d(() => '[connect] rejected (already connected)');
      if (registerPushDevice) unawaited(_registerPushDevice());
      // The cache can be briefly empty while a token refresh is in flight;
      // getToken serves the cached token when present and otherwise waits
      // for the refresh instead of failing.
      try {
        return await _tokens.getToken();
      } catch (e, stk) {
        _logger.e(() => '[connect] token fetching failed: $e');
        return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
      }
    }

    _connection = ConnectionState.connecting(_state.currentUser.id);
    _disconnected = false;
    _pushDeviceUnregistered = false;

    // The socket url carries the X-Stream-Client header.
    final environmentCollected = videoEnvironmentManager.ensureCollected();

    final user = _state.user.value;
    final Result<None> result;
    final UserToken token;
    try {
      // Establishes a guest's server-assigned identity, unless a request
      // that needed a token got there first.
      final tokenResult = await _tokens.getToken();
      if (tokenResult is! Success<UserToken>) {
        _logger.e(() => '[connect] token fetching failed: $tokenResult');
        _connection = ConnectionState.failed(
          _state.currentUser.id,
          error: (tokenResult as Failure).videoError,
        );
        return tokenResult;
      }
      token = tokenResult.data;

      await environmentCollected;
      _logger.v(() => '[connect] currentUser.id : ${user.id}');
      result = await _client.connectUser(
        user.toUserInfo(),
        includeUserDetails: includeUserDetails,
      );
    } catch (e, stk) {
      _logger.e(() => '[connect] failed(${user.id}): $e');
      final error = StreamVideoExceptions.compose(e, stk);
      _connection = ConnectionState.failed(_state.currentUser.id, error: error);
      return Result.failure(error, stk);
    }

    _logger.v(() => '[connect] completed: $result');
    if (result is Failure) {
      _connection = ConnectionState.failed(
        _state.currentUser.id,
        error: result.videoError,
      );
      return result;
    }

    // The socket is up, so the connection stays connected whatever the
    // steps after it do.
    _connection = ConnectionState.connected(_state.currentUser.id);
    _userConnected = true;
    try {
      _onConnected();
    } catch (e, stk) {
      _logger.e(() => '[connect] setting up the connection failed: $e\n$stk');
    }
    if (registerPushDevice) unawaited(_registerPushDevice());

    return Result.success(token);
  }

  Future<void> _registerPushDevice() async {
    final manager = _pushNotificationManager();
    if (manager == null) return;

    final result = await runCatchingResult(manager.registerDevice);
    result.onFailure((error, stk) {
      _logger.w(
        () => '[connect] registering the push device failed: $error\n$stk',
      );
    });
  }

  /// Disconnects the user, and with [unregisterPushDevice] unregisters the
  /// push device first, so the user gets no more pushes on it.
  ///
  /// The user ends up disconnected whatever a step fails with. Also when the
  /// socket dropped earlier and is still reconnecting: that is closed too.
  /// With no connect started since the last disconnect, it only unregisters
  /// the push device, if asked to and not done yet. Returns the failure of
  /// closing the socket, or else of unregistering the push device.
  ///
  /// [beforeDisconnect] runs first, inside the same turn, so a connect asked
  /// for meanwhile still runs after this disconnect.
  Future<Result<None>> disconnect({
    bool unregisterPushDevice = true,
    Future<void> Function()? beforeDisconnect,
  }) {
    return _lock.synchronized(() async {
      await beforeDisconnect?.call();
      return _disconnect(unregisterPushDevice: unregisterPushDevice);
    });
  }

  Future<Result<None>> _disconnect({required bool unregisterPushDevice}) async {
    _logger.i(() => '[disconnect] currentUser.id: ${_state.currentUser.id}');
    _userConnected = false;
    _cancelRetry();

    var unregistered = const Result.success(none);
    if (unregisterPushDevice && !_pushDeviceUnregistered) {
      unregistered = await _unregisterPushDevice();
      _pushDeviceUnregistered = unregistered.isSuccess;
    }

    if (_disconnected) {
      _logger.v(() => '[disconnect] skipped (no connect since the last one)');
      return unregistered;
    }

    // Closes a socket that is still reconnecting after a drop as well; with
    // no user connected it does nothing.
    Result<None> result;
    try {
      result = await _client.disconnectUser();
    } catch (e, stk) {
      result = Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
    if (result case Failure(:final error)) {
      _logger.e(() => '[disconnect] closing the socket failed: $error');
    }

    try {
      await _onDisconnected();
    } catch (e, stk) {
      _logger.e(() => '[disconnect] dropping the connection failed: $e\n$stk');
    }

    _connection = ConnectionState.disconnected(_state.currentUser.id);
    _disconnected = true;
    _logger.v(() => '[disconnect] completed');
    return result.isFailure ? result : unregistered;
  }

  Future<Result<None>> _unregisterPushDevice() async {
    final manager = _pushNotificationManager();
    if (manager == null) return const Result.success(none);

    final result = await runCatchingResult(manager.unregisterDevice);
    result.onFailure((error, stk) {
      _logger.w(
        () => '[disconnect] unregistering the push device failed: $error\n$stk',
      );
    });
    return result;
  }

  /// Runs [action], such as closing or reopening the socket, while the user
  /// is connected, in order with the connects and disconnects. The user stays
  /// connected from a successful connect until a disconnect, also while the
  /// socket is closed, as in the background. Fails without running it when
  /// the user is not connected by then.
  Future<Result<None>> runWhileUserConnected(
    Future<Result<None>> Function() action,
  ) {
    return _lock.synchronized(() {
      if (!_userConnected) {
        _logger.w(() => '[runWhileUserConnected] rejected (not connected)');
        return failureWithError('The user is not connected');
      }
      return action();
    });
  }

  /// Disconnects the user without unregistering the push device, and refuses
  /// every later connect.
  Future<void> dispose() {
    return _lock.synchronized(() async {
      _disposed = true;
      final result = await _disconnect(unregisterPushDevice: false);
      if (result case Failure(:final error)) {
        _logger.w(() => '[dispose] disconnect failed: $error');
      }
    });
  }

  /// Follows the socket's own connected and disconnected events.
  void handleEvent(StreamVideoEvent event) {
    if (event is CoordinatorConnectedEvent) {
      _logger.i(() => '[onCoordinatorEvent] connected ${event.userId}');
      _connection = ConnectionState.connected(_state.currentUser.id);
    } else if (event is CoordinatorDisconnectedEvent) {
      _logger.i(() => '[onCoordinatorEvent] disconnected ${event.userId}');
      _connection = ConnectionState.disconnected(_state.currentUser.id);
    } else if (event is CoordinatorReconnectedEvent) {
      _logger.i(() => '[onCoordinatorEvent] reconnected ${event.userId}');
    }
  }
}
