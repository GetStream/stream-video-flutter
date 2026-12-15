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
