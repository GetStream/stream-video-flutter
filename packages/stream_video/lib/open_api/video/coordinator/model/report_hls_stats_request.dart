//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ReportHLSStatsRequest {
  /// Returns a new [ReportHLSStatsRequest] instance.
  ReportHLSStatsRequest({
    this.browser,
    this.browserVersion,
    required this.callSessionId,
    this.endReason,
    this.errorCode,
    this.events = const [],
    this.os,
    this.osVersion,
    this.sdk,
    this.sdkVersion,
    this.stats,
    required this.statsToken,
    required this.timestamp,
    required this.type,
    required this.unifiedSessionId,
    required this.userSessionId,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? browser;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? browserVersion;

  /// Call session the viewer is watching
  String callSessionId;

  /// Why playback ended, on an ended report. One of: left, error. Defaults to left
  ReportHLSStatsRequestEndReasonEnum? endReason;

  /// Player error code when end_reason is error
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? errorCode;

  /// Player events since the previous report, shown on the participant timeline
  List<HLSPlayerEvent> events;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? os;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? osVersion;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sdk;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? sdkVersion;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  HLSPlaybackStats? stats;

  /// playback.stats_token from the join call response that sent the viewer to HLS
  String statsToken;

  /// Client time of the report, Unix time in milliseconds (UTC) Deprecated: ignored; the server dates every report at the time it receives it
  ///
  /// Minimum value: 0
  int timestamp;

  /// Report type. One of: started, stats, ended
  ReportHLSStatsRequestTypeEnum type;

  /// SDK session ID for this call, the same value the SDK sends for its WebRTC sessions. Links the viewer's HLS and WebRTC sessions in call stats
  String unifiedSessionId;

  /// Client-generated ID of this playback session, constant from started to ended
  String userSessionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportHLSStatsRequest &&
          other.browser == browser &&
          other.browserVersion == browserVersion &&
          other.callSessionId == callSessionId &&
          other.endReason == endReason &&
          other.errorCode == errorCode &&
          other.events == events &&
          other.os == os &&
          other.osVersion == osVersion &&
          other.sdk == sdk &&
          other.sdkVersion == sdkVersion &&
          other.stats == stats &&
          other.statsToken == statsToken &&
          other.timestamp == timestamp &&
          other.type == type &&
          other.unifiedSessionId == unifiedSessionId &&
          other.userSessionId == userSessionId;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (browser == null ? 0 : browser!.hashCode) +
      (browserVersion == null ? 0 : browserVersion!.hashCode) +
      (callSessionId.hashCode) +
      (endReason == null ? 0 : endReason!.hashCode) +
      (errorCode == null ? 0 : errorCode!.hashCode) +
      (events.hashCode) +
      (os == null ? 0 : os!.hashCode) +
      (osVersion == null ? 0 : osVersion!.hashCode) +
      (sdk == null ? 0 : sdk!.hashCode) +
      (sdkVersion == null ? 0 : sdkVersion!.hashCode) +
      (stats == null ? 0 : stats!.hashCode) +
      (statsToken.hashCode) +
      (timestamp.hashCode) +
      (type.hashCode) +
      (unifiedSessionId.hashCode) +
      (userSessionId.hashCode);

  @override
  String toString() =>
      'ReportHLSStatsRequest[browser=$browser, browserVersion=$browserVersion, callSessionId=$callSessionId, endReason=$endReason, errorCode=$errorCode, events=$events, os=$os, osVersion=$osVersion, sdk=$sdk, sdkVersion=$sdkVersion, stats=$stats, statsToken=$statsToken, timestamp=$timestamp, type=$type, unifiedSessionId=$unifiedSessionId, userSessionId=$userSessionId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.browser != null) {
      json[r'browser'] = this.browser;
    } else {
      json[r'browser'] = null;
    }
    if (this.browserVersion != null) {
      json[r'browser_version'] = this.browserVersion;
    } else {
      json[r'browser_version'] = null;
    }
    json[r'call_session_id'] = this.callSessionId;
    if (this.endReason != null) {
      json[r'end_reason'] = this.endReason;
    } else {
      json[r'end_reason'] = null;
    }
    if (this.errorCode != null) {
      json[r'error_code'] = this.errorCode;
    } else {
      json[r'error_code'] = null;
    }
    json[r'events'] = this.events;
    if (this.os != null) {
      json[r'os'] = this.os;
    } else {
      json[r'os'] = null;
    }
    if (this.osVersion != null) {
      json[r'os_version'] = this.osVersion;
    } else {
      json[r'os_version'] = null;
    }
    if (this.sdk != null) {
      json[r'sdk'] = this.sdk;
    } else {
      json[r'sdk'] = null;
    }
    if (this.sdkVersion != null) {
      json[r'sdk_version'] = this.sdkVersion;
    } else {
      json[r'sdk_version'] = null;
    }
    if (this.stats != null) {
      json[r'stats'] = this.stats;
    } else {
      json[r'stats'] = null;
    }
    json[r'stats_token'] = this.statsToken;
    json[r'timestamp'] = this.timestamp;
    json[r'type'] = this.type;
    json[r'unified_session_id'] = this.unifiedSessionId;
    json[r'user_session_id'] = this.userSessionId;
    return json;
  }

  /// Returns a new [ReportHLSStatsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportHLSStatsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key),
              'Required key "ReportHLSStatsRequest[$key]" is missing from JSON.');
          assert(json[key] != null,
              'Required key "ReportHLSStatsRequest[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return ReportHLSStatsRequest(
        browser: mapValueOfType<String>(json, r'browser'),
        browserVersion: mapValueOfType<String>(json, r'browser_version'),
        callSessionId: mapValueOfType<String>(json, r'call_session_id')!,
        endReason:
            ReportHLSStatsRequestEndReasonEnum.fromJson(json[r'end_reason']),
        errorCode: mapValueOfType<String>(json, r'error_code'),
        events: HLSPlayerEvent.listFromJson(json[r'events']) ?? const [],
        os: mapValueOfType<String>(json, r'os'),
        osVersion: mapValueOfType<String>(json, r'os_version'),
        sdk: mapValueOfType<String>(json, r'sdk'),
        sdkVersion: mapValueOfType<String>(json, r'sdk_version'),
        stats: HLSPlaybackStats.fromJson(json[r'stats']),
        statsToken: mapValueOfType<String>(json, r'stats_token')!,
        timestamp: mapValueOfType<int>(json, r'timestamp')!,
        type: ReportHLSStatsRequestTypeEnum.fromJson(json[r'type'])!,
        unifiedSessionId: mapValueOfType<String>(json, r'unified_session_id')!,
        userSessionId: mapValueOfType<String>(json, r'user_session_id')!,
      );
    }
    return null;
  }

  static List<ReportHLSStatsRequest>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReportHLSStatsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportHLSStatsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportHLSStatsRequest> mapFromJson(dynamic json) {
    final map = <String, ReportHLSStatsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportHLSStatsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportHLSStatsRequest-objects as value to a dart map
  static Map<String, List<ReportHLSStatsRequest>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ReportHLSStatsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportHLSStatsRequest.listFromJson(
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
    'call_session_id',
    'stats_token',
    'timestamp',
    'type',
    'unified_session_id',
    'user_session_id',
  };
}

