// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_v3_comment_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsV3CommentResponse {
  /// Create a copy of FeedsV3CommentResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsV3CommentResponseCopyWith<FeedsV3CommentResponse> get copyWith =>
      _$FeedsV3CommentResponseCopyWithImpl<FeedsV3CommentResponse>(
        this as FeedsV3CommentResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsV3CommentResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsV3CommentResponse &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            (identical(other.bookmarkCount, _this.bookmarkCount) ||
                other.bookmarkCount == _this.bookmarkCount) &&
            (identical(other.confidenceScore, _this.confidenceScore) ||
                other.confidenceScore == _this.confidenceScore) &&
            (identical(other.controversyScore, _this.controversyScore) ||
                other.controversyScore == _this.controversyScore) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.downvoteCount, _this.downvoteCount) ||
                other.downvoteCount == _this.downvoteCount) &&
            (identical(other.editedAt, _this.editedAt) ||
                other.editedAt == _this.editedAt) &&
            (identical(other.hidden, _this.hidden) ||
                other.hidden == _this.hidden) &&
            const DeepCollectionEquality().equals(other.i18n, _this.i18n) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(
              other.latestReactions,
              _this.latestReactions,
            ) &&
            const DeepCollectionEquality().equals(
              other.mentionedUsers,
              _this.mentionedUsers,
            ) &&
            (identical(other.moderation, _this.moderation) ||
                other.moderation == _this.moderation) &&
            (identical(other.objectId, _this.objectId) ||
                other.objectId == _this.objectId) &&
            (identical(other.objectType, _this.objectType) ||
                other.objectType == _this.objectType) &&
            const DeepCollectionEquality().equals(
              other.ownReactions,
              _this.ownReactions,
            ) &&
            (identical(other.parentId, _this.parentId) ||
                other.parentId == _this.parentId) &&
            (identical(other.reactionCount, _this.reactionCount) ||
                other.reactionCount == _this.reactionCount) &&
            const DeepCollectionEquality().equals(
              other.reactionGroups,
              _this.reactionGroups,
            ) &&
            (identical(other.replyCount, _this.replyCount) ||
                other.replyCount == _this.replyCount) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.upvoteCount, _this.upvoteCount) ||
                other.upvoteCount == _this.upvoteCount) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as FeedsV3CommentResponse;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.attachments),
      _this.bookmarkCount,
      _this.confidenceScore,
      _this.controversyScore,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deletedAt,
      _this.downvoteCount,
      _this.editedAt,
      _this.hidden,
      const DeepCollectionEquality().hash(_this.i18n),
      _this.id,
      const DeepCollectionEquality().hash(_this.latestReactions),
      const DeepCollectionEquality().hash(_this.mentionedUsers),
      _this.moderation,
      _this.objectId,
      _this.objectType,
      const DeepCollectionEquality().hash(_this.ownReactions),
      _this.parentId,
      _this.reactionCount,
      const DeepCollectionEquality().hash(_this.reactionGroups),
      _this.replyCount,
      _this.score,
      _this.status,
      _this.text,
      _this.updatedAt,
      _this.upvoteCount,
      _this.user,
    ]);
  }

  @override
  String toString() {
    final _this = this as FeedsV3CommentResponse;
    return 'FeedsV3CommentResponse(attachments: ${_this.attachments}, bookmarkCount: ${_this.bookmarkCount}, confidenceScore: ${_this.confidenceScore}, controversyScore: ${_this.controversyScore}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, deletedAt: ${_this.deletedAt}, downvoteCount: ${_this.downvoteCount}, editedAt: ${_this.editedAt}, hidden: ${_this.hidden}, i18n: ${_this.i18n}, id: ${_this.id}, latestReactions: ${_this.latestReactions}, mentionedUsers: ${_this.mentionedUsers}, moderation: ${_this.moderation}, objectId: ${_this.objectId}, objectType: ${_this.objectType}, ownReactions: ${_this.ownReactions}, parentId: ${_this.parentId}, reactionCount: ${_this.reactionCount}, reactionGroups: ${_this.reactionGroups}, replyCount: ${_this.replyCount}, score: ${_this.score}, status: ${_this.status}, text: ${_this.text}, updatedAt: ${_this.updatedAt}, upvoteCount: ${_this.upvoteCount}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $FeedsV3CommentResponseCopyWith<$Res> {
  factory $FeedsV3CommentResponseCopyWith(
    FeedsV3CommentResponse value,
    $Res Function(FeedsV3CommentResponse) _then,
  ) = _$FeedsV3CommentResponseCopyWithImpl;
  @useResult
  $Res call({
    List<Attachment>? attachments,
    int bookmarkCount,
    double confidenceScore,
    double? controversyScore,
    DateTime createdAt,
    Map<String, Object?>? custom,
    DateTime? deletedAt,
    int downvoteCount,
    DateTime? editedAt,
    bool hidden,
    Map<String, String>? i18n,
    String id,
    List<FeedsReactionResponse>? latestReactions,
    List<UserResponse> mentionedUsers,
    ModerationV2Response? moderation,
    String objectId,
    String objectType,
    List<FeedsReactionResponse> ownReactions,
    String? parentId,
    int reactionCount,
    Map<String, FeedsReactionGroupResponse>? reactionGroups,
    int replyCount,
    int score,
    CommentStatus status,
    String? text,
    DateTime updatedAt,
    int upvoteCount,
    UserResponse user,
  });
}

