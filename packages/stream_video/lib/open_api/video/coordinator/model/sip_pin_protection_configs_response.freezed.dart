// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_pin_protection_configs_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SIPPinProtectionConfigsResponse {
  /// Create a copy of SIPPinProtectionConfigsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SIPPinProtectionConfigsResponseCopyWith<SIPPinProtectionConfigsResponse>
  get copyWith =>
      _$SIPPinProtectionConfigsResponseCopyWithImpl<
        SIPPinProtectionConfigsResponse
      >(this as SIPPinProtectionConfigsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SIPPinProtectionConfigsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SIPPinProtectionConfigsResponse &&
            (identical(other.defaultPin, _this.defaultPin) ||
                other.defaultPin == _this.defaultPin) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.maxAttempts, _this.maxAttempts) ||
                other.maxAttempts == _this.maxAttempts) &&
            (identical(other.requiredPinDigits, _this.requiredPinDigits) ||
                other.requiredPinDigits == _this.requiredPinDigits));
  }

  @override
  int get hashCode {
    final _this = this as SIPPinProtectionConfigsResponse;
    return Object.hash(
      runtimeType,
      _this.defaultPin,
      _this.enabled,
      _this.maxAttempts,
      _this.requiredPinDigits,
    );
  }

  @override
  String toString() {
    final _this = this as SIPPinProtectionConfigsResponse;
    return 'SIPPinProtectionConfigsResponse(defaultPin: ${_this.defaultPin}, enabled: ${_this.enabled}, maxAttempts: ${_this.maxAttempts}, requiredPinDigits: ${_this.requiredPinDigits})';
  }
}

/// @nodoc
abstract mixin class $SIPPinProtectionConfigsResponseCopyWith<$Res> {
  factory $SIPPinProtectionConfigsResponseCopyWith(
    SIPPinProtectionConfigsResponse value,
    $Res Function(SIPPinProtectionConfigsResponse) _then,
  ) = _$SIPPinProtectionConfigsResponseCopyWithImpl;
  @useResult
  $Res call({
    String? defaultPin,
    bool enabled,
    int? maxAttempts,
    int? requiredPinDigits,
  });
}

/// @nodoc
class _$SIPPinProtectionConfigsResponseCopyWithImpl<$Res>
    implements $SIPPinProtectionConfigsResponseCopyWith<$Res> {
  _$SIPPinProtectionConfigsResponseCopyWithImpl(this._self, this._then);

  final SIPPinProtectionConfigsResponse _self;
  final $Res Function(SIPPinProtectionConfigsResponse) _then;

  /// Create a copy of SIPPinProtectionConfigsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? defaultPin = freezed,
    Object? enabled = null,
    Object? maxAttempts = freezed,
    Object? requiredPinDigits = freezed,
  }) {
    return _then(
      SIPPinProtectionConfigsResponse(
        defaultPin: freezed == defaultPin
            ? _self.defaultPin
            : defaultPin // ignore: cast_nullable_to_non_nullable
                  as String?,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        maxAttempts: freezed == maxAttempts
            ? _self.maxAttempts
            : maxAttempts // ignore: cast_nullable_to_non_nullable
                  as int?,
        requiredPinDigits: freezed == requiredPinDigits
            ? _self.requiredPinDigits
            : requiredPinDigits // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}
