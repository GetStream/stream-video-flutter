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
  /// Create a copy of QueryAggregateCallStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryAggregateCallStatsResponseCopyWith<QueryAggregateCallStatsResponse>
  get copyWith =>
      _$QueryAggregateCallStatsResponseCopyWithImpl<
        QueryAggregateCallStatsResponse
      >(this as QueryAggregateCallStatsResponse, _$identity);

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

/// @nodoc
abstract mixin class $QueryAggregateCallStatsResponseCopyWith<$Res> {
  factory $QueryAggregateCallStatsResponseCopyWith(
    QueryAggregateCallStatsResponse value,
    $Res Function(QueryAggregateCallStatsResponse) _then,
  ) = _$QueryAggregateCallStatsResponseCopyWithImpl;
  @useResult
  $Res call({
    CallDurationReportResponse? callDurationReport,
    CallParticipantCountReportResponse? callParticipantCountReport,
    CallsPerDayReportResponse? callsPerDayReport,
    String duration,
    NetworkMetricsReportResponse? networkMetricsReport,
    QualityScoreReportResponse? qualityScoreReport,
    SDKUsageReportResponse? sdkUsageReport,
    UserFeedbackReportResponse? userFeedbackReport,
  });
}

/// @nodoc
class _$QueryAggregateCallStatsResponseCopyWithImpl<$Res>
    implements $QueryAggregateCallStatsResponseCopyWith<$Res> {
  _$QueryAggregateCallStatsResponseCopyWithImpl(this._self, this._then);

  final QueryAggregateCallStatsResponse _self;
  final $Res Function(QueryAggregateCallStatsResponse) _then;

  /// Create a copy of QueryAggregateCallStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callDurationReport = freezed,
    Object? callParticipantCountReport = freezed,
    Object? callsPerDayReport = freezed,
    Object? duration = null,
    Object? networkMetricsReport = freezed,
    Object? qualityScoreReport = freezed,
    Object? sdkUsageReport = freezed,
    Object? userFeedbackReport = freezed,
  }) {
    return _then(
      QueryAggregateCallStatsResponse(
        callDurationReport: freezed == callDurationReport
            ? _self.callDurationReport
            : callDurationReport // ignore: cast_nullable_to_non_nullable
                  as CallDurationReportResponse?,
        callParticipantCountReport: freezed == callParticipantCountReport
            ? _self.callParticipantCountReport
            : callParticipantCountReport // ignore: cast_nullable_to_non_nullable
                  as CallParticipantCountReportResponse?,
        callsPerDayReport: freezed == callsPerDayReport
            ? _self.callsPerDayReport
            : callsPerDayReport // ignore: cast_nullable_to_non_nullable
                  as CallsPerDayReportResponse?,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        networkMetricsReport: freezed == networkMetricsReport
            ? _self.networkMetricsReport
            : networkMetricsReport // ignore: cast_nullable_to_non_nullable
                  as NetworkMetricsReportResponse?,
        qualityScoreReport: freezed == qualityScoreReport
            ? _self.qualityScoreReport
            : qualityScoreReport // ignore: cast_nullable_to_non_nullable
                  as QualityScoreReportResponse?,
        sdkUsageReport: freezed == sdkUsageReport
            ? _self.sdkUsageReport
            : sdkUsageReport // ignore: cast_nullable_to_non_nullable
                  as SDKUsageReportResponse?,
        userFeedbackReport: freezed == userFeedbackReport
            ? _self.userFeedbackReport
            : userFeedbackReport // ignore: cast_nullable_to_non_nullable
                  as UserFeedbackReportResponse?,
      ),
    );
  }
}