/// Why playback ended, on an ended report. One of: left, error. Defaults to left
class ReportHLSStatsRequestEndReasonEnum {
  /// Instantiate a new enum with the provided [value].
  const ReportHLSStatsRequestEndReasonEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const left = ReportHLSStatsRequestEndReasonEnum._(r'left');
  static const error = ReportHLSStatsRequestEndReasonEnum._(r'error');

  /// List of all possible values in this [enum][ReportHLSStatsRequestEndReasonEnum].
  static const values = <ReportHLSStatsRequestEndReasonEnum>[
    left,
    error,
  ];

  static ReportHLSStatsRequestEndReasonEnum? fromJson(dynamic value) =>
      ReportHLSStatsRequestEndReasonEnumTypeTransformer().decode(value);

  static List<ReportHLSStatsRequestEndReasonEnum>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReportHLSStatsRequestEndReasonEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportHLSStatsRequestEndReasonEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReportHLSStatsRequestEndReasonEnum] to String,
/// and [decode] dynamic data back to [ReportHLSStatsRequestEndReasonEnum].
class ReportHLSStatsRequestEndReasonEnumTypeTransformer {
  factory ReportHLSStatsRequestEndReasonEnumTypeTransformer() =>
      _instance ??= const ReportHLSStatsRequestEndReasonEnumTypeTransformer._();

  const ReportHLSStatsRequestEndReasonEnumTypeTransformer._();

  String encode(ReportHLSStatsRequestEndReasonEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ReportHLSStatsRequestEndReasonEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReportHLSStatsRequestEndReasonEnum? decode(dynamic data,
      {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'left':
          return ReportHLSStatsRequestEndReasonEnum.left;
        case r'error':
          return ReportHLSStatsRequestEndReasonEnum.error;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReportHLSStatsRequestEndReasonEnumTypeTransformer] instance.
  static ReportHLSStatsRequestEndReasonEnumTypeTransformer? _instance;
}

/// Report type. One of: started, stats, ended
class ReportHLSStatsRequestTypeEnum {
  /// Instantiate a new enum with the provided [value].
  const ReportHLSStatsRequestTypeEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const started = ReportHLSStatsRequestTypeEnum._(r'started');
  static const stats = ReportHLSStatsRequestTypeEnum._(r'stats');
  static const ended = ReportHLSStatsRequestTypeEnum._(r'ended');

  /// List of all possible values in this [enum][ReportHLSStatsRequestTypeEnum].
  static const values = <ReportHLSStatsRequestTypeEnum>[
    started,
    stats,
    ended,
  ];

  static ReportHLSStatsRequestTypeEnum? fromJson(dynamic value) =>
      ReportHLSStatsRequestTypeEnumTypeTransformer().decode(value);

  static List<ReportHLSStatsRequestTypeEnum>? listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReportHLSStatsRequestTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportHLSStatsRequestTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReportHLSStatsRequestTypeEnum] to String,
/// and [decode] dynamic data back to [ReportHLSStatsRequestTypeEnum].
class ReportHLSStatsRequestTypeEnumTypeTransformer {
  factory ReportHLSStatsRequestTypeEnumTypeTransformer() =>
      _instance ??= const ReportHLSStatsRequestTypeEnumTypeTransformer._();

  const ReportHLSStatsRequestTypeEnumTypeTransformer._();

  String encode(ReportHLSStatsRequestTypeEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a ReportHLSStatsRequestTypeEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReportHLSStatsRequestTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'started':
          return ReportHLSStatsRequestTypeEnum.started;
        case r'stats':
          return ReportHLSStatsRequestTypeEnum.stats;
        case r'ended':
          return ReportHLSStatsRequestTypeEnum.ended;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [ReportHLSStatsRequestTypeEnumTypeTransformer] instance.
  static ReportHLSStatsRequestTypeEnumTypeTransformer? _instance;
}
