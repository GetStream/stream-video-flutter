import 'package:meta/meta.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart';

import 'audio_only_webrtc_engine.dart';

/// Registers the WebRTC plugin's engine.
///
/// Flutter's plugin registrant calls [registerWith] before the app's `main`,
/// and before the entry point of every Flutter engine the app starts, such as
/// one for a background push.
@internal
// ignore: avoid_classes_with_only_static_members, the shape Flutter's plugin registrant calls
class AudioOnlyWebRtcRegistrant {
  /// Registers an [AudioOnlyWebRtcEngine] as `WebRtcEngine.instance`, unless
  /// an engine is registered already.
  static void registerWith() {
    if (!WebRtcEngine.isRegistered) {
      WebRtcEngine.instance = AudioOnlyWebRtcEngine();
    }
  }
}
