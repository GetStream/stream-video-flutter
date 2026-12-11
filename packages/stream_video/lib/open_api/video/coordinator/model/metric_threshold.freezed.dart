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
