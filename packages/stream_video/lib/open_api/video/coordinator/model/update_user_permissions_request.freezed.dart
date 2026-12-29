// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_user_permissions_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateUserPermissionsRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as UpdateUserPermissionsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateUserPermissionsRequest &&
            const DeepCollectionEquality().equals(
              other.grantPermissions,
              _this.grantPermissions,
            ) &&
            const DeepCollectionEquality().equals(
              other.revokePermissions,
              _this.revokePermissions,
            ) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as UpdateUserPermissionsRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.grantPermissions),
      const DeepCollectionEquality().hash(_this.revokePermissions),
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as UpdateUserPermissionsRequest;
    return 'UpdateUserPermissionsRequest(grantPermissions: ${_this.grantPermissions}, revokePermissions: ${_this.revokePermissions}, userId: ${_this.userId})';
  }
}
