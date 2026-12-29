import 'dart:async';

import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_core/stream_core.dart' show InFlightCache;
import 'package:stream_video/stream_video.dart';
import 'package:synchronized/synchronized.dart';

import '../stream_video_push_provider.dart';
import 'push_token_source.dart';

/// Registers this device's push tokens with the Stream backend and removes
/// them again, remembering what it registered so a token is sent once.
///
/// The push provider is picked per platform from the two the app configured;
/// its token stream drives registration. On iOS the APNs token is registered
/// as well when the app asked for it, for missed-call pushes. Everything
/// here waits for the shared preferences it caches tokens in, so it can be
/// called straight after construction.
@internal
class PushDeviceRegistrar {
  PushDeviceRegistrar({
    required this._client,
    required this._iosPushProvider,
    required this._androidPushProvider,
    required this._registerApnDeviceToken,
    required this._currentDeviceToken,
    this._apnsTokenSource = const ApnsTokenSource(),
    Future<SharedPreferences>? preferences,
  }) : _preferencesOverride = preferences;

  /// Preferences key of the last APNs token registered.
  static const userDeviceTokenKey = 'io.getstream.userDeviceToken';

  /// Preferences key of the last provider token registered (VoIP on iOS,
  /// Firebase on Android).
  static const userDeviceTokenVoIPKey = 'io.getstream.userDeviceTokenVoIP';

  final CoordinatorClient _client;
  final StreamVideoPushProvider _iosPushProvider;
  final StreamVideoPushProvider _androidPushProvider;
  final bool _registerApnDeviceToken;

  final Future<String?> Function() _currentDeviceToken;
  final PushTokenSource _apnsTokenSource;
  final Future<SharedPreferences>? _preferencesOverride;

  // Loaded on first use, so building a registrar touches no platform channel.
  late final Future<SharedPreferences> _preferences =
      _preferencesOverride ?? SharedPreferences.getInstance();

  final _logger = taggedLogger(tag: 'SV:PNRegistrar');

  // Runs unregisters, and the start of registrations, in the order called.
  final _registrationLock = Lock();

  // Keyed by `isVoIP`: the provider's token, or the APNs one.
  final _subscriptions = <bool, StreamSubscription<String>>{};
  final _lastTokens = <bool, String>{};
  final _pendingResults = <bool, Completer<Result<None>>>{};

  final _registrations = InFlightCache<String, Result<None>>();

  // Tokens to delete on the next unregister, kept until that succeeds.
  final _tokens = <String>{};

  var _disposed = false;

  bool get _registersApnsToken =>
      CurrentPlatform.isIos && _registerApnDeviceToken;

  /// Registers the device's push tokens, now and on every refresh.
  ///
  /// Fails if a token could not be registered or was not issued in time.
  Future<Result<None>> registerDevice() {
    return runCatchingResult(() async {
      final pushProvider = switch (CurrentPlatform.type) {
        PlatformType.ios => _iosPushProvider,
        PlatformType.android => _androidPushProvider,
        _ => null,
      };

      if (pushProvider == null) {
        return failureWithError('Cannot register device: unsupported platform');
      }

      // Holds the lock only to start, so an unregister never waits for a token.
      final results = await _registrationLock.synchronized(() {
        if (_disposed) throw StateError('The registrar was disposed');
        return [
          if (_registersApnsToken)
            _follow(_apnsTokenSource.tokens, pushProvider, isVoIP: false),
          _follow(pushProvider.onTokenRefresh, pushProvider, isVoIP: true),
        ];
      });
      return _firstFailure(await Future.wait(results));
    });
  }

