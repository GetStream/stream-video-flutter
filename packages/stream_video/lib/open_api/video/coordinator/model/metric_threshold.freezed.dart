// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metric_threshold.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MetricThreshold {
  /// Create a copy of MetricThreshold
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MetricThresholdCopyWith<MetricThreshold> get copyWith =>
      _$MetricThresholdCopyWithImpl<MetricThreshold>(
        this as MetricThreshold,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as MetricThreshold;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MetricThreshold &&
            (identical(other.level, _this.level) ||
                other.level == _this.level) &&
            (identical(other.operator, _this.operator) ||
                other.operator == _this.operator) &&
            (identical(other.value, _this.value) ||
                other.value == _this.value) &&
            (identical(other.valueUnit, _this.valueUnit) ||
                other.valueUnit == _this.valueUnit) &&
            (identical(other.windowSeconds, _this.windowSeconds) ||
                other.windowSeconds == _this.windowSeconds));
  }

  @override
  int get hashCode {
    final _this = this as MetricThreshold;
    return Object.hash(
      runtimeType,
      _this.level,
      _this.operator,
      _this.value,
      _this.valueUnit,
      _this.windowSeconds,
    );
  }

  @override
  String toString() {
    final _this = this as MetricThreshold;
    return 'MetricThreshold(level: ${_this.level}, operator: ${_this.operator}, value: ${_this.value}, valueUnit: ${_this.valueUnit}, windowSeconds: ${_this.windowSeconds})';
  }
}

/// @nodoc
abstract mixin class $MetricThresholdCopyWith<$Res> {
  factory $MetricThresholdCopyWith(
    MetricThreshold value,
    $Res Function(MetricThreshold) _then,
  ) = _$MetricThresholdCopyWithImpl;
  @useResult
  $Res call({
    String level,
    String operator,
    double value,
    String? valueUnit,
    int? windowSeconds,
  });
}

/// @nodoc
class _$MetricThresholdCopyWithImpl<$Res>
    implements $MetricThresholdCopyWith<$Res> {
  _$MetricThresholdCopyWithImpl(this._self, this._then);

  final MetricThreshold _self;
  final $Res Function(MetricThreshold) _then;

  /// Create a copy of MetricThreshold
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? level = null,
    Object? operator = null,
    Object? value = null,
    Object? valueUnit = freezed,
    Object? windowSeconds = freezed,
  }) {
    return _then(
      MetricThreshold(
        level: null == level
            ? _self.level
            : level // ignore: cast_nullable_to_non_nullable
                  as String,
        operator: null == operator
            ? _self.operator
            : operator // ignore: cast_nullable_to_non_nullable
                  as String,
        value: null == value
            ? _self.value
            : value // ignore: cast_nullable_to_non_nullable
                  as double,
        valueUnit: freezed == valueUnit
            ? _self.valueUnit
            : valueUnit // ignore: cast_nullable_to_non_nullable
                  as String?,
        windowSeconds: freezed == windowSeconds
            ? _self.windowSeconds
            : windowSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}
