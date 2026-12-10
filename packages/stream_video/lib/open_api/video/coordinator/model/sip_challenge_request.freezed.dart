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
