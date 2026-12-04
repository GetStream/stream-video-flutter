// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_closed_caption.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallClosedCaption {
  /// Create a copy of CallClosedCaption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallClosedCaptionCopyWith<CallClosedCaption> get copyWith =>
      _$CallClosedCaptionCopyWithImpl<CallClosedCaption>(
        this as CallClosedCaption,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallClosedCaption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallClosedCaption &&
            (identical(other.endTime, _this.endTime) ||
                other.endTime == _this.endTime) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.service, _this.service) ||
                other.service == _this.service) &&
            (identical(other.speakerId, _this.speakerId) ||
                other.speakerId == _this.speakerId) &&
            (identical(other.startTime, _this.startTime) ||
                other.startTime == _this.startTime) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.translated, _this.translated) ||
                other.translated == _this.translated) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as CallClosedCaption;
    return Object.hash(
      runtimeType,
      _this.endTime,
      _this.id,
      _this.language,
      _this.service,
      _this.speakerId,
      _this.startTime,
      _this.text,
      _this.translated,
      _this.user,
    );
  }

  @override
  String toString() {
    final _this = this as CallClosedCaption;
    return 'CallClosedCaption(endTime: ${_this.endTime}, id: ${_this.id}, language: ${_this.language}, service: ${_this.service}, speakerId: ${_this.speakerId}, startTime: ${_this.startTime}, text: ${_this.text}, translated: ${_this.translated}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $CallClosedCaptionCopyWith<$Res> {
  factory $CallClosedCaptionCopyWith(
    CallClosedCaption value,
    $Res Function(CallClosedCaption) _then,
  ) = _$CallClosedCaptionCopyWithImpl;
  @useResult
  $Res call({
    DateTime endTime,
    String id,
    String language,
    String? service,
    String speakerId,
    DateTime startTime,
    String text,
    bool translated,
    UserResponse user,
  });
}

/// @nodoc
class _$CallClosedCaptionCopyWithImpl<$Res>
    implements $CallClosedCaptionCopyWith<$Res> {
  _$CallClosedCaptionCopyWithImpl(this._self, this._then);

  final CallClosedCaption _self;
  final $Res Function(CallClosedCaption) _then;

  /// Create a copy of CallClosedCaption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? endTime = null,
    Object? id = null,
    Object? language = null,
    Object? service = freezed,
    Object? speakerId = null,
    Object? startTime = null,
    Object? text = null,
    Object? translated = null,
    Object? user = null,
  }) {
    return _then(
      CallClosedCaption(
        endTime: null == endTime
            ? _self.endTime
            : endTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        service: freezed == service
            ? _self.service
            : service // ignore: cast_nullable_to_non_nullable
                  as String?,
        speakerId: null == speakerId
            ? _self.speakerId
            : speakerId // ignore: cast_nullable_to_non_nullable
                  as String,
        startTime: null == startTime
            ? _self.startTime
            : startTime // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        text: null == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
        translated: null == translated
            ? _self.translated
            : translated // ignore: cast_nullable_to_non_nullable
                  as bool,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}
