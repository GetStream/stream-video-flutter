// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'percentiles.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Percentiles {
  @override
  bool operator ==(Object other) {
    final _this = this as Percentiles;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Percentiles &&
            (identical(other.p50, _this.p50) || other.p50 == _this.p50) &&
            (identical(other.p95, _this.p95) || other.p95 == _this.p95));
  }

  @override
  int get hashCode {
    final _this = this as Percentiles;
    return Object.hash(runtimeType, _this.p50, _this.p95);
  }

  @override
  String toString() {
    final _this = this as Percentiles;
    return 'Percentiles(p50: ${_this.p50}, p95: ${_this.p95})';
  }
}
