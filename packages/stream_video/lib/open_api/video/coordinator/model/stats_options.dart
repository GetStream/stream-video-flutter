//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class StatsOptions {
  /// Returns a new [StatsOptions] instance.
  StatsOptions({
    this.enableHlsStats,
    required this.enableRtcStats,
    this.reportingHlsIntervalMs,
    required this.reportingIntervalMs,
  });

  /// Whether to send HLS stats reports when playing the call over HLS (beta)
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? enableHlsStats;

  /// Whether to send WebRTC stats reports
  bool enableRtcStats;

  /// How often to send HLS stats reports when playing the call over HLS, in milliseconds (beta)
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? reportingHlsIntervalMs;

  /// How often to send WebRTC stats reports, in milliseconds
  int reportingIntervalMs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatsOptions &&
          other.enableHlsStats == enableHlsStats &&
          other.enableRtcStats == enableRtcStats &&
          other.reportingHlsIntervalMs == reportingHlsIntervalMs &&
          other.reportingIntervalMs == reportingIntervalMs;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (enableHlsStats == null ? 0 : enableHlsStats!.hashCode) +
      (enableRtcStats.hashCode) +
      (reportingHlsIntervalMs == null ? 0 : reportingHlsIntervalMs!.hashCode) +
      (reportingIntervalMs.hashCode);

  @override
  String toString() =>
      'StatsOptions[enableHlsStats=$enableHlsStats, enableRtcStats=$enableRtcStats, reportingHlsIntervalMs=$reportingHlsIntervalMs, reportingIntervalMs=$reportingIntervalMs]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.enableHlsStats != null) {
      json[r'enable_hls_stats'] = this.enableHlsStats;
    } else {
      json[r'enable_hls_stats'] = null;
    }
    json[r'enable_rtc_stats'] = this.enableRtcStats;
    if (this.reportingHlsIntervalMs != null) {
      json[r'reporting_hls_interval_ms'] = this.reportingHlsIntervalMs;
    } else {
      json[r'reporting_hls_interval_ms'] = null;
    }
    json[r'reporting_interval_ms'] = this.reportingIntervalMs;
    return json;
  }

  /// Returns a new [StatsOptions] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StatsOptions? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'enable_rtc_stats'),
            'Required key "StatsOptions[enable_rtc_stats]" is missing from JSON.');
        assert(json[r'enable_rtc_stats'] != null,
            'Required key "StatsOptions[enable_rtc_stats]" has a null value in JSON.');
        assert(json.containsKey(r'reporting_interval_ms'),
            'Required key "StatsOptions[reporting_interval_ms]" is missing from JSON.');
        assert(json[r'reporting_interval_ms'] != null,
            'Required key "StatsOptions[reporting_interval_ms]" has a null value in JSON.');
        return true;
      }());

      return StatsOptions(
        enableHlsStats: mapValueOfType<bool>(json, r'enable_hls_stats'),
        enableRtcStats: mapValueOfType<bool>(json, r'enable_rtc_stats')!,
        reportingHlsIntervalMs:
            mapValueOfType<int>(json, r'reporting_hls_interval_ms'),
        reportingIntervalMs:
            mapValueOfType<int>(json, r'reporting_interval_ms')!,
      );
    }
    return null;
  }

  static List<StatsOptions> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <StatsOptions>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StatsOptions.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StatsOptions> mapFromJson(dynamic json) {
    final map = <String, StatsOptions>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StatsOptions.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StatsOptions-objects as value to a dart map
  static Map<String, List<StatsOptions>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<StatsOptions>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StatsOptions.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'enable_rtc_stats',
    'reporting_interval_ms',
  };
}
