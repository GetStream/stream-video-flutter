// An app's own manager implemented these commands without core's interface
// declaring them any more, so they are reached dynamically.
// ignore_for_file: avoid_dynamic_calls

import 'package:stream_video/stream_video.dart';

import 'stream_video_push_notification.dart';

final _logger = taggedLogger(tag: 'SV:PNManager');

/// The native call commands that core's [PushNotificationManager] declared
/// before they moved to [StreamVideoPushNotificationManager], kept so code
/// that calls them through `StreamVideo.pushNotificationManager` still
/// compiles.
///
/// Each forwards to the [StreamVideoPushNotificationManager] the client was
/// created with. Another implementation gets the call if it has a method of
/// that name, as every implementation of the earlier interface does; if it
/// has none, nothing is done, a warning is logged, and
/// [getDevicePushTokenVoIP] answers null.
extension PushNotificationManagerCommands on PushNotificationManager {
  Future<T?> _forward<T>(
    String command,
    Future<T?> Function(StreamVideoPushNotificationManager manager) sdk,
    Future<Object?> Function(dynamic manager) other,
  ) async {
    final manager = this;
    if (manager is StreamVideoPushNotificationManager) return sdk(manager);

    try {
      return await other(manager) as T?;
      // A manager without the command is a supported case, not a bug.
      // ignore: avoid_catching_errors
    } on NoSuchMethodError catch (error) {
      _logger.w(
        () =>
            '[$command] ${manager.runtimeType} does not implement it, so '
            'nothing is done: $error',
      );
      return null;
    }
  }

  @Deprecated(
    'Use StreamVideoPushNotificationManager.startOutgoingCall instead.',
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
      (manager) async => manager.startOutgoingCall(
        uuid: uuid,
        callCid: callCid,
        avatar: avatar,
        handle: handle,
        callerName: callerName,
        hasVideo: hasVideo,
      ),
    );
  }

  @Deprecated('Use StreamVideoPushNotificationManager.muteCall instead.')
  Future<void> muteCall(String uuid, {bool isMuted = true}) {
    return _forward(
      'muteCall',
      (manager) => manager.muteCall(uuid, isMuted: isMuted),
      (manager) async => manager.muteCall(uuid, isMuted: isMuted),
    );
  }

  @Deprecated('Use StreamVideoPushNotificationManager.holdCall instead.')
  Future<void> holdCall(String uuid, {bool isOnHold = true}) {
    return _forward(
      'holdCall',
      (manager) => manager.holdCall(uuid, isOnHold: isOnHold),
      (manager) async => manager.holdCall(uuid, isOnHold: isOnHold),
    );
  }

  @Deprecated('Use StreamVideoPushNotificationManager.endCall instead.')
  Future<void> endCall(String uuid) {
    return _forward(
      'endCall',
      (manager) => manager.endCall(uuid),
      (manager) async => manager.endCall(uuid),
    );
  }

  @Deprecated('Use StreamVideoPushNotificationManager.endCallByCid instead.')
  Future<void> endCallByCid(String cid, {bool silent = false}) {
    return _forward(
      'endCallByCid',
      (manager) => manager.endCallByCid(cid, silent: silent),
      (manager) async => manager.endCallByCid(cid, silent: silent),
    );
  }

  @Deprecated('Use StreamVideoPushNotificationManager.endAllCalls instead.')
  Future<void> endAllCalls() {
    return _forward(
      'endAllCalls',
      (manager) => manager.endAllCalls(),
      (manager) async => manager.endAllCalls(),
    );
  }

  @Deprecated(
    'Use StreamVideoPushNotificationManager.setCallConnected instead.',
  )
  Future<void> setCallConnected(String uuid) {
    return _forward(
      'setCallConnected',
      (manager) => manager.setCallConnected(uuid),
      (manager) async => manager.setCallConnected(uuid),
    );
  }

  @Deprecated(
    'Use StreamVideoPushNotificationManager.getDevicePushTokenVoIP instead.',
  )
  Future<String?> getDevicePushTokenVoIP() {
    return _forward(
      'getDevicePushTokenVoIP',
      (manager) => manager.getDevicePushTokenVoIP(),
      (manager) async => manager.getDevicePushTokenVoIP(),
    );
  }
}
