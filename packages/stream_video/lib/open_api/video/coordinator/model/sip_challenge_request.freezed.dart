// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_challenge_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SIPChallengeRequest {
  /// Create a copy of SIPChallengeRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SIPChallengeRequestCopyWith<SIPChallengeRequest> get copyWith =>
      _$SIPChallengeRequestCopyWithImpl<SIPChallengeRequest>(
        this as SIPChallengeRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SIPChallengeRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SIPChallengeRequest &&
            (identical(other.a1, _this.a1) || other.a1 == _this.a1) &&
            (identical(other.algorithm, _this.algorithm) ||
                other.algorithm == _this.algorithm) &&
            (identical(other.charset, _this.charset) ||
                other.charset == _this.charset) &&
            (identical(other.cnonce, _this.cnonce) ||
                other.cnonce == _this.cnonce) &&
            const DeepCollectionEquality().equals(other.domain, _this.domain) &&
            (identical(other.method, _this.method) ||
                other.method == _this.method) &&
            (identical(other.nc, _this.nc) || other.nc == _this.nc) &&
            (identical(other.nonce, _this.nonce) ||
                other.nonce == _this.nonce) &&
            (identical(other.opaque, _this.opaque) ||
                other.opaque == _this.opaque) &&
            const DeepCollectionEquality().equals(other.qop, _this.qop) &&
            (identical(other.realm, _this.realm) ||
                other.realm == _this.realm) &&
            (identical(other.response, _this.response) ||
                other.response == _this.response) &&
            (identical(other.stale, _this.stale) ||
                other.stale == _this.stale) &&
            (identical(other.uri, _this.uri) || other.uri == _this.uri) &&
            (identical(other.userhash, _this.userhash) ||
                other.userhash == _this.userhash) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username));
  }

  @override
  int get hashCode {
    final _this = this as SIPChallengeRequest;
    return Object.hash(
      runtimeType,
      _this.a1,
      _this.algorithm,
      _this.charset,
      _this.cnonce,
      const DeepCollectionEquality().hash(_this.domain),
      _this.method,
      _this.nc,
      _this.nonce,
      _this.opaque,
      const DeepCollectionEquality().hash(_this.qop),
      _this.realm,
      _this.response,
      _this.stale,
      _this.uri,
      _this.userhash,
      _this.username,
    );
  }

  @override
  String toString() {
    final _this = this as SIPChallengeRequest;
    return 'SIPChallengeRequest(a1: ${_this.a1}, algorithm: ${_this.algorithm}, charset: ${_this.charset}, cnonce: ${_this.cnonce}, domain: ${_this.domain}, method: ${_this.method}, nc: ${_this.nc}, nonce: ${_this.nonce}, opaque: ${_this.opaque}, qop: ${_this.qop}, realm: ${_this.realm}, response: ${_this.response}, stale: ${_this.stale}, uri: ${_this.uri}, userhash: ${_this.userhash}, username: ${_this.username})';
  }
}

/// @nodoc
abstract mixin class $SIPChallengeRequestCopyWith<$Res> {
  factory $SIPChallengeRequestCopyWith(
    SIPChallengeRequest value,
    $Res Function(SIPChallengeRequest) _then,
  ) = _$SIPChallengeRequestCopyWithImpl;
  @useResult
  $Res call({
    String? a1,
    String? algorithm,
    String? charset,
    String? cnonce,
    List<String>? domain,
    String? method,
    String? nc,
    String? nonce,
    String? opaque,
    List<String>? qop,
    String? realm,
    String? response,
    bool? stale,
    String? uri,
    bool? userhash,
    String? username,
  });
}

/// @nodoc
class _$SIPChallengeRequestCopyWithImpl<$Res>
    implements $SIPChallengeRequestCopyWith<$Res> {
  _$SIPChallengeRequestCopyWithImpl(this._self, this._then);

  final SIPChallengeRequest _self;
  final $Res Function(SIPChallengeRequest) _then;

  /// Create a copy of SIPChallengeRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? a1 = freezed,
    Object? algorithm = freezed,
    Object? charset = freezed,
    Object? cnonce = freezed,
    Object? domain = freezed,
    Object? method = freezed,
    Object? nc = freezed,
    Object? nonce = freezed,
    Object? opaque = freezed,
    Object? qop = freezed,
    Object? realm = freezed,
    Object? response = freezed,
    Object? stale = freezed,
    Object? uri = freezed,
    Object? userhash = freezed,
    Object? username = freezed,
  }) {
    return _then(
      SIPChallengeRequest(
        a1: freezed == a1
            ? _self.a1
            : a1 // ignore: cast_nullable_to_non_nullable
                  as String?,
        algorithm: freezed == algorithm
            ? _self.algorithm
            : algorithm // ignore: cast_nullable_to_non_nullable
                  as String?,
        charset: freezed == charset
            ? _self.charset
            : charset // ignore: cast_nullable_to_non_nullable
                  as String?,
        cnonce: freezed == cnonce
            ? _self.cnonce
            : cnonce // ignore: cast_nullable_to_non_nullable
                  as String?,
        domain: freezed == domain
            ? _self.domain
            : domain // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        method: freezed == method
            ? _self.method
            : method // ignore: cast_nullable_to_non_nullable
                  as String?,
        nc: freezed == nc
            ? _self.nc
            : nc // ignore: cast_nullable_to_non_nullable
                  as String?,
        nonce: freezed == nonce
            ? _self.nonce
            : nonce // ignore: cast_nullable_to_non_nullable
                  as String?,
        opaque: freezed == opaque
            ? _self.opaque
            : opaque // ignore: cast_nullable_to_non_nullable
                  as String?,
        qop: freezed == qop
            ? _self.qop
            : qop // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        realm: freezed == realm
            ? _self.realm
            : realm // ignore: cast_nullable_to_non_nullable
                  as String?,
        response: freezed == response
            ? _self.response
            : response // ignore: cast_nullable_to_non_nullable
                  as String?,
        stale: freezed == stale
            ? _self.stale
            : stale // ignore: cast_nullable_to_non_nullable
                  as bool?,
        uri: freezed == uri
            ? _self.uri
            : uri // ignore: cast_nullable_to_non_nullable
                  as String?,
        userhash: freezed == userhash
            ? _self.userhash
            : userhash // ignore: cast_nullable_to_non_nullable
                  as bool?,
        username: freezed == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
