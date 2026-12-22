import 'dart:async';

import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_core/stream_core.dart' show InFlightCache;
import 'package:stream_video/stream_video.dart';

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

  /// The token [unregisterDevice] deletes first: the one the platform's
  /// provider registered the device with.
  final Future<String?> Function() _currentDeviceToken;
  final PushTokenSource _apnsTokenSource;
  final Future<SharedPreferences>? _preferencesOverride;

  /// Loaded on first use, so building a registrar touches no platform
  /// channel.
  late final Future<SharedPreferences> _preferences =
      _preferencesOverride ?? SharedPreferences.getInstance();

  final _logger = taggedLogger(tag: 'SV:PNRegistrar');

  final _providerToken = _FollowedToken(isVoIP: true);
  final _apnsToken = _FollowedToken(isVoIP: false);

  /// The registrations in flight, by token and the [_unregistrations] they
  /// started at, so a retry does not send one twice. One that started before
  /// an unregister does not hold up the registration after it.
  final _registering = InFlightCache<(String, int), Result<None>>();

  /// How many times the device was unregistered. A registration that started
  /// before an unregister neither registers nor remembers its token.
  int _unregistrations = 0;

  /// Whether the APNs token is registered next to the provider's token.
  bool get _registersApnsToken =>
      CurrentPlatform.isIos && _registerApnDeviceToken;

  /// Registers the device's push tokens, now and on every refresh.
  ///
  /// The APNs token is registered next to the provider's when asked for. Each
  /// call reads the tokens again and follows them anew, so a refresh that
  /// never reached Dart is registered by the next call.
  ///
  /// Succeeds once the tokens are registered. Fails when one could not be, or
  /// was not issued within [nativeTokenReadTimeout]; one issued later is still
  /// registered. A repeated call answers for the token already known, not for
  /// a newer one it reads.
  Future<Result<None>> registerDevice() => runCatchingResult(_registerDevice);

  Future<Result<None>> _registerDevice() async {
    final pushProvider = switch (CurrentPlatform.type) {
      PlatformType.ios => _iosPushProvider,
      PlatformType.android => _androidPushProvider,
      _ => null,
    };

    if (pushProvider == null) {
      return failureWithError('Cannot register device: unsupported platform');
    }

    final results = await Future.wait([
      if (_registersApnsToken)
        _follow(_apnsToken, _apnsTokenSource.tokens, pushProvider),
      _follow(_providerToken, pushProvider.onTokenRefresh, pushProvider),
    ]);
    return results.firstWhere(
      (result) => result.isFailure,
      orElse: () => const Result.success(none),
    );
  }

  /// Registers each of [tokens] with [pushProvider], until the next
  /// registration follows a new stream, or the stream ends.
  ///
  /// Registers the last token of the stream followed before again, unless it
  /// is registered already. Returns the result of the first registration.
  Future<Result<None>> _follow(
    _FollowedToken followed,
    Stream<String> tokens,
    StreamVideoPushProvider pushProvider,
  ) {
    final result = followed.nextResult();
    _logCancelFailure(followed.subscription?.cancel());

    void register(String token) => followed.settle(
      _register(token, pushProvider, isVoIP: followed.isVoIP),
    );

    late final StreamSubscription<String> subscription;
    subscription = tokens.listen(
      (token) {
        followed.last = token;
        register(token);
      },
      onError: (Object error) {
        final message = 'Reading the ${followed.kind} token failed: $error';
        _logger.e(() => message);
        followed.settle(failureWithError(message, cause: error));
      },
      onDone: () {
        if (!identical(followed.subscription, subscription)) return;
        followed
          ..clear()
          ..settle(followed.noToken());
      },
    );
    followed.subscription = subscription;

    if (followed.last case final last?) register(last);
    return result;
  }

  /// Registers [token] with [pushProvider], or joins its registration already
  /// in flight. Never throws.
  Future<Result<None>> _register(
    String token,
    StreamVideoPushProvider pushProvider, {
    required bool isVoIP,
  }) {
    final unregistrations = _unregistrations;
    return _registering.run((token, unregistrations), () async {
      final result = await runCatchingResult(
        () => _send(
          token,
          pushProvider,
          isVoIP: isVoIP,
          unregistrations: unregistrations,
        ),
      );
      if (result case Failure(:final error)) {
        _logger.w(() => 'Registering the push token failed: $error');
      }
      return result;
    });
  }

  /// Sends [token] to the backend unless it is the token registered last, and
  /// remembers it on success. Fails once the device was unregistered after
  /// [unregistrations] was read.
  Future<Result<None>> _send(
    String token,
    StreamVideoPushProvider pushProvider, {
    required bool isVoIP,
    required int unregistrations,
  }) async {
    final tokenKey = isVoIP ? userDeviceTokenVoIPKey : userDeviceTokenKey;
    Result<None> unregistered() =>
        failureWithError('The device was unregistered meanwhile');

    final preferences = await _preferences;
    if (unregistrations != _unregistrations) return unregistered();
    if (preferences.getString(tokenKey) == token) {
      return const Result.success(none);
    }

    final result = await _client.createDevice(
      id: token,
      voipToken: isVoIP,
      pushProvider: pushProvider.type,
      pushProviderName: pushProvider.name,
    );
    if (unregistrations != _unregistrations) return unregistered();
    if (result.isSuccess) await preferences.setString(tokenKey, token);
    return result;
  }

  /// Stops registering, deletes the device's tokens from the backend and
  /// forgets them.
  Future<void> unregisterDevice() async {
    _stopTokenRefreshes();
    _unregistrations++;

    String? token;
    try {
      token = await _currentDeviceToken();
    } catch (error) {
      _logger.w(() => 'Reading the push token to delete failed: $error');
    }

    final preferences = await _preferences;

    // The current provider token and the one stored on a successful
    // registration, which is all that is left when the current one cannot be
    // read.
    final providerTokens = {
      ?token,
      ?preferences.getString(userDeviceTokenVoIPKey),
    };
    for (final providerToken in providerTokens) {
      await _client.deleteDevice(id: providerToken);
    }

    // The APN token stored on a successful registration, which also covers
    // tokens registered before `registerApnDeviceToken` was disabled, plus
    // the current one if APN registration is enabled.
    final apnTokens = {
      ?preferences.getString(userDeviceTokenKey),
      if (_registersApnsToken) ?await _currentApnsToken(),
    };
    for (final apnToken in apnTokens) {
      await _client.deleteDevice(id: apnToken);
    }

    await removeStoredTokens();
  }

  /// The current APNs token, or null when it cannot be read.
  Future<String?> _currentApnsToken() async {
    try {
      return await _apnsTokenSource.token();
    } catch (error) {
      _logger.w(() => 'Reading the APNs token to delete failed: $error');
      return null;
    }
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
    _stopTokenRefreshes();
  }

  /// Cancels the token subscriptions without waiting for the cancels to
  /// complete.
  void _stopTokenRefreshes() {
    for (final followed in [_providerToken, _apnsToken]) {
      _logCancelFailure(followed.subscription?.cancel());
      followed
        ..clear()
        ..settle(failureWithError('The registration was stopped'));
    }
  }

  /// Lets a subscription's [cancel], if any, complete on its own, logging
  /// its failure.
  void _logCancelFailure(Future<void>? cancel) {
    if (cancel == null) return;
    unawaited(
      cancel.onError<Object>(
        (error, _) =>
            _logger.w(() => 'Stopping the token refreshes failed: $error'),
      ),
    );
  }
}

/// A push token being followed, and the result of registering it.
class _FollowedToken {
  _FollowedToken({required this.isVoIP});

  final bool isVoIP;

  StreamSubscription<String>? subscription;

  /// The token the stream sent last. The next registration registers it
  /// again, so one that failed is retried even for a stream that does not
  /// send its current token again when it is followed anew.
  String? last;

  Completer<Result<None>>? _registration;

  String get kind => isVoIP ? 'push' : 'APNs';

  Result<None> noToken() =>
      failureWithError('The platform issued no $kind token');

  /// The result of the next registration, shared by the calls waiting for it.
  ///
  /// Only the wait for a token is bounded, not its registration.
  Future<Result<None>> nextResult() {
    final pending = switch (_registration) {
      final current? when !current.isCompleted => current,
      _ => _registration = Completer<Result<None>>(),
    };
    return pending.future.timeout(
      nativeTokenReadTimeout,
      onTimeout: () => pending.isCompleted ? pending.future : noToken(),
    );
  }

  /// Answers the calls waiting for a registration with [result].
  void settle(FutureOr<Result<None>> result) {
    final registration = _registration;
    if (registration == null || registration.isCompleted) return;
    registration.complete(result);
  }

  void clear() {
    subscription = null;
    last = null;
  }
}
