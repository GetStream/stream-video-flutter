// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_aggregate_sdk_usage_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyAggregateSDKUsageReportResponse {
  /// Create a copy of DailyAggregateSDKUsageReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DailyAggregateSDKUsageReportResponseCopyWith<
    DailyAggregateSDKUsageReportResponse
  >
  get copyWith =>
      _$DailyAggregateSDKUsageReportResponseCopyWithImpl<
        DailyAggregateSDKUsageReportResponse
      >(this as DailyAggregateSDKUsageReportResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as DailyAggregateSDKUsageReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DailyAggregateSDKUsageReportResponse &&
            (identical(other.date, _this.date) || other.date == _this.date) &&
            (identical(other.report, _this.report) ||
                other.report == _this.report));
  }

  @override
  int get hashCode {
    final _this = this as DailyAggregateSDKUsageReportResponse;
    return Object.hash(runtimeType, _this.date, _this.report);
  }

  @override
  String toString() {
    final _this = this as DailyAggregateSDKUsageReportResponse;
    return 'DailyAggregateSDKUsageReportResponse(date: ${_this.date}, report: ${_this.report})';
  }
}

/// @nodoc
abstract mixin class $DailyAggregateSDKUsageReportResponseCopyWith<$Res> {
  factory $DailyAggregateSDKUsageReportResponseCopyWith(
    DailyAggregateSDKUsageReportResponse value,
    $Res Function(DailyAggregateSDKUsageReportResponse) _then,
  ) = _$DailyAggregateSDKUsageReportResponseCopyWithImpl;
  @useResult
  $Res call({String date, SDKUsageReport report});
}

/// @nodoc
class _$DailyAggregateSDKUsageReportResponseCopyWithImpl<$Res>
    implements $DailyAggregateSDKUsageReportResponseCopyWith<$Res> {
  _$DailyAggregateSDKUsageReportResponseCopyWithImpl(this._self, this._then);

  final DailyAggregateSDKUsageReportResponse _self;
  final $Res Function(DailyAggregateSDKUsageReportResponse) _then;

  /// Create a copy of DailyAggregateSDKUsageReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? date = null, Object? report = null}) {
    return _then(
      DailyAggregateSDKUsageReportResponse(
        date: null == date
            ? _self.date
            : date // ignore: cast_nullable_to_non_nullable
                  as String,
        report: null == report
            ? _self.report
            : report // ignore: cast_nullable_to_non_nullable
                  as SDKUsageReport,
      ),
    );
  }
}
