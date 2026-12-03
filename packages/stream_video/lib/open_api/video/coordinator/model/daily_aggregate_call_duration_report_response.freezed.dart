// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_aggregate_call_duration_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyAggregateCallDurationReportResponse {
  /// Create a copy of DailyAggregateCallDurationReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DailyAggregateCallDurationReportResponseCopyWith<
    DailyAggregateCallDurationReportResponse
  >
  get copyWith =>
      _$DailyAggregateCallDurationReportResponseCopyWithImpl<
        DailyAggregateCallDurationReportResponse
      >(this as DailyAggregateCallDurationReportResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as DailyAggregateCallDurationReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DailyAggregateCallDurationReportResponse &&
            (identical(other.date, _this.date) || other.date == _this.date) &&
            (identical(other.report, _this.report) ||
                other.report == _this.report));
  }

  @override
  int get hashCode {
    final _this = this as DailyAggregateCallDurationReportResponse;
    return Object.hash(runtimeType, _this.date, _this.report);
  }

  @override
  String toString() {
    final _this = this as DailyAggregateCallDurationReportResponse;
    return 'DailyAggregateCallDurationReportResponse(date: ${_this.date}, report: ${_this.report})';
  }
}

/// @nodoc
abstract mixin class $DailyAggregateCallDurationReportResponseCopyWith<$Res> {
  factory $DailyAggregateCallDurationReportResponseCopyWith(
    DailyAggregateCallDurationReportResponse value,
    $Res Function(DailyAggregateCallDurationReportResponse) _then,
  ) = _$DailyAggregateCallDurationReportResponseCopyWithImpl;
  @useResult
  $Res call({String date, CallDurationReport report});
}

/// @nodoc
class _$DailyAggregateCallDurationReportResponseCopyWithImpl<$Res>
    implements $DailyAggregateCallDurationReportResponseCopyWith<$Res> {
  _$DailyAggregateCallDurationReportResponseCopyWithImpl(
    this._self,
    this._then,
  );

  final DailyAggregateCallDurationReportResponse _self;
  final $Res Function(DailyAggregateCallDurationReportResponse) _then;

  /// Create a copy of DailyAggregateCallDurationReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? date = null, Object? report = null}) {
    return _then(
      DailyAggregateCallDurationReportResponse(
        date: null == date
            ? _self.date
            : date // ignore: cast_nullable_to_non_nullable
                  as String,
        report: null == report
            ? _self.report
            : report // ignore: cast_nullable_to_non_nullable
                  as CallDurationReport,
      ),
    );
  }
}
