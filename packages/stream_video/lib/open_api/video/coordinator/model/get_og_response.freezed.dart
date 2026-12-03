// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_og_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetOGResponse {
  /// Create a copy of GetOGResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GetOGResponseCopyWith<GetOGResponse> get copyWith =>
      _$GetOGResponseCopyWithImpl<GetOGResponse>(
        this as GetOGResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as GetOGResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GetOGResponse &&
            const DeepCollectionEquality().equals(
              other.actions,
              _this.actions,
            ) &&
            (identical(other.assetUrl, _this.assetUrl) ||
                other.assetUrl == _this.assetUrl) &&
            (identical(other.authorIcon, _this.authorIcon) ||
                other.authorIcon == _this.authorIcon) &&
            (identical(other.authorLink, _this.authorLink) ||
                other.authorLink == _this.authorLink) &&
            (identical(other.authorName, _this.authorName) ||
                other.authorName == _this.authorName) &&
            (identical(other.color, _this.color) ||
                other.color == _this.color) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.fallback, _this.fallback) ||
                other.fallback == _this.fallback) &&
            const DeepCollectionEquality().equals(other.fields, _this.fields) &&
            (identical(other.footer, _this.footer) ||
                other.footer == _this.footer) &&
            (identical(other.footerIcon, _this.footerIcon) ||
                other.footerIcon == _this.footerIcon) &&
            (identical(other.giphy, _this.giphy) ||
                other.giphy == _this.giphy) &&
            (identical(other.imageUrl, _this.imageUrl) ||
                other.imageUrl == _this.imageUrl) &&
            (identical(other.ogScrapeUrl, _this.ogScrapeUrl) ||
                other.ogScrapeUrl == _this.ogScrapeUrl) &&
            (identical(other.originalHeight, _this.originalHeight) ||
                other.originalHeight == _this.originalHeight) &&
            (identical(other.originalWidth, _this.originalWidth) ||
                other.originalWidth == _this.originalWidth) &&
            (identical(other.pretext, _this.pretext) ||
                other.pretext == _this.pretext) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.thumbUrl, _this.thumbUrl) ||
                other.thumbUrl == _this.thumbUrl) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.titleLink, _this.titleLink) ||
                other.titleLink == _this.titleLink) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.voiceTranscript, _this.voiceTranscript) ||
                other.voiceTranscript == _this.voiceTranscript));
  }

  @override
  int get hashCode {
    final _this = this as GetOGResponse;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.actions),
      _this.assetUrl,
      _this.authorIcon,
      _this.authorLink,
      _this.authorName,
      _this.color,
      const DeepCollectionEquality().hash(_this.custom),
      _this.duration,
      _this.fallback,
      const DeepCollectionEquality().hash(_this.fields),
      _this.footer,
      _this.footerIcon,
      _this.giphy,
      _this.imageUrl,
      _this.ogScrapeUrl,
      _this.originalHeight,
      _this.originalWidth,
      _this.pretext,
      _this.text,
      _this.thumbUrl,
      _this.title,
      _this.titleLink,
      _this.type,
      _this.voiceTranscript,
    ]);
  }

  @override
  String toString() {
    final _this = this as GetOGResponse;
    return 'GetOGResponse(actions: ${_this.actions}, assetUrl: ${_this.assetUrl}, authorIcon: ${_this.authorIcon}, authorLink: ${_this.authorLink}, authorName: ${_this.authorName}, color: ${_this.color}, custom: ${_this.custom}, duration: ${_this.duration}, fallback: ${_this.fallback}, fields: ${_this.fields}, footer: ${_this.footer}, footerIcon: ${_this.footerIcon}, giphy: ${_this.giphy}, imageUrl: ${_this.imageUrl}, ogScrapeUrl: ${_this.ogScrapeUrl}, originalHeight: ${_this.originalHeight}, originalWidth: ${_this.originalWidth}, pretext: ${_this.pretext}, text: ${_this.text}, thumbUrl: ${_this.thumbUrl}, title: ${_this.title}, titleLink: ${_this.titleLink}, type: ${_this.type}, voiceTranscript: ${_this.voiceTranscript})';
  }
}

