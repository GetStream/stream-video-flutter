// The WebRTC calls that differ per platform. On web they come from
// stream_dart_webrtc, so the web build does not import the native plugin.
export 'webrtc_platform_native.dart'
    if (dart.library.js_interop) 'webrtc_platform_web.dart';
