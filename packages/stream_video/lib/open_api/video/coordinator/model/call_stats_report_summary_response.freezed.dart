// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_report_summary_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsReportSummaryResponse {
  /// Create a copy of CallStatsReportSummaryResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallStatsReportSummaryResponseCopyWith<CallStatsReportSummaryResponse>
  get copyWith =>
      _$CallStatsReportSummaryResponseCopyWithImpl<
        CallStatsReportSummaryResponse
      >(this as CallStatsReportSummaryResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsReportSummaryResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsReportSummaryResponse &&
            (identical(other.callCid, _this.callCid) ||
                other.callCid == _this.callCid) &&
            (identical(other.callDurationSeconds, _this.callDurationSeconds) ||
                other.callDurationSeconds == _this.callDurationSeconds) &&
            (identical(other.callSessionId, _this.callSessionId) ||
                other.callSessionId == _this.callSessionId) &&
            (identical(other.callStatus, _this.callStatus) ||
                other.callStatus == _this.callStatus) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.firstStatsTime, _this.firstStatsTime) ||
                other.firstStatsTime == _this.firstStatsTime) &&
            (identical(other.minUserRating, _this.minUserRating) ||
                other.minUserRating == _this.minUserRating) &&
            (identical(other.qualityScore, _this.qualityScore) ||
                other.qualityScore == _this.qualityScore));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsReportSummaryResponse;
    return Object.hash(
      runtimeType,
      _this.callCid,
      _this.callDurationSeconds,
      _this.callSessionId,
      _this.callStatus,
      _this.createdAt,
      _this.firstStatsTime,
      _this.minUserRating,
      _this.qualityScore,
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsReportSummaryResponse;
    return 'CallStatsReportSummaryResponse(callCid: ${_this.callCid}, callDurationSeconds: ${_this.callDurationSeconds}, callSessionId: ${_this.callSessionId}, callStatus: ${_this.callStatus}, createdAt: ${_this.createdAt}, firstStatsTime: ${_this.firstStatsTime}, minUserRating: ${_this.minUserRating}, qualityScore: ${_this.qualityScore})';
  }
}

/// @nodoc
abstract mixin class $CallStatsReportSummaryResponseCopyWith<$Res> {
  factory $CallStatsReportSummaryResponseCopyWith(
    CallStatsReportSummaryResponse value,
    $Res Function(CallStatsReportSummaryResponse) _then,
  ) = _$CallStatsReportSummaryResponseCopyWithImpl;
  @useResult
  $Res call({
    String callCid,
    int callDurationSeconds,
    String callSessionId,
    String callStatus,
    DateTime? createdAt,
    DateTime firstStatsTime,
    int? minUserRating,
    int? qualityScore,
  });
}

/// @nodoc
class _$CallStatsReportSummaryResponseCopyWithImpl<$Res>
    implements $CallStatsReportSummaryResponseCopyWith<$Res> {
  _$CallStatsReportSummaryResponseCopyWithImpl(this._self, this._then);

  final CallStatsReportSummaryResponse _self;
  final $Res Function(CallStatsReportSummaryResponse) _then;

  /// Create a copy of CallStatsReportSummaryResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callCid = null,
    Object? callDurationSeconds = null,
    Object? callSessionId = null,
    Object? callStatus = null,
    Object? createdAt = freezed,
    Object? firstStatsTime = null,
    Object? minUserRating = freezed,
    Object? qualityScore = freezed,
  }) {
    return _then(
      CallStatsReportSummaryResponse(
        callCid: null == callCid
            ? _self.callCid
            : callCid // ignore: cast_nullable_to_non_nullable
                  as String,
        callDurationSeconds: null == callDurationSeconds
            ? _self.callDurationSeconds
            : callDurationSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        callSessionId: null == callSessionId
            ? _self.callSessionId
            : callSessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        callStatus: null == callStatus
            ? _self.callStatus
            : callStatus // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: freezed == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        firstStatsTime: null == firstStatsTime
            ? _self.firstStatsTime
            : firstStatsTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        minUserRating: freezed == minUserRating
            ? _self.minUserRating
            : minUserRating // ignore: cast_nullable_to_non_nullable
                  as int?,
        qualityScore: freezed == qualityScore
            ? _self.qualityScore
            : qualityScore // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}
