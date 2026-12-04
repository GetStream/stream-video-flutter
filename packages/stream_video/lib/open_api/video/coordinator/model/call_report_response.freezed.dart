// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallReportResponse {
  /// Create a copy of CallReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallReportResponseCopyWith<CallReportResponse> get copyWith =>
      _$CallReportResponseCopyWithImpl<CallReportResponse>(
        this as CallReportResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallReportResponse &&
            (identical(other.endedAt, _this.endedAt) ||
                other.endedAt == _this.endedAt) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score) &&
            (identical(other.startedAt, _this.startedAt) ||
                other.startedAt == _this.startedAt));
  }

  @override
  int get hashCode {
    final _this = this as CallReportResponse;
    return Object.hash(
      runtimeType,
      _this.endedAt,
      _this.score,
      _this.startedAt,
    );
  }

  @override
  String toString() {
    final _this = this as CallReportResponse;
    return 'CallReportResponse(endedAt: ${_this.endedAt}, score: ${_this.score}, startedAt: ${_this.startedAt})';
  }
}

/// @nodoc
abstract mixin class $CallReportResponseCopyWith<$Res> {
  factory $CallReportResponseCopyWith(
    CallReportResponse value,
    $Res Function(CallReportResponse) _then,
  ) = _$CallReportResponseCopyWithImpl;
  @useResult
  $Res call({DateTime? endedAt, double score, DateTime? startedAt});
}

/// @nodoc
class _$CallReportResponseCopyWithImpl<$Res>
    implements $CallReportResponseCopyWith<$Res> {
  _$CallReportResponseCopyWithImpl(this._self, this._then);

  final CallReportResponse _self;
  final $Res Function(CallReportResponse) _then;

  /// Create a copy of CallReportResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? endedAt = freezed,
    Object? score = null,
    Object? startedAt = freezed,
  }) {
    return _then(
      CallReportResponse(
        endedAt: freezed == endedAt
            ? _self.endedAt
            : endedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        score: null == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double,
        startedAt: freezed == startedAt
            ? _self.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}
