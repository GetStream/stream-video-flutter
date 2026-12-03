// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_draft_payload_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatDraftPayloadResponse {
  /// Create a copy of ChatDraftPayloadResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChatDraftPayloadResponseCopyWith<ChatDraftPayloadResponse> get copyWith =>
      _$ChatDraftPayloadResponseCopyWithImpl<ChatDraftPayloadResponse>(
        this as ChatDraftPayloadResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChatDraftPayloadResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChatDraftPayloadResponse &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.html, _this.html) || other.html == _this.html) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(
              other.mentionedUsers,
              _this.mentionedUsers,
            ) &&
            (identical(other.mml, _this.mml) || other.mml == _this.mml) &&
            (identical(other.parentId, _this.parentId) ||
                other.parentId == _this.parentId) &&
            (identical(other.pollId, _this.pollId) ||
                other.pollId == _this.pollId) &&
            (identical(other.quotedMessageId, _this.quotedMessageId) ||
                other.quotedMessageId == _this.quotedMessageId) &&
            (identical(other.showInChannel, _this.showInChannel) ||
                other.showInChannel == _this.showInChannel) &&
            (identical(other.silent, _this.silent) ||
                other.silent == _this.silent) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as ChatDraftPayloadResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.attachments),
      const DeepCollectionEquality().hash(_this.custom),
      _this.html,
      _this.id,
      const DeepCollectionEquality().hash(_this.mentionedUsers),
      _this.mml,
      _this.parentId,
      _this.pollId,
      _this.quotedMessageId,
      _this.showInChannel,
      _this.silent,
      _this.text,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as ChatDraftPayloadResponse;
    return 'ChatDraftPayloadResponse(attachments: ${_this.attachments}, custom: ${_this.custom}, html: ${_this.html}, id: ${_this.id}, mentionedUsers: ${_this.mentionedUsers}, mml: ${_this.mml}, parentId: ${_this.parentId}, pollId: ${_this.pollId}, quotedMessageId: ${_this.quotedMessageId}, showInChannel: ${_this.showInChannel}, silent: ${_this.silent}, text: ${_this.text}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $ChatDraftPayloadResponseCopyWith<$Res> {
  factory $ChatDraftPayloadResponseCopyWith(
    ChatDraftPayloadResponse value,
    $Res Function(ChatDraftPayloadResponse) _then,
  ) = _$ChatDraftPayloadResponseCopyWithImpl;
  @useResult
  $Res call({
    List<Attachment>? attachments,
    Map<String, Object?> custom,
    String? html,
    String id,
    List<UserResponse>? mentionedUsers,
    String? mml,
    String? parentId,
    String? pollId,
    String? quotedMessageId,
    bool? showInChannel,
    bool? silent,
    String text,
    String? type,
  });
}

/// @nodoc
class _$ChatDraftPayloadResponseCopyWithImpl<$Res>
    implements $ChatDraftPayloadResponseCopyWith<$Res> {
  _$ChatDraftPayloadResponseCopyWithImpl(this._self, this._then);

  final ChatDraftPayloadResponse _self;
  final $Res Function(ChatDraftPayloadResponse) _then;

  /// Create a copy of ChatDraftPayloadResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attachments = freezed,
    Object? custom = null,
    Object? html = freezed,
    Object? id = null,
    Object? mentionedUsers = freezed,
    Object? mml = freezed,
    Object? parentId = freezed,
    Object? pollId = freezed,
    Object? quotedMessageId = freezed,
    Object? showInChannel = freezed,
    Object? silent = freezed,
    Object? text = null,
    Object? type = freezed,
  }) {
    return _then(
      ChatDraftPayloadResponse(
        attachments: freezed == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<Attachment>?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        html: freezed == html
            ? _self.html
            : html // ignore: cast_nullable_to_non_nullable
                  as String?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        mentionedUsers: freezed == mentionedUsers
            ? _self.mentionedUsers
            : mentionedUsers // ignore: cast_nullable_to_non_nullable
                  as List<UserResponse>?,
        mml: freezed == mml
            ? _self.mml
            : mml // ignore: cast_nullable_to_non_nullable
                  as String?,
        parentId: freezed == parentId
            ? _self.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        pollId: freezed == pollId
            ? _self.pollId
            : pollId // ignore: cast_nullable_to_non_nullable
                  as String?,
        quotedMessageId: freezed == quotedMessageId
            ? _self.quotedMessageId
            : quotedMessageId // ignore: cast_nullable_to_non_nullable
                  as String?,
        showInChannel: freezed == showInChannel
            ? _self.showInChannel
            : showInChannel // ignore: cast_nullable_to_non_nullable
                  as bool?,
        silent: freezed == silent
            ? _self.silent
            : silent // ignore: cast_nullable_to_non_nullable
                  as bool?,
        text: null == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
        type: freezed == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
