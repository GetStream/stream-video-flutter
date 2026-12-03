// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'save_config_version_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SaveConfigVersionRequest {
  /// Create a copy of SaveConfigVersionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SaveConfigVersionRequestCopyWith<SaveConfigVersionRequest> get copyWith =>
      _$SaveConfigVersionRequestCopyWithImpl<SaveConfigVersionRequest>(
        this as SaveConfigVersionRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SaveConfigVersionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SaveConfigVersionRequest &&
            (identical(other.aiAudioConfig, _this.aiAudioConfig) ||
                other.aiAudioConfig == _this.aiAudioConfig) &&
            (identical(other.aiImageConfig, _this.aiImageConfig) ||
                other.aiImageConfig == _this.aiImageConfig) &&
            (identical(other.aiTextConfig, _this.aiTextConfig) ||
                other.aiTextConfig == _this.aiTextConfig) &&
            (identical(other.aiVideoConfig, _this.aiVideoConfig) ||
                other.aiVideoConfig == _this.aiVideoConfig) &&
            (identical(other.async, _this.async) ||
                other.async == _this.async) &&
            (identical(
                  other.automodPlatformCircumventionConfig,
                  _this.automodPlatformCircumventionConfig,
                ) ||
                other.automodPlatformCircumventionConfig ==
                    _this.automodPlatformCircumventionConfig) &&
            (identical(
                  other.automodSemanticFiltersConfig,
                  _this.automodSemanticFiltersConfig,
                ) ||
                other.automodSemanticFiltersConfig ==
                    _this.automodSemanticFiltersConfig) &&
            (identical(
                  other.automodToxicityConfig,
                  _this.automodToxicityConfig,
                ) ||
                other.automodToxicityConfig == _this.automodToxicityConfig) &&
            (identical(
                  other.awsRekognitionConfig,
                  _this.awsRekognitionConfig,
                ) ||
                other.awsRekognitionConfig == _this.awsRekognitionConfig) &&
            (identical(other.baseVersion, _this.baseVersion) ||
                other.baseVersion == _this.baseVersion) &&
            (identical(other.blockListConfig, _this.blockListConfig) ||
                other.blockListConfig == _this.blockListConfig) &&
            (identical(other.bodyguardConfig, _this.bodyguardConfig) ||
                other.bodyguardConfig == _this.bodyguardConfig) &&
            (identical(other.engine, _this.engine) ||
                other.engine == _this.engine) &&
            (identical(other.floodConfig, _this.floodConfig) ||
                other.floodConfig == _this.floodConfig) &&
            (identical(other.googleVisionConfig, _this.googleVisionConfig) ||
                other.googleVisionConfig == _this.googleVisionConfig) &&
            (identical(other.intentConfig, _this.intentConfig) ||
                other.intentConfig == _this.intentConfig) &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.llmConfig, _this.llmConfig) ||
                other.llmConfig == _this.llmConfig) &&
            (identical(other.ruleBuilderConfig, _this.ruleBuilderConfig) ||
                other.ruleBuilderConfig == _this.ruleBuilderConfig) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(
                  other.velocityFilterConfig,
                  _this.velocityFilterConfig,
                ) ||
                other.velocityFilterConfig == _this.velocityFilterConfig) &&
            (identical(other.videoCallRuleConfig, _this.videoCallRuleConfig) ||
                other.videoCallRuleConfig == _this.videoCallRuleConfig));
  }

  @override
  int get hashCode {
    final _this = this as SaveConfigVersionRequest;
    return Object.hashAll([
      runtimeType,
      _this.aiAudioConfig,
      _this.aiImageConfig,
      _this.aiTextConfig,
      _this.aiVideoConfig,
      _this.async,
      _this.automodPlatformCircumventionConfig,
      _this.automodSemanticFiltersConfig,
      _this.automodToxicityConfig,
      _this.awsRekognitionConfig,
      _this.baseVersion,
      _this.blockListConfig,
      _this.bodyguardConfig,
      _this.engine,
      _this.floodConfig,
      _this.googleVisionConfig,
      _this.intentConfig,
      _this.key,
      _this.llmConfig,
      _this.ruleBuilderConfig,
      _this.team,
      _this.velocityFilterConfig,
      _this.videoCallRuleConfig,
    ]);
  }

  @override
  String toString() {
    final _this = this as SaveConfigVersionRequest;
    return 'SaveConfigVersionRequest(aiAudioConfig: ${_this.aiAudioConfig}, aiImageConfig: ${_this.aiImageConfig}, aiTextConfig: ${_this.aiTextConfig}, aiVideoConfig: ${_this.aiVideoConfig}, async: ${_this.async}, automodPlatformCircumventionConfig: ${_this.automodPlatformCircumventionConfig}, automodSemanticFiltersConfig: ${_this.automodSemanticFiltersConfig}, automodToxicityConfig: ${_this.automodToxicityConfig}, awsRekognitionConfig: ${_this.awsRekognitionConfig}, baseVersion: ${_this.baseVersion}, blockListConfig: ${_this.blockListConfig}, bodyguardConfig: ${_this.bodyguardConfig}, engine: ${_this.engine}, floodConfig: ${_this.floodConfig}, googleVisionConfig: ${_this.googleVisionConfig}, intentConfig: ${_this.intentConfig}, key: ${_this.key}, llmConfig: ${_this.llmConfig}, ruleBuilderConfig: ${_this.ruleBuilderConfig}, team: ${_this.team}, velocityFilterConfig: ${_this.velocityFilterConfig}, videoCallRuleConfig: ${_this.videoCallRuleConfig})';
  }
}

