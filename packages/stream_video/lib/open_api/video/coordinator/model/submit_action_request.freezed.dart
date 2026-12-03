// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'submit_action_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubmitActionRequest {
  /// Create a copy of SubmitActionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SubmitActionRequestCopyWith<SubmitActionRequest> get copyWith =>
      _$SubmitActionRequestCopyWithImpl<SubmitActionRequest>(
        this as SubmitActionRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as SubmitActionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SubmitActionRequest &&
            (identical(other.actionType, _this.actionType) ||
                other.actionType == _this.actionType) &&
            (identical(other.agentRecommendation, _this.agentRecommendation) ||
                other.agentRecommendation == _this.agentRecommendation) &&
            (identical(other.appealId, _this.appealId) ||
                other.appealId == _this.appealId) &&
            (identical(other.ban, _this.ban) || other.ban == _this.ban) &&
            (identical(other.block, _this.block) ||
                other.block == _this.block) &&
            (identical(other.bypass, _this.bypass) ||
                other.bypass == _this.bypass) &&
            (identical(other.custom, _this.custom) ||
                other.custom == _this.custom) &&
            (identical(other.deleteActivity, _this.deleteActivity) ||
                other.deleteActivity == _this.deleteActivity) &&
            (identical(other.deleteComment, _this.deleteComment) ||
                other.deleteComment == _this.deleteComment) &&
            (identical(other.deleteMessage, _this.deleteMessage) ||
                other.deleteMessage == _this.deleteMessage) &&
            (identical(other.deletePoll, _this.deletePoll) ||
                other.deletePoll == _this.deletePoll) &&
            (identical(other.deletePollAnswer, _this.deletePollAnswer) ||
                other.deletePollAnswer == _this.deletePollAnswer) &&
            (identical(other.deletePollOption, _this.deletePollOption) ||
                other.deletePollOption == _this.deletePollOption) &&
            (identical(other.deleteReaction, _this.deleteReaction) ||
                other.deleteReaction == _this.deleteReaction) &&
            (identical(other.deleteUser, _this.deleteUser) ||
                other.deleteUser == _this.deleteUser) &&
            (identical(other.deleteUserMessages, _this.deleteUserMessages) ||
                other.deleteUserMessages == _this.deleteUserMessages) &&
            (identical(other.escalate, _this.escalate) ||
                other.escalate == _this.escalate) &&
            (identical(other.flag, _this.flag) || other.flag == _this.flag) &&
            (identical(other.itemId, _this.itemId) ||
                other.itemId == _this.itemId) &&
            (identical(other.markReviewed, _this.markReviewed) ||
                other.markReviewed == _this.markReviewed) &&
            (identical(other.rejectAppeal, _this.rejectAppeal) ||
                other.rejectAppeal == _this.rejectAppeal) &&
            (identical(other.restore, _this.restore) ||
                other.restore == _this.restore) &&
            (identical(other.shadowBlock, _this.shadowBlock) ||
                other.shadowBlock == _this.shadowBlock) &&
            (identical(other.unban, _this.unban) ||
                other.unban == _this.unban) &&
            (identical(other.unblock, _this.unblock) ||
                other.unblock == _this.unblock));
  }

  @override
  int get hashCode {
    final _this = this as SubmitActionRequest;
    return Object.hashAll([
      runtimeType,
      _this.actionType,
      _this.agentRecommendation,
      _this.appealId,
      _this.ban,
      _this.block,
      _this.bypass,
      _this.custom,
      _this.deleteActivity,
      _this.deleteComment,
      _this.deleteMessage,
      _this.deletePoll,
      _this.deletePollAnswer,
      _this.deletePollOption,
      _this.deleteReaction,
      _this.deleteUser,
      _this.deleteUserMessages,
      _this.escalate,
      _this.flag,
      _this.itemId,
      _this.markReviewed,
      _this.rejectAppeal,
      _this.restore,
      _this.shadowBlock,
      _this.unban,
      _this.unblock,
    ]);
  }

  @override
  String toString() {
    final _this = this as SubmitActionRequest;
    return 'SubmitActionRequest(actionType: ${_this.actionType}, agentRecommendation: ${_this.agentRecommendation}, appealId: ${_this.appealId}, ban: ${_this.ban}, block: ${_this.block}, bypass: ${_this.bypass}, custom: ${_this.custom}, deleteActivity: ${_this.deleteActivity}, deleteComment: ${_this.deleteComment}, deleteMessage: ${_this.deleteMessage}, deletePoll: ${_this.deletePoll}, deletePollAnswer: ${_this.deletePollAnswer}, deletePollOption: ${_this.deletePollOption}, deleteReaction: ${_this.deleteReaction}, deleteUser: ${_this.deleteUser}, deleteUserMessages: ${_this.deleteUserMessages}, escalate: ${_this.escalate}, flag: ${_this.flag}, itemId: ${_this.itemId}, markReviewed: ${_this.markReviewed}, rejectAppeal: ${_this.rejectAppeal}, restore: ${_this.restore}, shadowBlock: ${_this.shadowBlock}, unban: ${_this.unban}, unblock: ${_this.unblock})';
  }
}

