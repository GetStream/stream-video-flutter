// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metric_descriptor.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MetricDescriptor {
  @override
  bool operator ==(Object other) {
    final _this = this as MetricDescriptor;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MetricDescriptor &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.unit, _this.unit) || other.unit == _this.unit));
  }

  @override
  int get hashCode {
    final _this = this as MetricDescriptor;
    return Object.hash(runtimeType, _this.description, _this.label, _this.unit);
  }

  @override
  String toString() {
    final _this = this as MetricDescriptor;
    return 'MetricDescriptor(description: ${_this.description}, label: ${_this.label}, unit: ${_this.unit})';
  }
}
