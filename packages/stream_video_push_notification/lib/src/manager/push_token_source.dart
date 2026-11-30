import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/stream_video.dart';

import '../../stream_video_push_notification_platform_interface.dart';
import 'ringing_event_broadcaster.dart';

/// One kind of device push token: where to read it and when it changes.
@internal
abstract class PushTokenSource {
  const PushTokenSource();

  /// The current token, or null when the platform has not issued one.
  Future<String?> token();

  /// Emits a token whenever the platform issues a new one.
  Stream<String> get onRefresh;

  /// The current token, when there is one, followed by every refresh.
  ///
  /// Refreshes are listened to before the current token is read, and held
  /// until it is emitted, so one the platform sends while the read is in
  /// flight is not lost and still comes after the token it replaces. A read
  /// that fails ends the stream, so the next registration reads again. A
  /// refresh that carries the token just read is left out.
  Stream<String> get tokens async* {
    final refreshes = ReplaySubject<String>();
    final subscription = onRefresh.listen(
      refreshes.add,
      onError: refreshes.addError,
      onDone: refreshes.close,
    );

    try {
      final current = await token();
      if (current != null) yield current;

      yield* refreshes.where((refreshed) => refreshed != current);
    } finally {
      await subscription.cancel();
      await refreshes.close();
    }
  }
}

/// The PushKit VoIP token of this device. iOS only; empty elsewhere.
@internal
final class VoIPTokenSource extends PushTokenSource {
  const VoIPTokenSource();

  @override
  Future<String?> token() async {
    if (!CurrentPlatform.isIos) return null;

    final token = await StreamVideoPushNotificationPlatform.instance
        .getDevicePushTokenVoIP();

    if (token.isEmpty) return null;
    return token;
  }

  /// Emits each new token PushKit issues. PushKit invalidating the token
  /// arrives as an empty one, which is left out: there is nothing to register
  /// until PushKit issues the next.
  @override
  Stream<String> get onRefresh {
    if (!CurrentPlatform.isIos) return const Stream.empty();

    return RingingEventBroadcaster.shared.onEvent
        .whereType<ActionDidUpdateDevicePushTokenVoip>()
        .map((event) => event.token)
        .where((token) => token.isNotEmpty);
  }
}

/// A push token the plugin reads natively: [token] asks the platform for it,
/// and [onRefresh] follows the tokens the platform sends as it issues them.
abstract class _NativePushTokenSource extends PushTokenSource {
  const _NativePushTokenSource(this._kind);

  final PushTokenKind _kind;

  /// Whether the platform the app runs on issues this kind of token.
  bool get _isIssuedHere;

  @override
  Future<String?> token() async {
    if (!_isIssuedHere) return null;

    final token = await StreamVideoPushNotificationPlatform.instance
        .getPushToken(_kind)
        .timeout(nativeTokenReadTimeout);

    if (token.isEmpty) return null;
    return token;
  }

  @override
  Stream<String> get onRefresh {
    if (!_isIssuedHere) return const Stream.empty();

    return StreamVideoPushNotificationPlatform.instance.onPushTokenUpdated
        .where((update) => update.kind == _kind && update.token.isNotEmpty)
        .map((update) => update.token);
  }
}

/// How long a read of a native push token may take before it counts as
/// failed. Firebase asks its servers for a token it does not have yet, and a
/// read that never answered would leave the device unregistered for the rest
/// of the session.
@internal
const nativeTokenReadTimeout = Duration(seconds: 30);

/// The APNs token of this device, which the plugin registers for when the
/// app sets `registerApnDeviceToken`. iOS only; null elsewhere. Used for the
/// missed-call pushes. Sent in uppercase hex, as Firebase Messaging reports
/// it, so a device registered before keeps its id.
@internal
final class ApnsTokenSource extends _NativePushTokenSource {
  const ApnsTokenSource() : super(PushTokenKind.apns);

  @override
  bool get _isIssuedHere => CurrentPlatform.isIos;
}

/// The Firebase Cloud Messaging token of this device, which the plugin reads
/// from the Firebase SDK the app set up. Android only; null elsewhere: an iOS
/// app that registers an FCM token passes its own token stream to
/// `StreamVideoPushProvider.firebase`.
@internal
final class FcmTokenSource extends _NativePushTokenSource {
  const FcmTokenSource() : super(PushTokenKind.fcm);

  @override
  bool get _isIssuedHere => CurrentPlatform.isAndroid;

  static var _loggedIos = false;

  @override
  Future<String?> token() {
    if (CurrentPlatform.isIos && !_loggedIos) {
      _loggedIos = true;
      taggedLogger(tag: 'SV:PNTokens').w(
        () =>
            'StreamVideoPushProvider.firebase registers no FCM token on iOS; '
            'pass a tokenStreamProvider that reads it from Firebase Messaging',
      );
    }
    return super.token();
  }

  /// Empty: the plugin does not hear about Firebase issuing a new token. So
  /// [tokens] ends after the current one, and the next registration reads the
  /// token again.
  @override
  Stream<String> get onRefresh => const Stream.empty();
}
