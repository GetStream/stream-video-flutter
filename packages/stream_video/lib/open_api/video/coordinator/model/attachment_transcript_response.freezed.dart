// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attachment_transcript_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttachmentTranscriptResponse {
  /// Create a copy of AttachmentTranscriptResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AttachmentTranscriptResponseCopyWith<AttachmentTranscriptResponse>
  get copyWith =>
      _$AttachmentTranscriptResponseCopyWithImpl<AttachmentTranscriptResponse>(
        this as AttachmentTranscriptResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AttachmentTranscriptResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AttachmentTranscriptResponse &&
            (identical(other.error, _this.error) ||
                other.error == _this.error) &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.text, _this.text) || other.text == _this.text));
  }

  @override
  int get hashCode {
    final _this = this as AttachmentTranscriptResponse;
    return Object.hash(
      runtimeType,
      _this.error,
      const DeepCollectionEquality().hash(_this.languages),
      _this.status,
      _this.text,
    );
  }

  @override
  String toString() {
    final _this = this as AttachmentTranscriptResponse;
    return 'AttachmentTranscriptResponse(error: ${_this.error}, languages: ${_this.languages}, status: ${_this.status}, text: ${_this.text})';
  }
}

/// @nodoc
abstract mixin class $AttachmentTranscriptResponseCopyWith<$Res> {
  factory $AttachmentTranscriptResponseCopyWith(
    AttachmentTranscriptResponse value,
    $Res Function(AttachmentTranscriptResponse) _then,
  ) = _$AttachmentTranscriptResponseCopyWithImpl;
  @useResult
  $Res call({
    String? error,
    List<TranscriptLanguageResponse>? languages,
    String? status,
    String? text,
  });
}

/// @nodoc
class _$AttachmentTranscriptResponseCopyWithImpl<$Res>
    implements $AttachmentTranscriptResponseCopyWith<$Res> {
  _$AttachmentTranscriptResponseCopyWithImpl(this._self, this._then);

  final AttachmentTranscriptResponse _self;
  final $Res Function(AttachmentTranscriptResponse) _then;

  /// Create a copy of AttachmentTranscriptResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? error = freezed,
    Object? languages = freezed,
    Object? status = freezed,
    Object? text = freezed,
  }) {
    return _then(
      AttachmentTranscriptResponse(
        error: freezed == error
            ? _self.error
            : error // ignore: cast_nullable_to_non_nullable
                  as String?,
        languages: freezed == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<TranscriptLanguageResponse>?,
        status: freezed == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String?,
        text: freezed == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
