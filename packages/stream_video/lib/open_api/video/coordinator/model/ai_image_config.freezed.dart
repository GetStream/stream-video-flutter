// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_image_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AIImageConfig {
  /// Create a copy of AIImageConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AIImageConfigCopyWith<AIImageConfig> get copyWith =>
      _$AIImageConfigCopyWithImpl<AIImageConfig>(
        this as AIImageConfig,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AIImageConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AIImageConfig &&
            (identical(other.async, _this.async) ||
                other.async == _this.async) &&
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
    final _this = this as AIImageConfig;
    return Object.hash(
      runtimeType,
      _this.async,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.ocrRules),
      const DeepCollectionEquality().hash(_this.ocrSeverityRules),
      const DeepCollectionEquality().hash(_this.rules),
    );
  }

  @override
  String toString() {
    final _this = this as AIImageConfig;
    return 'AIImageConfig(async: ${_this.async}, enabled: ${_this.enabled}, ocrRules: ${_this.ocrRules}, ocrSeverityRules: ${_this.ocrSeverityRules}, rules: ${_this.rules})';
  }
}

/// @nodoc
abstract mixin class $AIImageConfigCopyWith<$Res> {
  factory $AIImageConfigCopyWith(
    AIImageConfig value,
    $Res Function(AIImageConfig) _then,
  ) = _$AIImageConfigCopyWithImpl;
  @useResult
  $Res call({
    bool? async,
    bool enabled,
    List<OCRRule> ocrRules,
    List<BodyguardRule>? ocrSeverityRules,
    List<AWSRekognitionRule> rules,
  });
}

/// @nodoc
class _$AIImageConfigCopyWithImpl<$Res>
    implements $AIImageConfigCopyWith<$Res> {
  _$AIImageConfigCopyWithImpl(this._self, this._then);

  final AIImageConfig _self;
  final $Res Function(AIImageConfig) _then;

  /// Create a copy of AIImageConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? async = freezed,
    Object? enabled = null,
    Object? ocrRules = null,
    Object? ocrSeverityRules = freezed,
    Object? rules = null,
  }) {
    return _then(
      AIImageConfig(
        async: freezed == async
            ? _self.async
            : async // ignore: cast_nullable_to_non_nullable
                  as bool?,
        enabled: null == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        ocrRules: null == ocrRules
            ? _self.ocrRules
            : ocrRules // ignore: cast_nullable_to_non_nullable
                  as List<OCRRule>,
        ocrSeverityRules: freezed == ocrSeverityRules
            ? _self.ocrSeverityRules
            : ocrSeverityRules // ignore: cast_nullable_to_non_nullable
                  as List<BodyguardRule>?,
        rules: null == rules
            ? _self.rules
            : rules // ignore: cast_nullable_to_non_nullable
                  as List<AWSRekognitionRule>,
      ),
    );
  }
}
