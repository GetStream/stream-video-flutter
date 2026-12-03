// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'start_closed_captions_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StartClosedCaptionsRequest {
  /// Create a copy of StartClosedCaptionsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StartClosedCaptionsRequestCopyWith<StartClosedCaptionsRequest>
  get copyWith =>
      _$StartClosedCaptionsRequestCopyWithImpl<StartClosedCaptionsRequest>(
        this as StartClosedCaptionsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as StartClosedCaptionsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StartClosedCaptionsRequest &&
            (identical(other.enableTranscription, _this.enableTranscription) ||
                other.enableTranscription == _this.enableTranscription) &&
            (identical(other.externalStorage, _this.externalStorage) ||
                other.externalStorage == _this.externalStorage) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.speechSegmentConfig, _this.speechSegmentConfig) ||
                other.speechSegmentConfig == _this.speechSegmentConfig));
  }

  @override
  int get hashCode {
    final _this = this as StartClosedCaptionsRequest;
    return Object.hash(
      runtimeType,
      _this.enableTranscription,
      _this.externalStorage,
      _this.language,
      _this.speechSegmentConfig,
    );
  }

  @override
  String toString() {
    final _this = this as StartClosedCaptionsRequest;
    return 'StartClosedCaptionsRequest(enableTranscription: ${_this.enableTranscription}, externalStorage: ${_this.externalStorage}, language: ${_this.language}, speechSegmentConfig: ${_this.speechSegmentConfig})';
  }
}

/// @nodoc
abstract mixin class $StartClosedCaptionsRequestCopyWith<$Res> {
  factory $StartClosedCaptionsRequestCopyWith(
    StartClosedCaptionsRequest value,
    $Res Function(StartClosedCaptionsRequest) _then,
  ) = _$StartClosedCaptionsRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? enableTranscription,
    String? externalStorage,
    TranscriptionLanguage? language,
    SpeechSegmentConfig? speechSegmentConfig,
  });
}

/// @nodoc
class _$StartClosedCaptionsRequestCopyWithImpl<$Res>
    implements $StartClosedCaptionsRequestCopyWith<$Res> {
  _$StartClosedCaptionsRequestCopyWithImpl(this._self, this._then);

  final StartClosedCaptionsRequest _self;
  final $Res Function(StartClosedCaptionsRequest) _then;

  /// Create a copy of StartClosedCaptionsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? enableTranscription = freezed,
    Object? externalStorage = freezed,
    Object? language = freezed,
    Object? speechSegmentConfig = freezed,
  }) {
    return _then(
      StartClosedCaptionsRequest(
        enableTranscription: freezed == enableTranscription
            ? _self.enableTranscription
            : enableTranscription // ignore: cast_nullable_to_non_nullable
                  as bool?,
        externalStorage: freezed == externalStorage
            ? _self.externalStorage
            : externalStorage // ignore: cast_nullable_to_non_nullable
                  as String?,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as TranscriptionLanguage?,
        speechSegmentConfig: freezed == speechSegmentConfig
            ? _self.speechSegmentConfig
            : speechSegmentConfig // ignore: cast_nullable_to_non_nullable
                  as SpeechSegmentConfig?,
      ),
    );
  }
}
