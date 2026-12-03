// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SessionClient {
  /// Create a copy of SessionClient
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SessionClientCopyWith<SessionClient> get copyWith =>
      _$SessionClientCopyWithImpl<SessionClient>(
        this as SessionClient,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SessionClient;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SessionClient &&
            (identical(other.ip, _this.ip) || other.ip == _this.ip) &&
            (identical(other.location, _this.location) ||
                other.location == _this.location) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.networkType, _this.networkType) ||
                other.networkType == _this.networkType) &&
            (identical(other.version, _this.version) ||
                other.version == _this.version));
  }

  @override
  int get hashCode {
    final _this = this as SessionClient;
    return Object.hash(
      runtimeType,
      _this.ip,
      _this.location,
      _this.name,
      _this.networkType,
      _this.version,
    );
  }

  @override
  String toString() {
    final _this = this as SessionClient;
    return 'SessionClient(ip: ${_this.ip}, location: ${_this.location}, name: ${_this.name}, networkType: ${_this.networkType}, version: ${_this.version})';
  }
}

/// @nodoc
abstract mixin class $SessionClientCopyWith<$Res> {
  factory $SessionClientCopyWith(
    SessionClient value,
    $Res Function(SessionClient) _then,
  ) = _$SessionClientCopyWithImpl;
  @useResult
  $Res call({
    String? ip,
    CallStatsLocation? location,
    String? name,
    String? networkType,
    String? version,
  });
}

/// @nodoc
class _$SessionClientCopyWithImpl<$Res>
    implements $SessionClientCopyWith<$Res> {
  _$SessionClientCopyWithImpl(this._self, this._then);

  final SessionClient _self;
  final $Res Function(SessionClient) _then;

  /// Create a copy of SessionClient
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? ip = freezed,
    Object? location = freezed,
    Object? name = freezed,
    Object? networkType = freezed,
    Object? version = freezed,
  }) {
    return _then(
      SessionClient(
        ip: freezed == ip
            ? _self.ip
            : ip // ignore: cast_nullable_to_non_nullable
                  as String?,
        location: freezed == location
            ? _self.location
            : location // ignore: cast_nullable_to_non_nullable
                  as CallStatsLocation?,
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        networkType: freezed == networkType
            ? _self.networkType
            : networkType // ignore: cast_nullable_to_non_nullable
                  as String?,
        version: freezed == version
            ? _self.version
            : version // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
