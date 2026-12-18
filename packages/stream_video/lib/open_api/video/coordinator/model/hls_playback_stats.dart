//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class HLSPlaybackStats {
  /// Returns a new [HLSPlaybackStats] instance.
  HLSPlaybackStats({
    required this.bitrateKbps,
    required this.bufferLengthMs,
    required this.droppedFrames,
    required this.height,
    required this.liveLatencyMs,
    required this.maxStallDurationMs,
    required this.stallCount,
    required this.stallDurationMs,
    required this.watchDurationMs,
    required this.width,
  });

  /// Minimum value: 0
  int bitrateKbps;

  /// Minimum value: 0
  int bufferLengthMs;

  /// Minimum value: 0
  int droppedFrames;

  /// Minimum value: 0
  int height;

  /// Minimum value: 0
  int liveLatencyMs;

  /// Minimum value: 0
  int maxStallDurationMs;

  /// Minimum value: 0
  int stallCount;

  /// Minimum value: 0
  int stallDurationMs;

  /// Minimum value: 0
  int watchDurationMs;

  /// Minimum value: 0
  int width;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HLSPlaybackStats &&
          other.bitrateKbps == bitrateKbps &&
          other.bufferLengthMs == bufferLengthMs &&
          other.droppedFrames == droppedFrames &&
          other.height == height &&
          other.liveLatencyMs == liveLatencyMs &&
          other.maxStallDurationMs == maxStallDurationMs &&
          other.stallCount == stallCount &&
          other.stallDurationMs == stallDurationMs &&
          other.watchDurationMs == watchDurationMs &&
          other.width == width;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (bitrateKbps.hashCode) +
      (bufferLengthMs.hashCode) +
      (droppedFrames.hashCode) +
      (height.hashCode) +
      (liveLatencyMs.hashCode) +
      (maxStallDurationMs.hashCode) +
      (stallCount.hashCode) +
      (stallDurationMs.hashCode) +
      (watchDurationMs.hashCode) +
      (width.hashCode);

  @override
  String toString() =>
      'HLSPlaybackStats[bitrateKbps=$bitrateKbps, bufferLengthMs=$bufferLengthMs, droppedFrames=$droppedFrames, height=$height, liveLatencyMs=$liveLatencyMs, maxStallDurationMs=$maxStallDurationMs, stallCount=$stallCount, stallDurationMs=$stallDurationMs, watchDurationMs=$watchDurationMs, width=$width]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'bitrate_kbps'] = this.bitrateKbps;
    json[r'buffer_length_ms'] = this.bufferLengthMs;
    json[r'dropped_frames'] = this.droppedFrames;
    json[r'height'] = this.height;
    json[r'live_latency_ms'] = this.liveLatencyMs;
    json[r'max_stall_duration_ms'] = this.maxStallDurationMs;
    json[r'stall_count'] = this.stallCount;
    json[r'stall_duration_ms'] = this.stallDurationMs;
    json[r'watch_duration_ms'] = this.watchDurationMs;
    json[r'width'] = this.width;
    return json;
  }

  /// Returns a new [HLSPlaybackStats] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static HLSPlaybackStats? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "HLSPlaybackStats[$key]" is missing from JSON.');
          assert(json[key] != null,
              'Required key "HLSPlaybackStats[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return HLSPlaybackStats(
        bitrateKbps: mapValueOfType<int>(json, r'bitrate_kbps')!,
        bufferLengthMs: mapValueOfType<int>(json, r'buffer_length_ms')!,
        droppedFrames: mapValueOfType<int>(json, r'dropped_frames')!,
        height: mapValueOfType<int>(json, r'height')!,
        liveLatencyMs: mapValueOfType<int>(json, r'live_latency_ms')!,
        maxStallDurationMs:
            mapValueOfType<int>(json, r'max_stall_duration_ms')!,
        stallCount: mapValueOfType<int>(json, r'stall_count')!,
        stallDurationMs: mapValueOfType<int>(json, r'stall_duration_ms')!,
        watchDurationMs: mapValueOfType<int>(json, r'watch_duration_ms')!,
        width: mapValueOfType<int>(json, r'width')!,
      );
    }
    return null;
  }

  static List<HLSPlaybackStats>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <HLSPlaybackStats>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = HLSPlaybackStats.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, HLSPlaybackStats> mapFromJson(dynamic json) {
    final map = <String, HLSPlaybackStats>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = HLSPlaybackStats.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of HLSPlaybackStats-objects as value to a dart map
  static Map<String, List<HLSPlaybackStats>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<HLSPlaybackStats>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = HLSPlaybackStats.listFromJson(
          entry.value,
          growable: growable,
        );
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bitrate_kbps',
    'buffer_length_ms',
    'dropped_frames',
    'height',
    'live_latency_ms',
    'max_stall_duration_ms',
    'stall_count',
    'stall_duration_ms',
    'watch_duration_ms',
    'width',
  };
}
