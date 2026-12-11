// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coordinates_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoordinatesResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as CoordinatesResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CoordinatesResponse &&
            (identical(other.latitude, _this.latitude) ||
                other.latitude == _this.latitude) &&
            (identical(other.longitude, _this.longitude) ||
                other.longitude == _this.longitude));
  }

  @override
  int get hashCode {
    final _this = this as CoordinatesResponse;
    return Object.hash(runtimeType, _this.latitude, _this.longitude);
  }

  @override
  String toString() {
    final _this = this as CoordinatesResponse;
    return 'CoordinatesResponse(latitude: ${_this.latitude}, longitude: ${_this.longitude})';
  }
}
