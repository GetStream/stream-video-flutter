// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_trunk_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SIPTrunkResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as SIPTrunkResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SIPTrunkResponse &&
            const DeepCollectionEquality().equals(
              other.allowedIps,
              _this.allowedIps,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(
              other.numbers,
              _this.numbers,
            ) &&
            (identical(other.password, _this.password) ||
                other.password == _this.password) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.uri, _this.uri) || other.uri == _this.uri) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username));
  }

  @override
  int get hashCode {
    final _this = this as SIPTrunkResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.allowedIps),
      _this.createdAt,
      _this.id,
      _this.name,
      const DeepCollectionEquality().hash(_this.numbers),
      _this.password,
      _this.updatedAt,
      _this.uri,
      _this.username,
    );
  }

  @override
  String toString() {
    final _this = this as SIPTrunkResponse;
    return 'SIPTrunkResponse(allowedIps: ${_this.allowedIps}, createdAt: ${_this.createdAt}, id: ${_this.id}, name: ${_this.name}, numbers: ${_this.numbers}, password: ${_this.password}, updatedAt: ${_this.updatedAt}, uri: ${_this.uri}, username: ${_this.username})';
  }
}
