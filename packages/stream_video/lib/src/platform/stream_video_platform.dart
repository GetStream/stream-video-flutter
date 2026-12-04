import 'dart:async';

import 'package:meta/meta.dart';

import '../lifecycle/video_lifecycle_state.dart';
import '../webrtc/model/rtc_video_dimension.dart';

/// Platform services that stream_video cannot provide in plain Dart, such as
/// the app lifecycle, the battery and device info.
///
/// Each method has a default that reports nothing. stream_video_flutter
/// registers Flutter's implementation before the app's `main`, so Flutter
/// apps register nothing themselves. Another framework can extend this class
/// and set [instance] before creating `StreamVideo`.
abstract base class StreamVideoPlatform {
  /// Creates platform services; override the methods the platform supports.
  const StreamVideoPlatform();

  static StreamVideoPlatform? _instance;

  /// The registered platform services, or defaults that report nothing.
  static StreamVideoPlatform get instance =>
      _instance ?? const _DefaultStreamVideoPlatform();

  /// Registers [platform] as the services stream_video uses.
  static set instance(StreamVideoPlatform platform) => _instance = platform;

  /// Whether platform services were registered.
  static bool get isRegistered => _instance != null;

  /// Clears the registered services, for tests.
  @visibleForTesting
  static void reset() => _instance = null;

  /// The app's lifecycle states. The stream starts with the current state
  /// when it is known.
  Stream<VideoLifecycleState> appLifecycleStates() => const Stream.empty();

  /// The physical size of the app's main view, or null when unknown.
  RtcVideoDimension? screenDimension() => null;

  /// The battery level in percent, or null when unknown.
  Future<int?> batteryLevel() async => null;

  /// Whether the device is in battery saver or low power mode, or null when
  /// unknown.
  Future<bool?> isInBatterySaveMode() async => null;

  /// The device's thermal status, or null when unknown.
  Future<DeviceThermalStatus?> thermalStatus() async => null;

  /// Changes of the device's thermal status, or null when not reported.
  Stream<DeviceThermalStatus>? thermalStatusChanges() => null;

  /// Information about the app, device and browser.
  Future<PlatformEnvironment> environment() async =>
      const PlatformEnvironment();

  /// Fires when the network connectivity changes, which makes the network
  /// monitor check the connection at once. Null when not reported; the
  /// monitor then only checks on its interval.
  Stream<Object?>? connectivityChanges() => null;

  /// Writes one line of the console log.
  void printLine(String line) {
    // ignore: avoid_print
    print(line);
  }
}

final class _DefaultStreamVideoPlatform extends StreamVideoPlatform {
  const _DefaultStreamVideoPlatform();
}

/// The thermal status of the device, from none to shutdown.
enum DeviceThermalStatus {
  none,
  light,
  moderate,
  severe,
  critical,
  emergency,
  shutdown,
}

/// Information about the app, device and browser, reported to the SFU.
/// Unknown fields are null.
@immutable
final class PlatformEnvironment {
  const PlatformEnvironment({
    this.appName,
    this.appVersion,
    this.osVersion,
    this.osArchitecture,
    this.deviceModel,
    this.deviceVersion,
    this.browserName,
    this.browserVersion,
  });

  final String? appName;
  final String? appVersion;
  final String? osVersion;
  final String? osArchitecture;
  final String? deviceModel;
  final String? deviceVersion;
  final String? browserName;
  final String? browserVersion;
}