/// @nodoc
abstract mixin class $GetOGResponseCopyWith<$Res> {
  factory $GetOGResponseCopyWith(
    GetOGResponse value,
    $Res Function(GetOGResponse) _then,
  ) = _$GetOGResponseCopyWithImpl;
  @useResult
  $Res call({
    List<Action>? actions,
    String? assetUrl,
    String? authorIcon,
    String? authorLink,
    String? authorName,
    String? color,
    Map<String, Object?> custom,
    String duration,
    String? fallback,
    List<Field>? fields,
    String? footer,
    String? footerIcon,
    Images? giphy,
    String? imageUrl,
    String? ogScrapeUrl,
    int? originalHeight,
    int? originalWidth,
    String? pretext,
    String? text,
    String? thumbUrl,
    String? title,
    String? titleLink,
    String? type,
    AttachmentTranscriptResponse? voiceTranscript,
  });
}

/// @nodoc
class _$GetOGResponseCopyWithImpl<$Res>
    implements $GetOGResponseCopyWith<$Res> {
  _$GetOGResponseCopyWithImpl(this._self, this._then);

  final GetOGResponse _self;
  final $Res Function(GetOGResponse) _then;

  /// Create a copy of GetOGResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? actions = freezed,
    Object? assetUrl = freezed,
    Object? authorIcon = freezed,
    Object? authorLink = freezed,
    Object? authorName = freezed,
    Object? color = freezed,
    Object? custom = null,
    Object? duration = null,
    Object? fallback = freezed,
    Object? fields = freezed,
    Object? footer = freezed,
    Object? footerIcon = freezed,
    Object? giphy = freezed,
    Object? imageUrl = freezed,
    Object? ogScrapeUrl = freezed,
    Object? originalHeight = freezed,
    Object? originalWidth = freezed,
    Object? pretext = freezed,
    Object? text = freezed,
    Object? thumbUrl = freezed,
    Object? title = freezed,
    Object? titleLink = freezed,
    Object? type = freezed,
    Object? voiceTranscript = freezed,
  }) {
    return _then(
      GetOGResponse(
        actions: freezed == actions
            ? _self.actions
            : actions // ignore: cast_nullable_to_non_nullable
                  as List<Action>?,
        assetUrl: freezed == assetUrl
            ? _self.assetUrl
            : assetUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorIcon: freezed == authorIcon
            ? _self.authorIcon
            : authorIcon // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorLink: freezed == authorLink
            ? _self.authorLink
            : authorLink // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorName: freezed == authorName
            ? _self.authorName
            : authorName // ignore: cast_nullable_to_non_nullable
                  as String?,
        color: freezed == color
            ? _self.color
            : color // ignore: cast_nullable_to_non_nullable
                  as String?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        fallback: freezed == fallback
            ? _self.fallback
            : fallback // ignore: cast_nullable_to_non_nullable
                  as String?,
        fields: freezed == fields
            ? _self.fields
            : fields // ignore: cast_nullable_to_non_nullable
                  as List<Field>?,
        footer: freezed == footer
            ? _self.footer
            : footer // ignore: cast_nullable_to_non_nullable
                  as String?,
        footerIcon: freezed == footerIcon
            ? _self.footerIcon
            : footerIcon // ignore: cast_nullable_to_non_nullable
                  as String?,
        giphy: freezed == giphy
            ? _self.giphy
            : giphy // ignore: cast_nullable_to_non_nullable
                  as Images?,
        imageUrl: freezed == imageUrl
            ? _self.imageUrl
            : imageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        ogScrapeUrl: freezed == ogScrapeUrl
            ? _self.ogScrapeUrl
            : ogScrapeUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        originalHeight: freezed == originalHeight
            ? _self.originalHeight
            : originalHeight // ignore: cast_nullable_to_non_nullable
                  as int?,
        originalWidth: freezed == originalWidth
            ? _self.originalWidth
            : originalWidth // ignore: cast_nullable_to_non_nullable
                  as int?,
        pretext: freezed == pretext
            ? _self.pretext
            : pretext // ignore: cast_nullable_to_non_nullable
                  as String?,
        text: freezed == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String?,
        thumbUrl: freezed == thumbUrl
            ? _self.thumbUrl
            : thumbUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: freezed == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        titleLink: freezed == titleLink
            ? _self.titleLink
            : titleLink // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: freezed == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String?,
        voiceTranscript: freezed == voiceTranscript
            ? _self.voiceTranscript
            : voiceTranscript // ignore: cast_nullable_to_non_nullable
                  as AttachmentTranscriptResponse?,
      ),
    );
  }
}
