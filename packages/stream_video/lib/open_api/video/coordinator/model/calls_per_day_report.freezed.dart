// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calls_per_day_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallsPerDayReport {
  /// Create a copy of CallsPerDayReport
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallsPerDayReportCopyWith<CallsPerDayReport> get copyWith =>
      _$CallsPerDayReportCopyWithImpl<CallsPerDayReport>(
        this as CallsPerDayReport,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallsPerDayReport;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallsPerDayReport &&
            (identical(other.count, _this.count) ||
                other.count == _this.count));
  }

  @override
  int get hashCode {
    final _this = this as CallsPerDayReport;
    return Object.hash(runtimeType, _this.count);
  }

  @override
  String toString() {
    final _this = this as CallsPerDayReport;
    return 'CallsPerDayReport(count: ${_this.count})';
  }
}

/// @nodoc
abstract mixin class $CallsPerDayReportCopyWith<$Res> {
  factory $CallsPerDayReportCopyWith(
    CallsPerDayReport value,
    $Res Function(CallsPerDayReport) _then,
  ) = _$CallsPerDayReportCopyWithImpl;
  @useResult
  $Res call({int count});
}

/// @nodoc
class _$CallsPerDayReportCopyWithImpl<$Res>
    implements $CallsPerDayReportCopyWith<$Res> {
  _$CallsPerDayReportCopyWithImpl(this._self, this._then);

  final CallsPerDayReport _self;
  final $Res Function(CallsPerDayReport) _then;

  /// Create a copy of CallsPerDayReport
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? count = null}) {
    return _then(
      CallsPerDayReport(
        count: null == count
            ? _self.count
            : count // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
