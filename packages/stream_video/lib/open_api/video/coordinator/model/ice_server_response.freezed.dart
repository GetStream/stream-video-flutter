// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ice_server_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ICEServerResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as ICEServerResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ICEServerResponse &&
            (identical(other.password, _this.password) ||
                other.password == _this.password) &&
            const DeepCollectionEquality().equals(other.urls, _this.urls) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username));
  }

  @override
  int get hashCode {
    final _this = this as ICEServerResponse;
    return Object.hash(
      runtimeType,
      _this.password,
      const DeepCollectionEquality().hash(_this.urls),
      _this.username,
    );
  }

  @override
  String toString() {
    final _this = this as ICEServerResponse;
    return 'ICEServerResponse(password: ${_this.password}, urls: ${_this.urls}, username: ${_this.username})';
  }
}
