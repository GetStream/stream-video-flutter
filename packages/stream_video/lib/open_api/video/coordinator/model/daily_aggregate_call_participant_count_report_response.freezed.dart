// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_aggregate_call_participant_count_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyAggregateCallParticipantCountReportResponse {
  /// Create a copy of DailyAggregateCallParticipantCountReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DailyAggregateCallParticipantCountReportResponseCopyWith<
    DailyAggregateCallParticipantCountReportResponse
  >
  get copyWith =>
      _$DailyAggregateCallParticipantCountReportResponseCopyWithImpl<
        DailyAggregateCallParticipantCountReportResponse
      >(this as DailyAggregateCallParticipantCountReportResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as DailyAggregateCallParticipantCountReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DailyAggregateCallParticipantCountReportResponse &&
            (identical(other.date, _this.date) || other.date == _this.date) &&
            (identical(other.report, _this.report) ||
                other.report == _this.report));
  }

  @override
  int get hashCode {
    final _this = this as DailyAggregateCallParticipantCountReportResponse;
    return Object.hash(runtimeType, _this.date, _this.report);
  }

  @override
  String toString() {
    final _this = this as DailyAggregateCallParticipantCountReportResponse;
    return 'DailyAggregateCallParticipantCountReportResponse(date: ${_this.date}, report: ${_this.report})';
  }
}

/// @nodoc
abstract mixin class $DailyAggregateCallParticipantCountReportResponseCopyWith<
  $Res
> {
  factory $DailyAggregateCallParticipantCountReportResponseCopyWith(
    DailyAggregateCallParticipantCountReportResponse value,
    $Res Function(DailyAggregateCallParticipantCountReportResponse) _then,
  ) = _$DailyAggregateCallParticipantCountReportResponseCopyWithImpl;
  @useResult
  $Res call({String date, CallParticipantCountReport report});
}

/// @nodoc
class _$DailyAggregateCallParticipantCountReportResponseCopyWithImpl<$Res>
    implements $DailyAggregateCallParticipantCountReportResponseCopyWith<$Res> {
  _$DailyAggregateCallParticipantCountReportResponseCopyWithImpl(
    this._self,
    this._then,
  );

  final DailyAggregateCallParticipantCountReportResponse _self;
  final $Res Function(DailyAggregateCallParticipantCountReportResponse) _then;

  /// Create a copy of DailyAggregateCallParticipantCountReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? date = null, Object? report = null}) {
    return _then(
      DailyAggregateCallParticipantCountReportResponse(
        date: null == date
            ? _self.date
            : date // ignore: cast_nullable_to_non_nullable
                  as String,
        report: null == report
            ? _self.report
            : report // ignore: cast_nullable_to_non_nullable
                  as CallParticipantCountReport,
      ),
    );
  }
}
