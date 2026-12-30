//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JoinCallRequest {
  /// Returns a new [JoinCallRequest] instance.
  JoinCallRequest({
    this.create,
    this.data,
    this.e2ee,
    this.hintHighScaleLivestreamPublisher,
    required this.location,
    this.membersLimit,
    this.migratingFrom,
    this.migratingFromList = const [],
    this.notify,
    this.playbackCapabilities = const [],
    this.ring,
    this.ringId,
    this.unifiedSessionId,
    this.video,
  });

  /// if true the call will be created if it doesn't exist
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? create;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  CallRequest? data;

  /// the encryption mode the client intends to use for this join; the join is rejected if it does not match the call's encryption configuration
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? e2ee;

  /// if true, the participant will be marked as publsihing to large audience
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? hintHighScaleLivestreamPublisher;

  String location;

  /// Maximum value: 100
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? membersLimit;

  /// If the participant is migrating from another SFU, then this is the ID of the previous SFU
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? migratingFrom;

  /// List of SFU IDs to exclude when picking a new SFU for the participant
  List<String> migratingFromList;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? notify;

  /// if true and the call is created, the notification will include ring=true
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  /// Playback modes other than WebRTC that the client can play. One of: hls. When empty, the response always contains SFU credentials
  List<JoinCallRequestPlaybackCapabilitiesEnum> playbackCapabilities;

  bool? ring;

  /// The id of the ring this join answers, if any
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? ringId;

  /// SDK session ID for this call, the same value the SDK sends for its WebRTC sessions and HLS stats reports
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? unifiedSessionId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? video;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JoinCallRequest &&
          other.create == create &&
          other.data == data &&
          other.e2ee == e2ee &&
          other.hintHighScaleLivestreamPublisher ==
              hintHighScaleLivestreamPublisher &&
          other.location == location &&
          other.membersLimit == membersLimit &&
          other.migratingFrom == migratingFrom &&
          _deepEquality.equals(other.migratingFromList, migratingFromList) &&
          other.notify == notify &&
          _deepEquality.equals(
            other.playbackCapabilities,
            playbackCapabilities,
          ) &&
          other.ring == ring &&
          other.video == video &&
          other.ringId == ringId &&
          other.unifiedSessionId == unifiedSessionId;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (create == null ? 0 : create!.hashCode) +
      (data == null ? 0 : data!.hashCode) +
      (e2ee == null ? 0 : e2ee!.hashCode) +
      (hintHighScaleLivestreamPublisher == null
          ? 0
          : hintHighScaleLivestreamPublisher!.hashCode) +
      (location.hashCode) +
      (membersLimit == null ? 0 : membersLimit!.hashCode) +
      (migratingFrom == null ? 0 : migratingFrom!.hashCode) +
      (migratingFromList.hashCode) +
      (notify == null ? 0 : notify!.hashCode) +
      (playbackCapabilities.hashCode) +
      (ring == null ? 0 : ring!.hashCode) +
      (video == null ? 0 : video!.hashCode) +
      (ringId == null ? 0 : ringId!.hashCode) +
      (unifiedSessionId == null ? 0 : unifiedSessionId!.hashCode);

  @override
  String toString() =>
      'JoinCallRequest[create=$create, data=$data, e2ee=$e2ee, hintHighScaleLivestreamPublisher=$hintHighScaleLivestreamPublisher, location=$location, membersLimit=$membersLimit, migratingFrom=$migratingFrom, migratingFromList=$migratingFromList, notify=$notify, playbackCapabilities=$playbackCapabilities, ring=$ring, ringId=$ringId, unifiedSessionId=$unifiedSessionId, video=$video]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.create != null) {
      json[r'create'] = this.create;
    } else {
      json[r'create'] = null;
    }
    if (this.data != null) {
      json[r'data'] = this.data;
    } else {
      json[r'data'] = null;
    }
    if (this.e2ee != null) {
      json[r'e2ee'] = this.e2ee;
    } else {
      json[r'e2ee'] = null;
    }
    if (this.hintHighScaleLivestreamPublisher != null) {
      json[r'hint_high_scale_livestream_publisher'] =
          this.hintHighScaleLivestreamPublisher;
    } else {
      json[r'hint_high_scale_livestream_publisher'] = null;
    }
    json[r'location'] = this.location;
    if (this.membersLimit != null) {
      json[r'members_limit'] = this.membersLimit;
    } else {
      json[r'members_limit'] = null;
    }
    if (this.migratingFrom != null) {
      json[r'migrating_from'] = this.migratingFrom;
    } else {
      json[r'migrating_from'] = null;
    }
    json[r'migrating_from_list'] = this.migratingFromList;
    if (this.notify != null) {
      json[r'notify'] = this.notify;
    } else {
      json[r'notify'] = null;
    }
    // MANUAL_EDIT: left out when empty, so a join that cannot play HLS is sent as before.
    if (this.playbackCapabilities.isNotEmpty) {
      json[r'playback_capabilities'] = this.playbackCapabilities;
    }
    if (this.ring != null) {
      json[r'ring'] = this.ring;
    } else {
      json[r'ring'] = null;
    }
    // MANUAL_EDIT: left out when null, so a request without a ring id is sent as before.
    if (this.ringId != null) {
      json[r'ring_id'] = this.ringId;
    }
    if (this.unifiedSessionId != null) {
      json[r'unified_session_id'] = this.unifiedSessionId;
    } else {
      json[r'unified_session_id'] = null;
    }
    if (this.video != null) {
      json[r'video'] = this.video;
    } else {
      json[r'video'] = null;
    }
    return json;
  }

  /// Returns a new [JoinCallRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JoinCallRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'location'),
            'Required key "JoinCallRequest[location]" is missing from JSON.');
        assert(json[r'location'] != null,
            'Required key "JoinCallRequest[location]" has a null value in JSON.');
        return true;
      }());

      return JoinCallRequest(
        create: mapValueOfType<bool>(json, r'create'),
        data: CallRequest.fromJson(json[r'data']),
        e2ee: mapValueOfType<bool>(json, r'e2ee'),
        hintHighScaleLivestreamPublisher:
            mapValueOfType<bool>(json, r'hint_high_scale_livestream_publisher'),
        location: mapValueOfType<String>(json, r'location')!,
        membersLimit: mapValueOfType<int>(json, r'members_limit'),
        migratingFrom: mapValueOfType<String>(json, r'migrating_from'),
        migratingFromList: json[r'migrating_from_list'] is Iterable
            ? (json[r'migrating_from_list'] as Iterable)
                .cast<String>()
                .toList(growable: false)
            : const [],
        notify: mapValueOfType<bool>(json, r'notify'),
        ring: mapValueOfType<bool>(json, r'ring'),
        playbackCapabilities:
            JoinCallRequestPlaybackCapabilitiesEnum.listFromJson(
                  json[r'playback_capabilities'],
                ) ??
                const [],
        ringId: mapValueOfType<String>(json, r'ring_id'),
        unifiedSessionId: mapValueOfType<String>(json, r'unified_session_id'),
        video: mapValueOfType<bool>(json, r'video'),
      );
    }
    return null;
  }

  static List<JoinCallRequest> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <JoinCallRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JoinCallRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JoinCallRequest> mapFromJson(dynamic json) {
    final map = <String, JoinCallRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JoinCallRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JoinCallRequest-objects as value to a dart map
  static Map<String, List<JoinCallRequest>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<JoinCallRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JoinCallRequest.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'location',
  };
}