  // Registers each of [tokens] and returns the first result.
  Future<Result<None>> _follow(
    Stream<String> tokens,
    StreamVideoPushProvider pushProvider, {
    required bool isVoIP,
  }) {
    // Shared with an earlier call still waiting for a token.
    final registered = switch (_pendingResults[isVoIP]) {
      final pending? when !pending.isCompleted => pending,
      _ => _pendingResults[isVoIP] = Completer(),
    };
    void complete(FutureOr<Result<None>> result) {
      if (!registered.isCompleted) registered.complete(result);
    }

    _subscriptions[isVoIP]?.cancel().ignore();
    _subscriptions[isVoIP] = tokens.listen(
      (token) {
        _lastTokens[isVoIP] = token;
        complete(_register(token, pushProvider, isVoIP: isVoIP));
      },
      onError: (Object error, StackTrace stackTrace) {
        _logger.e(() => 'Reading a push token failed: $error');
        complete(Result.failure(error, stackTrace));
      },
      onDone: () {
        _subscriptions.remove(isVoIP);
        _lastTokens.remove(isVoIP);
        complete(_noToken());
      },
    );

    // The stream may not send its current token again.
    final lastToken = _lastTokens[isVoIP];
    if (lastToken != null) {
      complete(_register(lastToken, pushProvider, isVoIP: isVoIP));
    }

    return registered.future.timeout(
      nativeTokenReadTimeout,
      onTimeout: () => registered.isCompleted ? registered.future : _noToken(),
    );
  }

  // Registers [token] unless it is registered already.
  Future<Result<None>> _register(
    String token,
    StreamVideoPushProvider pushProvider, {
    required bool isVoIP,
  }) {
    final tokenKey = isVoIP ? userDeviceTokenVoIPKey : userDeviceTokenKey;
    _tokens.add(token);
    return _registrations.run(
      token,
      () async {
        final result = await runCatchingResult(() async {
          final preferences = await _preferences;
          if (preferences.getString(tokenKey) == token) {
            return const Result.success(none);
          }

          final created = await _client.createDevice(
            id: token,
            voipToken: isVoIP,
            pushProvider: pushProvider.type,
            pushProviderName: pushProvider.name,
          );

          if (created.isSuccess) await preferences.setString(tokenKey, token);
          return created;
        });

        result.onFailure((error, _) {
          _logger.w(() => 'Registering the push token failed: $error');
        });
        return result;
      },
    );
  }

  /// Stops registering and unregisters the device's push tokens.
  ///
  /// Fails if a token could not be unregistered; the next call retries it.
  Future<Result<None>> unregisterDevice() {
    return _registrationLock.synchronized(
      () => runCatchingResult(_unregisterDevice),
    );
  }

  Future<Result<None>> _unregisterDevice() async {
    _stopTokenRefreshes();
    // A registration that lands after the delete would undo it.
    await Future.wait([
      for (final token in _tokens) ?_registrations.inFlight(token),
    ]);

    final preferences = await _preferences;
    _tokens.addAll([
      ?await _readToken(_currentDeviceToken),
      ?preferences.getString(userDeviceTokenVoIPKey),
      ?preferences.getString(userDeviceTokenKey),
      if (_registersApnsToken) ?await _readToken(_apnsTokenSource.token),
    ]);

    final results = [
      for (final token in _tokens.toList()) await _deleteDevice(token),
    ];
    await removeStoredTokens();
    return _firstFailure(results);
  }

  Future<Result<None>> _deleteDevice(String token) async {
    final result = await _client.deleteDevice(id: token);
    final alreadyDeleted = result.getErrorOrNull()?.apiStatusCode == 404;
    if (result.isFailure && !alreadyDeleted) return result;

    _tokens.remove(token);
    return const Result.success(none);
  }

  Result<None> _noToken() => failureWithError('No push token was issued');

  Result<None> _firstFailure(List<Result<None>> results) {
    return results.firstWhere(
      (result) => result.isFailure,
      orElse: () => const Result.success(none),
    );
  }

  // The token to delete, or null when it cannot be read.
  Future<String?> _readToken(Future<String?> Function() read) async {
    final result = await runSafely(read);
    result.onFailure((error, _) {
      _logger.w(() => 'Reading the push token to delete failed: $error');
    });
    return result.getOrNull();
  }

  /// Forgets the tokens registered so far, so the next registration sends
  /// them again.
  Future<void> removeStoredTokens() async {
    final preferences = await _preferences;
    await preferences.remove(userDeviceTokenKey);
    await preferences.remove(userDeviceTokenVoIPKey);
  }

  /// Stops listening for token refreshes.
  Future<void> dispose() async {
    _disposed = true;
    _stopTokenRefreshes();
  }

  void _stopTokenRefreshes() {
    for (final subscription in _subscriptions.values) {
      subscription.cancel().ignore();
    }
    _subscriptions.clear();
    _lastTokens.clear();
    for (final registered in _pendingResults.values) {
      if (!registered.isCompleted) registered.complete(_noToken());
    }
  }
}
