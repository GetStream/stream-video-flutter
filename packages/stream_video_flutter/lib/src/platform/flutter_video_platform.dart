import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:collection/collection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:stream_video/stream_video.dart';
import 'package:system_info2/system_info2.dart';
import 'package:thermal/thermal.dart';

import 'browser_brands.dart';
import 'web_browser.dart';

const _tag = 'SV:FlutterPlatform';

/// Registers [FlutterVideoPlatform] as stream_video's platform services,
/// unless services are registered already.
@internal
void registerFlutterVideoPlatform() {
  if (StreamVideoPlatform.isRegistered) return;
  StreamVideoPlatform.instance = FlutterVideoPlatform();
}

/// stream_video's platform services on Flutter.
@internal
final class FlutterVideoPlatform extends StreamVideoPlatform {
  FlutterVideoPlatform({
    @visibleForTesting DeviceInfoPlugin? deviceInfo,
    @visibleForTesting Future<List<WebBrowser>?> Function()? browserBrands,
  }) : _deviceInfo = deviceInfo ?? DeviceInfoPlugin(),
       _browserBrands = browserBrands ?? readBrowserBrands;

  final DeviceInfoPlugin _deviceInfo;
  final Future<List<WebBrowser>?> Function() _browserBrands;

  late final _battery = Battery();
  late final _thermal = Thermal();
  late final _connectivityChanges = Connectivity().onConnectivityChanged.map(
    (_) {},
  );

  @override
  Stream<VideoLifecycleState> appLifecycleStates() {
    // The app lifecycle is not followed on web.
    if (kIsWeb) return const Stream.empty();

    final controller = StreamController<VideoLifecycleState>();
    final observer = _LifecycleObserver(controller.add);
    controller.onListen = () {
      WidgetsBinding.instance.addObserver(observer);
      final state = WidgetsBinding.instance.lifecycleState;
      if (state != null) controller.add(state.toVideoLifecycleState());
    };
    controller.onCancel = () {
      WidgetsBinding.instance.removeObserver(observer);
      controller.close();
    };
    return controller.stream;
  }

  @override
  RtcVideoDimension? screenDimension() {
    final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
    if (view == null) return null;

    final dimension = RtcVideoDimension(
      width: view.physicalSize.width.toInt(),
      height: view.physicalSize.height.toInt(),
    );

    // No size yet, for example when the app was started in the background.
    return dimension.isEmpty ? null : dimension;
  }

  /// Whether the battery is read on this platform.
  static bool get _readsBattery =>
      CurrentPlatform.isAndroid ||
      CurrentPlatform.isIos ||
      CurrentPlatform.isMacOS ||
      CurrentPlatform.isWindows;

  /// Whether the thermal status is read on this platform.
  static bool get _readsThermal =>
      CurrentPlatform.isAndroid || CurrentPlatform.isIos;

  @override
  Future<int?> batteryLevel() async {
    if (!_readsBattery) return null;
    return _battery.batteryLevel;
  }

  @override
  Future<bool?> isInBatterySaveMode() async {
    if (!_readsBattery) return null;
    return _battery.isInBatterySaveMode;
  }

  @override
  Future<DeviceThermalStatus?> thermalStatus() async {
    if (!_readsThermal) return null;
    final status = await _thermal.thermalStatus;
    return status.toDeviceThermalStatus();
  }

  @override
  Stream<DeviceThermalStatus> thermalStatusChanges() {
    if (!_readsThermal) return const Stream.empty();
    return _thermal.onThermalStatusChanged.map(
      (status) => status.toDeviceThermalStatus(),
    );
  }

  @override
  Stream<void> connectivityChanges() => _connectivityChanges;

  @override
  void printLine(String line) => debugPrint(line);

  @override
  Future<PlatformEnvironment> environment() async {
    String? appName;
    String? appVersion;
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appName = packageInfo.appName;
      appVersion = packageInfo.version;
    } catch (e, stk) {
      streamLog.e(_tag, () => '[environment] package info failed: $e\n$stk');
    }

