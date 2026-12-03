// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_v3_activity_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsV3ActivityResponse {
  /// Create a copy of FeedsV3ActivityResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsV3ActivityResponseCopyWith<FeedsV3ActivityResponse> get copyWith =>
      _$FeedsV3ActivityResponseCopyWithImpl<FeedsV3ActivityResponse>(
        this as FeedsV3ActivityResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsV3ActivityResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsV3ActivityResponse &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            (identical(other.bookmarkCount, _this.bookmarkCount) ||
                other.bookmarkCount == _this.bookmarkCount) &&
            const DeepCollectionEquality().equals(
              other.collections,
              _this.collections,
            ) &&
            (identical(other.commentCount, _this.commentCount) ||
                other.commentCount == _this.commentCount) &&
            const DeepCollectionEquality().equals(
              other.comments,
              _this.comments,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.currentFeed, _this.currentFeed) ||
                other.currentFeed == _this.currentFeed) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.editedAt, _this.editedAt) ||
                other.editedAt == _this.editedAt) &&
            (identical(other.expiresAt, _this.expiresAt) ||
                other.expiresAt == _this.expiresAt) &&
            const DeepCollectionEquality().equals(other.feeds, _this.feeds) &&
            const DeepCollectionEquality().equals(
              other.filterTags,
              _this.filterTags,
            ) &&
            (identical(other.friendReactionCount, _this.friendReactionCount) ||
                other.friendReactionCount == _this.friendReactionCount) &&
            const DeepCollectionEquality().equals(
              other.friendReactions,
              _this.friendReactions,
            ) &&
            (identical(other.hidden, _this.hidden) ||
                other.hidden == _this.hidden) &&
            const DeepCollectionEquality().equals(other.i18n, _this.i18n) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(
              other.interestTags,
              _this.interestTags,
            ) &&
            (identical(other.isRead, _this.isRead) ||
                other.isRead == _this.isRead) &&
            (identical(other.isSeen, _this.isSeen) ||
                other.isSeen == _this.isSeen) &&
            (identical(other.isWatched, _this.isWatched) ||
                other.isWatched == _this.isWatched) &&
            const DeepCollectionEquality().equals(
              other.latestReactions,
              _this.latestReactions,
            ) &&
            const DeepCollectionEquality().equals(
              other.latestShares,
              _this.latestShares,
            ) &&
            (identical(other.location, _this.location) ||
                other.location == _this.location) &&
            const DeepCollectionEquality().equals(
              other.mentionedUsers,
              _this.mentionedUsers,
            ) &&
            const DeepCollectionEquality().equals(
              other.metrics,
              _this.metrics,
            ) &&
            (identical(other.moderation, _this.moderation) ||
                other.moderation == _this.moderation) &&
            (identical(other.moderationAction, _this.moderationAction) ||
                other.moderationAction == _this.moderationAction) &&
            (identical(other.notificationContext, _this.notificationContext) ||
                other.notificationContext == _this.notificationContext) &&
            const DeepCollectionEquality().equals(
              other.ownBookmarks,
              _this.ownBookmarks,
            ) &&
            const DeepCollectionEquality().equals(
              other.ownReactions,
              _this.ownReactions,
            ) &&
            (identical(other.parent, _this.parent) ||
                other.parent == _this.parent) &&
            (identical(other.poll, _this.poll) || other.poll == _this.poll) &&
            (identical(other.popularity, _this.popularity) ||
                other.popularity == _this.popularity) &&
            (identical(other.preview, _this.preview) ||
                other.preview == _this.preview) &&
            (identical(other.reactionCount, _this.reactionCount) ||
                other.reactionCount == _this.reactionCount) &&
            const DeepCollectionEquality().equals(
              other.reactionGroups,
              _this.reactionGroups,
            ) &&
            (identical(other.restrictReplies, _this.restrictReplies) ||
                other.restrictReplies == _this.restrictReplies) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score) &&
            const DeepCollectionEquality().equals(
              other.scoreVars,
              _this.scoreVars,
            ) &&
            const DeepCollectionEquality().equals(
              other.searchData,
              _this.searchData,
            ) &&
            (identical(other.selectorSource, _this.selectorSource) ||
                other.selectorSource == _this.selectorSource) &&
            (identical(other.shareCount, _this.shareCount) ||
                other.shareCount == _this.shareCount) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.visibility, _this.visibility) ||
                other.visibility == _this.visibility) &&
            (identical(other.visibilityTag, _this.visibilityTag) ||
                other.visibilityTag == _this.visibilityTag));
  }

  @override
  int get hashCode {
    final _this = this as FeedsV3ActivityResponse;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.attachments),
      _this.bookmarkCount,
      const DeepCollectionEquality().hash(_this.collections),
      _this.commentCount,
      const DeepCollectionEquality().hash(_this.comments),
      _this.createdAt,
      _this.currentFeed,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deletedAt,
      _this.editedAt,
      _this.expiresAt,
      const DeepCollectionEquality().hash(_this.feeds),
      const DeepCollectionEquality().hash(_this.filterTags),
      _this.friendReactionCount,
      const DeepCollectionEquality().hash(_this.friendReactions),
      _this.hidden,
      const DeepCollectionEquality().hash(_this.i18n),
      _this.id,
      const DeepCollectionEquality().hash(_this.interestTags),
      _this.isRead,
      _this.isSeen,
      _this.isWatched,
      const DeepCollectionEquality().hash(_this.latestReactions),
      const DeepCollectionEquality().hash(_this.latestShares),
      _this.location,
      const DeepCollectionEquality().hash(_this.mentionedUsers),
      const DeepCollectionEquality().hash(_this.metrics),
      _this.moderation,
      _this.moderationAction,
      _this.notificationContext,
      const DeepCollectionEquality().hash(_this.ownBookmarks),
      const DeepCollectionEquality().hash(_this.ownReactions),
      _this.parent,
      _this.poll,
      _this.popularity,
      _this.preview,
      _this.reactionCount,
      const DeepCollectionEquality().hash(_this.reactionGroups),
      _this.restrictReplies,
      _this.score,
      const DeepCollectionEquality().hash(_this.scoreVars),
      const DeepCollectionEquality().hash(_this.searchData),
      _this.selectorSource,
      _this.shareCount,
      _this.text,
      _this.type,
      _this.updatedAt,
      _this.user,
      _this.visibility,
      _this.visibilityTag,
    ]);
  }

  @override
  String toString() {
    final _this = this as FeedsV3ActivityResponse;
    return 'FeedsV3ActivityResponse(attachments: ${_this.attachments}, bookmarkCount: ${_this.bookmarkCount}, collections: ${_this.collections}, commentCount: ${_this.commentCount}, comments: ${_this.comments}, createdAt: ${_this.createdAt}, currentFeed: ${_this.currentFeed}, custom: ${_this.custom}, deletedAt: ${_this.deletedAt}, editedAt: ${_this.editedAt}, expiresAt: ${_this.expiresAt}, feeds: ${_this.feeds}, filterTags: ${_this.filterTags}, friendReactionCount: ${_this.friendReactionCount}, friendReactions: ${_this.friendReactions}, hidden: ${_this.hidden}, i18n: ${_this.i18n}, id: ${_this.id}, interestTags: ${_this.interestTags}, isRead: ${_this.isRead}, isSeen: ${_this.isSeen}, isWatched: ${_this.isWatched}, latestReactions: ${_this.latestReactions}, latestShares: ${_this.latestShares}, location: ${_this.location}, mentionedUsers: ${_this.mentionedUsers}, metrics: ${_this.metrics}, moderation: ${_this.moderation}, moderationAction: ${_this.moderationAction}, notificationContext: ${_this.notificationContext}, ownBookmarks: ${_this.ownBookmarks}, ownReactions: ${_this.ownReactions}, parent: ${_this.parent}, poll: ${_this.poll}, popularity: ${_this.popularity}, preview: ${_this.preview}, reactionCount: ${_this.reactionCount}, reactionGroups: ${_this.reactionGroups}, restrictReplies: ${_this.restrictReplies}, score: ${_this.score}, scoreVars: ${_this.scoreVars}, searchData: ${_this.searchData}, selectorSource: ${_this.selectorSource}, shareCount: ${_this.shareCount}, text: ${_this.text}, type: ${_this.type}, updatedAt: ${_this.updatedAt}, user: ${_this.user}, visibility: ${_this.visibility}, visibilityTag: ${_this.visibilityTag})';
  }
}

