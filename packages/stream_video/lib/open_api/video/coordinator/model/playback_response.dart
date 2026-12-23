//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PlaybackResponse {
  /// Returns a new [PlaybackResponse] instance.
  PlaybackResponse({
    required this.playlistUrl,
    required this.reason,
    this.statsToken,
    required this.type,
  });

  /// URL of the HLS playlist to play
  String playlistUrl;

  /// Why this mode was chosen. One of: percentage, hint, above_max, platform_capacity
  PlaybackResponseReasonEnum reason;

  /// Token to send as stats_token on HLS stats reports for this call session
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? statsToken;

  /// Playback mode. One of: hls
  PlaybackResponseTypeEnum type;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackResponse &&
          other.playlistUrl == playlistUrl &&
          other.reason == reason &&
          other.statsToken == statsToken &&
          other.type == type;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (playlistUrl.hashCode) +
      (reason.hashCode) +
      (statsToken == null ? 0 : statsToken!.hashCode) +
      (type.hashCode);

  @override
  String toString() =>
      'PlaybackResponse[playlistUrl=$playlistUrl, reason=$reason, statsToken=$statsToken, type=$type]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'playlist_url'] = this.playlistUrl;
    json[r'reason'] = this.reason;
    if (this.statsToken != null) {
      json[r'stats_token'] = this.statsToken;
    } else {
      json[r'stats_token'] = null;
    }
    json[r'type'] = this.type;
    return json;
  }

  /// Returns a new [PlaybackResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PlaybackResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "PlaybackResponse[$key]" is missing from JSON.');
          assert(json[key] != null,
              'Required key "PlaybackResponse[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return PlaybackResponse(
        playlistUrl: mapValueOfType<String>(json, r'playlist_url')!,
        //MANUAL_EDIT: a value this SDK does not know is kept, so a new reason
        // does not fail the join and a new type reaches the grant validation
        reason: PlaybackResponseReasonEnum.fromJson(json[r'reason']) ??
            PlaybackResponseReasonEnum._('${json[r'reason']}'),
        statsToken: mapValueOfType<String>(json, r'stats_token'),
        type: PlaybackResponseTypeEnum.fromJson(json[r'type']) ??
            PlaybackResponseTypeEnum._('${json[r'type']}'),
      );
    }
    return null;
  }

  static List<PlaybackResponse>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <PlaybackResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PlaybackResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PlaybackResponse> mapFromJson(dynamic json) {
    final map = <String, PlaybackResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PlaybackResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PlaybackResponse-objects as value to a dart map
  static Map<String, List<PlaybackResponse>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<PlaybackResponse>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PlaybackResponse.listFromJson(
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
    'playlist_url',
    'reason',
    'type',
  };
}

/// Why this mode was chosen. One of: percentage, hint, above_max, platform_capacity
class PlaybackResponseReasonEnum {
  /// Instantiate a new enum with the provided [value].
  const PlaybackResponseReasonEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const percentage = PlaybackResponseReasonEnum._(r'percentage');
  static const hint = PlaybackResponseReasonEnum._(r'hint');
  static const aboveMax = PlaybackResponseReasonEnum._(r'above_max');
  static const platformCapacity =
      PlaybackResponseReasonEnum._(r'platform_capacity');

  /// List of all possible values in this [enum][PlaybackResponseReasonEnum].
  static const values = <PlaybackResponseReasonEnum>[
    percentage,
    hint,
    aboveMax,
    platformCapacity,
  ];

  static PlaybackResponseReasonEnum? fromJson(dynamic value) =>
      PlaybackResponseReasonEnumTypeTransformer().decode(value);

  static List<PlaybackResponseReasonEnum>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <PlaybackResponseReasonEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PlaybackResponseReasonEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PlaybackResponseReasonEnum] to String,
/// and [decode] dynamic data back to [PlaybackResponseReasonEnum].
class PlaybackResponseReasonEnumTypeTransformer {
  factory PlaybackResponseReasonEnumTypeTransformer() =>
      _instance ??= const PlaybackResponseReasonEnumTypeTransformer._();

  const PlaybackResponseReasonEnumTypeTransformer._();

  String encode(PlaybackResponseReasonEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PlaybackResponseReasonEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PlaybackResponseReasonEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'percentage':
          return PlaybackResponseReasonEnum.percentage;
        case r'hint':
          return PlaybackResponseReasonEnum.hint;
        case r'above_max':
          return PlaybackResponseReasonEnum.aboveMax;
        case r'platform_capacity':
          return PlaybackResponseReasonEnum.platformCapacity;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PlaybackResponseReasonEnumTypeTransformer] instance.
  static PlaybackResponseReasonEnumTypeTransformer? _instance;
}

/// Playback mode. One of: hls
class PlaybackResponseTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const PlaybackResponseTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const hls = PlaybackResponseTypeEnum._(r'hls');

  /// List of all possible values in this [enum][PlaybackResponseTypeEnum].
  static const values = <PlaybackResponseTypeEnum>[
    hls,
  ];

  static PlaybackResponseTypeEnum? fromJson(dynamic value) =>
      PlaybackResponseTypeEnumTypeTransformer().decode(value);

  static List<PlaybackResponseTypeEnum>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <PlaybackResponseTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PlaybackResponseTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PlaybackResponseTypeEnum] to String,
/// and [decode] dynamic data back to [PlaybackResponseTypeEnum].
class PlaybackResponseTypeEnumTypeTransformer {
  factory PlaybackResponseTypeEnumTypeTransformer() =>
      _instance ??= const PlaybackResponseTypeEnumTypeTransformer._();

  const PlaybackResponseTypeEnumTypeTransformer._();

  String encode(PlaybackResponseTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a PlaybackResponseTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PlaybackResponseTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'hls':
          return PlaybackResponseTypeEnum.hls;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [PlaybackResponseTypeEnumTypeTransformer] instance.
  static PlaybackResponseTypeEnumTypeTransformer? _instance;
}
