// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resolve_sip_auth_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResolveSipAuthRequest {
  /// Create a copy of ResolveSipAuthRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ResolveSipAuthRequestCopyWith<ResolveSipAuthRequest> get copyWith =>
      _$ResolveSipAuthRequestCopyWithImpl<ResolveSipAuthRequest>(
        this as ResolveSipAuthRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ResolveSipAuthRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ResolveSipAuthRequest &&
            (identical(other.fromHost, _this.fromHost) ||
                other.fromHost == _this.fromHost) &&
            (identical(other.sipCallerNumber, _this.sipCallerNumber) ||
                other.sipCallerNumber == _this.sipCallerNumber) &&
            (identical(other.sipTrunkNumber, _this.sipTrunkNumber) ||
                other.sipTrunkNumber == _this.sipTrunkNumber) &&
            (identical(other.sourceIp, _this.sourceIp) ||
                other.sourceIp == _this.sourceIp));
  }

  @override
  int get hashCode {
    final _this = this as ResolveSipAuthRequest;
    return Object.hash(
      runtimeType,
      _this.fromHost,
      _this.sipCallerNumber,
      _this.sipTrunkNumber,
      _this.sourceIp,
    );
  }

  @override
  String toString() {
    final _this = this as ResolveSipAuthRequest;
    return 'ResolveSipAuthRequest(fromHost: ${_this.fromHost}, sipCallerNumber: ${_this.sipCallerNumber}, sipTrunkNumber: ${_this.sipTrunkNumber}, sourceIp: ${_this.sourceIp})';
  }
}

/// @nodoc
abstract mixin class $ResolveSipAuthRequestCopyWith<$Res> {
  factory $ResolveSipAuthRequestCopyWith(
    ResolveSipAuthRequest value,
    $Res Function(ResolveSipAuthRequest) _then,
  ) = _$ResolveSipAuthRequestCopyWithImpl;
  @useResult
  $Res call({
    String? fromHost,
    String sipCallerNumber,
    String sipTrunkNumber,
    String? sourceIp,
  });
}

/// @nodoc
class _$ResolveSipAuthRequestCopyWithImpl<$Res>
    implements $ResolveSipAuthRequestCopyWith<$Res> {
  _$ResolveSipAuthRequestCopyWithImpl(this._self, this._then);

  final ResolveSipAuthRequest _self;
  final $Res Function(ResolveSipAuthRequest) _then;

  /// Create a copy of ResolveSipAuthRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fromHost = freezed,
    Object? sipCallerNumber = null,
    Object? sipTrunkNumber = null,
    Object? sourceIp = freezed,
  }) {
    return _then(
      ResolveSipAuthRequest(
        fromHost: freezed == fromHost
            ? _self.fromHost
            : fromHost // ignore: cast_nullable_to_non_nullable
                  as String?,
        sipCallerNumber: null == sipCallerNumber
            ? _self.sipCallerNumber
            : sipCallerNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        sipTrunkNumber: null == sipTrunkNumber
            ? _self.sipTrunkNumber
            : sipTrunkNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        sourceIp: freezed == sourceIp
            ? _self.sourceIp
            : sourceIp // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