/// @nodoc
abstract mixin class $SubmitActionRequestCopyWith<$Res> {
  factory $SubmitActionRequestCopyWith(
    SubmitActionRequest value,
    $Res Function(SubmitActionRequest) _then,
  ) = _$SubmitActionRequestCopyWithImpl;
  @useResult
  $Res call({
    SubmitActionRequestActionType actionType,
    AgentRecommendationPayload? agentRecommendation,
    String? appealId,
    BanActionRequestPayload? ban,
    BlockActionRequestPayload? block,
    BypassActionRequest? bypass,
    CustomActionRequestPayload? custom,
    DeleteActivityRequestPayload? deleteActivity,
    DeleteCommentRequestPayload? deleteComment,
    DeleteMessageRequestPayload? deleteMessage,
    DeletePollRequestPayload? deletePoll,
    DeletePollAnswerRequestPayload? deletePollAnswer,
    DeletePollOptionRequestPayload? deletePollOption,
    DeleteReactionRequestPayload? deleteReaction,
    DeleteUserRequestPayload? deleteUser,
    DeleteUserMessagesRequestPayload? deleteUserMessages,
    EscalatePayload? escalate,
    FlagRequest? flag,
    String? itemId,
    MarkReviewedRequestPayload? markReviewed,
    RejectAppealRequestPayload? rejectAppeal,
    RestoreActionRequestPayload? restore,
    ShadowBlockActionRequestPayload? shadowBlock,
    UnbanActionRequestPayload? unban,
    UnblockActionRequestPayload? unblock,
  });
}

