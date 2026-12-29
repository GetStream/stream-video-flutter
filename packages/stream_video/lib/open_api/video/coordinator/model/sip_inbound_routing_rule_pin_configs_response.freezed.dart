// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_inbound_routing_rule_pin_configs_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SIPInboundRoutingRulePinConfigsResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as SIPInboundRoutingRulePinConfigsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SIPInboundRoutingRulePinConfigsResponse &&
            (identical(other.customWebhookUrl, _this.customWebhookUrl) ||
                other.customWebhookUrl == _this.customWebhookUrl) &&
            (identical(
                  other.pinFailedAttemptPrompt,
                  _this.pinFailedAttemptPrompt,
                ) ||
                other.pinFailedAttemptPrompt == _this.pinFailedAttemptPrompt) &&
            (identical(other.pinHangupPrompt, _this.pinHangupPrompt) ||
                other.pinHangupPrompt == _this.pinHangupPrompt) &&
            (identical(other.pinPrompt, _this.pinPrompt) ||
                other.pinPrompt == _this.pinPrompt) &&
            (identical(other.pinSuccessPrompt, _this.pinSuccessPrompt) ||
                other.pinSuccessPrompt == _this.pinSuccessPrompt));
  }

  @override
  int get hashCode {
    final _this = this as SIPInboundRoutingRulePinConfigsResponse;
    return Object.hash(
      runtimeType,
      _this.customWebhookUrl,
      _this.pinFailedAttemptPrompt,
      _this.pinHangupPrompt,
      _this.pinPrompt,
      _this.pinSuccessPrompt,
    );
  }

  @override
  String toString() {
    final _this = this as SIPInboundRoutingRulePinConfigsResponse;
    return 'SIPInboundRoutingRulePinConfigsResponse(customWebhookUrl: ${_this.customWebhookUrl}, pinFailedAttemptPrompt: ${_this.pinFailedAttemptPrompt}, pinHangupPrompt: ${_this.pinHangupPrompt}, pinPrompt: ${_this.pinPrompt}, pinSuccessPrompt: ${_this.pinSuccessPrompt})';
  }
}
