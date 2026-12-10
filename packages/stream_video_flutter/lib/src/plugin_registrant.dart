import 'package:flutter/foundation.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart';

import 'platform/flutter_video_platform.dart';

/// Registers Flutter's platform services for stream_video, and the WebRTC
/// plugin's engine, which stream_video uses on Android, iOS, macOS, Windows
/// and Linux.
///
/// Flutter's plugin registrant calls [registerWith] before the app's `main`,
/// and before the entry point of every Flutter engine the app starts, such as
/// one for a background push.
@internal
// ignore: avoid_classes_with_only_static_members, the shape Flutter's plugin registrant calls
class StreamVideoFlutterRegistrant {
  /// Registers a [NativeWebRtcEngine] as `WebRtcEngine.instance` and a
  /// [FlutterVideoPlatform] as `StreamVideoPlatform.instance`, unless they
  /// are registered already.
  static void registerWith() {
    if (!WebRtcEngine.isRegistered) {
      WebRtcEngine.instance = NativeWebRtcEngine();
    }
    registerFlutterVideoPlatform();
  }
}