/// @nodoc
abstract mixin class $FeedsV3ActivityResponseCopyWith<$Res> {
  factory $FeedsV3ActivityResponseCopyWith(
    FeedsV3ActivityResponse value,
    $Res Function(FeedsV3ActivityResponse) _then,
  ) = _$FeedsV3ActivityResponseCopyWithImpl;
  @useResult
  $Res call({
    List<Attachment> attachments,
    int bookmarkCount,
    Map<String, FeedsEnrichedCollectionResponse> collections,
    int commentCount,
    List<FeedsV3CommentResponse> comments,
    DateTime createdAt,
    FeedsFeedResponse? currentFeed,
    Map<String, Object?> custom,
    DateTime? deletedAt,
    DateTime? editedAt,
    DateTime? expiresAt,
    List<String> feeds,
    List<String> filterTags,
    int? friendReactionCount,
    List<FeedsReactionResponse>? friendReactions,
    bool hidden,
    Map<String, String>? i18n,
    String id,
    List<String> interestTags,
    bool? isRead,
    bool? isSeen,
    bool? isWatched,
    List<FeedsReactionResponse> latestReactions,
    List<FeedsShareResponse>? latestShares,
    FeedsActivityLocation? location,
    List<UserResponse> mentionedUsers,
    Map<String, int>? metrics,
    ModerationV2Response? moderation,
    String? moderationAction,
    FeedsNotificationContext? notificationContext,
    List<FeedsBookmarkResponse> ownBookmarks,
    List<FeedsReactionResponse> ownReactions,
    FeedsV3ActivityResponse? parent,
    PollResponseData? poll,
    int popularity,
    bool preview,
    int reactionCount,
    Map<String, FeedsReactionGroupResponse> reactionGroups,
    RestrictReplies restrictReplies,
    double score,
    Map<String, Object?>? scoreVars,
    Map<String, Object?> searchData,
    String? selectorSource,
    int shareCount,
    String? text,
    String type,
    DateTime updatedAt,
    UserResponse user,
    ActivityVisibility visibility,
    String? visibilityTag,
  });
}

