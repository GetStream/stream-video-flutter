// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'config_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConfigResponse {
  /// Create a copy of ConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ConfigResponseCopyWith<ConfigResponse> get copyWith =>
      _$ConfigResponseCopyWithImpl<ConfigResponse>(
        this as ConfigResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ConfigResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ConfigResponse &&
            (identical(other.aiAudioConfig, _this.aiAudioConfig) ||
                other.aiAudioConfig == _this.aiAudioConfig) &&
            (identical(other.aiImageConfig, _this.aiImageConfig) ||
                other.aiImageConfig == _this.aiImageConfig) &&
            const DeepCollectionEquality().equals(
              other.aiImageLabelDefinitions,
              _this.aiImageLabelDefinitions,
            ) &&
            const DeepCollectionEquality().equals(
              other.aiImageSubclassifications,
              _this.aiImageSubclassifications,
            ) &&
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
            const DeepCollectionEquality().equals(
              other.availableBodyguardProfiles,
              _this.availableBodyguardProfiles,
            ) &&
            (identical(other.blockListConfig, _this.blockListConfig) ||
                other.blockListConfig == _this.blockListConfig) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.engine, _this.engine) ||
                other.engine == _this.engine) &&
            (identical(other.floodConfig, _this.floodConfig) ||
                other.floodConfig == _this.floodConfig) &&
            (identical(other.intentConfig, _this.intentConfig) ||
                other.intentConfig == _this.intentConfig) &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.llmConfig, _this.llmConfig) ||
                other.llmConfig == _this.llmConfig) &&
            (identical(other.publishedVersion, _this.publishedVersion) ||
                other.publishedVersion == _this.publishedVersion) &&
            const DeepCollectionEquality().equals(
              other.supportedVideoCallHarmTypes,
              _this.supportedVideoCallHarmTypes,
            ) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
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
    final _this = this as ConfigResponse;
    return Object.hashAll([
      runtimeType,
      _this.aiAudioConfig,
      _this.aiImageConfig,
      const DeepCollectionEquality().hash(_this.aiImageLabelDefinitions),
      const DeepCollectionEquality().hash(_this.aiImageSubclassifications),
      _this.aiTextConfig,
      _this.aiVideoConfig,
      _this.async,
      _this.automodPlatformCircumventionConfig,
      _this.automodSemanticFiltersConfig,
      _this.automodToxicityConfig,
      const DeepCollectionEquality().hash(_this.availableBodyguardProfiles),
      _this.blockListConfig,
      _this.createdAt,
      _this.engine,
      _this.floodConfig,
      _this.intentConfig,
      _this.key,
      _this.llmConfig,
      _this.publishedVersion,
      const DeepCollectionEquality().hash(_this.supportedVideoCallHarmTypes),
      _this.team,
      _this.updatedAt,
      _this.velocityFilterConfig,
      _this.videoCallRuleConfig,
    ]);
  }

  @override
  String toString() {
    final _this = this as ConfigResponse;
    return 'ConfigResponse(aiAudioConfig: ${_this.aiAudioConfig}, aiImageConfig: ${_this.aiImageConfig}, aiImageLabelDefinitions: ${_this.aiImageLabelDefinitions}, aiImageSubclassifications: ${_this.aiImageSubclassifications}, aiTextConfig: ${_this.aiTextConfig}, aiVideoConfig: ${_this.aiVideoConfig}, async: ${_this.async}, automodPlatformCircumventionConfig: ${_this.automodPlatformCircumventionConfig}, automodSemanticFiltersConfig: ${_this.automodSemanticFiltersConfig}, automodToxicityConfig: ${_this.automodToxicityConfig}, availableBodyguardProfiles: ${_this.availableBodyguardProfiles}, blockListConfig: ${_this.blockListConfig}, createdAt: ${_this.createdAt}, engine: ${_this.engine}, floodConfig: ${_this.floodConfig}, intentConfig: ${_this.intentConfig}, key: ${_this.key}, llmConfig: ${_this.llmConfig}, publishedVersion: ${_this.publishedVersion}, supportedVideoCallHarmTypes: ${_this.supportedVideoCallHarmTypes}, team: ${_this.team}, updatedAt: ${_this.updatedAt}, velocityFilterConfig: ${_this.velocityFilterConfig}, videoCallRuleConfig: ${_this.videoCallRuleConfig})';
  }
}

