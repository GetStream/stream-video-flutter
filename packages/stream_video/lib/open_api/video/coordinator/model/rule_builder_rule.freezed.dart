// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_builder_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RuleBuilderRule {
  /// Create a copy of RuleBuilderRule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RuleBuilderRuleCopyWith<RuleBuilderRule> get copyWith =>
      _$RuleBuilderRuleCopyWithImpl<RuleBuilderRule>(
        this as RuleBuilderRule,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RuleBuilderRule;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RuleBuilderRule &&
            (identical(other.action, _this.action) ||
                other.action == _this.action) &&
            const DeepCollectionEquality().equals(
              other.actionSequences,
              _this.actionSequences,
            ) &&
            const DeepCollectionEquality().equals(
              other.conditions,
              _this.conditions,
            ) &&
            (identical(other.cooldownPeriod, _this.cooldownPeriod) ||
                other.cooldownPeriod == _this.cooldownPeriod) &&
            const DeepCollectionEquality().equals(other.groups, _this.groups) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.logic, _this.logic) ||
                other.logic == _this.logic) &&
            (identical(other.ruleType, _this.ruleType) ||
                other.ruleType == _this.ruleType));
  }

  @override
  int get hashCode {
    final _this = this as RuleBuilderRule;
    return Object.hash(
      runtimeType,
      _this.action,
      const DeepCollectionEquality().hash(_this.actionSequences),
      const DeepCollectionEquality().hash(_this.conditions),
      _this.cooldownPeriod,
      const DeepCollectionEquality().hash(_this.groups),
      _this.id,
      _this.logic,
      _this.ruleType,
    );
  }

  @override
  String toString() {
    final _this = this as RuleBuilderRule;
    return 'RuleBuilderRule(action: ${_this.action}, actionSequences: ${_this.actionSequences}, conditions: ${_this.conditions}, cooldownPeriod: ${_this.cooldownPeriod}, groups: ${_this.groups}, id: ${_this.id}, logic: ${_this.logic}, ruleType: ${_this.ruleType})';
  }
}

/// @nodoc
abstract mixin class $RuleBuilderRuleCopyWith<$Res> {
  factory $RuleBuilderRuleCopyWith(
    RuleBuilderRule value,
    $Res Function(RuleBuilderRule) _then,
  ) = _$RuleBuilderRuleCopyWithImpl;
  @useResult
  $Res call({
    RuleBuilderAction? action,
    List<CallRuleActionSequence>? actionSequences,
    List<RuleBuilderCondition>? conditions,
    String? cooldownPeriod,
    List<RuleBuilderConditionGroup>? groups,
    String? id,
    String? logic,
    String ruleType,
  });
}

/// @nodoc
class _$RuleBuilderRuleCopyWithImpl<$Res>
    implements $RuleBuilderRuleCopyWith<$Res> {
  _$RuleBuilderRuleCopyWithImpl(this._self, this._then);

  final RuleBuilderRule _self;
  final $Res Function(RuleBuilderRule) _then;

  /// Create a copy of RuleBuilderRule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? action = freezed,
    Object? actionSequences = freezed,
    Object? conditions = freezed,
    Object? cooldownPeriod = freezed,
    Object? groups = freezed,
    Object? id = freezed,
    Object? logic = freezed,
    Object? ruleType = null,
  }) {
    return _then(
      RuleBuilderRule(
        action: freezed == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as RuleBuilderAction?,
        actionSequences: freezed == actionSequences
            ? _self.actionSequences
            : actionSequences // ignore: cast_nullable_to_non_nullable
                  as List<CallRuleActionSequence>?,
        conditions: freezed == conditions
            ? _self.conditions
            : conditions // ignore: cast_nullable_to_non_nullable
                  as List<RuleBuilderCondition>?,
        cooldownPeriod: freezed == cooldownPeriod
            ? _self.cooldownPeriod
            : cooldownPeriod // ignore: cast_nullable_to_non_nullable
                  as String?,
        groups: freezed == groups
            ? _self.groups
            : groups // ignore: cast_nullable_to_non_nullable
                  as List<RuleBuilderConditionGroup>?,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        logic: freezed == logic
            ? _self.logic
            : logic // ignore: cast_nullable_to_non_nullable
                  as String?,
        ruleType: null == ruleType
            ? _self.ruleType
            : ruleType // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
