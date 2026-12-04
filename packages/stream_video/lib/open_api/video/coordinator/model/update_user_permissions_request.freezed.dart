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
  /// Create a copy of UpdateUserPermissionsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateUserPermissionsRequestCopyWith<UpdateUserPermissionsRequest>
  get copyWith =>
      _$UpdateUserPermissionsRequestCopyWithImpl<UpdateUserPermissionsRequest>(
        this as UpdateUserPermissionsRequest,
        _$identity,
      );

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

/// @nodoc
abstract mixin class $UpdateUserPermissionsRequestCopyWith<$Res> {
  factory $UpdateUserPermissionsRequestCopyWith(
    UpdateUserPermissionsRequest value,
    $Res Function(UpdateUserPermissionsRequest) _then,
  ) = _$UpdateUserPermissionsRequestCopyWithImpl;
  @useResult
  $Res call({
    List<UpdateUserPermissionsRequestGrantPermissions>? grantPermissions,
    List<UpdateUserPermissionsRequestRevokePermissions>? revokePermissions,
    String userId,
  });
}

/// @nodoc
class _$UpdateUserPermissionsRequestCopyWithImpl<$Res>
    implements $UpdateUserPermissionsRequestCopyWith<$Res> {
  _$UpdateUserPermissionsRequestCopyWithImpl(this._self, this._then);

  final UpdateUserPermissionsRequest _self;
  final $Res Function(UpdateUserPermissionsRequest) _then;

  /// Create a copy of UpdateUserPermissionsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? grantPermissions = freezed,
    Object? revokePermissions = freezed,
    Object? userId = null,
  }) {
    return _then(
      UpdateUserPermissionsRequest(
        grantPermissions: freezed == grantPermissions
            ? _self.grantPermissions
            : grantPermissions // ignore: cast_nullable_to_non_nullable
                  as List<UpdateUserPermissionsRequestGrantPermissions>?,
        revokePermissions: freezed == revokePermissions
            ? _self.revokePermissions
            : revokePermissions // ignore: cast_nullable_to_non_nullable
                  as List<UpdateUserPermissionsRequestRevokePermissions>?,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