/// @nodoc
class _$FeedsV3CommentResponseCopyWithImpl<$Res>
    implements $FeedsV3CommentResponseCopyWith<$Res> {
  _$FeedsV3CommentResponseCopyWithImpl(this._self, this._then);

  final FeedsV3CommentResponse _self;
  final $Res Function(FeedsV3CommentResponse) _then;

  /// Create a copy of FeedsV3CommentResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attachments = freezed,
    Object? bookmarkCount = null,
    Object? confidenceScore = null,
    Object? controversyScore = freezed,
    Object? createdAt = null,
    Object? custom = freezed,
    Object? deletedAt = freezed,
    Object? downvoteCount = null,
    Object? editedAt = freezed,
    Object? hidden = null,
    Object? i18n = freezed,
    Object? id = null,
    Object? latestReactions = freezed,
    Object? mentionedUsers = null,
    Object? moderation = freezed,
    Object? objectId = null,
    Object? objectType = null,
    Object? ownReactions = null,
    Object? parentId = freezed,
    Object? reactionCount = null,
    Object? reactionGroups = freezed,
    Object? replyCount = null,
    Object? score = null,
    Object? status = null,
    Object? text = freezed,
    Object? updatedAt = null,
    Object? upvoteCount = null,
    Object? user = null,
  }) {
    return _then(
      FeedsV3CommentResponse(
        attachments: freezed == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<Attachment>?,
        bookmarkCount: null == bookmarkCount
            ? _self.bookmarkCount
            : bookmarkCount // ignore: cast_nullable_to_non_nullable
                  as int,
        confidenceScore: null == confidenceScore
            ? _self.confidenceScore
            : confidenceScore // ignore: cast_nullable_to_non_nullable
                  as double,
        controversyScore: freezed == controversyScore
            ? _self.controversyScore
            : controversyScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        downvoteCount: null == downvoteCount
            ? _self.downvoteCount
            : downvoteCount // ignore: cast_nullable_to_non_nullable
                  as int,
        editedAt: freezed == editedAt
            ? _self.editedAt
            : editedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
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
        latestReactions: freezed == latestReactions
            ? _self.latestReactions
            : latestReactions // ignore: cast_nullable_to_non_nullable
                  as List<FeedsReactionResponse>?,
        mentionedUsers: null == mentionedUsers
            ? _self.mentionedUsers
            : mentionedUsers // ignore: cast_nullable_to_non_nullable
                  as List<UserResponse>,
        moderation: freezed == moderation
            ? _self.moderation
            : moderation // ignore: cast_nullable_to_non_nullable
                  as ModerationV2Response?,
        objectId: null == objectId
            ? _self.objectId
            : objectId // ignore: cast_nullable_to_non_nullable
                  as String,
        objectType: null == objectType
            ? _self.objectType
            : objectType // ignore: cast_nullable_to_non_nullable
                  as String,
        ownReactions: null == ownReactions
            ? _self.ownReactions
            : ownReactions // ignore: cast_nullable_to_non_nullable
                  as List<FeedsReactionResponse>,
        parentId: freezed == parentId
            ? _self.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        reactionCount: null == reactionCount
            ? _self.reactionCount
            : reactionCount // ignore: cast_nullable_to_non_nullable
                  as int,
        reactionGroups: freezed == reactionGroups
            ? _self.reactionGroups
            : reactionGroups // ignore: cast_nullable_to_non_nullable
                  as Map<String, FeedsReactionGroupResponse>?,
        replyCount: null == replyCount
            ? _self.replyCount
            : replyCount // ignore: cast_nullable_to_non_nullable
                  as int,
        score: null == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as int,
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as CommentStatus,
        text: freezed == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String?,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        upvoteCount: null == upvoteCount
            ? _self.upvoteCount
            : upvoteCount // ignore: cast_nullable_to_non_nullable
                  as int,
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
      ),
    );
  }
}
