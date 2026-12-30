//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class HLSPlayerEvent {
  /// Returns a new [HLSPlayerEvent] instance.
  HLSPlayerEvent({
    this.data = const {},
    required this.timestamp,
    required this.type,
  });

  Map<String, Object> data;

  /// Unix time in milliseconds when the event happened on the client. Not used for dating: the server dates the event at the time it receives the report
  int timestamp;

  /// Event type, e.g. stall_start, stall_end, quality_change, error
  String type;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HLSPlayerEvent &&
          other.data == data &&
          other.timestamp == timestamp &&
          other.type == type;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (data.hashCode) + (timestamp.hashCode) + (type.hashCode);

  @override
  String toString() =>
      'HLSPlayerEvent[data=$data, timestamp=$timestamp, type=$type]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'data'] = this.data;
    json[r'timestamp'] = this.timestamp;
    json[r'type'] = this.type;
    return json;
  }

  /// Returns a new [HLSPlayerEvent] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static HLSPlayerEvent? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "HLSPlayerEvent[$key]" is missing from JSON.');
          assert(json[key] != null,
              'Required key "HLSPlayerEvent[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return HLSPlayerEvent(
        data: mapCastOfType<String, Object>(json, r'data') ?? const {},
        timestamp: mapValueOfType<int>(json, r'timestamp')!,
        type: mapValueOfType<String>(json, r'type')!,
      );
    }
    return null;
  }

  static List<HLSPlayerEvent>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <HLSPlayerEvent>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = HLSPlayerEvent.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, HLSPlayerEvent> mapFromJson(dynamic json) {
    final map = <String, HLSPlayerEvent>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = HLSPlayerEvent.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of HLSPlayerEvent-objects as value to a dart map
  static Map<String, List<HLSPlayerEvent>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<HLSPlayerEvent>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = HLSPlayerEvent.listFromJson(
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
    'timestamp',
    'type',
  };
}
