// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_text_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AITextConfig {
  /// Create a copy of AITextConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AITextConfigCopyWith<AITextConfig> get copyWith =>
      _$AITextConfigCopyWithImpl<AITextConfig>(
        this as AITextConfig,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AITextConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AITextConfig &&
            (identical(other.async, _this.async) ||
                other.async == _this.async) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.profile, _this.profile) ||
                other.profile == _this.profile) &&
            const DeepCollectionEquality().equals(other.rules, _this.rules) &&
            const DeepCollectionEquality().equals(
              other.severityRules,
              _this.severityRules,
            ));
  }

  @override
  int get hashCode {
    final _this = this as AITextConfig;
    return Object.hash(
      runtimeType,
      _this.async,
      _this.enabled,
      _this.profile,
      const DeepCollectionEquality().hash(_this.rules),
      const DeepCollectionEquality().hash(_this.severityRules),
    );
  }

  @override
  String toString() {
    final _this = this as AITextConfig;
    return 'AITextConfig(async: ${_this.async}, enabled: ${_this.enabled}, profile: ${_this.profile}, rules: ${_this.rules}, severityRules: ${_this.severityRules})';
  }
}

/// @nodoc
abstract mixin class $AITextConfigCopyWith<$Res> {
  factory $AITextConfigCopyWith(
    AITextConfig value,
    $Res Function(AITextConfig) _then,
  ) = _$AITextConfigCopyWithImpl;
  @useResult
  $Res call({
    bool? async,
    bool enabled,
    String profile,
    List<BodyguardRule> rules,
    List<BodyguardSeverityRule> severityRules,
  });
}

/// @nodoc
class _$AITextConfigCopyWithImpl<$Res> implements $AITextConfigCopyWith<$Res> {
  _$AITextConfigCopyWithImpl(this._self, this._then);

  final AITextConfig _self;
  final $Res Function(AITextConfig) _then;

  /// Create a copy of AITextConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? async = freezed,
    Object? enabled = null,
    Object? profile = null,
    Object? rules = null,
    Object? severityRules = null,
  }) {
    return _then(
      AITextConfig(
        async: freezed == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool?,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        profile: null == profile
            ? _self.profile
            : profile // ignore: cast_nullable_to_non_nullable
                  as String,
        rules: null == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<BodyguardRule>,
        severityRules: null == severityRules
            ? _self.severityRules
            : severityRules // ignore: cast_nullable_to_non_nullable
                  as List<BodyguardSeverityRule>,
      ),
    );
  }
}
