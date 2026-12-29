// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bound.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Bound {
  @override
  bool operator ==(Object other) {
    final _this = this as Bound;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Bound &&
            (identical(other.inclusive, _this.inclusive) ||
                other.inclusive == _this.inclusive) &&
            (identical(other.value, _this.value) ||
                other.value == _this.value));
  }

  @override
  int get hashCode {
    final _this = this as Bound;
    return Object.hash(runtimeType, _this.inclusive, _this.value);
  }

  @override
  String toString() {
    final _this = this as Bound;
    return 'Bound(inclusive: ${_this.inclusive}, value: ${_this.value})';
  }
}
