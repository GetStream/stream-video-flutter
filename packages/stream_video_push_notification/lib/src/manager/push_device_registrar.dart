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

  // The token the platform's provider registered the device with.
  final Future<String?> Function() _currentDeviceToken;
  final PushTokenSource _apnsTokenSource;
  final Future<SharedPreferences>? _preferencesOverride;

  // Loaded on first use, so building a registrar touches no platform channel.
  late final Future<SharedPreferences> _preferences =
      _preferencesOverride ?? SharedPreferences.getInstance();

  final _logger = taggedLogger(tag: 'SV:PNRegistrar');

  // Keyed by `isVoIP`: the provider's token, or the APNs one.
  final _subscriptions = <bool, StreamSubscription<String>>{};
  final _lastTokens = <bool, String>{};

  // Keyed by token and [_unregistrations], so a registration made after an
  // unregister does not join one made before it.
  final _registrations = InFlightCache<(String, int), Result<None>>();

  int _unregistrations = 0;

  bool get _registersApnsToken =>
      CurrentPlatform.isIos && _registerApnDeviceToken;

  /// Registers the device's push tokens, now and on every refresh.
  ///
  /// Fails if a token could not be registered or was not issued in time; one
  /// issued later is still registered.
  Future<Result<None>> registerDevice() async {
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
        _follow(_apnsTokenSource.tokens, pushProvider, isVoIP: false),
      _follow(pushProvider.onTokenRefresh, pushProvider, isVoIP: true),
    ]);
    return _firstFailure(results);
  }

  // Registers each of [tokens] and returns the first result.
  Future<Result<None>> _follow(
    Stream<String> tokens,
    StreamVideoPushProvider pushProvider, {
    required bool isVoIP,
  }) {
    final registered = Completer<Result<None>>();
    void complete(FutureOr<Result<None>> result) {
      if (!registered.isCompleted) registered.complete(result);
    }

    final noToken = failureWithError<None>('No push token was issued');

    _logCancelFailure(_subscriptions[isVoIP]?.cancel());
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
        complete(noToken);
      },
    );

    // The stream may not send its current token again.
    final lastToken = _lastTokens[isVoIP];
    if (lastToken != null) {
      complete(_register(lastToken, pushProvider, isVoIP: isVoIP));
    }

    return registered.future.timeout(
      nativeTokenReadTimeout,
      onTimeout: () => registered.isCompleted ? registered.future : noToken,
    );
  }

  // Registers [token] unless it is registered already.
  Future<Result<None>> _register(
    String token,
    StreamVideoPushProvider pushProvider, {
    required bool isVoIP,
  }) {
    final tokenKey = isVoIP ? userDeviceTokenVoIPKey : userDeviceTokenKey;
    final unregistrations = _unregistrations;
    final unregistered = failureWithError<None>('The device was unregistered');

    return _registrations.run(
      (token, unregistrations),
      () => runCatchingResult(() async {
        final preferences = await _preferences;
        if (unregistrations != _unregistrations) return unregistered;
        if (preferences.getString(tokenKey) == token) {
          return const Result.success(none);
        }

        final result = await _client.createDevice(
          id: token,
          voipToken: isVoIP,
          pushProvider: pushProvider.type,
          pushProviderName: pushProvider.name,
        );
        if (unregistrations != _unregistrations) return unregistered;

        if (result.isSuccess) {
          await preferences.setString(tokenKey, token);
        } else {
          _logger.w(() => 'Registering the push token failed: $result');
        }
        return result;
      }),
    );
  }

  /// Stops registering and unregisters the device's push tokens.
  ///
  /// Fails if a token could not be unregistered.
  Future<Result<None>> unregisterDevice() async {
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
    final results = [
      for (final token in providerTokens) await _deleteDevice(token),
    ];

    // The APN token stored on a successful registration, which also covers
    // tokens registered before `registerApnDeviceToken` was disabled, plus
    // the current one if APN registration is enabled.
    final apnTokens = {
      ?preferences.getString(userDeviceTokenKey),
      if (_registersApnsToken) ?await _currentApnsToken(),
    };
    for (final apnToken in apnTokens) {
      results.add(await _deleteDevice(apnToken));
    }

    await removeStoredTokens();
    return _firstFailure(results);
  }

  Future<Result<None>> _deleteDevice(String token) async {
    final result = await _client.deleteDevice(id: token);
    // Already unregistered.
    if (result.getErrorOrNull()?.apiStatusCode == 404) {
      return const Result.success(none);
    }
    return result;
  }

  Result<None> _firstFailure(List<Result<None>> results) {
    return results.firstWhere(
      (result) => result.isFailure,
      orElse: () => const Result.success(none),
    );
  }

  // The current APNs token, or null when it cannot be read.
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

  void _stopTokenRefreshes() {
    for (final subscription in _subscriptions.values) {
      _logCancelFailure(subscription.cancel());
    }
    _subscriptions.clear();
    _lastTokens.clear();
  }

  // Lets [cancel] complete on its own, logging its failure.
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
