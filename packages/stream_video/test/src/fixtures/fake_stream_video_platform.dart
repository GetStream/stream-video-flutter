import 'package:stream_video/stream_video.dart';

/// Platform services that report what the test sets.
final class FakeStreamVideoPlatform extends StreamVideoPlatform {
  FakeStreamVideoPlatform({
    this.screen,
    this.batterySaveMode,
    this.battery,
    this.thermal,
    this.environmentInfo = const PlatformEnvironment(),
    this.thermalChanges = const Stream.empty(),
  });

  /// The size [screenDimension] reports.
  RtcVideoDimension? screen;

  /// Answers [isInBatterySaveMode]; unknown when null.
  Future<bool?> Function()? batterySaveMode;

  /// The level [batteryLevel] reports.
  int? battery;

  /// The status [thermalStatus] reports.
  DeviceThermalStatus? thermal;

  /// What [environment] reports.
  PlatformEnvironment environmentInfo;

  /// What [thermalStatusChanges] reports.
  Stream<DeviceThermalStatus> thermalChanges;

  @override
  RtcVideoDimension? screenDimension() => screen;

  @override
  Future<bool?> isInBatterySaveMode() async => batterySaveMode?.call();

  @override
  Future<int?> batteryLevel() async => battery;

  @override
  Future<DeviceThermalStatus?> thermalStatus() async => thermal;

  @override
  Future<PlatformEnvironment> environment() async => environmentInfo;

  @override
  Stream<DeviceThermalStatus> thermalStatusChanges() => thermalChanges;
}
