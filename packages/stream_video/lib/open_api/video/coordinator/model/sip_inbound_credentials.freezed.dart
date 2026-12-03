// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_inbound_credentials.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SipInboundCredentials {
  /// Create a copy of SipInboundCredentials
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SipInboundCredentialsCopyWith<SipInboundCredentials> get copyWith =>
      _$SipInboundCredentialsCopyWithImpl<SipInboundCredentials>(
        this as SipInboundCredentials,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SipInboundCredentials;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SipInboundCredentials &&
            (identical(other.apiKey, _this.apiKey) ||
                other.apiKey == _this.apiKey) &&
            const DeepCollectionEquality().equals(
              other.callCustomData,
              _this.callCustomData,
            ) &&
            (identical(other.callId, _this.callId) ||
                other.callId == _this.callId) &&
            (identical(other.callType, _this.callType) ||
                other.callType == _this.callType) &&
            (identical(other.token, _this.token) ||
                other.token == _this.token) &&
            const DeepCollectionEquality().equals(
              other.userCustomData,
              _this.userCustomData,
            ) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as SipInboundCredentials;
    return Object.hash(
      runtimeType,
      _this.apiKey,
      const DeepCollectionEquality().hash(_this.callCustomData),
      _this.callId,
      _this.callType,
      _this.token,
      const DeepCollectionEquality().hash(_this.userCustomData),
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as SipInboundCredentials;
    return 'SipInboundCredentials(apiKey: ${_this.apiKey}, callCustomData: ${_this.callCustomData}, callId: ${_this.callId}, callType: ${_this.callType}, token: ${_this.token}, userCustomData: ${_this.userCustomData}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $SipInboundCredentialsCopyWith<$Res> {
  factory $SipInboundCredentialsCopyWith(
    SipInboundCredentials value,
    $Res Function(SipInboundCredentials) _then,
  ) = _$SipInboundCredentialsCopyWithImpl;
  @useResult
  $Res call({
    String apiKey,
    Map<String, Object?> callCustomData,
    String callId,
    String callType,
    String token,
    Map<String, Object?> userCustomData,
    String userId,
  });
}

/// @nodoc
class _$SipInboundCredentialsCopyWithImpl<$Res>
    implements $SipInboundCredentialsCopyWith<$Res> {
  _$SipInboundCredentialsCopyWithImpl(this._self, this._then);

  final SipInboundCredentials _self;
  final $Res Function(SipInboundCredentials) _then;

  /// Create a copy of SipInboundCredentials
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? apiKey = null,
    Object? callCustomData = null,
    Object? callId = null,
    Object? callType = null,
    Object? token = null,
    Object? userCustomData = null,
    Object? userId = null,
  }) {
    return _then(
      SipInboundCredentials(
        apiKey: null == apiKey
            ? _self.apiKey
            : apiKey // ignore: cast_nullable_to_non_nullable
                  as String,
        callCustomData: null == callCustomData
            ? _self.callCustomData
            : callCustomData // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        callId: null == callId
            ? _self.callId
            : callId // ignore: cast_nullable_to_non_nullable
                  as String,
        callType: null == callType
            ? _self.callType
            : callType // ignore: cast_nullable_to_non_nullable
                  as String,
        token: null == token
            ? _self.token
            : token // ignore: cast_nullable_to_non_nullable
                  as String,
        userCustomData: null == userCustomData
            ? _self.userCustomData
            : userCustomData // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
