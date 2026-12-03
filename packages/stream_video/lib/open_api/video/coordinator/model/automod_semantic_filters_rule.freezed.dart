// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'automod_semantic_filters_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AutomodSemanticFiltersRule {
  /// Create a copy of AutomodSemanticFiltersRule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AutomodSemanticFiltersRuleCopyWith<AutomodSemanticFiltersRule>
  get copyWith =>
      _$AutomodSemanticFiltersRuleCopyWithImpl<AutomodSemanticFiltersRule>(
        this as AutomodSemanticFiltersRule,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AutomodSemanticFiltersRule;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AutomodSemanticFiltersRule &&
            (identical(other.action, _this.action) ||
                other.action == _this.action) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.threshold, _this.threshold) ||
                other.threshold == _this.threshold));
  }

  @override
  int get hashCode {
    final _this = this as AutomodSemanticFiltersRule;
    return Object.hash(runtimeType, _this.action, _this.name, _this.threshold);
  }

  @override
  String toString() {
    final _this = this as AutomodSemanticFiltersRule;
    return 'AutomodSemanticFiltersRule(action: ${_this.action}, name: ${_this.name}, threshold: ${_this.threshold})';
  }
}

/// @nodoc
abstract mixin class $AutomodSemanticFiltersRuleCopyWith<$Res> {
  factory $AutomodSemanticFiltersRuleCopyWith(
    AutomodSemanticFiltersRule value,
    $Res Function(AutomodSemanticFiltersRule) _then,
  ) = _$AutomodSemanticFiltersRuleCopyWithImpl;
  @useResult
  $Res call({ModerationAction action, String name, double threshold});
}

/// @nodoc
class _$AutomodSemanticFiltersRuleCopyWithImpl<$Res>
    implements $AutomodSemanticFiltersRuleCopyWith<$Res> {
  _$AutomodSemanticFiltersRuleCopyWithImpl(this._self, this._then);

  final AutomodSemanticFiltersRule _self;
  final $Res Function(AutomodSemanticFiltersRule) _then;

  /// Create a copy of AutomodSemanticFiltersRule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? action = null,
    Object? name = null,
    Object? threshold = null,
  }) {
    return _then(
      AutomodSemanticFiltersRule(
        action: null == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as ModerationAction,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        threshold: null == threshold
            ? _self.threshold
            : threshold // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}
