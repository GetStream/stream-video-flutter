// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_user_group_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateUserGroupRequest {
  /// Create a copy of UpdateUserGroupRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateUserGroupRequestCopyWith<UpdateUserGroupRequest> get copyWith =>
      _$UpdateUserGroupRequestCopyWithImpl<UpdateUserGroupRequest>(
        this as UpdateUserGroupRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UpdateUserGroupRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateUserGroupRequest &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.teamId, _this.teamId) ||
                other.teamId == _this.teamId));
  }

  @override
  int get hashCode {
    final _this = this as UpdateUserGroupRequest;
    return Object.hash(
      runtimeType,
      _this.description,
      _this.name,
      _this.teamId,
    );
  }

  @override
  String toString() {
    final _this = this as UpdateUserGroupRequest;
    return 'UpdateUserGroupRequest(description: ${_this.description}, name: ${_this.name}, teamId: ${_this.teamId})';
  }
}

/// @nodoc
abstract mixin class $UpdateUserGroupRequestCopyWith<$Res> {
  factory $UpdateUserGroupRequestCopyWith(
    UpdateUserGroupRequest value,
    $Res Function(UpdateUserGroupRequest) _then,
  ) = _$UpdateUserGroupRequestCopyWithImpl;
  @useResult
  $Res call({String? description, String? name, String? teamId});
}

/// @nodoc
class _$UpdateUserGroupRequestCopyWithImpl<$Res>
    implements $UpdateUserGroupRequestCopyWith<$Res> {
  _$UpdateUserGroupRequestCopyWithImpl(this._self, this._then);

  final UpdateUserGroupRequest _self;
  final $Res Function(UpdateUserGroupRequest) _then;

  /// Create a copy of UpdateUserGroupRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? description = freezed,
    Object? name = freezed,
    Object? teamId = freezed,
  }) {
    return _then(
      UpdateUserGroupRequest(
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        teamId: freezed == teamId
            ? _self.teamId
            : teamId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
