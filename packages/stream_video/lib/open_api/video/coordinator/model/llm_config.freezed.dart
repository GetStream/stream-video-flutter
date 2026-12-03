// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'llm_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LLMConfig {
  /// Create a copy of LLMConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LLMConfigCopyWith<LLMConfig> get copyWith =>
      _$LLMConfigCopyWithImpl<LLMConfig>(this as LLMConfig, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as LLMConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LLMConfig &&
            (identical(other.appContext, _this.appContext) ||
                other.appContext == _this.appContext) &&
            (identical(other.async, _this.async) ||
                other.async == _this.async) &&
            const DeepCollectionEquality().equals(
              other.contextCustomKeys,
              _this.contextCustomKeys,
            ) &&
            (identical(
                  other.customKeysContextDescription,
                  _this.customKeysContextDescription,
                ) ||
                other.customKeysContextDescription ==
                    _this.customKeysContextDescription) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            const DeepCollectionEquality().equals(other.rules, _this.rules) &&
            const DeepCollectionEquality().equals(
              other.severityDescriptions,
              _this.severityDescriptions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as LLMConfig;
    return Object.hash(
      runtimeType,
      _this.appContext,
      _this.async,
      const DeepCollectionEquality().hash(_this.contextCustomKeys),
      _this.customKeysContextDescription,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.rules),
      const DeepCollectionEquality().hash(_this.severityDescriptions),
    );
  }

  @override
  String toString() {
    final _this = this as LLMConfig;
    return 'LLMConfig(appContext: ${_this.appContext}, async: ${_this.async}, contextCustomKeys: ${_this.contextCustomKeys}, customKeysContextDescription: ${_this.customKeysContextDescription}, enabled: ${_this.enabled}, rules: ${_this.rules}, severityDescriptions: ${_this.severityDescriptions})';
  }
}

/// @nodoc
abstract mixin class $LLMConfigCopyWith<$Res> {
  factory $LLMConfigCopyWith(LLMConfig value, $Res Function(LLMConfig) _then) =
      _$LLMConfigCopyWithImpl;
  @useResult
  $Res call({
    String? appContext,
    bool? async,
    List<String>? contextCustomKeys,
    String? customKeysContextDescription,
    bool enabled,
    List<LLMRule> rules,
    Map<String, String>? severityDescriptions,
  });
}

/// @nodoc
class _$LLMConfigCopyWithImpl<$Res> implements $LLMConfigCopyWith<$Res> {
  _$LLMConfigCopyWithImpl(this._self, this._then);

  final LLMConfig _self;
  final $Res Function(LLMConfig) _then;

  /// Create a copy of LLMConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? appContext = freezed,
    Object? async = freezed,
    Object? contextCustomKeys = freezed,
    Object? customKeysContextDescription = freezed,
    Object? enabled = null,
    Object? rules = null,
    Object? severityDescriptions = freezed,
  }) {
    return _then(
      LLMConfig(
        appContext: freezed == appContext
            ? _self.appContext
            : appContext // ignore: cast_nullable_to_non_nullable
                  as String?,
        async: freezed == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool?,
        contextCustomKeys: freezed == contextCustomKeys
            ? _self.contextCustomKeys
            : contextCustomKeys // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        customKeysContextDescription: freezed == customKeysContextDescription
            ? _self.customKeysContextDescription
            : customKeysContextDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        rules: null == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<LLMRule>,
        severityDescriptions: freezed == severityDescriptions
            ? _self.severityDescriptions
            : severityDescriptions // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
      ),
    );
  }
}
