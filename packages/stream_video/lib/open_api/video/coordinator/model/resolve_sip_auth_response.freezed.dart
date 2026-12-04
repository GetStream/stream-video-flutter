// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resolve_sip_auth_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResolveSipAuthResponse {
  /// Create a copy of ResolveSipAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ResolveSipAuthResponseCopyWith<ResolveSipAuthResponse> get copyWith =>
      _$ResolveSipAuthResponseCopyWithImpl<ResolveSipAuthResponse>(
        this as ResolveSipAuthResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ResolveSipAuthResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ResolveSipAuthResponse &&
            (identical(other.authResult, _this.authResult) ||
                other.authResult == _this.authResult) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.password, _this.password) ||
                other.password == _this.password) &&
            (identical(other.trunkId, _this.trunkId) ||
                other.trunkId == _this.trunkId) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username));
  }

  @override
  int get hashCode {
    final _this = this as ResolveSipAuthResponse;
    return Object.hash(
      runtimeType,
      _this.authResult,
      _this.duration,
      _this.password,
      _this.trunkId,
      _this.username,
    );
  }

  @override
  String toString() {
    final _this = this as ResolveSipAuthResponse;
    return 'ResolveSipAuthResponse(authResult: ${_this.authResult}, duration: ${_this.duration}, password: ${_this.password}, trunkId: ${_this.trunkId}, username: ${_this.username})';
  }
}

/// @nodoc
abstract mixin class $ResolveSipAuthResponseCopyWith<$Res> {
  factory $ResolveSipAuthResponseCopyWith(
    ResolveSipAuthResponse value,
    $Res Function(ResolveSipAuthResponse) _then,
  ) = _$ResolveSipAuthResponseCopyWithImpl;
  @useResult
  $Res call({
    String authResult,
    String duration,
    String? password,
    String? trunkId,
    String? username,
  });
}

/// @nodoc
class _$ResolveSipAuthResponseCopyWithImpl<$Res>
    implements $ResolveSipAuthResponseCopyWith<$Res> {
  _$ResolveSipAuthResponseCopyWithImpl(this._self, this._then);

  final ResolveSipAuthResponse _self;
  final $Res Function(ResolveSipAuthResponse) _then;

  /// Create a copy of ResolveSipAuthResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? authResult = null,
    Object? duration = null,
    Object? password = freezed,
    Object? trunkId = freezed,
    Object? username = freezed,
  }) {
    return _then(
      ResolveSipAuthResponse(
        authResult: null == authResult
            ? _self.authResult
            : authResult // ignore: cast_nullable_to_non_nullable
                  as String,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        password: freezed == password
            ? _self.password
            : password // ignore: cast_nullable_to_non_nullable
                  as String?,
        trunkId: freezed == trunkId
            ? _self.trunkId
            : trunkId // ignore: cast_nullable_to_non_nullable
                  as String?,
        username: freezed == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
