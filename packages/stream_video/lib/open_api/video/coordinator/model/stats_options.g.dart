// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_options.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatsOptions _$StatsOptionsFromJson(Map<String, dynamic> json) => StatsOptions(
  enableHlsStats: json['enable_hls_stats'] as bool?,
  enableRtcStats: json['enable_rtc_stats'] as bool,
  reportingHlsIntervalMs: (json['reporting_hls_interval_ms'] as num?)?.toInt(),
  reportingIntervalMs: (json['reporting_interval_ms'] as num).toInt(),
);

Map<String, dynamic> _$StatsOptionsToJson(StatsOptions instance) =>
    <String, dynamic>{
      'enable_hls_stats': instance.enableHlsStats,
      'enable_rtc_stats': instance.enableRtcStats,
      'reporting_hls_interval_ms': instance.reportingHlsIntervalMs,
      'reporting_interval_ms': instance.reportingIntervalMs,
    };
