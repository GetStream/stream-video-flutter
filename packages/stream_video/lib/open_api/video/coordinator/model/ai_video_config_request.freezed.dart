// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_video_config_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AIVideoConfigRequest {
  /// Create a copy of AIVideoConfigRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AIVideoConfigRequestCopyWith<AIVideoConfigRequest> get copyWith =>
      _$AIVideoConfigRequestCopyWithImpl<AIVideoConfigRequest>(
        this as AIVideoConfigRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AIVideoConfigRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AIVideoConfigRequest &&
            (identical(other.async, _this.async) ||
                other.async == _this.async) &&
            (identical(other.audioConfig, _this.audioConfig) ||
                other.audioConfig == _this.audioConfig) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            const DeepCollectionEquality().equals(
              other.ocrRules,
              _this.ocrRules,
            ) &&
            const DeepCollectionEquality().equals(
              other.ocrSeverityRules,
              _this.ocrSeverityRules,
            ) &&
            const DeepCollectionEquality().equals(other.rules, _this.rules));
  }

  @override
  int get hashCode {
    final _this = this as AIVideoConfigRequest;
    return Object.hash(
      runtimeType,
      _this.async,
      _this.audioConfig,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.ocrRules),
      const DeepCollectionEquality().hash(_this.ocrSeverityRules),
      const DeepCollectionEquality().hash(_this.rules),
    );
  }

  @override
  String toString() {
    final _this = this as AIVideoConfigRequest;
    return 'AIVideoConfigRequest(async: ${_this.async}, audioConfig: ${_this.audioConfig}, enabled: ${_this.enabled}, ocrRules: ${_this.ocrRules}, ocrSeverityRules: ${_this.ocrSeverityRules}, rules: ${_this.rules})';
  }
}

/// @nodoc
abstract mixin class $AIVideoConfigRequestCopyWith<$Res> {
  factory $AIVideoConfigRequestCopyWith(
    AIVideoConfigRequest value,
    $Res Function(AIVideoConfigRequest) _then,
  ) = _$AIVideoConfigRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? async,
    AIAudioConfigRequest? audioConfig,
    bool? enabled,
    List<OCRRule>? ocrRules,
    List<BodyguardRule>? ocrSeverityRules,
    List<AWSRekognitionRule>? rules,
  });
}

/// @nodoc
class _$AIVideoConfigRequestCopyWithImpl<$Res>
    implements $AIVideoConfigRequestCopyWith<$Res> {
  _$AIVideoConfigRequestCopyWithImpl(this._self, this._then);

  final AIVideoConfigRequest _self;
  final $Res Function(AIVideoConfigRequest) _then;

  /// Create a copy of AIVideoConfigRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? async = freezed,
    Object? audioConfig = freezed,
    Object? enabled = freezed,
    Object? ocrRules = freezed,
    Object? ocrSeverityRules = freezed,
    Object? rules = freezed,
  }) {
    return _then(
      AIVideoConfigRequest(
        async: freezed == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool?,
        audioConfig: freezed == audioConfig
            ? _self.audioConfig
            : audioConfig // ignore: cast_nullable_to_non_nullable
                  as AIAudioConfigRequest?,
        enabled: freezed == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        ocrRules: freezed == ocrRules
            ? _self.ocrRules
            : ocrRules // ignore: cast_nullable_to_non_nullable
                  as List<OCRRule>?,
        ocrSeverityRules: freezed == ocrSeverityRules
            ? _self.ocrSeverityRules
            : ocrSeverityRules // ignore: cast_nullable_to_non_nullable
                  as List<BodyguardRule>?,
        rules: freezed == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<AWSRekognitionRule>?,
      ),
    );
  }
}
