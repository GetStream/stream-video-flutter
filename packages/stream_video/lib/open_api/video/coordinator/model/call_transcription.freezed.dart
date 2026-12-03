// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_transcription.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallTranscription {
  /// Create a copy of CallTranscription
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallTranscriptionCopyWith<CallTranscription> get copyWith =>
      _$CallTranscriptionCopyWithImpl<CallTranscription>(
        this as CallTranscription,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallTranscription;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallTranscription &&
            (identical(other.endTime, _this.endTime) ||
                other.endTime == _this.endTime) &&
            (identical(other.filename, _this.filename) ||
                other.filename == _this.filename) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.startTime, _this.startTime) ||
                other.startTime == _this.startTime) &&
            (identical(other.translated, _this.translated) ||
                other.translated == _this.translated) &&
            (identical(other.url, _this.url) || other.url == _this.url));
  }

  @override
  int get hashCode {
    final _this = this as CallTranscription;
    return Object.hash(
      runtimeType,
      _this.endTime,
      _this.filename,
      _this.language,
      _this.sessionId,
      _this.startTime,
      _this.translated,
      _this.url,
    );
  }

  @override
  String toString() {
    final _this = this as CallTranscription;
    return 'CallTranscription(endTime: ${_this.endTime}, filename: ${_this.filename}, language: ${_this.language}, sessionId: ${_this.sessionId}, startTime: ${_this.startTime}, translated: ${_this.translated}, url: ${_this.url})';
  }
}

/// @nodoc
abstract mixin class $CallTranscriptionCopyWith<$Res> {
  factory $CallTranscriptionCopyWith(
    CallTranscription value,
    $Res Function(CallTranscription) _then,
  ) = _$CallTranscriptionCopyWithImpl;
  @useResult
  $Res call({
    DateTime endTime,
    String filename,
    String? language,
    String sessionId,
    DateTime startTime,
    bool? translated,
    String url,
  });
}

/// @nodoc
class _$CallTranscriptionCopyWithImpl<$Res>
    implements $CallTranscriptionCopyWith<$Res> {
  _$CallTranscriptionCopyWithImpl(this._self, this._then);

  final CallTranscription _self;
  final $Res Function(CallTranscription) _then;

  /// Create a copy of CallTranscription
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? endTime = null,
    Object? filename = null,
    Object? language = freezed,
    Object? sessionId = null,
    Object? startTime = null,
    Object? translated = freezed,
    Object? url = null,
  }) {
    return _then(
      CallTranscription(
        endTime: null == endTime
            ? _self.endTime
            : endTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        filename: null == filename
            ? _self.filename
            : filename // ignore: cast_nullable_to_non_nullable
                  as String,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        startTime: null == startTime
            ? _self.startTime
            : startTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        translated: freezed == translated
            ? _self.translated
            : translated // ignore: cast_nullable_to_non_nullable
                  as bool?,
        url: null == url
            ? _self.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