/// @nodoc
class _$FeedsV3ActivityResponseCopyWithImpl<$Res>
    implements $FeedsV3ActivityResponseCopyWith<$Res> {
  _$FeedsV3ActivityResponseCopyWithImpl(this._self, this._then);

  final FeedsV3ActivityResponse _self;
  final $Res Function(FeedsV3ActivityResponse) _then;

  /// Create a copy of FeedsV3ActivityResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attachments = null,
    Object? bookmarkCount = null,
    Object? collections = null,
    Object? commentCount = null,
    Object? comments = null,
    Object? createdAt = null,
    Object? currentFeed = freezed,
    Object? custom = null,
    Object? deletedAt = freezed,
    Object? editedAt = freezed,
    Object? expiresAt = freezed,
    Object? feeds = null,
    Object? filterTags = null,
    Object? friendReactionCount = freezed,
    Object? friendReactions = freezed,
    Object? hidden = null,
    Object? i18n = freezed,
    Object? id = null,
    Object? interestTags = null,
    Object? isRead = freezed,
    Object? isSeen = freezed,
    Object? isWatched = freezed,
    Object? latestReactions = null,
    Object? latestShares = freezed,
    Object? location = freezed,
    Object? mentionedUsers = null,
    Object? metrics = freezed,
    Object? moderation = freezed,
    Object? moderationAction = freezed,
    Object? notificationContext = freezed,
    Object? ownBookmarks = null,
    Object? ownReactions = null,
    Object? parent = freezed,
    Object? poll = freezed,
    Object? popularity = null,
    Object? preview = null,
    Object? reactionCount = null,
    Object? reactionGroups = null,
    Object? restrictReplies = null,
    Object? score = null,
    Object? scoreVars = freezed,
    Object? searchData = null,
    Object? selectorSource = freezed,
    Object? shareCount = null,
    Object? text = freezed,
    Object? type = null,
    Object? updatedAt = null,
    Object? user = null,
    Object? visibility = null,
    Object? visibilityTag = freezed,
  }) {
    return _then(
      FeedsV3ActivityResponse(
        attachments: null == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<Attachment>,
        bookmarkCount: null == bookmarkCount
            ? _self.bookmarkCount
            : bookmarkCount // ignore: cast_nullable_to_non_nullable
                  as int,
        collections: null == collections
            ? _self.collections
            : collections // ignore: cast_nullable_to_non_nullable
                  as Map<String, FeedsEnrichedCollectionResponse>,
        commentCount: null == commentCount
            ? _self.commentCount
            : commentCount // ignore: cast_nullable_to_non_nullable
                  as int,
        comments: null == comments
            ? _self.comments
            : comments // ignore: cast_nullable_to_non_nullable
                  as List<FeedsV3CommentResponse>,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        currentFeed: freezed == currentFeed
            ? _self.currentFeed
            : currentFeed // ignore: cast_nullable_to_non_nullable
                  as FeedsFeedResponse?,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        editedAt: freezed == editedAt
            ? _self.editedAt
            : editedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        expiresAt: freezed == expiresAt
            ? _self.expiresAt
            : expiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        feeds: null == feeds
            ? _self.feeds
            : feeds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        filterTags: null == filterTags
            ? _self.filterTags
            : filterTags // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        friendReactionCount: freezed == friendReactionCount
            ? _self.friendReactionCount
            : friendReactionCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        friendReactions: freezed == friendReactions
            ? _self.friendReactions
            : friendReactions // ignore: cast_nullable_to_non_nullable
                  as List<FeedsReactionResponse>?,
        hidden: null == hidden
            ? _self.hidden
            : hidden // ignore: cast_nullable_to_non_nullable
                  as bool,
        i18n: freezed == i18n
            ? _self.i18n
            : i18n // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        interestTags: null == interestTags
            ? _self.interestTags
            : interestTags // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        isRead: freezed == isRead
            ? _self.isRead
            : isRead // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isSeen: freezed == isSeen
            ? _self.isSeen
            : isSeen // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isWatched: freezed == isWatched
            ? _self.isWatched
            : isWatched // ignore: cast_nullable_to_non_nullable
                  as bool?,
        latestReactions: null == latestReactions
            ? _self.latestReactions
            : latestReactions // ignore: cast_nullable_to_non_nullable
                  as List<FeedsReactionResponse>,
        latestShares: freezed == latestShares
            ? _self.latestShares
            : latestShares // ignore: cast_nullable_to_non_nullable
                  as List<FeedsShareResponse>?,
        location: freezed == location
            ? _self.location
            : location // ignore: cast_nullable_to_non_nullable
                  as FeedsActivityLocation?,
        mentionedUsers: null == mentionedUsers
            ? _self.mentionedUsers
            : mentionedUsers // ignore: cast_nullable_to_non_nullable
                  as List<UserResponse>,
        metrics: freezed == metrics
            ? _self.metrics
            : metrics // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>?,
        moderation: freezed == moderation
            ? _self.moderation
            : moderation // ignore: cast_nullable_to_non_nullable
                  as ModerationV2Response?,
        moderationAction: freezed == moderationAction
            ? _self.moderationAction
            : moderationAction // ignore: cast_nullable_to_non_nullable
                  as String?,
        notificationContext: freezed == notificationContext
            ? _self.notificationContext
            : notificationContext // ignore: cast_nullable_to_non_nullable
                  as FeedsNotificationContext?,
        ownBookmarks: null == ownBookmarks
            ? _self.ownBookmarks
            : ownBookmarks // ignore: cast_nullable_to_non_nullable
                  as List<FeedsBookmarkResponse>,
        ownReactions: null == ownReactions
            ? _self.ownReactions
            : ownReactions // ignore: cast_nullable_to_non_nullable
                  as List<FeedsReactionResponse>,
        parent: freezed == parent
            ? _self.parent
            : parent // ignore: cast_nullable_to_non_nullable
                  as FeedsV3ActivityResponse?,
        poll: freezed == poll
            ? _self.poll
            : poll // ignore: cast_nullable_to_non_nullable
                  as PollResponseData?,
        popularity: null == popularity
            ? _self.popularity
            : popularity // ignore: cast_nullable_to_non_nullable
                  as int,
        preview: null == preview
            ? _self.preview
            : preview // ignore: cast_nullable_to_non_nullable
                  as bool,
        reactionCount: null == reactionCount
            ? _self.reactionCount
            : reactionCount // ignore: cast_nullable_to_non_nullable
                  as int,
        reactionGroups: null == reactionGroups
            ? _self.reactionGroups
            : reactionGroups // ignore: cast_nullable_to_non_nullable
                  as Map<String, FeedsReactionGroupResponse>,
        restrictReplies: null == restrictReplies
            ? _self.restrictReplies
            : restrictReplies // ignore: cast_nullable_to_non_nullable
                  as RestrictReplies,
        score: null == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double,
        scoreVars: freezed == scoreVars
            ? _self.scoreVars
            : scoreVars // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        searchData: null == searchData
            ? _self.searchData
            : searchData // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        selectorSource: freezed == selectorSource
            ? _self.selectorSource
            : selectorSource // ignore: cast_nullable_to_non_nullable
                  as String?,
        shareCount: null == shareCount
            ? _self.shareCount
            : shareCount // ignore: cast_nullable_to_non_nullable
                  as int,
        text: freezed == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String?,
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
        visibility: null == visibility
            ? _self.visibility
            : visibility // ignore: cast_nullable_to_non_nullable
                  as ActivityVisibility,
        visibilityTag: freezed == visibilityTag
            ? _self.visibilityTag
            : visibilityTag // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
