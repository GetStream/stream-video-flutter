// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transcription_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TranscriptionSettingsResponse {
  /// Create a copy of TranscriptionSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TranscriptionSettingsResponseCopyWith<TranscriptionSettingsResponse>
  get copyWith =>
      _$TranscriptionSettingsResponseCopyWithImpl<
        TranscriptionSettingsResponse
      >(this as TranscriptionSettingsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as TranscriptionSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TranscriptionSettingsResponse &&
            (identical(other.closedCaptionMode, _this.closedCaptionMode) ||
                other.closedCaptionMode == _this.closedCaptionMode) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            (identical(other.speechSegmentConfig, _this.speechSegmentConfig) ||
                other.speechSegmentConfig == _this.speechSegmentConfig) &&
            (identical(other.translation, _this.translation) ||
                other.translation == _this.translation));
  }

  @override
  int get hashCode {
    final _this = this as TranscriptionSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.closedCaptionMode,
      _this.language,
      _this.mode,
      _this.speechSegmentConfig,
      _this.translation,
    );
  }

  @override
  String toString() {
    final _this = this as TranscriptionSettingsResponse;
    return 'TranscriptionSettingsResponse(closedCaptionMode: ${_this.closedCaptionMode}, language: ${_this.language}, mode: ${_this.mode}, speechSegmentConfig: ${_this.speechSegmentConfig}, translation: ${_this.translation})';
  }
}

/// @nodoc
abstract mixin class $TranscriptionSettingsResponseCopyWith<$Res> {
  factory $TranscriptionSettingsResponseCopyWith(
    TranscriptionSettingsResponse value,
    $Res Function(TranscriptionSettingsResponse) _then,
  ) = _$TranscriptionSettingsResponseCopyWithImpl;
  @useResult
  $Res call({
    FeatureActivationMode closedCaptionMode,
    TranscriptionLanguage language,
    FeatureActivationMode mode,
    SpeechSegmentConfig? speechSegmentConfig,
    TranslationSettings? translation,
  });
}

/// @nodoc
class _$TranscriptionSettingsResponseCopyWithImpl<$Res>
    implements $TranscriptionSettingsResponseCopyWith<$Res> {
  _$TranscriptionSettingsResponseCopyWithImpl(this._self, this._then);

  final TranscriptionSettingsResponse _self;
  final $Res Function(TranscriptionSettingsResponse) _then;

  /// Create a copy of TranscriptionSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? closedCaptionMode = null,
    Object? language = null,
    Object? mode = null,
    Object? speechSegmentConfig = freezed,
    Object? translation = freezed,
  }) {
    return _then(
      TranscriptionSettingsResponse(
        closedCaptionMode: null == closedCaptionMode
            ? _self.closedCaptionMode
            : closedCaptionMode // ignore: cast_nullable_to_non_nullable
                  as FeatureActivationMode,
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as TranscriptionLanguage,
        mode: null == mode
            ? _self.mode
            : mode // ignore: cast_nullable_to_non_nullable
                  as FeatureActivationMode,
        speechSegmentConfig: freezed == speechSegmentConfig
            ? _self.speechSegmentConfig
            : speechSegmentConfig // ignore: cast_nullable_to_non_nullable
                  as SpeechSegmentConfig?,
        translation: freezed == translation
            ? _self.translation
            : translation // ignore: cast_nullable_to_non_nullable
                  as TranslationSettings?,
      ),
    );
  }
}
