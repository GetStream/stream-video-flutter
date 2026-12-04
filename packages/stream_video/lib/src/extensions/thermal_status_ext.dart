import '../platform/stream_video_platform.dart';
import '../../../protobuf/video/sfu/models/models.pb.dart' as sfu_models;

extension ThermalStatusExt on DeviceThermalStatus {
  sfu_models.AndroidThermalState toAndroidThermalState() {
    return switch (this) {
      DeviceThermalStatus.none =>
        sfu_models.AndroidThermalState.ANDROID_THERMAL_STATE_NONE,
      DeviceThermalStatus.light =>
        sfu_models.AndroidThermalState.ANDROID_THERMAL_STATE_LIGHT,
      DeviceThermalStatus.moderate =>
        sfu_models.AndroidThermalState.ANDROID_THERMAL_STATE_MODERATE,
      DeviceThermalStatus.severe =>
        sfu_models.AndroidThermalState.ANDROID_THERMAL_STATE_SEVERE,
      DeviceThermalStatus.critical =>
        sfu_models.AndroidThermalState.ANDROID_THERMAL_STATE_CRITICAL,
      DeviceThermalStatus.emergency =>
        sfu_models.AndroidThermalState.ANDROID_THERMAL_STATE_EMERGENCY,
      DeviceThermalStatus.shutdown =>
        sfu_models.AndroidThermalState.ANDROID_THERMAL_STATE_SHUTDOWN,
    };
  }

  sfu_models.AppleThermalState toAppleThermalState() {
    return switch (this) {
      DeviceThermalStatus.none =>
        sfu_models.AppleThermalState.APPLE_THERMAL_STATE_NOMINAL,
      DeviceThermalStatus.light =>
        sfu_models.AppleThermalState.APPLE_THERMAL_STATE_FAIR,
      DeviceThermalStatus.moderate =>
        sfu_models.AppleThermalState.APPLE_THERMAL_STATE_FAIR,
      DeviceThermalStatus.severe =>
        sfu_models.AppleThermalState.APPLE_THERMAL_STATE_SERIOUS,
      DeviceThermalStatus.critical =>
        sfu_models.AppleThermalState.APPLE_THERMAL_STATE_CRITICAL,
      DeviceThermalStatus.emergency =>
        sfu_models.AppleThermalState.APPLE_THERMAL_STATE_CRITICAL,
      DeviceThermalStatus.shutdown =>
        sfu_models.AppleThermalState.APPLE_THERMAL_STATE_CRITICAL,
    };
  }
}
