// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_hls_stats_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportHLSStatsRequest _$ReportHLSStatsRequestFromJson(
  Map<String, dynamic> json,
) => ReportHLSStatsRequest(
  browser: json['browser'] as String?,
  browserVersion: json['browser_version'] as String?,
  callSessionId: json['call_session_id'] as String,
  endReason: json['end_reason'] as ReportHLSStatsRequestEndReason?,
  errorCode: json['error_code'] as String?,
  events: (json['events'] as List<dynamic>?)
      ?.map((e) => HLSPlayerEvent.fromJson(e as Map<String, dynamic>))
      .toList(),
  os: json['os'] as String?,
  osVersion: json['os_version'] as String?,
  sdk: json['sdk'] as String?,
  sdkVersion: json['sdk_version'] as String?,
  stats: json['stats'] == null
      ? null
      : HLSPlaybackStats.fromJson(json['stats'] as Map<String, dynamic>),
  statsToken: json['stats_token'] as String,
  timestamp: (json['timestamp'] as num).toInt(),
  type: json['type'] as ReportHLSStatsRequestType,
  unifiedSessionId: json['unified_session_id'] as String,
  userSessionId: json['user_session_id'] as String,
);

Map<String, dynamic> _$ReportHLSStatsRequestToJson(
  ReportHLSStatsRequest instance,
) => <String, dynamic>{
  'browser': instance.browser,
  'browser_version': instance.browserVersion,
  'call_session_id': instance.callSessionId,
  'end_reason': instance.endReason,
  'error_code': instance.errorCode,
  'events': instance.events?.map((e) => e.toJson()).toList(),
  'os': instance.os,
  'os_version': instance.osVersion,
  'sdk': instance.sdk,
  'sdk_version': instance.sdkVersion,
  'stats': instance.stats?.toJson(),
  'stats_token': instance.statsToken,
  'timestamp': instance.timestamp,
  'type': instance.type,
  'unified_session_id': instance.unifiedSessionId,
  'user_session_id': instance.userSessionId,
};
