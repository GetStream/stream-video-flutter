// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_guest_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateGuestResponse {
  /// Create a copy of CreateGuestResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CreateGuestResponseCopyWith<CreateGuestResponse> get copyWith =>
      _$CreateGuestResponseCopyWithImpl<CreateGuestResponse>(
        this as CreateGuestResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CreateGuestResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CreateGuestResponse &&
            (identical(other.accessToken, _this.accessToken) ||
                other.accessToken == _this.accessToken) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CreateGuestResponse;
    return Object.hash(
      runtimeType,
      _this.accessToken,
      _this.duration,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CreateGuestResponse;
    return 'CreateGuestResponse(accessToken: ${_this.accessToken}, duration: ${_this.duration}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CreateGuestResponseCopyWith<$Res> {
  factory $CreateGuestResponseCopyWith(
    CreateGuestResponse value,
    $Res Function(CreateGuestResponse) _then,
  ) = _$CreateGuestResponseCopyWithImpl;
  @useResult
  $Res call({String accessToken, String duration, UserResponse user});
}

/// @nodoc
class _$CreateGuestResponseCopyWithImpl<$Res>
    implements $CreateGuestResponseCopyWith<$Res> {
  _$CreateGuestResponseCopyWithImpl(this._self, this._then);

  final CreateGuestResponse _self;
  final $Res Function(CreateGuestResponse) _then;

  /// Create a copy of CreateGuestResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? duration = null,
    Object? user = null,
  }) {
    return _then(
      CreateGuestResponse(
        accessToken: null == accessToken
            ? _self.accessToken
            : accessToken // ignore: cast_nullable_to_non_nullable
                  as String,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}
