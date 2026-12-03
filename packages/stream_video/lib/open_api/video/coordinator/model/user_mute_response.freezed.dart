// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_mute_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserMuteResponse {
  /// Create a copy of UserMuteResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserMuteResponseCopyWith<UserMuteResponse> get copyWith =>
      _$UserMuteResponseCopyWithImpl<UserMuteResponse>(
        this as UserMuteResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserMuteResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserMuteResponse &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.expires, _this.expires) ||
                other.expires == _this.expires) &&
            (identical(other.target, _this.target) ||
                other.target == _this.target) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as UserMuteResponse;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      _this.expires,
      _this.target,
      _this.updatedAt,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as UserMuteResponse;
    return 'UserMuteResponse(createdAt: ${_this.createdAt}, expires: ${_this.expires}, target: ${_this.target}, updatedAt: ${_this.updatedAt}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $UserMuteResponseCopyWith<$Res> {
  factory $UserMuteResponseCopyWith(
    UserMuteResponse value,
    $Res Function(UserMuteResponse) _then,
  ) = _$UserMuteResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime createdAt,
    DateTime? expires,
    UserResponse? target,
    DateTime updatedAt,
    UserResponse? user,
  });
}

/// @nodoc
class _$UserMuteResponseCopyWithImpl<$Res>
    implements $UserMuteResponseCopyWith<$Res> {
  _$UserMuteResponseCopyWithImpl(this._self, this._then);

  final UserMuteResponse _self;
  final $Res Function(UserMuteResponse) _then;

  /// Create a copy of UserMuteResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = null,
    Object? expires = freezed,
    Object? target = freezed,
    Object? updatedAt = null,
    Object? user = freezed,
  }) {
    return _then(
      UserMuteResponse(
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        expires: freezed == expires
            ? _self.expires
            : expires // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        target: freezed == target
            ? _self.target
            : target // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
      ),
    );
  }
}
