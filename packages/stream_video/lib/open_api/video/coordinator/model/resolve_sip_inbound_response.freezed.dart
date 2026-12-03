// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resolve_sip_inbound_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResolveSipInboundResponse {
  /// Create a copy of ResolveSipInboundResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ResolveSipInboundResponseCopyWith<ResolveSipInboundResponse> get copyWith =>
      _$ResolveSipInboundResponseCopyWithImpl<ResolveSipInboundResponse>(
        this as ResolveSipInboundResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ResolveSipInboundResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ResolveSipInboundResponse &&
            (identical(other.credentials, _this.credentials) ||
                other.credentials == _this.credentials) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.sipRoutingRule, _this.sipRoutingRule) ||
                other.sipRoutingRule == _this.sipRoutingRule) &&
            (identical(other.sipTrunk, _this.sipTrunk) ||
                other.sipTrunk == _this.sipTrunk));
  }

  @override
  int get hashCode {
    final _this = this as ResolveSipInboundResponse;
    return Object.hash(
      runtimeType,
      _this.credentials,
      _this.duration,
      _this.sipRoutingRule,
      _this.sipTrunk,
    );
  }

  @override
  String toString() {
    final _this = this as ResolveSipInboundResponse;
    return 'ResolveSipInboundResponse(credentials: ${_this.credentials}, duration: ${_this.duration}, sipRoutingRule: ${_this.sipRoutingRule}, sipTrunk: ${_this.sipTrunk})';
  }
}

/// @nodoc
abstract mixin class $ResolveSipInboundResponseCopyWith<$Res> {
  factory $ResolveSipInboundResponseCopyWith(
    ResolveSipInboundResponse value,
    $Res Function(ResolveSipInboundResponse) _then,
  ) = _$ResolveSipInboundResponseCopyWithImpl;
  @useResult
  $Res call({
    SipInboundCredentials credentials,
    String duration,
    SIPInboundRoutingRuleResponse? sipRoutingRule,
    SIPTrunkResponse? sipTrunk,
  });
}

/// @nodoc
class _$ResolveSipInboundResponseCopyWithImpl<$Res>
    implements $ResolveSipInboundResponseCopyWith<$Res> {
  _$ResolveSipInboundResponseCopyWithImpl(this._self, this._then);

  final ResolveSipInboundResponse _self;
  final $Res Function(ResolveSipInboundResponse) _then;

  /// Create a copy of ResolveSipInboundResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? credentials = null,
    Object? duration = null,
    Object? sipRoutingRule = freezed,
    Object? sipTrunk = freezed,
  }) {
    return _then(
      ResolveSipInboundResponse(
        credentials: null == credentials
            ? _self.credentials
            : credentials // ignore: cast_nullable_to_non_nullable
                  as SipInboundCredentials,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        sipRoutingRule: freezed == sipRoutingRule
            ? _self.sipRoutingRule
            : sipRoutingRule // ignore: cast_nullable_to_non_nullable
                  as SIPInboundRoutingRuleResponse?,
        sipTrunk: freezed == sipTrunk
            ? _self.sipTrunk
            : sipTrunk // ignore: cast_nullable_to_non_nullable
                  as SIPTrunkResponse?,
      ),
    );
  }
}
