// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'start_transcription_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StartTranscriptionRequest {
  /// Create a copy of StartTranscriptionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StartTranscriptionRequestCopyWith<StartTranscriptionRequest> get copyWith =>
      _$StartTranscriptionRequestCopyWithImpl<StartTranscriptionRequest>(
        this as StartTranscriptionRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as StartTranscriptionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StartTranscriptionRequest &&
            (identical(
                  other.enableClosedCaptions,
                  _this.enableClosedCaptions,
                ) ||
                other.enableClosedCaptions == _this.enableClosedCaptions) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(
                  other.transcriptionExternalStorage,
                  _this.transcriptionExternalStorage,
                ) ||
                other.transcriptionExternalStorage ==
                    _this.transcriptionExternalStorage));
  }

  @override
  int get hashCode {
    final _this = this as StartTranscriptionRequest;
    return Object.hash(
      runtimeType,
      _this.enableClosedCaptions,
      _this.language,
      _this.transcriptionExternalStorage,
    );
  }

  @override
  String toString() {
    final _this = this as StartTranscriptionRequest;
    return 'StartTranscriptionRequest(enableClosedCaptions: ${_this.enableClosedCaptions}, language: ${_this.language}, transcriptionExternalStorage: ${_this.transcriptionExternalStorage})';
  }
}

/// @nodoc
abstract mixin class $StartTranscriptionRequestCopyWith<$Res> {
  factory $StartTranscriptionRequestCopyWith(
    StartTranscriptionRequest value,
    $Res Function(StartTranscriptionRequest) _then,
  ) = _$StartTranscriptionRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? enableClosedCaptions,
    TranscriptionLanguage? language,
    String? transcriptionExternalStorage,
  });
}

/// @nodoc
class _$StartTranscriptionRequestCopyWithImpl<$Res>
    implements $StartTranscriptionRequestCopyWith<$Res> {
  _$StartTranscriptionRequestCopyWithImpl(this._self, this._then);

  final StartTranscriptionRequest _self;
  final $Res Function(StartTranscriptionRequest) _then;

  /// Create a copy of StartTranscriptionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? enableClosedCaptions = freezed,
    Object? language = freezed,
    Object? transcriptionExternalStorage = freezed,
  }) {
    return _then(
      StartTranscriptionRequest(
        enableClosedCaptions: freezed == enableClosedCaptions
            ? _self.enableClosedCaptions
            : enableClosedCaptions // ignore: cast_nullable_to_non_nullable
                  as bool?,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as TranscriptionLanguage?,
        transcriptionExternalStorage: freezed == transcriptionExternalStorage
            ? _self.transcriptionExternalStorage
            : transcriptionExternalStorage // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
