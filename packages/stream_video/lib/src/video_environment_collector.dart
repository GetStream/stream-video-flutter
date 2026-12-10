import 'package:meta/meta.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart'
    show WebRtcEngine;

import '../globals.dart';
import '../stream_video.dart';
import 'platform/stream_video_platform.dart';
import 'video_environment.dart';

const _tag = 'SV:EnvCollector';

/// Collects platform and app info for [VideoEnvironment].
// ignore: avoid_classes_with_only_static_members
class VideoEnvironmentCollector {
  /// Override for testing. When set, replaces [collect] implementation.
  @visibleForTesting
  static Future<VideoEnvironment> Function()? override;

  /// Collects platform and app info and returns a fully-populated
  /// [VideoEnvironment].
  static Future<VideoEnvironment> collect() {
    return override?.call() ?? _collect();
  }

  static Future<VideoEnvironment> _collect() async {
    // The registered engine's, if any.
    final webrtcVersion = WebRtcEngine.isRegistered
        ? WebRtcEngine.instance.webRtcVersion
        : null;

    try {
      final platform = await StreamVideoPlatform.instance.environment();
      return VideoEnvironment(
        sdkVersion: streamVideoVersion,
        osName: CurrentPlatform.operatingSystem,
        appName: platform.appName,
        appVersion: platform.appVersion,
        osVersion: platform.osVersion,
        osArchitecture: platform.osArchitecture,
        deviceModel: platform.deviceModel,
        deviceVersion: platform.deviceVersion,
        browserName: platform.browserName,
        browserVersion: platform.browserVersion,
        webrtcVersion: webrtcVersion,
      );
    } catch (e, stk) {
      streamLog.e(
        _tag,
        () => '[collect] failed: $e\n$stk',
      );
      return VideoEnvironment(
        sdkVersion: streamVideoVersion,
        osName: CurrentPlatform.operatingSystem,
        webrtcVersion: webrtcVersion,
      );
    }
  }
}