/// @nodoc
abstract mixin class $ConfigResponseCopyWith<$Res> {
  factory $ConfigResponseCopyWith(
    ConfigResponse value,
    $Res Function(ConfigResponse) _then,
  ) = _$ConfigResponseCopyWithImpl;
  @useResult
  $Res call({
    AIAudioConfigResponse? aiAudioConfig,
    AIImageConfig? aiImageConfig,
    List<AIImageLabelDefinition>? aiImageLabelDefinitions,
    Map<String, List<String>>? aiImageSubclassifications,
    AITextConfig? aiTextConfig,
    AIVideoConfigResponse? aiVideoConfig,
    bool async,
    AutomodPlatformCircumventionConfig? automodPlatformCircumventionConfig,
    AutomodSemanticFiltersConfig? automodSemanticFiltersConfig,
    AutomodToxicityConfig? automodToxicityConfig,
    List<BodyguardProfileSummary>? availableBodyguardProfiles,
    BlockListConfig? blockListConfig,
    DateTime createdAt,
    ModerationEngineConfigResponse? engine,
    FloodConfig? floodConfig,
    IntentConfigResponse? intentConfig,
    String key,
    LLMConfig? llmConfig,
    int? publishedVersion,
    List<String> supportedVideoCallHarmTypes,
    String team,
    DateTime updatedAt,
    VelocityFilterConfig? velocityFilterConfig,
    VideoCallRuleConfig? videoCallRuleConfig,
  });
}

/// @nodoc
class _$ConfigResponseCopyWithImpl<$Res>
    implements $ConfigResponseCopyWith<$Res> {
  _$ConfigResponseCopyWithImpl(this._self, this._then);

  final ConfigResponse _self;
  final $Res Function(ConfigResponse) _then;

  /// Create a copy of ConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? aiAudioConfig = freezed,
    Object? aiImageConfig = freezed,
    Object? aiImageLabelDefinitions = freezed,
    Object? aiImageSubclassifications = freezed,
    Object? aiTextConfig = freezed,
    Object? aiVideoConfig = freezed,
    Object? async = null,
    Object? automodPlatformCircumventionConfig = freezed,
    Object? automodSemanticFiltersConfig = freezed,
    Object? automodToxicityConfig = freezed,
    Object? availableBodyguardProfiles = freezed,
    Object? blockListConfig = freezed,
    Object? createdAt = null,
    Object? engine = freezed,
    Object? floodConfig = freezed,
    Object? intentConfig = freezed,
    Object? key = null,
    Object? llmConfig = freezed,
    Object? publishedVersion = freezed,
    Object? supportedVideoCallHarmTypes = null,
    Object? team = null,
    Object? updatedAt = null,
    Object? velocityFilterConfig = freezed,
    Object? videoCallRuleConfig = freezed,
  }) {
    return _then(
      ConfigResponse(
        aiAudioConfig: freezed == aiAudioConfig
            ? _self.aiAudioConfig
            : aiAudioConfig // ignore: cast_nullable_to_non_nullable
                  as AIAudioConfigResponse?,
        aiImageConfig: freezed == aiImageConfig
            ? _self.aiImageConfig
            : aiImageConfig // ignore: cast_nullable_to_non_nullable
                  as AIImageConfig?,
        aiImageLabelDefinitions: freezed == aiImageLabelDefinitions
            ? _self.aiImageLabelDefinitions
            : aiImageLabelDefinitions // ignore: cast_nullable_to_non_nullable
                  as List<AIImageLabelDefinition>?,
        aiImageSubclassifications: freezed == aiImageSubclassifications
            ? _self.aiImageSubclassifications
            : aiImageSubclassifications // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<String>>?,
        aiTextConfig: freezed == aiTextConfig
            ? _self.aiTextConfig
            : aiTextConfig // ignore: cast_nullable_to_non_nullable
                  as AITextConfig?,
        aiVideoConfig: freezed == aiVideoConfig
            ? _self.aiVideoConfig
            : aiVideoConfig // ignore: cast_nullable_to_non_nullable
                  as AIVideoConfigResponse?,
        async: null == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool,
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
        availableBodyguardProfiles: freezed == availableBodyguardProfiles
            ? _self.availableBodyguardProfiles
            : availableBodyguardProfiles // ignore: cast_nullable_to_non_nullable
                  as List<BodyguardProfileSummary>?,
        blockListConfig: freezed == blockListConfig
            ? _self.blockListConfig
            : blockListConfig // ignore: cast_nullable_to_non_nullable
                  as BlockListConfig?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        engine: freezed == engine
            ? _self.engine
            : engine // ignore: cast_nullable_to_non_nullable
                  as ModerationEngineConfigResponse?,
        floodConfig: freezed == floodConfig
            ? _self.floodConfig
            : floodConfig // ignore: cast_nullable_to_non_nullable
                  as FloodConfig?,
        intentConfig: freezed == intentConfig
            ? _self.intentConfig
            : intentConfig // ignore: cast_nullable_to_non_nullable
                  as IntentConfigResponse?,
        key: null == key
            ? _self.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        llmConfig: freezed == llmConfig
            ? _self.llmConfig
            : llmConfig // ignore: cast_nullable_to_non_nullable
                  as LLMConfig?,
        publishedVersion: freezed == publishedVersion
            ? _self.publishedVersion
            : publishedVersion // ignore: cast_nullable_to_non_nullable
                  as int?,
        supportedVideoCallHarmTypes: null == supportedVideoCallHarmTypes
            ? _self.supportedVideoCallHarmTypes
            : supportedVideoCallHarmTypes // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        team: null == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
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
