// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appeal_item_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppealItemResponse {
  /// Create a copy of AppealItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AppealItemResponseCopyWith<AppealItemResponse> get copyWith =>
      _$AppealItemResponseCopyWithImpl<AppealItemResponse>(
        this as AppealItemResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as AppealItemResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppealItemResponse &&
            const DeepCollectionEquality().equals(
              other.actions,
              _this.actions,
            ) &&
            (identical(other.aiTextSeverity, _this.aiTextSeverity) ||
                other.aiTextSeverity == _this.aiTextSeverity) &&
            (identical(other.appealReason, _this.appealReason) ||
                other.appealReason == _this.appealReason) &&
            (identical(
                  other.appealReasonLanguage,
                  _this.appealReasonLanguage,
                ) ||
                other.appealReasonLanguage == _this.appealReasonLanguage) &&
            const DeepCollectionEquality().equals(
              other.attachments,
              _this.attachments,
            ) &&
            (identical(other.channelCid, _this.channelCid) ||
                other.channelCid == _this.channelCid) &&
            (identical(other.configKey, _this.configKey) ||
                other.configKey == _this.configKey) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.decisionReason, _this.decisionReason) ||
                other.decisionReason == _this.decisionReason) &&
            (identical(other.entityContent, _this.entityContent) ||
                other.entityContent == _this.entityContent) &&
            (identical(other.entityId, _this.entityId) ||
                other.entityId == _this.entityId) &&
            (identical(other.entityType, _this.entityType) ||
                other.entityType == _this.entityType) &&
            const DeepCollectionEquality().equals(
              other.flagLabels,
              _this.flagLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.flagTypes,
              _this.flagTypes,
            ) &&
            const DeepCollectionEquality().equals(other.flags, _this.flags) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ) &&
            (identical(other.moderationAction, _this.moderationAction) ||
                other.moderationAction == _this.moderationAction) &&
            (identical(
                  other.originalModerationAction,
                  _this.originalModerationAction,
                ) ||
                other.originalModerationAction ==
                    _this.originalModerationAction) &&
            (identical(other.recommendedAction, _this.recommendedAction) ||
                other.recommendedAction == _this.recommendedAction) &&
            (identical(other.reviewQueueItemId, _this.reviewQueueItemId) ||
                other.reviewQueueItemId == _this.reviewQueueItemId) &&
            (identical(other.severity, _this.severity) ||
                other.severity == _this.severity) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user));
  }

  @override
  int get hashCode {
    final _this = this as AppealItemResponse;
    return Object.hashAll([
      runtimeType,
      const DeepCollectionEquality().hash(_this.actions),
      _this.aiTextSeverity,
      _this.appealReason,
      _this.appealReasonLanguage,
      const DeepCollectionEquality().hash(_this.attachments),
      _this.channelCid,
      _this.configKey,
      _this.createdAt,
      _this.decisionReason,
      _this.entityContent,
      _this.entityId,
      _this.entityType,
      const DeepCollectionEquality().hash(_this.flagLabels),
      const DeepCollectionEquality().hash(_this.flagTypes),
      const DeepCollectionEquality().hash(_this.flags),
      _this.id,
      const DeepCollectionEquality().hash(_this.languages),
      _this.moderationAction,
      _this.originalModerationAction,
      _this.recommendedAction,
      _this.reviewQueueItemId,
      _this.severity,
      _this.status,
      _this.updatedAt,
      _this.user,
    ]);
  }

  @override
  String toString() {
    final _this = this as AppealItemResponse;
    return 'AppealItemResponse(actions: ${_this.actions}, aiTextSeverity: ${_this.aiTextSeverity}, appealReason: ${_this.appealReason}, appealReasonLanguage: ${_this.appealReasonLanguage}, attachments: ${_this.attachments}, channelCid: ${_this.channelCid}, configKey: ${_this.configKey}, createdAt: ${_this.createdAt}, decisionReason: ${_this.decisionReason}, entityContent: ${_this.entityContent}, entityId: ${_this.entityId}, entityType: ${_this.entityType}, flagLabels: ${_this.flagLabels}, flagTypes: ${_this.flagTypes}, flags: ${_this.flags}, id: ${_this.id}, languages: ${_this.languages}, moderationAction: ${_this.moderationAction}, originalModerationAction: ${_this.originalModerationAction}, recommendedAction: ${_this.recommendedAction}, reviewQueueItemId: ${_this.reviewQueueItemId}, severity: ${_this.severity}, status: ${_this.status}, updatedAt: ${_this.updatedAt}, user: ${_this.user})';
  }
}

