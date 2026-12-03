// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_audio_config_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AIAudioConfigResponse {
  /// Create a copy of AIAudioConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AIAudioConfigResponseCopyWith<AIAudioConfigResponse> get copyWith =>
      _$AIAudioConfigResponseCopyWithImpl<AIAudioConfigResponse>(
        this as AIAudioConfigResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AIAudioConfigResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AIAudioConfigResponse &&
            (identical(other.aiTextConfig, _this.aiTextConfig) ||
                other.aiTextConfig == _this.aiTextConfig) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.llmConfig, _this.llmConfig) ||
                other.llmConfig == _this.llmConfig) &&
            (identical(other.profile, _this.profile) ||
                other.profile == _this.profile) &&
            const DeepCollectionEquality().equals(other.rules, _this.rules));
  }

  @override
  int get hashCode {
    final _this = this as AIAudioConfigResponse;
    return Object.hash(
      runtimeType,
      _this.aiTextConfig,
      _this.enabled,
      _this.llmConfig,
      _this.profile,
      const DeepCollectionEquality().hash(_this.rules),
    );
  }

  @override
  String toString() {
    final _this = this as AIAudioConfigResponse;
    return 'AIAudioConfigResponse(aiTextConfig: ${_this.aiTextConfig}, enabled: ${_this.enabled}, llmConfig: ${_this.llmConfig}, profile: ${_this.profile}, rules: ${_this.rules})';
  }
}

/// @nodoc
abstract mixin class $AIAudioConfigResponseCopyWith<$Res> {
  factory $AIAudioConfigResponseCopyWith(
    AIAudioConfigResponse value,
    $Res Function(AIAudioConfigResponse) _then,
  ) = _$AIAudioConfigResponseCopyWithImpl;
  @useResult
  $Res call({
    AITextConfig? aiTextConfig,
    bool enabled,
    LLMConfig? llmConfig,
    String profile,
    List<BodyguardRule> rules,
  });
}

/// @nodoc
class _$AIAudioConfigResponseCopyWithImpl<$Res>
    implements $AIAudioConfigResponseCopyWith<$Res> {
  _$AIAudioConfigResponseCopyWithImpl(this._self, this._then);

  final AIAudioConfigResponse _self;
  final $Res Function(AIAudioConfigResponse) _then;

  /// Create a copy of AIAudioConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? aiTextConfig = freezed,
    Object? enabled = null,
    Object? llmConfig = freezed,
    Object? profile = null,
    Object? rules = null,
  }) {
    return _then(
      AIAudioConfigResponse(
        aiTextConfig: freezed == aiTextConfig
            ? _self.aiTextConfig
            : aiTextConfig // ignore: cast_nullable_to_non_nullable
                  as AITextConfig?,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        llmConfig: freezed == llmConfig
            ? _self.llmConfig
            : llmConfig // ignore: cast_nullable_to_non_nullable
                  as LLMConfig?,
        profile: null == profile
            ? _self.profile
            : profile // ignore: cast_nullable_to_non_nullable
                  as String,
        rules: null == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<BodyguardRule>,
      ),
    );
  }
}
