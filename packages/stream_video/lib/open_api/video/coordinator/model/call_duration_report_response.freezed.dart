// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_duration_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallDurationReportResponse {
  /// Create a copy of CallDurationReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallDurationReportResponseCopyWith<CallDurationReportResponse>
  get copyWith =>
      _$CallDurationReportResponseCopyWithImpl<CallDurationReportResponse>(
        this as CallDurationReportResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallDurationReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallDurationReportResponse &&
            const DeepCollectionEquality().equals(other.daily, _this.daily));
  }

  @override
  int get hashCode {
    final _this = this as CallDurationReportResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.daily),
    );
  }

  @override
  String toString() {
    final _this = this as CallDurationReportResponse;
    return 'CallDurationReportResponse(daily: ${_this.daily})';
  }
}

/// @nodoc
abstract mixin class $CallDurationReportResponseCopyWith<$Res> {
  factory $CallDurationReportResponseCopyWith(
    CallDurationReportResponse value,
    $Res Function(CallDurationReportResponse) _then,
  ) = _$CallDurationReportResponseCopyWithImpl;
  @useResult
  $Res call({List<DailyAggregateCallDurationReportResponse> daily});
}

/// @nodoc
class _$CallDurationReportResponseCopyWithImpl<$Res>
    implements $CallDurationReportResponseCopyWith<$Res> {
  _$CallDurationReportResponseCopyWithImpl(this._self, this._then);

  final CallDurationReportResponse _self;
  final $Res Function(CallDurationReportResponse) _then;

  /// Create a copy of CallDurationReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? daily = null}) {
    return _then(
      CallDurationReportResponse(
        daily: null == daily
            ? _self.daily
            : daily // ignore: cast_nullable_to_non_nullable
                  as List<DailyAggregateCallDurationReportResponse>,
      ),
    );
  }
}