    try {
      return switch (CurrentPlatform.type) {
        PlatformType.android => await _androidEnvironment(appName, appVersion),
        PlatformType.ios => await _iosEnvironment(appName, appVersion),
        PlatformType.macOS => await _macOsEnvironment(appName, appVersion),
        PlatformType.windows => await _windowsEnvironment(appName, appVersion),
        PlatformType.linux => await _linuxEnvironment(appName, appVersion),
        PlatformType.web => await _webEnvironment(appName, appVersion),
        _ => PlatformEnvironment(appName: appName, appVersion: appVersion),
      };
    } catch (e, stk) {
      streamLog.e(_tag, () => '[environment] platform info failed: $e\n$stk');
      return PlatformEnvironment(appName: appName, appVersion: appVersion);
    }
  }

  Future<PlatformEnvironment> _androidEnvironment(
    String? appName,
    String? appVersion,
  ) async {
    final info = await _deviceInfo.androidInfo;
    return PlatformEnvironment(
      appName: appName,
      appVersion: appVersion,
      osVersion: info.version.release,
      osArchitecture: SysInfo.rawKernelArchitecture,
      deviceModel: '${info.manufacturer} ${info.model}',
    );
  }

  Future<PlatformEnvironment> _iosEnvironment(
    String? appName,
    String? appVersion,
  ) async {
    final info = await _deviceInfo.iosInfo;
    return PlatformEnvironment(
      appName: appName,
      appVersion: appVersion,
      osVersion: info.systemVersion,
      deviceModel: info.utsname.machine,
    );
  }

  Future<PlatformEnvironment> _macOsEnvironment(
    String? appName,
    String? appVersion,
  ) async {
    final info = await _deviceInfo.macOsInfo;
    return PlatformEnvironment(
      appName: appName,
      appVersion: appVersion,
      osVersion:
          '${info.majorVersion}.${info.minorVersion}.${info.patchVersion}',
      osArchitecture: info.arch,
      deviceModel: info.model,
      deviceVersion: info.osRelease,
    );
  }

  Future<PlatformEnvironment> _windowsEnvironment(
    String? appName,
    String? appVersion,
  ) async {
    final info = await _deviceInfo.windowsInfo;
    return PlatformEnvironment(
      appName: appName,
      appVersion: appVersion,
      osVersion:
          '${info.majorVersion}.${info.minorVersion}.${info.buildNumber}',
      osArchitecture: info.buildLabEx,
    );
  }

  Future<PlatformEnvironment> _linuxEnvironment(
    String? appName,
    String? appVersion,
  ) async {
    final info = await _deviceInfo.linuxInfo;
    return PlatformEnvironment(
      appName: appName,
      appVersion: appVersion,
      osVersion: '${info.name} ${info.version}',
    );
  }

  Future<PlatformEnvironment> _webEnvironment(
    String? appName,
    String? appVersion,
  ) async {
    final info = await _deviceInfo.webBrowserInfo;
    final browser = await _browserFromBrands() ?? _browserFromUserAgent(info);
    return PlatformEnvironment(
      appName: appName,
      appVersion: appVersion,
      browserName: browser?.name ?? info.browserName.name,
      browserVersion: browser?.version,
    );
  }

  /// The browser from the client hints, which Chromium browsers have.
  Future<WebBrowser?> _browserFromBrands() async {
    try {
      final brands = await _browserBrands();
      return brands == null ? null : webBrowserFromBrands(brands);
    } catch (e, stk) {
      streamLog.w(_tag, () => '[environment] client hints failed: $e\n$stk');
      return null;
    }
  }

  static WebBrowser? _browserFromUserAgent(WebBrowserInfo info) {
    final userAgent = info.userAgent;
    return userAgent == null ? null : webBrowserFromUserAgent(userAgent);
  }
}

class _LifecycleObserver extends WidgetsBindingObserver {
  _LifecycleObserver(this.onStateChanged);

  final void Function(VideoLifecycleState state) onStateChanged;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    onStateChanged(state.toVideoLifecycleState());
  }
}

extension on AppLifecycleState {
  VideoLifecycleState toVideoLifecycleState() {
    return switch (this) {
      AppLifecycleState.resumed => VideoLifecycleState.resumed,
      AppLifecycleState.inactive => VideoLifecycleState.inactive,
      AppLifecycleState.hidden => VideoLifecycleState.hidden,
      AppLifecycleState.paused => VideoLifecycleState.paused,
      AppLifecycleState.detached => VideoLifecycleState.detached,
    };
  }
}

extension on ThermalStatus {
  DeviceThermalStatus toDeviceThermalStatus() {
    return switch (this) {
      ThermalStatus.none => DeviceThermalStatus.none,
      ThermalStatus.light => DeviceThermalStatus.light,
      ThermalStatus.moderate => DeviceThermalStatus.moderate,
      ThermalStatus.severe => DeviceThermalStatus.severe,
      ThermalStatus.critical => DeviceThermalStatus.critical,
      ThermalStatus.emergency => DeviceThermalStatus.emergency,
      ThermalStatus.shutdown => DeviceThermalStatus.shutdown,
    };
  }
}
