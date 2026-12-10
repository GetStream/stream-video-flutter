// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'credentials.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Credentials {
  @override
  bool operator ==(Object other) {
    final _this = this as Credentials;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Credentials &&
            const DeepCollectionEquality().equals(
              other.iceServers,
              _this.iceServers,
            ) &&
            (identical(other.server, _this.server) ||
                other.server == _this.server) &&
            (identical(other.token, _this.token) ||
                other.token == _this.token));
  }

  @override
  int get hashCode {
    final _this = this as Credentials;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.iceServers),
      _this.server,
      _this.token,
    );
  }

  @override
  String toString() {
    final _this = this as Credentials;
    return 'Credentials(iceServers: ${_this.iceServers}, server: ${_this.server}, token: ${_this.token})';
  }
}
