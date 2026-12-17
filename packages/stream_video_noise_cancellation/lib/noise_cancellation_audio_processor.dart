/// Noise cancellation audio processor for Stream Video.
///
/// This library provides real-time noise cancellation capabilities
/// during video calls.
library;

import 'dart:developer' as developer;

import 'package:flutter/services.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart';

import 'src/web/browser_noise_cancellation.dart';
import 'src/web/web_noise_cancellation_options.dart';
import 'stream_video_noise_cancellation.dart';

export 'src/web/web_noise_cancellation_options.dart';

/// An [AudioProcessor] implementation that provides real-time noise cancellation.
///
/// Noise cancellation runs natively on Android and iOS, and in the browser on
/// web, with the engine the call type selects; see
/// [WebNoiseCancellationOptions]. Elsewhere, and in browsers that do not run
/// the engine, [isEnabled] and [deviceSupportsAdvancedAudioProcessing] report
/// false, turning it off does nothing and turning it on throws.
final class NoiseCancellationAudioProcessor extends AudioProcessor {
  /// Creates a new [NoiseCancellationAudioProcessor] instance, and registers
  /// the native processor. A registration that fails is tried again by the
  /// next call.
  ///
  /// [webOptions] set where the browser implementation loads from, and
  /// whether it runs on Safari. They are used on web only.
  NoiseCancellationAudioProcessor({
    WebNoiseCancellationOptions webOptions =
        const WebNoiseCancellationOptions(),
  }) : _browser = createBrowserNoiseCancellation(webOptions) {
    if (_browser == null) _registered().ignore();
  }

  /// The noise cancellation of the browser, on web.
  final BrowserNoiseCancellation? _browser;

  Future<void>? _registration;

  Future<void> _registered() => _registration ??= _register();

  Future<void> _register() async {
    try {
      await StreamVideoNoiseCancellation().registerProcessor();
    } catch (e, stk) {
      if (_isUnsupported(e)) {
        _log('Noise cancellation is not supported on this platform: $e');
        return;
      }
      _registration = null;
      _log(
        'Failed to register noise cancellation: $e',
        error: e,
        stackTrace: stk,
      );
    }
  }

  /// Returns whether noise cancellation is currently enabled.
  @override
  Future<bool> isEnabled() async {
    if (_browser case final browser?) return browser.isEnabled();
    await _registered();
    try {
      return await StreamVideoNoiseCancellation().isEnabled() ?? false;
    } catch (e, stk) {
      if (_isUnsupported(e)) return false;
      _log('Failed to read noise cancellation: $e', error: e, stackTrace: stk);
      rethrow;
    }
  }

  /// Enables or disables noise cancellation. Where it is not supported,
  /// enabling throws and disabling does nothing.
  @override
  Future<void> setEnabled(bool enabled) async {
    if (_browser case final browser?) return browser.setEnabled(enabled);
    await _registered();
    try {
      await StreamVideoNoiseCancellation().setEnabled(enabled);
    } catch (e, stk) {
      final unsupported = _isUnsupported(e);
      if (unsupported && !enabled) return;
      if (!unsupported) {
        _log(
          'Failed to turn noise cancellation ${enabled ? 'on' : 'off'}: $e',
          error: e,
          stackTrace: stk,
        );
      }
      rethrow;
    }
  }

  /// Checks if the current device supports advanced audio processing. On
  /// web, whether the browser runs the engine the call type selects.
  @override
  Future<bool> deviceSupportsAdvancedAudioProcessing() async {
    if (_browser case final browser?) return browser.canAutoEnable();
    await _registered();
    try {
      return await StreamVideoNoiseCancellation()
              .deviceSupportsAdvancedAudioProcessing() ??
          false;
    } catch (e, stk) {
      if (_isUnsupported(e)) return false;
      _log(
        'Failed to read the advanced audio processing support: $e',
        error: e,
        stackTrace: stk,
      );
      rethrow;
    }
  }

  /// On web, the filter that runs noise cancellation on the microphone.
  /// Null elsewhere, where it runs natively.
  @override
  AudioFilter? toFilter() => _browser?.filter;

  /// On web, picks the engine and its options from the call type's
  /// `noise_cancellation` client options. Does nothing elsewhere.
  @override
  void configure(AudioProcessorConfiguration configuration) {
    _browser?.configure(configuration.callExtraOptions);
  }

  static bool _isUnsupported(Object error) =>
      error is UnsupportedError || error is MissingPluginException;

  static void _log(String message, {Object? error, StackTrace? stackTrace}) {
    developer.log(
      message,
      name: 'SV:NoiseCancellationAudioProcessor',
      level: error == null ? 800 : 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
