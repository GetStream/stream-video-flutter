//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class GetOrCreateCallResponse {
  /// Returns a new [GetOrCreateCallResponse] instance.
  GetOrCreateCallResponse({
    required this.call,
    required this.created,
    required this.duration,
    this.members = const [],
    this.membership,
    this.ownCapabilities = const [],
    this.ringId,
  });

  CallResponse call;

  bool created;

  String duration;

  List<MemberResponse> members;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  MemberResponse? membership;

  List<OwnCapability> ownCapabilities;

  /// The id of the ring sent, when the request rang
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ringId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetOrCreateCallResponse &&
          other.call == call &&
          other.created == created &&
          other.duration == duration &&
          _deepEquality.equals(other.members, members) &&
          other.membership == membership &&
          _deepEquality.equals(other.ownCapabilities, ownCapabilities) &&
          other.ringId == ringId;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (call.hashCode) +
      (created.hashCode) +
      (duration.hashCode) +
      (members.hashCode) +
      (membership == null ? 0 : membership!.hashCode) +
      (ownCapabilities.hashCode) +
      (ringId == null ? 0 : ringId!.hashCode);

  @override
  String toString() =>
      'GetOrCreateCallResponse[call=$call, created=$created, duration=$duration, members=$members, membership=$membership, ownCapabilities=$ownCapabilities, ringId=$ringId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'call'] = this.call;
    json[r'created'] = this.created;
    json[r'duration'] = this.duration;
    json[r'members'] = this.members;
    if (this.membership != null) {
      json[r'membership'] = this.membership;
    } else {
      json[r'membership'] = null;
    }
    json[r'own_capabilities'] = this.ownCapabilities;
    if (this.ringId != null) {
      json[r'ring_id'] = this.ringId;
    } else {
      json[r'ring_id'] = null;
    }
    return json;
  }

  /// Returns a new [GetOrCreateCallResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GetOrCreateCallResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'call'),
            'Required key "GetOrCreateCallResponse[call]" is missing from JSON.');
        assert(json[r'call'] != null,
            'Required key "GetOrCreateCallResponse[call]" has a null value in JSON.');
        assert(json.containsKey(r'created'),
            'Required key "GetOrCreateCallResponse[created]" is missing from JSON.');
        assert(json[r'created'] != null,
            'Required key "GetOrCreateCallResponse[created]" has a null value in JSON.');
        assert(json.containsKey(r'duration'),
            'Required key "GetOrCreateCallResponse[duration]" is missing from JSON.');
        assert(json[r'duration'] != null,
            'Required key "GetOrCreateCallResponse[duration]" has a null value in JSON.');
        assert(json.containsKey(r'members'),
            'Required key "GetOrCreateCallResponse[members]" is missing from JSON.');
        assert(json[r'members'] != null,
            'Required key "GetOrCreateCallResponse[members]" has a null value in JSON.');
        assert(json.containsKey(r'own_capabilities'),
            'Required key "GetOrCreateCallResponse[own_capabilities]" is missing from JSON.');
        assert(json[r'own_capabilities'] != null,
            'Required key "GetOrCreateCallResponse[own_capabilities]" has a null value in JSON.');
        return true;
      }());

      return GetOrCreateCallResponse(
        call: CallResponse.fromJson(json[r'call'])!,
        created: mapValueOfType<bool>(json, r'created')!,
        duration: mapValueOfType<String>(json, r'duration')!,
        members: MemberResponse.listFromJson(json[r'members']),
        membership: MemberResponse.fromJson(json[r'membership']),
        ownCapabilities: OwnCapability.listFromJson(json[r'own_capabilities']),
        ringId: mapValueOfType<String>(json, r'ring_id'),
      );
    }
    return null;
  }

  static List<GetOrCreateCallResponse> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <GetOrCreateCallResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GetOrCreateCallResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GetOrCreateCallResponse> mapFromJson(dynamic json) {
    final map = <String, GetOrCreateCallResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GetOrCreateCallResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GetOrCreateCallResponse-objects as value to a dart map
  static Map<String, List<GetOrCreateCallResponse>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<GetOrCreateCallResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GetOrCreateCallResponse.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'call',
    'created',
    'duration',
    'members',
    'own_capabilities',
  };
}