class JoinCallRequestPlaybackCapabilitiesEnum {
  /// Instantiate a new enum with the provided [value].
  const JoinCallRequestPlaybackCapabilitiesEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const hls = JoinCallRequestPlaybackCapabilitiesEnum._(r'hls');

  /// List of all possible values in this [enum][JoinCallRequestPlaybackCapabilitiesEnum].
  static const values = <JoinCallRequestPlaybackCapabilitiesEnum>[
    hls,
  ];

  static JoinCallRequestPlaybackCapabilitiesEnum? fromJson(dynamic value) =>
      JoinCallRequestPlaybackCapabilitiesEnumTypeTransformer().decode(value);

  static List<JoinCallRequestPlaybackCapabilitiesEnum>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <JoinCallRequestPlaybackCapabilitiesEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JoinCallRequestPlaybackCapabilitiesEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [JoinCallRequestPlaybackCapabilitiesEnum] to String,
/// and [decode] dynamic data back to [JoinCallRequestPlaybackCapabilitiesEnum].
class JoinCallRequestPlaybackCapabilitiesEnumTypeTransformer {
  factory JoinCallRequestPlaybackCapabilitiesEnumTypeTransformer() =>
      _instance ??=
          const JoinCallRequestPlaybackCapabilitiesEnumTypeTransformer._();

  const JoinCallRequestPlaybackCapabilitiesEnumTypeTransformer._();

  String encode(JoinCallRequestPlaybackCapabilitiesEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a JoinCallRequestPlaybackCapabilitiesEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  JoinCallRequestPlaybackCapabilitiesEnum? decode(dynamic data,
      {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'hls':
          return JoinCallRequestPlaybackCapabilitiesEnum.hls;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [JoinCallRequestPlaybackCapabilitiesEnumTypeTransformer] instance.
  static JoinCallRequestPlaybackCapabilitiesEnumTypeTransformer? _instance;
}
