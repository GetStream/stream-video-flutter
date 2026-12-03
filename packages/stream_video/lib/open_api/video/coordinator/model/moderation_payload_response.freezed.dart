// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation_payload_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModerationPayloadResponse {
  /// Create a copy of ModerationPayloadResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationPayloadResponseCopyWith<ModerationPayloadResponse> get copyWith =>
      _$ModerationPayloadResponseCopyWithImpl<ModerationPayloadResponse>(
        this as ModerationPayloadResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationPayloadResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationPayloadResponse &&
            const DeepCollectionEquality().equals(other.audios, _this.audios) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            const DeepCollectionEquality().equals(
              other.imageIds,
              _this.imageIds,
            ) &&
            const DeepCollectionEquality().equals(
              other.imageOrderedKeys,
              _this.imageOrderedKeys,
            ) &&
            const DeepCollectionEquality().equals(other.images, _this.images) &&
            const DeepCollectionEquality().equals(
              other.otherMedia,
              _this.otherMedia,
            ) &&
            const DeepCollectionEquality().equals(
              other.textIds,
              _this.textIds,
            ) &&
            const DeepCollectionEquality().equals(
              other.textOrderedKeys,
              _this.textOrderedKeys,
            ) &&
            const DeepCollectionEquality().equals(other.texts, _this.texts) &&
            const DeepCollectionEquality().equals(other.videos, _this.videos));
  }

  @override
  int get hashCode {
    final _this = this as ModerationPayloadResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.audios),
      const DeepCollectionEquality().hash(_this.custom),
      const DeepCollectionEquality().hash(_this.imageIds),
      const DeepCollectionEquality().hash(_this.imageOrderedKeys),
      const DeepCollectionEquality().hash(_this.images),
      const DeepCollectionEquality().hash(_this.otherMedia),
      const DeepCollectionEquality().hash(_this.textIds),
      const DeepCollectionEquality().hash(_this.textOrderedKeys),
      const DeepCollectionEquality().hash(_this.texts),
      const DeepCollectionEquality().hash(_this.videos),
    );
  }

  @override
  String toString() {
    final _this = this as ModerationPayloadResponse;
    return 'ModerationPayloadResponse(audios: ${_this.audios}, custom: ${_this.custom}, imageIds: ${_this.imageIds}, imageOrderedKeys: ${_this.imageOrderedKeys}, images: ${_this.images}, otherMedia: ${_this.otherMedia}, textIds: ${_this.textIds}, textOrderedKeys: ${_this.textOrderedKeys}, texts: ${_this.texts}, videos: ${_this.videos})';
  }
}

/// @nodoc
abstract mixin class $ModerationPayloadResponseCopyWith<$Res> {
  factory $ModerationPayloadResponseCopyWith(
    ModerationPayloadResponse value,
    $Res Function(ModerationPayloadResponse) _then,
  ) = _$ModerationPayloadResponseCopyWithImpl;
  @useResult
  $Res call({
    List<String>? audios,
    Map<String, Object?>? custom,
    Map<String, String>? imageIds,
    List<String>? imageOrderedKeys,
    List<String>? images,
    List<String>? otherMedia,
    Map<String, String>? textIds,
    List<String>? textOrderedKeys,
    List<String>? texts,
    List<String>? videos,
  });
}

/// @nodoc
class _$ModerationPayloadResponseCopyWithImpl<$Res>
    implements $ModerationPayloadResponseCopyWith<$Res> {
  _$ModerationPayloadResponseCopyWithImpl(this._self, this._then);

  final ModerationPayloadResponse _self;
  final $Res Function(ModerationPayloadResponse) _then;

  /// Create a copy of ModerationPayloadResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? audios = freezed,
    Object? custom = freezed,
    Object? imageIds = freezed,
    Object? imageOrderedKeys = freezed,
    Object? images = freezed,
    Object? otherMedia = freezed,
    Object? textIds = freezed,
    Object? textOrderedKeys = freezed,
    Object? texts = freezed,
    Object? videos = freezed,
  }) {
    return _then(
      ModerationPayloadResponse(
        audios: freezed == audios
            ? _self.audios
            : audios // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        imageIds: freezed == imageIds
            ? _self.imageIds
            : imageIds // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        imageOrderedKeys: freezed == imageOrderedKeys
            ? _self.imageOrderedKeys
            : imageOrderedKeys // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        images: freezed == images
            ? _self.images
            : images // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        otherMedia: freezed == otherMedia
            ? _self.otherMedia
            : otherMedia // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        textIds: freezed == textIds
            ? _self.textIds
            : textIds // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        textOrderedKeys: freezed == textOrderedKeys
            ? _self.textOrderedKeys
            : textOrderedKeys // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        texts: freezed == texts
            ? _self.texts
            : texts // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        videos: freezed == videos
            ? _self.videos
            : videos // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}