/// @nodoc
abstract mixin class $AppealItemResponseCopyWith<$Res> {
  factory $AppealItemResponseCopyWith(
    AppealItemResponse value,
    $Res Function(AppealItemResponse) _then,
  ) = _$AppealItemResponseCopyWithImpl;
  @useResult
  $Res call({
    List<ActionLogResponse>? actions,
    String? aiTextSeverity,
    String appealReason,
    String? appealReasonLanguage,
    List<String>? attachments,
    String? channelCid,
    String? configKey,
    DateTime createdAt,
    String? decisionReason,
    ModerationPayload? entityContent,
    String entityId,
    String entityType,
    List<String>? flagLabels,
    List<String>? flagTypes,
    List<ModerationFlagResponse>? flags,
    String id,
    List<String>? languages,
    ActionLogResponse? moderationAction,
    ActionLogResponse? originalModerationAction,
    String? recommendedAction,
    String? reviewQueueItemId,
    int? severity,
    String status,
    DateTime updatedAt,
    UserResponse? user,
  });
}

/// @nodoc
class _$AppealItemResponseCopyWithImpl<$Res>
    implements $AppealItemResponseCopyWith<$Res> {
  _$AppealItemResponseCopyWithImpl(this._self, this._then);

  final AppealItemResponse _self;
  final $Res Function(AppealItemResponse) _then;

  /// Create a copy of AppealItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? actions = freezed,
    Object? aiTextSeverity = freezed,
    Object? appealReason = null,
    Object? appealReasonLanguage = freezed,
    Object? attachments = freezed,
    Object? channelCid = freezed,
    Object? configKey = freezed,
    Object? createdAt = null,
    Object? decisionReason = freezed,
    Object? entityContent = freezed,
    Object? entityId = null,
    Object? entityType = null,
    Object? flagLabels = freezed,
    Object? flagTypes = freezed,
    Object? flags = freezed,
    Object? id = null,
    Object? languages = freezed,
    Object? moderationAction = freezed,
    Object? originalModerationAction = freezed,
    Object? recommendedAction = freezed,
    Object? reviewQueueItemId = freezed,
    Object? severity = freezed,
    Object? status = null,
    Object? updatedAt = null,
    Object? user = freezed,
  }) {
    return _then(
      AppealItemResponse(
        actions: freezed == actions
            ? _self.actions
            : actions // ignore: cast_nullable_to_non_nullable
                  as List<ActionLogResponse>?,
        aiTextSeverity: freezed == aiTextSeverity
            ? _self.aiTextSeverity
            : aiTextSeverity // ignore: cast_nullable_to_non_nullable
                  as String?,
        appealReason: null == appealReason
            ? _self.appealReason
            : appealReason // ignore: cast_nullable_to_non_nullable
                  as String,
        appealReasonLanguage: freezed == appealReasonLanguage
            ? _self.appealReasonLanguage
            : appealReasonLanguage // ignore: cast_nullable_to_non_nullable
                  as String?,
        attachments: freezed == attachments
            ? _self.attachments
            : attachments // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        channelCid: freezed == channelCid
            ? _self.channelCid
            : channelCid // ignore: cast_nullable_to_non_nullable
                  as String?,
        configKey: freezed == configKey
            ? _self.configKey
            : configKey // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        decisionReason: freezed == decisionReason
            ? _self.decisionReason
            : decisionReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        entityContent: freezed == entityContent
            ? _self.entityContent
            : entityContent // ignore: cast_nullable_to_non_nullable
                  as ModerationPayload?,
        entityId: null == entityId
            ? _self.entityId
            : entityId // ignore: cast_nullable_to_non_nullable
                  as String,
        entityType: null == entityType
            ? _self.entityType
            : entityType // ignore: cast_nullable_to_non_nullable
                  as String,
        flagLabels: freezed == flagLabels
            ? _self.flagLabels
            : flagLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        flagTypes: freezed == flagTypes
            ? _self.flagTypes
            : flagTypes // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        flags: freezed == flags
            ? _self.flags
            : flags // ignore: cast_nullable_to_non_nullable
                  as List<ModerationFlagResponse>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        languages: freezed == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        moderationAction: freezed == moderationAction
            ? _self.moderationAction
            : moderationAction // ignore: cast_nullable_to_non_nullable
                  as ActionLogResponse?,
        originalModerationAction: freezed == originalModerationAction
            ? _self.originalModerationAction
            : originalModerationAction // ignore: cast_nullable_to_non_nullable
                  as ActionLogResponse?,
        recommendedAction: freezed == recommendedAction
            ? _self.recommendedAction
            : recommendedAction // ignore: cast_nullable_to_non_nullable
                  as String?,
        reviewQueueItemId: freezed == reviewQueueItemId
            ? _self.reviewQueueItemId
            : reviewQueueItemId // ignore: cast_nullable_to_non_nullable
                  as String?,
        severity: freezed == severity
            ? _self.severity
            : severity // ignore: cast_nullable_to_non_nullable
                  as int?,
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
      ),
    );
  }
}
