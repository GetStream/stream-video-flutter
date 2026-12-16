// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sfu_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SFUResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as SFUResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SFUResponse &&
            (identical(other.edgeName, _this.edgeName) ||
                other.edgeName == _this.edgeName) &&
            (identical(other.url, _this.url) || other.url == _this.url) &&
            (identical(other.wsEndpoint, _this.wsEndpoint) ||
                other.wsEndpoint == _this.wsEndpoint));
  }

  @override
  int get hashCode {
    final _this = this as SFUResponse;
    return Object.hash(
      runtimeType,
      _this.edgeName,
      _this.url,
      _this.wsEndpoint,
    );
  }

  @override
  String toString() {
    final _this = this as SFUResponse;
    return 'SFUResponse(edgeName: ${_this.edgeName}, url: ${_this.url}, wsEndpoint: ${_this.wsEndpoint})';
  }
}
