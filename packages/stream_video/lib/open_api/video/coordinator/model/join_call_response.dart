//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JoinCallResponse {
  /// Returns a new [JoinCallResponse] instance.
  JoinCallResponse({
    required this.call,
    required this.created,
    required this.credentials,
    required this.duration,
    this.members = const [],
    this.membership,
    this.ownCapabilities = const [],
    this.playback,
    this.ringId,
    required this.statsOptions,
  });

  CallResponse call;

  bool created;

  Credentials credentials;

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

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  PlaybackResponse? playback;

  /// The id of the ring sent, when the request rang
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ringId;

  StatsOptions statsOptions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JoinCallResponse &&
          other.call == call &&
          other.created == created &&
          other.credentials == credentials &&
          other.duration == duration &&
          _deepEquality.equals(other.members, members) &&
          other.membership == membership &&
          _deepEquality.equals(other.ownCapabilities, ownCapabilities) &&
          other.playback == playback &&
          other.statsOptions == statsOptions &&
          other.ringId == ringId;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (call.hashCode) +
      (created.hashCode) +
      (credentials.hashCode) +
      (duration.hashCode) +
      (members.hashCode) +
      (membership == null ? 0 : membership!.hashCode) +
      (ownCapabilities.hashCode) +
      (playback == null ? 0 : playback!.hashCode) +
      (statsOptions.hashCode) +
      (ringId == null ? 0 : ringId!.hashCode);

  @override
  String toString() =>
      'JoinCallResponse[call=$call, created=$created, credentials=$credentials, duration=$duration, members=$members, membership=$membership, ownCapabilities=$ownCapabilities, playback=$playback, ringId=$ringId, statsOptions=$statsOptions]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'call'] = this.call;
    json[r'created'] = this.created;
    json[r'credentials'] = this.credentials;
    json[r'duration'] = this.duration;
    json[r'members'] = this.members;
    if (this.membership != null) {
      json[r'membership'] = this.membership;
    } else {
      json[r'membership'] = null;
    }
    json[r'own_capabilities'] = this.ownCapabilities;
    if (this.playback != null) {
      json[r'playback'] = this.playback;
    } else {
      json[r'playback'] = null;
    }
    if (this.ringId != null) {
      json[r'ring_id'] = this.ringId;
    } else {
      json[r'ring_id'] = null;
    }
    json[r'stats_options'] = this.statsOptions;
    return json;
  }

  /// Returns a new [JoinCallResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JoinCallResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'call'),
            'Required key "JoinCallResponse[call]" is missing from JSON.');
        assert(json[r'call'] != null,
            'Required key "JoinCallResponse[call]" has a null value in JSON.');
        assert(json.containsKey(r'created'),
            'Required key "JoinCallResponse[created]" is missing from JSON.');
        assert(json[r'created'] != null,
            'Required key "JoinCallResponse[created]" has a null value in JSON.');
        assert(json.containsKey(r'credentials'),
            'Required key "JoinCallResponse[credentials]" is missing from JSON.');
        assert(json[r'credentials'] != null,
            'Required key "JoinCallResponse[credentials]" has a null value in JSON.');
        assert(json.containsKey(r'duration'),
            'Required key "JoinCallResponse[duration]" is missing from JSON.');
        assert(json[r'duration'] != null,
            'Required key "JoinCallResponse[duration]" has a null value in JSON.');
        assert(json.containsKey(r'members'),
            'Required key "JoinCallResponse[members]" is missing from JSON.');
        assert(json[r'members'] != null,
            'Required key "JoinCallResponse[members]" has a null value in JSON.');
        assert(json.containsKey(r'own_capabilities'),
            'Required key "JoinCallResponse[own_capabilities]" is missing from JSON.');
        assert(json[r'own_capabilities'] != null,
            'Required key "JoinCallResponse[own_capabilities]" has a null value in JSON.');
        assert(json.containsKey(r'stats_options'),
            'Required key "JoinCallResponse[stats_options]" is missing from JSON.');
        assert(json[r'stats_options'] != null,
            'Required key "JoinCallResponse[stats_options]" has a null value in JSON.');
        return true;
      }());

      return JoinCallResponse(
        call: CallResponse.fromJson(json[r'call'])!,
        created: mapValueOfType<bool>(json, r'created')!,
        credentials: Credentials.fromJson(json[r'credentials'])!,
        duration: mapValueOfType<String>(json, r'duration')!,
        members: MemberResponse.listFromJson(json[r'members']),
        membership: MemberResponse.fromJson(json[r'membership']),
        ownCapabilities: OwnCapability.listFromJson(json[r'own_capabilities']),
        playback: PlaybackResponse.fromJson(json[r'playback']),
        ringId: mapValueOfType<String>(json, r'ring_id'),
        statsOptions: StatsOptions.fromJson(json[r'stats_options'])!,
      );
    }
    return null;
  }

  static List<JoinCallResponse> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <JoinCallResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JoinCallResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JoinCallResponse> mapFromJson(dynamic json) {
    final map = <String, JoinCallResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JoinCallResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JoinCallResponse-objects as value to a dart map
  static Map<String, List<JoinCallResponse>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<JoinCallResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JoinCallResponse.listFromJson(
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
    'credentials',
    'duration',
    'members',
    'own_capabilities',
    'stats_options',
  };
}
