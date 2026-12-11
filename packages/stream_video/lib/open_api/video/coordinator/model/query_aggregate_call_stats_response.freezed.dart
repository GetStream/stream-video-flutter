// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_aggregate_call_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryAggregateCallStatsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as QueryAggregateCallStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryAggregateCallStatsResponse &&
            (identical(other.callDurationReport, _this.callDurationReport) ||
                other.callDurationReport == _this.callDurationReport) &&
            (identical(
                  other.callParticipantCountReport,
                  _this.callParticipantCountReport,
                ) ||
                other.callParticipantCountReport ==
                    _this.callParticipantCountReport) &&
            (identical(other.callsPerDayReport, _this.callsPerDayReport) ||
                other.callsPerDayReport == _this.callsPerDayReport) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(
                  other.networkMetricsReport,
                  _this.networkMetricsReport,
                ) ||
                other.networkMetricsReport == _this.networkMetricsReport) &&
            (identical(other.qualityScoreReport, _this.qualityScoreReport) ||
                other.qualityScoreReport == _this.qualityScoreReport) &&
            (identical(other.sdkUsageReport, _this.sdkUsageReport) ||
                other.sdkUsageReport == _this.sdkUsageReport) &&
            (identical(other.userFeedbackReport, _this.userFeedbackReport) ||
                other.userFeedbackReport == _this.userFeedbackReport));
  }

  @override
  int get hashCode {
    final _this = this as QueryAggregateCallStatsResponse;
    return Object.hash(
      runtimeType,
      _this.callDurationReport,
      _this.callParticipantCountReport,
      _this.callsPerDayReport,
      _this.duration,
      _this.networkMetricsReport,
      _this.qualityScoreReport,
      _this.sdkUsageReport,
      _this.userFeedbackReport,
    );
  }

  @override
  String toString() {
    final _this = this as QueryAggregateCallStatsResponse;
    return 'QueryAggregateCallStatsResponse(callDurationReport: ${_this.callDurationReport}, callParticipantCountReport: ${_this.callParticipantCountReport}, callsPerDayReport: ${_this.callsPerDayReport}, duration: ${_this.duration}, networkMetricsReport: ${_this.networkMetricsReport}, qualityScoreReport: ${_this.qualityScoreReport}, sdkUsageReport: ${_this.sdkUsageReport}, userFeedbackReport: ${_this.userFeedbackReport})';
  }
}
