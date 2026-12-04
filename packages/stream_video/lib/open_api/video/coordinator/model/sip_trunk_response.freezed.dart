// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_trunk_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SIPTrunkResponse {
  /// Create a copy of SIPTrunkResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SIPTrunkResponseCopyWith<SIPTrunkResponse> get copyWith =>
      _$SIPTrunkResponseCopyWithImpl<SIPTrunkResponse>(
        this as SIPTrunkResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SIPTrunkResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SIPTrunkResponse &&
            const DeepCollectionEquality().equals(
              other.allowedIps,
              _this.allowedIps,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(
              other.numbers,
              _this.numbers,
            ) &&
            (identical(other.password, _this.password) ||
                other.password == _this.password) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.uri, _this.uri) || other.uri == _this.uri) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username));
  }

  @override
  int get hashCode {
    final _this = this as SIPTrunkResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.allowedIps),
      _this.createdAt,
      _this.id,
      _this.name,
      const DeepCollectionEquality().hash(_this.numbers),
      _this.password,
      _this.updatedAt,
      _this.uri,
      _this.username,
    );
  }

  @override
  String toString() {
    final _this = this as SIPTrunkResponse;
    return 'SIPTrunkResponse(allowedIps: ${_this.allowedIps}, createdAt: ${_this.createdAt}, id: ${_this.id}, name: ${_this.name}, numbers: ${_this.numbers}, password: ${_this.password}, updatedAt: ${_this.updatedAt}, uri: ${_this.uri}, username: ${_this.username})';
  }
}

/// @nodoc
abstract mixin class $SIPTrunkResponseCopyWith<$Res> {
  factory $SIPTrunkResponseCopyWith(
    SIPTrunkResponse value,
    $Res Function(SIPTrunkResponse) _then,
  ) = _$SIPTrunkResponseCopyWithImpl;
  @useResult
  $Res call({
    List<String> allowedIps,
    DateTime createdAt,
    String id,
    String name,
    List<String> numbers,
    String password,
    DateTime updatedAt,
    String uri,
    String username,
  });
}

/// @nodoc
class _$SIPTrunkResponseCopyWithImpl<$Res>
    implements $SIPTrunkResponseCopyWith<$Res> {
  _$SIPTrunkResponseCopyWithImpl(this._self, this._then);

  final SIPTrunkResponse _self;
  final $Res Function(SIPTrunkResponse) _then;

  /// Create a copy of SIPTrunkResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? allowedIps = null,
    Object? createdAt = null,
    Object? id = null,
    Object? name = null,
    Object? numbers = null,
    Object? password = null,
    Object? updatedAt = null,
    Object? uri = null,
    Object? username = null,
  }) {
    return _then(
      SIPTrunkResponse(
        allowedIps: null == allowedIps
            ? _self.allowedIps
            : allowedIps // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        numbers: null == numbers
            ? _self.numbers
            : numbers // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        password: null == password
            ? _self.password
            : password // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        uri: null == uri
            ? _self.uri
            : uri // ignore: cast_nullable_to_non_nullable
                  as String,
        username: null == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
