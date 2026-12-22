import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/stream_video.dart';

import '../../stream_video_push_notification_platform_interface.dart';

/// One kind of device push token: where to read it and when it changes.
@internal
abstract class PushTokenSource {
  const PushTokenSource();

  /// The current token, or null when the platform has not issued one.
  /// Throws when the platform failed to issue one.
  Future<String?> token();

  /// Emits a token whenever the platform issues a new one.
  Stream<String> get onRefresh;

  /// Whether [tokens] goes on to follow [onRefresh] after reading [current].
  /// When it does not, [tokens] ends after the current token, so the next
  /// registration reads the token again.
  @protected
  Future<bool> followsRefreshes(String? current) async => true;

  /// The current token, when there is one, followed by every refresh.
  ///
  /// Refreshes are listened to before the current token is read, and held
  /// until it is emitted, so one the platform sends while the read is in
  /// flight is not lost and still comes after the token it replaces. A read
  /// that fails ends the stream, so the next registration reads again, and so
  /// does a source that does not [followsRefreshes]. A refresh that carries
  /// the token emitted last is left out, as when the platform sends the token
  /// just read; a token that comes back after another one is not.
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
      if (!await followsRefreshes(current)) return;

      var last = current;
      yield* refreshes.where((refreshed) {
        if (refreshed == last) return false;
        last = refreshed;
        return true;
      });
    } finally {
      await subscription.cancel();
      await refreshes.close();
    }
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

    if (token == null || token.isEmpty) return null;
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
/// of the session. Also how long a registration waits for a token before it
/// reports a failure.
@internal
const nativeTokenReadTimeout = Duration(seconds: 30);

/// The PushKit VoIP token of this device. iOS only; null elsewhere. PushKit
/// invalidating the token arrives as an empty one, which is left out: there
/// is nothing to register until PushKit issues the next.
@internal
final class VoIPTokenSource extends _NativePushTokenSource {
  const VoIPTokenSource() : super(PushTokenKind.voip);

  @override
  bool get _isIssuedHere => CurrentPlatform.isIos;
}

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

  /// Whether the plugin hears of the tokens Firebase issues: only when its own
  /// Firebase messaging service is the one Firebase hands them to. Otherwise,
  /// or when the plugin cannot say, [tokens] ends after the current one, and
  /// the next registration reads the token again. So it does without a
  /// current token: Firebase may not have been set up yet, or failed to
  /// issue one, and does not report a token it already had once it does.
  @override
  Future<bool> followsRefreshes(String? current) async {
    if (current == null) return false;
    try {
      return await StreamVideoPushNotificationPlatform.instance
          .receivesPushTokenUpdates(PushTokenKind.fcm);
    } catch (error) {
      taggedLogger(tag: 'SV:PNTokens').w(
        () => 'Could not tell whether FCM token refreshes are heard: $error',
      );
      return false;
    }
  }
}
