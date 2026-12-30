import 'package:meta/meta.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

/// Noise cancellation that runs in the browser.
@internal
abstract interface class BrowserNoiseCancellation {
  /// Applies the client options of the call type that joined last.
  void configure(Map<String, Object?> callExtraOptions);

  /// Whether this browser runs the configured engine, and the engine allows
  /// turning it on by itself.
  Future<bool> canAutoEnable();

  /// Whether noise cancellation is on.
  Future<bool> isEnabled();

  /// Turns noise cancellation on or off. Enabling throws
  /// [UnsupportedError] where the browser does not run the engine.
  Future<void> setEnabled(bool enabled);

  /// The microphone filter that runs the engine.
  rtc.AudioFilter get filter;
}
