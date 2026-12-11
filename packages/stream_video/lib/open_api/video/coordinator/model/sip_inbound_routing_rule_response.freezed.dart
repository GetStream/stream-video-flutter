// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sip_inbound_routing_rule_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SIPInboundRoutingRuleResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as SIPInboundRoutingRuleResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SIPInboundRoutingRuleResponse &&
            (identical(other.callConfigs, _this.callConfigs) ||
                other.callConfigs == _this.callConfigs) &&
            const DeepCollectionEquality().equals(
              other.calledNumbers,
              _this.calledNumbers,
            ) &&
            (identical(other.callerConfigs, _this.callerConfigs) ||
                other.callerConfigs == _this.callerConfigs) &&
            const DeepCollectionEquality().equals(
              other.callerNumbers,
              _this.callerNumbers,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(
                  other.directRoutingConfigs,
                  _this.directRoutingConfigs,
                ) ||
                other.directRoutingConfigs == _this.directRoutingConfigs) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(
                  other.pinProtectionConfigs,
                  _this.pinProtectionConfigs,
                ) ||
                other.pinProtectionConfigs == _this.pinProtectionConfigs) &&
            (identical(other.pinRoutingConfigs, _this.pinRoutingConfigs) ||
                other.pinRoutingConfigs == _this.pinRoutingConfigs) &&
            const DeepCollectionEquality().equals(
              other.trunkIds,
              _this.trunkIds,
            ) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as SIPInboundRoutingRuleResponse;
    return Object.hash(
      runtimeType,
      _this.callConfigs,
      const DeepCollectionEquality().hash(_this.calledNumbers),
      _this.callerConfigs,
      const DeepCollectionEquality().hash(_this.callerNumbers),
      _this.createdAt,
      _this.directRoutingConfigs,
      _this.duration,
      _this.id,
      _this.name,
      _this.pinProtectionConfigs,
      _this.pinRoutingConfigs,
      const DeepCollectionEquality().hash(_this.trunkIds),
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as SIPInboundRoutingRuleResponse;
    return 'SIPInboundRoutingRuleResponse(callConfigs: ${_this.callConfigs}, calledNumbers: ${_this.calledNumbers}, callerConfigs: ${_this.callerConfigs}, callerNumbers: ${_this.callerNumbers}, createdAt: ${_this.createdAt}, directRoutingConfigs: ${_this.directRoutingConfigs}, duration: ${_this.duration}, id: ${_this.id}, name: ${_this.name}, pinProtectionConfigs: ${_this.pinProtectionConfigs}, pinRoutingConfigs: ${_this.pinRoutingConfigs}, trunkIds: ${_this.trunkIds}, updatedAt: ${_this.updatedAt})';
  }
}
