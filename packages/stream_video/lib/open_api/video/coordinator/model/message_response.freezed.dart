// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'message_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MessageResponse {
  /// Create a copy of MessageResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MessageResponseCopyWith<MessageResponse> get copyWith =>
      _$MessageResponseCopyWithImpl<MessageResponse>(
        this as MessageResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as MessageResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MessageResponse &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            (identical(other.cid, _this.cid) || other.cid == _this.cid) &&
            (identical(other.command, _this.command) ||
                other.command == _this.command) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.deletedForMe, _this.deletedForMe) ||
                other.deletedForMe == _this.deletedForMe) &&
            (identical(other.deletedReplyCount, _this.deletedReplyCount) ||
                other.deletedReplyCount == _this.deletedReplyCount) &&
            (identical(other.draft, _this.draft) ||
                other.draft == _this.draft) &&
            (identical(other.html, _this.html) || other.html == _this.html) &&
            const DeepCollectionEquality().equals(other.i18n, _this.i18n) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(
              other.imageLabels,
              _this.imageLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.latestReactions,
              _this.latestReactions,
            ) &&
            const DeepCollectionEquality().equals(
              other.markGroups,
              _this.markGroups,
            ) &&
            (identical(other.member, _this.member) ||
                other.member == _this.member) &&
            (identical(other.mentionedChannel, _this.mentionedChannel) ||
                other.mentionedChannel == _this.mentionedChannel) &&
            const DeepCollectionEquality().equals(
              other.mentionedChannelMembers,
              _this.mentionedChannelMembers,
            ) &&
            const DeepCollectionEquality().equals(
              other.mentionedGroupIds,
              _this.mentionedGroupIds,
            ) &&
            const DeepCollectionEquality().equals(
              other.mentionedGroups,
              _this.mentionedGroups,
            ) &&
            (identical(other.mentionedHere, _this.mentionedHere) ||
                other.mentionedHere == _this.mentionedHere) &&
            const DeepCollectionEquality().equals(
              other.mentionedRoles,
              _this.mentionedRoles,
            ) &&
            const DeepCollectionEquality().equals(
              other.mentionedUsers,
              _this.mentionedUsers,
            ) &&
            (identical(
                  other.messageTextUpdatedAt,
                  _this.messageTextUpdatedAt,
                ) ||
                other.messageTextUpdatedAt == _this.messageTextUpdatedAt) &&
            (identical(other.mml, _this.mml) || other.mml == _this.mml) &&
            (identical(other.moderation, _this.moderation) ||
                other.moderation == _this.moderation) &&
            const DeepCollectionEquality().equals(
              other.ownMarks,
              _this.ownMarks,
            ) &&
            const DeepCollectionEquality().equals(
              other.ownReactions,
              _this.ownReactions,
            ) &&
            (identical(other.parentId, _this.parentId) ||
                other.parentId == _this.parentId) &&
            (identical(other.pinExpires, _this.pinExpires) ||
                other.pinExpires == _this.pinExpires) &&
            (identical(other.pinned, _this.pinned) ||
                other.pinned == _this.pinned) &&
            (identical(other.pinnedAt, _this.pinnedAt) ||
                other.pinnedAt == _this.pinnedAt) &&
            (identical(other.pinnedBy, _this.pinnedBy) ||
                other.pinnedBy == _this.pinnedBy) &&
            (identical(other.poll, _this.poll) || other.poll == _this.poll) &&
            (identical(other.pollId, _this.pollId) ||
                other.pollId == _this.pollId) &&
            (identical(other.quotedMessage, _this.quotedMessage) ||
                other.quotedMessage == _this.quotedMessage) &&
            (identical(other.quotedMessageId, _this.quotedMessageId) ||
                other.quotedMessageId == _this.quotedMessageId) &&
            const DeepCollectionEquality().equals(
              other.reactionCounts,
              _this.reactionCounts,
            ) &&
            const DeepCollectionEquality().equals(
              other.reactionGroups,
              _this.reactionGroups,
            ) &&
            const DeepCollectionEquality().equals(
              other.reactionScores,
              _this.reactionScores,
            ) &&
            (identical(other.reminder, _this.reminder) ||
                other.reminder == _this.reminder) &&
            (identical(other.replyCount, _this.replyCount) ||
                other.replyCount == _this.replyCount) &&
            const DeepCollectionEquality().equals(
              other.restrictedVisibility,
              _this.restrictedVisibility,
            ) &&
            (identical(other.shadowed, _this.shadowed) ||
                other.shadowed == _this.shadowed) &&
            (identical(other.sharedLocation, _this.sharedLocation) ||
                other.sharedLocation == _this.sharedLocation) &&
            (identical(other.showInChannel, _this.showInChannel) ||
                other.showInChannel == _this.showInChannel) &&
            (identical(other.silent, _this.silent) ||
                other.silent == _this.silent) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            const DeepCollectionEquality().equals(
              other.threadParticipants,
              _this.threadParticipants,
            ) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as MessageResponse;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.attachments),
      _this.cid,
      _this.command,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deletedAt,
      _this.deletedForMe,
      _this.deletedReplyCount,
      _this.draft,
      _this.html,
      const DeepCollectionEquality().hash(_this.i18n),
      _this.id,
      const DeepCollectionEquality().hash(_this.imageLabels),
      const DeepCollectionEquality().hash(_this.latestReactions),
      const DeepCollectionEquality().hash(_this.markGroups),
      _this.member,
      _this.mentionedChannel,
      const DeepCollectionEquality().hash(_this.mentionedChannelMembers),
      const DeepCollectionEquality().hash(_this.mentionedGroupIds),
      const DeepCollectionEquality().hash(_this.mentionedGroups),
      _this.mentionedHere,
      const DeepCollectionEquality().hash(_this.mentionedRoles),
      const DeepCollectionEquality().hash(_this.mentionedUsers),
      _this.messageTextUpdatedAt,
      _this.mml,
      _this.moderation,
      const DeepCollectionEquality().hash(_this.ownMarks),
      const DeepCollectionEquality().hash(_this.ownReactions),
      _this.parentId,
      _this.pinExpires,
      _this.pinned,
      _this.pinnedAt,
      _this.pinnedBy,
      _this.poll,
      _this.pollId,
      _this.quotedMessage,
      _this.quotedMessageId,
      const DeepCollectionEquality().hash(_this.reactionCounts),
      const DeepCollectionEquality().hash(_this.reactionGroups),
      const DeepCollectionEquality().hash(_this.reactionScores),
      _this.reminder,
      _this.replyCount,
      const DeepCollectionEquality().hash(_this.restrictedVisibility),
      _this.shadowed,
      _this.sharedLocation,
      _this.showInChannel,
      _this.silent,
      _this.text,
      const DeepCollectionEquality().hash(_this.threadParticipants),
      _this.type,
      _this.updatedAt,
      _this.user,
    ]);
  }

  @override
  String toString() {
    final _this = this as MessageResponse;
    return 'MessageResponse(attachments: ${_this.attachments}, cid: ${_this.cid}, command: ${_this.command}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, deletedAt: ${_this.deletedAt}, deletedForMe: ${_this.deletedForMe}, deletedReplyCount: ${_this.deletedReplyCount}, draft: ${_this.draft}, html: ${_this.html}, i18n: ${_this.i18n}, id: ${_this.id}, imageLabels: ${_this.imageLabels}, latestReactions: ${_this.latestReactions}, markGroups: ${_this.markGroups}, member: ${_this.member}, mentionedChannel: ${_this.mentionedChannel}, mentionedChannelMembers: ${_this.mentionedChannelMembers}, mentionedGroupIds: ${_this.mentionedGroupIds}, mentionedGroups: ${_this.mentionedGroups}, mentionedHere: ${_this.mentionedHere}, mentionedRoles: ${_this.mentionedRoles}, mentionedUsers: ${_this.mentionedUsers}, messageTextUpdatedAt: ${_this.messageTextUpdatedAt}, mml: ${_this.mml}, moderation: ${_this.moderation}, ownMarks: ${_this.ownMarks}, ownReactions: ${_this.ownReactions}, parentId: ${_this.parentId}, pinExpires: ${_this.pinExpires}, pinned: ${_this.pinned}, pinnedAt: ${_this.pinnedAt}, pinnedBy: ${_this.pinnedBy}, poll: ${_this.poll}, pollId: ${_this.pollId}, quotedMessage: ${_this.quotedMessage}, quotedMessageId: ${_this.quotedMessageId}, reactionCounts: ${_this.reactionCounts}, reactionGroups: ${_this.reactionGroups}, reactionScores: ${_this.reactionScores}, reminder: ${_this.reminder}, replyCount: ${_this.replyCount}, restrictedVisibility: ${_this.restrictedVisibility}, shadowed: ${_this.shadowed}, sharedLocation: ${_this.sharedLocation}, showInChannel: ${_this.showInChannel}, silent: ${_this.silent}, text: ${_this.text}, threadParticipants: ${_this.threadParticipants}, type: ${_this.type}, updatedAt: ${_this.updatedAt}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $MessageResponseCopyWith<$Res> {
  factory $MessageResponseCopyWith(
    MessageResponse value,
    $Res Function(MessageResponse) _then,
  ) = _$MessageResponseCopyWithImpl;
  @useResult
  $Res call({
    List<Attachment> attachments,
    String cid,
    String? command,
    DateTime createdAt,
    Map<String, Object?> custom,
    DateTime? deletedAt,
    bool? deletedForMe,
    int deletedReplyCount,
    DraftResponse? draft,
    String html,
    Map<String, String>? i18n,
    String id,
    Map<String, List<String>>? imageLabels,
    List<ReactionResponse> latestReactions,
    Map<String, MarkGroupResponse>? markGroups,
    ChannelMemberPartialResponse? member,
    bool mentionedChannel,
    Map<String, ChannelMemberPartialResponse>? mentionedChannelMembers,
    List<String>? mentionedGroupIds,
    List<UserGroupResponse>? mentionedGroups,
    bool mentionedHere,
    List<String>? mentionedRoles,
    List<UserResponse> mentionedUsers,
    DateTime? messageTextUpdatedAt,
    String? mml,
    ModerationV2Response? moderation,
    List<OwnMarkResponse>? ownMarks,
    List<ReactionResponse> ownReactions,
    String? parentId,
    DateTime? pinExpires,
    bool pinned,
    DateTime? pinnedAt,
    UserResponse? pinnedBy,
    PollResponseData? poll,
    String? pollId,
    MessageResponse? quotedMessage,
    String? quotedMessageId,
    Map<String, int> reactionCounts,
    Map<String, ReactionGroupResponse>? reactionGroups,
    Map<String, int> reactionScores,
    ReminderResponseData? reminder,
    int replyCount,
    List<String> restrictedVisibility,
    bool shadowed,
    SharedLocationResponseData? sharedLocation,
    bool? showInChannel,
    bool silent,
    String text,
    List<UserResponse>? threadParticipants,
    String type,
    DateTime updatedAt,
    UserResponse user,
  });
}

