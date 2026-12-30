export 'package:stream_dart_webrtc/stream_dart_webrtc.dart'
    show webRtcCapabilities;

/// Native video effects do not run in the browser.
Future<void> setVideoEffects(
  String trackId, {
  required List<String> names,
}) async {
  throw UnsupportedError('setVideoEffects() is not supported on web');
}
