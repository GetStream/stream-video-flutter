// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coverage.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Coverage {
  @override
  bool operator ==(Object other) {
    final _this = this as Coverage;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Coverage &&
            const DeepCollectionEquality().equals(other.absent, _this.absent) &&
            (identical(other.metricsPct, _this.metricsPct) ||
                other.metricsPct == _this.metricsPct) &&
            (identical(
                  other.publisherEncodingProfiles,
                  _this.publisherEncodingProfiles,
                ) ||
                other.publisherEncodingProfiles ==
                    _this.publisherEncodingProfiles));
  }

  @override
  int get hashCode {
    final _this = this as Coverage;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.absent),
      _this.metricsPct,
      _this.publisherEncodingProfiles,
    );
  }

  @override
  String toString() {
    final _this = this as Coverage;
    return 'Coverage(absent: ${_this.absent}, metricsPct: ${_this.metricsPct}, publisherEncodingProfiles: ${_this.publisherEncodingProfiles})';
  }
}