/// @nodoc
abstract mixin class $SaveConfigVersionRequestCopyWith<$Res> {
  factory $SaveConfigVersionRequestCopyWith(
    SaveConfigVersionRequest value,
    $Res Function(SaveConfigVersionRequest) _then,
  ) = _$SaveConfigVersionRequestCopyWithImpl;
  @useResult
  $Res call({
    AIAudioConfigRequest? aiAudioConfig,
    AIImageConfig? aiImageConfig,
    AITextConfig? aiTextConfig,
    AIVideoConfigRequest? aiVideoConfig,
    bool? async,
    AutomodPlatformCircumventionConfig? automodPlatformCircumventionConfig,
    AutomodSemanticFiltersConfig? automodSemanticFiltersConfig,
    AutomodToxicityConfig? automodToxicityConfig,
    AIImageConfig? awsRekognitionConfig,
    int baseVersion,
    BlockListConfig? blockListConfig,
    AITextConfig? bodyguardConfig,
    ModerationEngineConfigRequest? engine,
    FloodConfig? floodConfig,
    GoogleVisionConfig? googleVisionConfig,
    IntentConfigRequest? intentConfig,
    String key,
    LLMConfig? llmConfig,
    RuleBuilderConfig? ruleBuilderConfig,
    String? team,
    VelocityFilterConfig? velocityFilterConfig,
    VideoCallRuleConfig? videoCallRuleConfig,
  });
}