/// @nodoc
class _$MessageResponseCopyWithImpl<$Res>
    implements $MessageResponseCopyWith<$Res> {
  _$MessageResponseCopyWithImpl(this._self, this._then);

  final MessageResponse _self;
  final $Res Function(MessageResponse) _then;

  /// Create a copy of MessageResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attachments = null,
    Object? cid = null,
    Object? command = freezed,
    Object? createdAt = null,
    Object? custom = null,
    Object? deletedAt = freezed,
    Object? deletedForMe = freezed,
    Object? deletedReplyCount = null,
    Object? draft = freezed,
    Object? html = null,
    Object? i18n = freezed,
    Object? id = null,
    Object? imageLabels = freezed,
    Object? latestReactions = null,
    Object? markGroups = freezed,
    Object? member = freezed,
    Object? mentionedChannel = null,
    Object? mentionedChannelMembers = freezed,
    Object? mentionedGroupIds = freezed,
    Object? mentionedGroups = freezed,
    Object? mentionedHere = null,
    Object? mentionedRoles = freezed,
    Object? mentionedUsers = null,
    Object? messageTextUpdatedAt = freezed,
    Object? mml = freezed,
    Object? moderation = freezed,
    Object? ownMarks = freezed,
    Object? ownReactions = null,
    Object? parentId = freezed,
    Object? pinExpires = freezed,
    Object? pinned = null,
    Object? pinnedAt = freezed,
    Object? pinnedBy = freezed,
    Object? poll = freezed,
    Object? pollId = freezed,
    Object? quotedMessage = freezed,
    Object? quotedMessageId = freezed,
    Object? reactionCounts = null,
    Object? reactionGroups = freezed,
    Object? reactionScores = null,
    Object? reminder = freezed,
    Object? replyCount = null,
    Object? restrictedVisibility = null,
    Object? shadowed = null,
    Object? sharedLocation = freezed,
    Object? showInChannel = freezed,
    Object? silent = null,
    Object? text = null,
    Object? threadParticipants = freezed,
    Object? type = null,
    Object? updatedAt = null,
    Object? user = null,
  }) {
    return _then(
      MessageResponse(
        attachments: null == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<Attachment>,
        cid: null == cid
            ? _self.cid
            : cid // ignore: cast_nullable_to_non_nullable
                  as String,
        command: freezed == command
            ? _self.command
            : command // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        deletedForMe: freezed == deletedForMe
            ? _self.deletedForMe
            : deletedForMe // ignore: cast_nullable_to_non_nullable
                  as bool?,
        deletedReplyCount: null == deletedReplyCount
            ? _self.deletedReplyCount
            : deletedReplyCount // ignore: cast_nullable_to_non_nullable
                  as int,
        draft: freezed == draft
            ? _self.draft
            : draft // ignore: cast_nullable_to_non_nullable
                  as DraftResponse?,
        html: null == html
            ? _self.html
            : html // ignore: cast_nullable_to_non_nullable
                  as String,
        i18n: freezed == i18n
            ? _self.i18n
            : i18n // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        imageLabels: freezed == imageLabels
            ? _self.imageLabels
            : imageLabels // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<String>>?,
        latestReactions: null == latestReactions
            ? _self.latestReactions
            : latestReactions // ignore: cast_nullable_to_non_nullable
                  as List<ReactionResponse>,
        markGroups: freezed == markGroups
            ? _self.markGroups
            : markGroups // ignore: cast_nullable_to_non_nullable
                  as Map<String, MarkGroupResponse>?,
        member: freezed == member
            ? _self.member
            : member // ignore: cast_nullable_to_non_nullable
                  as ChannelMemberPartialResponse?,
        mentionedChannel: null == mentionedChannel
            ? _self.mentionedChannel
            : mentionedChannel // ignore: cast_nullable_to_non_nullable
                  as bool,
        mentionedChannelMembers: freezed == mentionedChannelMembers
            ? _self.mentionedChannelMembers
            : mentionedChannelMembers // ignore: cast_nullable_to_non_nullable
                  as Map<String, ChannelMemberPartialResponse>?,
        mentionedGroupIds: freezed == mentionedGroupIds
            ? _self.mentionedGroupIds
            : mentionedGroupIds // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        mentionedGroups: freezed == mentionedGroups
            ? _self.mentionedGroups
            : mentionedGroups // ignore: cast_nullable_to_non_nullable
                  as List<UserGroupResponse>?,
        mentionedHere: null == mentionedHere
            ? _self.mentionedHere
            : mentionedHere // ignore: cast_nullable_to_non_nullable
                  as bool,
        mentionedRoles: freezed == mentionedRoles
            ? _self.mentionedRoles
            : mentionedRoles // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        mentionedUsers: null == mentionedUsers
            ? _self.mentionedUsers
            : mentionedUsers // ignore: cast_nullable_to_non_nullable
                  as List<UserResponse>,
        messageTextUpdatedAt: freezed == messageTextUpdatedAt
            ? _self.messageTextUpdatedAt
            : messageTextUpdatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        mml: freezed == mml
            ? _self.mml
            : mml // ignore: cast_nullable_to_non_nullable
                  as String?,
        moderation: freezed == moderation
            ? _self.moderation
            : moderation // ignore: cast_nullable_to_non_nullable
                  as ModerationV2Response?,
        ownMarks: freezed == ownMarks
            ? _self.ownMarks
            : ownMarks // ignore: cast_nullable_to_non_nullable
                  as List<OwnMarkResponse>?,
        ownReactions: null == ownReactions
            ? _self.ownReactions
            : ownReactions // ignore: cast_nullable_to_non_nullable
                  as List<ReactionResponse>,
        parentId: freezed == parentId
            ? _self.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        pinExpires: freezed == pinExpires
            ? _self.pinExpires
            : pinExpires // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        pinned: null == pinned
            ? _self.pinned
            : pinned // ignore: cast_nullable_to_non_nullable
                  as bool,
        pinnedAt: freezed == pinnedAt
            ? _self.pinnedAt
            : pinnedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        pinnedBy: freezed == pinnedBy
            ? _self.pinnedBy
            : pinnedBy // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        poll: freezed == poll
            ? _self.poll
            : poll // ignore: cast_nullable_to_non_nullable
                  as PollResponseData?,
        pollId: freezed == pollId
            ? _self.pollId
            : pollId // ignore: cast_nullable_to_non_nullable
                  as String?,
        quotedMessage: freezed == quotedMessage
            ? _self.quotedMessage
            : quotedMessage // ignore: cast_nullable_to_non_nullable
                  as MessageResponse?,
        quotedMessageId: freezed == quotedMessageId
            ? _self.quotedMessageId
            : quotedMessageId // ignore: cast_nullable_to_non_nullable
                  as String?,
        reactionCounts: null == reactionCounts
            ? _self.reactionCounts
            : reactionCounts // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        reactionGroups: freezed == reactionGroups
            ? _self.reactionGroups
            : reactionGroups // ignore: cast_nullable_to_non_nullable
                  as Map<String, ReactionGroupResponse>?,
        reactionScores: null == reactionScores
            ? _self.reactionScores
            : reactionScores // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        reminder: freezed == reminder
            ? _self.reminder
            : reminder // ignore: cast_nullable_to_non_nullable
                  as ReminderResponseData?,
        replyCount: null == replyCount
            ? _self.replyCount
            : replyCount // ignore: cast_nullable_to_non_nullable
                  as int,
        restrictedVisibility: null == restrictedVisibility
            ? _self.restrictedVisibility
            : restrictedVisibility // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        shadowed: null == shadowed
            ? _self.shadowed
            : shadowed // ignore: cast_nullable_to_non_nullable
                  as bool,
        sharedLocation: freezed == sharedLocation
            ? _self.sharedLocation
            : sharedLocation // ignore: cast_nullable_to_non_nullable
                  as SharedLocationResponseData?,
        showInChannel: freezed == showInChannel
            ? _self.showInChannel
            : showInChannel // ignore: cast_nullable_to_non_nullable
                  as bool?,
        silent: null == silent
            ? _self.silent
            : silent // ignore: cast_nullable_to_non_nullable
                  as bool,
        text: null == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
        threadParticipants: freezed == threadParticipants
            ? _self.threadParticipants
            : threadParticipants // ignore: cast_nullable_to_non_nullable
                  as List<UserResponse>?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}
