// A manager of the app's own is not required to have these commands, so it
// is reached dynamically.
// ignore_for_file: avoid_dynamic_calls

import 'package:stream_video/stream_video.dart';

import 'stream_video_push_notification.dart';

final _logger = taggedLogger(tag: 'SV:PNManager');

/// Native call commands callable on any [PushNotificationManager], such as
/// `StreamVideo.pushNotificationManager`.
///
/// Each runs on the manager itself when it is a
/// [StreamVideoPushNotificationManager]. A manager of the app's own gets the
/// call if it has a method of that name and signature; if it has none,
/// nothing is done, a warning is logged, and [getDevicePushTokenVoIP] answers
/// null.
extension PushNotificationManagerCommands on PushNotificationManager {
  Future<T?> _forward<T>(
    String command,
    Future<T?> Function(StreamVideoPushNotificationManager manager) sdk,
    Object? Function(dynamic manager) other,
  ) async {
    final manager = this;
    if (manager is StreamVideoPushNotificationManager) return sdk(manager);

    // Only the invocation is guarded: a missing method throws here, while an
    // error from an `async` command reaches the caller through its future. A
    // command that is not `async` and throws a NoSuchMethodError itself is
    // logged as missing too.
    final Object? result;
    try {
      result = other(manager);
      // A manager without the command is a supported case, not a bug.
      // ignore: avoid_catching_errors
    } on NoSuchMethodError catch (error, stackTrace) {
      _logger.w(
        () =>
            '[$command] ${manager.runtimeType} has no matching $command, so '
            'nothing is done: $error\n$stackTrace',
      );
      return null;
    }
    // A command may answer with a plain value as well as a future.
    final value = result is Future<Object?> ? await result : result;
    return value as T?;
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call startOutgoingCall on it.',
  )
  Future<void> startOutgoingCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
  }) {
    return _forward(
      'startOutgoingCall',
      (manager) => manager.startOutgoingCall(
        uuid: uuid,
        callCid: callCid,
        avatar: avatar,
        handle: handle,
        callerName: callerName,
        hasVideo: hasVideo,
      ),
      (manager) => manager.startOutgoingCall(
        uuid: uuid,
        callCid: callCid,
        avatar: avatar,
        handle: handle,
        callerName: callerName,
        hasVideo: hasVideo,
      ),
    );
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call muteCall on it.',
  )
  Future<void> muteCall(String uuid, {bool isMuted = true}) {
    return _forward(
      'muteCall',
      (manager) => manager.muteCall(uuid, isMuted: isMuted),
      (manager) => manager.muteCall(uuid, isMuted: isMuted),
    );
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call holdCall on it.',
  )
  Future<void> holdCall(String uuid, {bool isOnHold = true}) {
    return _forward(
      'holdCall',
      (manager) => manager.holdCall(uuid, isOnHold: isOnHold),
      (manager) => manager.holdCall(uuid, isOnHold: isOnHold),
    );
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call endCall on it.',
  )
  Future<void> endCall(String uuid) {
    return _forward(
      'endCall',
      (manager) => manager.endCall(uuid),
      (manager) => manager.endCall(uuid),
    );
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call endCallByCid on it.',
  )
  Future<void> endCallByCid(String cid, {bool silent = false}) {
    return _forward(
      'endCallByCid',
      (manager) => manager.endCallByCid(cid, silent: silent),
      (manager) => manager.endCallByCid(cid, silent: silent),
    );
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call endAllCalls on it.',
  )
  Future<void> endAllCalls() {
    return _forward(
      'endAllCalls',
      (manager) => manager.endAllCalls(),
      (manager) => manager.endAllCalls(),
    );
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call setCallConnected on it.',
  )
  Future<void> setCallConnected(String uuid) {
    return _forward(
      'setCallConnected',
      (manager) => manager.setCallConnected(uuid),
      (manager) => manager.setCallConnected(uuid),
    );
  }

  @Deprecated(
    'Cast to StreamVideoPushNotificationManager and call getDevicePushTokenVoIP on it.',
  )
  Future<String?> getDevicePushTokenVoIP() {
    return _forward(
      'getDevicePushTokenVoIP',
      (manager) => manager.getDevicePushTokenVoIP(),
      (manager) => manager.getDevicePushTokenVoIP(),
    );
  }
}
