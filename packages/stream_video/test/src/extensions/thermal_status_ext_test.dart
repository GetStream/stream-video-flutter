import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/protobuf/video/sfu/models/models.pb.dart';
import 'package:stream_video/src/extensions/thermal_status_ext.dart';
import 'package:stream_video/stream_video.dart';

void main() {
  const expected = {
    DeviceThermalStatus.none: (
      AndroidThermalState.ANDROID_THERMAL_STATE_NONE,
      AppleThermalState.APPLE_THERMAL_STATE_NOMINAL,
    ),
    DeviceThermalStatus.light: (
      AndroidThermalState.ANDROID_THERMAL_STATE_LIGHT,
      AppleThermalState.APPLE_THERMAL_STATE_FAIR,
    ),
    DeviceThermalStatus.moderate: (
      AndroidThermalState.ANDROID_THERMAL_STATE_MODERATE,
      AppleThermalState.APPLE_THERMAL_STATE_FAIR,
    ),
    DeviceThermalStatus.severe: (
      AndroidThermalState.ANDROID_THERMAL_STATE_SEVERE,
      AppleThermalState.APPLE_THERMAL_STATE_SERIOUS,
    ),
    DeviceThermalStatus.critical: (
      AndroidThermalState.ANDROID_THERMAL_STATE_CRITICAL,
      AppleThermalState.APPLE_THERMAL_STATE_CRITICAL,
    ),
    DeviceThermalStatus.emergency: (
      AndroidThermalState.ANDROID_THERMAL_STATE_EMERGENCY,
      AppleThermalState.APPLE_THERMAL_STATE_CRITICAL,
    ),
    DeviceThermalStatus.shutdown: (
      AndroidThermalState.ANDROID_THERMAL_STATE_SHUTDOWN,
      AppleThermalState.APPLE_THERMAL_STATE_CRITICAL,
    ),
  };

  test('every thermal status has a mapping', () {
    expect(expected.keys, unorderedEquals(DeviceThermalStatus.values));
  });

  for (final MapEntry(key: status, value: (android, apple))
      in expected.entries) {
    test('$status maps to $android and $apple', () {
      expect(status.toAndroidThermalState(), android);
      expect(status.toAppleThermalState(), apple);
    });
  }
}