/// @nodoc
class _$SaveConfigVersionRequestCopyWithImpl<$Res>
    implements $SaveConfigVersionRequestCopyWith<$Res> {
  _$SaveConfigVersionRequestCopyWithImpl(this._self, this._then);

  final SaveConfigVersionRequest _self;
  final $Res Function(SaveConfigVersionRequest) _then;

  /// Create a copy of SaveConfigVersionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? aiAudioConfig = freezed,
    Object? aiImageConfig = freezed,
    Object? aiTextConfig = freezed,
    Object? aiVideoConfig = freezed,
    Object? async = freezed,
    Object? automodPlatformCircumventionConfig = freezed,
    Object? automodSemanticFiltersConfig = freezed,
    Object? automodToxicityConfig = freezed,
    Object? awsRekognitionConfig = freezed,
    Object? baseVersion = null,
    Object? blockListConfig = freezed,
    Object? bodyguardConfig = freezed,
    Object? engine = freezed,
    Object? floodConfig = freezed,
    Object? googleVisionConfig = freezed,
    Object? intentConfig = freezed,
    Object? key = null,
    Object? llmConfig = freezed,
    Object? ruleBuilderConfig = freezed,
    Object? team = freezed,
    Object? velocityFilterConfig = freezed,
    Object? videoCallRuleConfig = freezed,
  }) {
    return _then(
      SaveConfigVersionRequest(
        aiAudioConfig: freezed == aiAudioConfig
            ? _self.aiAudioConfig
            : aiAudioConfig // ignore: cast_nullable_to_non_nullable
                  as AIAudioConfigRequest?,
        aiImageConfig: freezed == aiImageConfig
            ? _self.aiImageConfig
            : aiImageConfig // ignore: cast_nullable_to_non_nullable
                  as AIImageConfig?,
        aiTextConfig: freezed == aiTextConfig
            ? _self.aiTextConfig
            : aiTextConfig // ignore: cast_nullable_to_non_nullable
                  as AITextConfig?,
        aiVideoConfig: freezed == aiVideoConfig
            ? _self.aiVideoConfig
            : aiVideoConfig // ignore: cast_nullable_to_non_nullable
                  as AIVideoConfigRequest?,
        async: freezed == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool?,
        automodPlatformCircumventionConfig:
            freezed == automodPlatformCircumventionConfig
            ? _self.automodPlatformCircumventionConfig
            : automodPlatformCircumventionConfig // ignore: cast_nullable_to_non_nullable
                  as AutomodPlatformCircumventionConfig?,
        automodSemanticFiltersConfig: freezed == automodSemanticFiltersConfig
            ? _self.automodSemanticFiltersConfig
            : automodSemanticFiltersConfig // ignore: cast_nullable_to_non_nullable
                  as AutomodSemanticFiltersConfig?,
        automodToxicityConfig: freezed == automodToxicityConfig
            ? _self.automodToxicityConfig
            : automodToxicityConfig // ignore: cast_nullable_to_non_nullable
                  as AutomodToxicityConfig?,
        awsRekognitionConfig: freezed == awsRekognitionConfig
            ? _self.awsRekognitionConfig
            : awsRekognitionConfig // ignore: cast_nullable_to_non_nullable
                  as AIImageConfig?,
        baseVersion: null == baseVersion
            ? _self.baseVersion
            : baseVersion // ignore: cast_nullable_to_non_nullable
                  as int,
        blockListConfig: freezed == blockListConfig
            ? _self.blockListConfig
            : blockListConfig // ignore: cast_nullable_to_non_nullable
                  as BlockListConfig?,
        bodyguardConfig: freezed == bodyguardConfig
            ? _self.bodyguardConfig
            : bodyguardConfig // ignore: cast_nullable_to_non_nullable
                  as AITextConfig?,
        engine: freezed == engine
            ? _self.engine
            : engine // ignore: cast_nullable_to_non_nullable
                  as ModerationEngineConfigRequest?,
        floodConfig: freezed == floodConfig
            ? _self.floodConfig
            : floodConfig // ignore: cast_nullable_to_non_nullable
                  as FloodConfig?,
        googleVisionConfig: freezed == googleVisionConfig
            ? _self.googleVisionConfig
            : googleVisionConfig // ignore: cast_nullable_to_non_nullable
                  as GoogleVisionConfig?,
        intentConfig: freezed == intentConfig
            ? _self.intentConfig
            : intentConfig // ignore: cast_nullable_to_non_nullable
                  as IntentConfigRequest?,
        key: null == key
            ? _self.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        llmConfig: freezed == llmConfig
            ? _self.llmConfig
            : llmConfig // ignore: cast_nullable_to_non_nullable
                  as LLMConfig?,
        ruleBuilderConfig: freezed == ruleBuilderConfig
            ? _self.ruleBuilderConfig
            : ruleBuilderConfig // ignore: cast_nullable_to_non_nullable
                  as RuleBuilderConfig?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        velocityFilterConfig: freezed == velocityFilterConfig
            ? _self.velocityFilterConfig
            : velocityFilterConfig // ignore: cast_nullable_to_non_nullable
                  as VelocityFilterConfig?,
        videoCallRuleConfig: freezed == videoCallRuleConfig
            ? _self.videoCallRuleConfig
            : videoCallRuleConfig // ignore: cast_nullable_to_non_nullable
                  as VideoCallRuleConfig?,
      ),
    );
  }
}