/// @nodoc
class _$SubmitActionRequestCopyWithImpl<$Res>
    implements $SubmitActionRequestCopyWith<$Res> {
  _$SubmitActionRequestCopyWithImpl(this._self, this._then);

  final SubmitActionRequest _self;
  final $Res Function(SubmitActionRequest) _then;

  /// Create a copy of SubmitActionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? actionType = null,
    Object? agentRecommendation = freezed,
    Object? appealId = freezed,
    Object? ban = freezed,
    Object? block = freezed,
    Object? bypass = freezed,
    Object? custom = freezed,
    Object? deleteActivity = freezed,
    Object? deleteComment = freezed,
    Object? deleteMessage = freezed,
    Object? deletePoll = freezed,
    Object? deletePollAnswer = freezed,
    Object? deletePollOption = freezed,
    Object? deleteReaction = freezed,
    Object? deleteUser = freezed,
    Object? deleteUserMessages = freezed,
    Object? escalate = freezed,
    Object? flag = freezed,
    Object? itemId = freezed,
    Object? markReviewed = freezed,
    Object? rejectAppeal = freezed,
    Object? restore = freezed,
    Object? shadowBlock = freezed,
    Object? unban = freezed,
    Object? unblock = freezed,
  }) {
    return _then(
      SubmitActionRequest(
        actionType: null == actionType
            ? _self.actionType
            : actionType // ignore: cast_nullable_to_non_nullable
                  as SubmitActionRequestActionType,
        agentRecommendation: freezed == agentRecommendation
            ? _self.agentRecommendation
            : agentRecommendation // ignore: cast_nullable_to_non_nullable
                  as AgentRecommendationPayload?,
        appealId: freezed == appealId
            ? _self.appealId
            : appealId // ignore: cast_nullable_to_non_nullable
                  as String?,
        ban: freezed == ban
            ? _self.ban
            : ban // ignore: cast_nullable_to_non_nullable
                  as BanActionRequestPayload?,
        block: freezed == block
            ? _self.block
            : block // ignore: cast_nullable_to_non_nullable
                  as BlockActionRequestPayload?,
        bypass: freezed == bypass
            ? _self.bypass
            : bypass // ignore: cast_nullable_to_non_nullable
                  as BypassActionRequest?,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as CustomActionRequestPayload?,
        deleteActivity: freezed == deleteActivity
            ? _self.deleteActivity
            : deleteActivity // ignore: cast_nullable_to_non_nullable
                  as DeleteActivityRequestPayload?,
        deleteComment: freezed == deleteComment
            ? _self.deleteComment
            : deleteComment // ignore: cast_nullable_to_non_nullable
                  as DeleteCommentRequestPayload?,
        deleteMessage: freezed == deleteMessage
            ? _self.deleteMessage
            : deleteMessage // ignore: cast_nullable_to_non_nullable
                  as DeleteMessageRequestPayload?,
        deletePoll: freezed == deletePoll
            ? _self.deletePoll
            : deletePoll // ignore: cast_nullable_to_non_nullable
                  as DeletePollRequestPayload?,
        deletePollAnswer: freezed == deletePollAnswer
            ? _self.deletePollAnswer
            : deletePollAnswer // ignore: cast_nullable_to_non_nullable
                  as DeletePollAnswerRequestPayload?,
        deletePollOption: freezed == deletePollOption
            ? _self.deletePollOption
            : deletePollOption // ignore: cast_nullable_to_non_nullable
                  as DeletePollOptionRequestPayload?,
        deleteReaction: freezed == deleteReaction
            ? _self.deleteReaction
            : deleteReaction // ignore: cast_nullable_to_non_nullable
                  as DeleteReactionRequestPayload?,
        deleteUser: freezed == deleteUser
            ? _self.deleteUser
            : deleteUser // ignore: cast_nullable_to_non_nullable
                  as DeleteUserRequestPayload?,
        deleteUserMessages: freezed == deleteUserMessages
            ? _self.deleteUserMessages
            : deleteUserMessages // ignore: cast_nullable_to_non_nullable
                  as DeleteUserMessagesRequestPayload?,
        escalate: freezed == escalate
            ? _self.escalate
            : escalate // ignore: cast_nullable_to_non_nullable
                  as EscalatePayload?,
        flag: freezed == flag
            ? _self.flag
            : flag // ignore: cast_nullable_to_non_nullable
                  as FlagRequest?,
        itemId: freezed == itemId
            ? _self.itemId
            : itemId // ignore: cast_nullable_to_non_nullable
                  as String?,
        markReviewed: freezed == markReviewed
            ? _self.markReviewed
            : markReviewed // ignore: cast_nullable_to_non_nullable
                  as MarkReviewedRequestPayload?,
        rejectAppeal: freezed == rejectAppeal
            ? _self.rejectAppeal
            : rejectAppeal // ignore: cast_nullable_to_non_nullable
                  as RejectAppealRequestPayload?,
        restore: freezed == restore
            ? _self.restore
            : restore // ignore: cast_nullable_to_non_nullable
                  as RestoreActionRequestPayload?,
        shadowBlock: freezed == shadowBlock
            ? _self.shadowBlock
            : shadowBlock // ignore: cast_nullable_to_non_nullable
                  as ShadowBlockActionRequestPayload?,
        unban: freezed == unban
            ? _self.unban
            : unban // ignore: cast_nullable_to_non_nullable
                  as UnbanActionRequestPayload?,
        unblock: freezed == unblock
            ? _self.unblock
            : unblock // ignore: cast_nullable_to_non_nullable
                  as UnblockActionRequestPayload?,
      ),
    );
  }
}
