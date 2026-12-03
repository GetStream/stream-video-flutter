// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_queue_item_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReviewQueueItemResponse {
  /// Create a copy of ReviewQueueItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReviewQueueItemResponseCopyWith<ReviewQueueItemResponse> get copyWith =>
      _$ReviewQueueItemResponseCopyWithImpl<ReviewQueueItemResponse>(
        this as ReviewQueueItemResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ReviewQueueItemResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReviewQueueItemResponse &&
            const DeepCollectionEquality().equals(
              other.actions,
              _this.actions,
            ) &&
            (identical(other.activity, _this.activity) ||
                other.activity == _this.activity) &&
            (identical(other.agentReview, _this.agentReview) ||
                other.agentReview == _this.agentReview) &&
            (identical(other.aiTextSeverity, _this.aiTextSeverity) ||
                other.aiTextSeverity == _this.aiTextSeverity) &&
            (identical(other.appeal, _this.appeal) ||
                other.appeal == _this.appeal) &&
            (identical(other.assignedTo, _this.assignedTo) ||
                other.assignedTo == _this.assignedTo) &&
            const DeepCollectionEquality().equals(other.bans, _this.bans) &&
            (identical(other.call, _this.call) || other.call == _this.call) &&
            (identical(other.completedAt, _this.completedAt) ||
                other.completedAt == _this.completedAt) &&
            (identical(other.confidenceScore, _this.confidenceScore) ||
                other.confidenceScore == _this.confidenceScore) &&
            (identical(other.configKey, _this.configKey) ||
                other.configKey == _this.configKey) &&
            (identical(other.countryCode, _this.countryCode) ||
                other.countryCode == _this.countryCode) &&
            const DeepCollectionEquality().equals(
              other.countryCodes,
              _this.countryCodes,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.entityCreator, _this.entityCreator) ||
                other.entityCreator == _this.entityCreator) &&
            (identical(other.entityCreatorId, _this.entityCreatorId) ||
                other.entityCreatorId == _this.entityCreatorId) &&
            (identical(other.entityId, _this.entityId) ||
                other.entityId == _this.entityId) &&
            (identical(other.entityType, _this.entityType) ||
                other.entityType == _this.entityType) &&
            (identical(other.escalated, _this.escalated) ||
                other.escalated == _this.escalated) &&
            (identical(other.escalatedAt, _this.escalatedAt) ||
                other.escalatedAt == _this.escalatedAt) &&
            (identical(other.escalatedBy, _this.escalatedBy) ||
                other.escalatedBy == _this.escalatedBy) &&
            (identical(other.escalationMetadata, _this.escalationMetadata) ||
                other.escalationMetadata == _this.escalationMetadata) &&
            const DeepCollectionEquality().equals(
              other.falsePositiveFlags,
              _this.falsePositiveFlags,
            ) &&
            (identical(other.feedsV2Activity, _this.feedsV2Activity) ||
                other.feedsV2Activity == _this.feedsV2Activity) &&
            (identical(other.feedsV2Reaction, _this.feedsV2Reaction) ||
                other.feedsV2Reaction == _this.feedsV2Reaction) &&
            (identical(other.feedsV3Activity, _this.feedsV3Activity) ||
                other.feedsV3Activity == _this.feedsV3Activity) &&
            (identical(other.feedsV3Comment, _this.feedsV3Comment) ||
                other.feedsV3Comment == _this.feedsV3Comment) &&
            const DeepCollectionEquality().equals(other.flags, _this.flags) &&
            (identical(other.flagsCount, _this.flagsCount) ||
                other.flagsCount == _this.flagsCount) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ) &&
            (identical(
                  other.latestModeratorAction,
                  _this.latestModeratorAction,
                ) ||
                other.latestModeratorAction == _this.latestModeratorAction) &&
            (identical(other.mediaDisplay, _this.mediaDisplay) ||
                other.mediaDisplay == _this.mediaDisplay) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            (identical(other.moderationPayload, _this.moderationPayload) ||
                other.moderationPayload == _this.moderationPayload) &&
            (identical(other.poll, _this.poll) || other.poll == _this.poll) &&
            (identical(other.reaction, _this.reaction) ||
                other.reaction == _this.reaction) &&
            (identical(other.recommendedAction, _this.recommendedAction) ||
                other.recommendedAction == _this.recommendedAction) &&
            (identical(other.reviewedAt, _this.reviewedAt) ||
                other.reviewedAt == _this.reviewedAt) &&
            (identical(other.reviewedBy, _this.reviewedBy) ||
                other.reviewedBy == _this.reviewedBy) &&
            (identical(other.severity, _this.severity) ||
                other.severity == _this.severity) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            const DeepCollectionEquality().equals(other.teams, _this.teams) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as ReviewQueueItemResponse;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.actions),
      _this.activity,
      _this.agentReview,
      _this.aiTextSeverity,
      _this.appeal,
      _this.assignedTo,
      const DeepCollectionEquality().hash(_this.bans),
      _this.call,
      _this.completedAt,
      _this.confidenceScore,
      _this.configKey,
      _this.countryCode,
      const DeepCollectionEquality().hash(_this.countryCodes),
      _this.createdAt,
      _this.entityCreator,
      _this.entityCreatorId,
      _this.entityId,
      _this.entityType,
      _this.escalated,
      _this.escalatedAt,
      _this.escalatedBy,
      _this.escalationMetadata,
      const DeepCollectionEquality().hash(_this.falsePositiveFlags),
      _this.feedsV2Activity,
      _this.feedsV2Reaction,
      _this.feedsV3Activity,
      _this.feedsV3Comment,
      const DeepCollectionEquality().hash(_this.flags),
      _this.flagsCount,
      _this.id,
      const DeepCollectionEquality().hash(_this.languages),
      _this.latestModeratorAction,
      _this.mediaDisplay,
      _this.message,
      _this.moderationPayload,
      _this.poll,
      _this.reaction,
      _this.recommendedAction,
      _this.reviewedAt,
      _this.reviewedBy,
      _this.severity,
      _this.status,
      const DeepCollectionEquality().hash(_this.teams),
      _this.updatedAt,
    ]);
  }

  @override
  String toString() {
    final _this = this as ReviewQueueItemResponse;
    return 'ReviewQueueItemResponse(actions: ${_this.actions}, activity: ${_this.activity}, agentReview: ${_this.agentReview}, aiTextSeverity: ${_this.aiTextSeverity}, appeal: ${_this.appeal}, assignedTo: ${_this.assignedTo}, bans: ${_this.bans}, call: ${_this.call}, completedAt: ${_this.completedAt}, confidenceScore: ${_this.confidenceScore}, configKey: ${_this.configKey}, countryCode: ${_this.countryCode}, countryCodes: ${_this.countryCodes}, createdAt: ${_this.createdAt}, entityCreator: ${_this.entityCreator}, entityCreatorId: ${_this.entityCreatorId}, entityId: ${_this.entityId}, entityType: ${_this.entityType}, escalated: ${_this.escalated}, escalatedAt: ${_this.escalatedAt}, escalatedBy: ${_this.escalatedBy}, escalationMetadata: ${_this.escalationMetadata}, falsePositiveFlags: ${_this.falsePositiveFlags}, feedsV2Activity: ${_this.feedsV2Activity}, feedsV2Reaction: ${_this.feedsV2Reaction}, feedsV3Activity: ${_this.feedsV3Activity}, feedsV3Comment: ${_this.feedsV3Comment}, flags: ${_this.flags}, flagsCount: ${_this.flagsCount}, id: ${_this.id}, languages: ${_this.languages}, latestModeratorAction: ${_this.latestModeratorAction}, mediaDisplay: ${_this.mediaDisplay}, message: ${_this.message}, moderationPayload: ${_this.moderationPayload}, poll: ${_this.poll}, reaction: ${_this.reaction}, recommendedAction: ${_this.recommendedAction}, reviewedAt: ${_this.reviewedAt}, reviewedBy: ${_this.reviewedBy}, severity: ${_this.severity}, status: ${_this.status}, teams: ${_this.teams}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $ReviewQueueItemResponseCopyWith<$Res> {
  factory $ReviewQueueItemResponseCopyWith(
    ReviewQueueItemResponse value,
    $Res Function(ReviewQueueItemResponse) _then,
  ) = _$ReviewQueueItemResponseCopyWithImpl;
  @useResult
  $Res call({
    List<ActionLogResponse> actions,
    EnrichedActivity? activity,
    AgentReviewSummaryResponse? agentReview,
    String aiTextSeverity,
    AppealItemResponse? appeal,
    UserResponse? assignedTo,
    List<BanInfoResponse> bans,
    ModerationCallResponse? call,
    DateTime? completedAt,
    double? confidenceScore,
    String? configKey,
    String? countryCode,
    List<String>? countryCodes,
    DateTime createdAt,
    EntityCreatorResponse? entityCreator,
    String? entityCreatorId,
    String entityId,
    String entityType,
    bool escalated,
    DateTime? escalatedAt,
    String? escalatedBy,
    EscalationMetadata? escalationMetadata,
    List<String>? falsePositiveFlags,
    EnrichedActivity? feedsV2Activity,
    Reaction? feedsV2Reaction,
    FeedsV3ActivityResponse? feedsV3Activity,
    FeedsV3CommentResponse? feedsV3Comment,
    List<ModerationFlagResponse> flags,
    int flagsCount,
    String id,
    List<String> languages,
    String latestModeratorAction,
    MediaDisplayResponse mediaDisplay,
    ChatMessageResponse? message,
    ModerationPayloadResponse? moderationPayload,
    PollResponseData? poll,
    Reaction? reaction,
    String recommendedAction,
    DateTime? reviewedAt,
    String reviewedBy,
    int severity,
    String status,
    List<String>? teams,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$ReviewQueueItemResponseCopyWithImpl<$Res>
    implements $ReviewQueueItemResponseCopyWith<$Res> {
  _$ReviewQueueItemResponseCopyWithImpl(this._self, this._then);

  final ReviewQueueItemResponse _self;
  final $Res Function(ReviewQueueItemResponse) _then;

  /// Create a copy of ReviewQueueItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? actions = null,
    Object? activity = freezed,
    Object? agentReview = freezed,
    Object? aiTextSeverity = null,
    Object? appeal = freezed,
    Object? assignedTo = freezed,
    Object? bans = null,
    Object? call = freezed,
    Object? completedAt = freezed,
    Object? confidenceScore = freezed,
    Object? configKey = freezed,
    Object? countryCode = freezed,
    Object? countryCodes = freezed,
    Object? createdAt = null,
    Object? entityCreator = freezed,
    Object? entityCreatorId = freezed,
    Object? entityId = null,
    Object? entityType = null,
    Object? escalated = null,
    Object? escalatedAt = freezed,
    Object? escalatedBy = freezed,
    Object? escalationMetadata = freezed,
    Object? falsePositiveFlags = freezed,
    Object? feedsV2Activity = freezed,
    Object? feedsV2Reaction = freezed,
    Object? feedsV3Activity = freezed,
    Object? feedsV3Comment = freezed,
    Object? flags = null,
    Object? flagsCount = null,
    Object? id = null,
    Object? languages = null,
    Object? latestModeratorAction = null,
    Object? mediaDisplay = null,
    Object? message = freezed,
    Object? moderationPayload = freezed,
    Object? poll = freezed,
    Object? reaction = freezed,
    Object? recommendedAction = null,
    Object? reviewedAt = freezed,
    Object? reviewedBy = null,
    Object? severity = null,
    Object? status = null,
    Object? teams = freezed,
    Object? updatedAt = null,
  }) {
    return _then(
      ReviewQueueItemResponse(
        actions: null == actions
            ? _self.actions
            : actions // ignore: cast_nullable_to_non_nullable
                  as List<ActionLogResponse>,
        activity: freezed == activity
            ? _self.activity
            : activity // ignore: cast_nullable_to_non_nullable
                  as EnrichedActivity?,
        agentReview: freezed == agentReview
            ? _self.agentReview
            : agentReview // ignore: cast_nullable_to_non_nullable
                  as AgentReviewSummaryResponse?,
        aiTextSeverity: null == aiTextSeverity
            ? _self.aiTextSeverity
            : aiTextSeverity // ignore: cast_nullable_to_non_nullable
                  as String,
        appeal: freezed == appeal
            ? _self.appeal
            : appeal // ignore: cast_nullable_to_non_nullable
                  as AppealItemResponse?,
        assignedTo: freezed == assignedTo
            ? _self.assignedTo
            : assignedTo // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        bans: null == bans
            ? _self.bans
            : bans // ignore: cast_nullable_to_non_nullable
                  as List<BanInfoResponse>,
        call: freezed == call
            ? _self.call
            : call // ignore: cast_nullable_to_non_nullable
                  as ModerationCallResponse?,
        completedAt: freezed == completedAt
            ? _self.completedAt
            : completedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        confidenceScore: freezed == confidenceScore
            ? _self.confidenceScore
            : confidenceScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        configKey: freezed == configKey
            ? _self.configKey
            : configKey // ignore: cast_nullable_to_non_nullable
                  as String?,
        countryCode: freezed == countryCode
            ? _self.countryCode
            : countryCode // ignore: cast_nullable_to_non_nullable
                  as String?,
        countryCodes: freezed == countryCodes
            ? _self.countryCodes
            : countryCodes // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        entityCreator: freezed == entityCreator
            ? _self.entityCreator
            : entityCreator // ignore: cast_nullable_to_non_nullable
                  as EntityCreatorResponse?,
        entityCreatorId: freezed == entityCreatorId
            ? _self.entityCreatorId
            : entityCreatorId // ignore: cast_nullable_to_non_nullable
                  as String?,
        entityId: null == entityId
            ? _self.entityId
            : entityId // ignore: cast_nullable_to_non_nullable
                  as String,
        entityType: null == entityType
            ? _self.entityType
            : entityType // ignore: cast_nullable_to_non_nullable
                  as String,
        escalated: null == escalated
            ? _self.escalated
            : escalated // ignore: cast_nullable_to_non_nullable
                  as bool,
        escalatedAt: freezed == escalatedAt
            ? _self.escalatedAt
            : escalatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        escalatedBy: freezed == escalatedBy
            ? _self.escalatedBy
            : escalatedBy // ignore: cast_nullable_to_non_nullable
                  as String?,
        escalationMetadata: freezed == escalationMetadata
            ? _self.escalationMetadata
            : escalationMetadata // ignore: cast_nullable_to_non_nullable
                  as EscalationMetadata?,
        falsePositiveFlags: freezed == falsePositiveFlags
            ? _self.falsePositiveFlags
            : falsePositiveFlags // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        feedsV2Activity: freezed == feedsV2Activity
            ? _self.feedsV2Activity
            : feedsV2Activity // ignore: cast_nullable_to_non_nullable
                  as EnrichedActivity?,
        feedsV2Reaction: freezed == feedsV2Reaction
            ? _self.feedsV2Reaction
            : feedsV2Reaction // ignore: cast_nullable_to_non_nullable
                  as Reaction?,
        feedsV3Activity: freezed == feedsV3Activity
            ? _self.feedsV3Activity
            : feedsV3Activity // ignore: cast_nullable_to_non_nullable
                  as FeedsV3ActivityResponse?,
        feedsV3Comment: freezed == feedsV3Comment
            ? _self.feedsV3Comment
            : feedsV3Comment // ignore: cast_nullable_to_non_nullable
                  as FeedsV3CommentResponse?,
        flags: null == flags
            ? _self.flags
            : flags // ignore: cast_nullable_to_non_nullable
                  as List<ModerationFlagResponse>,
        flagsCount: null == flagsCount
            ? _self.flagsCount
            : flagsCount // ignore: cast_nullable_to_non_nullable
                  as int,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        languages: null == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        latestModeratorAction: null == latestModeratorAction
            ? _self.latestModeratorAction
            : latestModeratorAction // ignore: cast_nullable_to_non_nullable
                  as String,
        mediaDisplay: null == mediaDisplay
            ? _self.mediaDisplay
            : mediaDisplay // ignore: cast_nullable_to_non_nullable
                  as MediaDisplayResponse,
        message: freezed == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as ChatMessageResponse?,
        moderationPayload: freezed == moderationPayload
            ? _self.moderationPayload
            : moderationPayload // ignore: cast_nullable_to_non_nullable
                  as ModerationPayloadResponse?,
        poll: freezed == poll
            ? _self.poll
            : poll // ignore: cast_nullable_to_non_nullable
                  as PollResponseData?,
        reaction: freezed == reaction
            ? _self.reaction
            : reaction // ignore: cast_nullable_to_non_nullable
                  as Reaction?,
        recommendedAction: null == recommendedAction
            ? _self.recommendedAction
            : recommendedAction // ignore: cast_nullable_to_non_nullable
                  as String,
        reviewedAt: freezed == reviewedAt
            ? _self.reviewedAt
            : reviewedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        reviewedBy: null == reviewedBy
            ? _self.reviewedBy
            : reviewedBy // ignore: cast_nullable_to_non_nullable
                  as String,
        severity: null == severity
            ? _self.severity
            : severity // ignore: cast_nullable_to_non_nullable
                  as int,
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        teams: freezed == teams
            ? _self.teams
            : teams // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}
