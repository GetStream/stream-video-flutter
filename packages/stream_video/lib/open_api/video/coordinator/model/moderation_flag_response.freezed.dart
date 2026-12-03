// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation_flag_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModerationFlagResponse {
  /// Create a copy of ModerationFlagResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModerationFlagResponseCopyWith<ModerationFlagResponse> get copyWith =>
      _$ModerationFlagResponseCopyWithImpl<ModerationFlagResponse>(
        this as ModerationFlagResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ModerationFlagResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModerationFlagResponse &&
            (identical(other.contentPublishedAt, _this.contentPublishedAt) ||
                other.contentPublishedAt == _this.contentPublishedAt) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.entityCreatorId, _this.entityCreatorId) ||
                other.entityCreatorId == _this.entityCreatorId) &&
            (identical(other.entityId, _this.entityId) ||
                other.entityId == _this.entityId) &&
            (identical(other.entityType, _this.entityType) ||
                other.entityType == _this.entityType) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(other.labels, _this.labels) &&
            (identical(other.moderationPayload, _this.moderationPayload) ||
                other.moderationPayload == _this.moderationPayload) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            const DeepCollectionEquality().equals(other.result, _this.result) &&
            (identical(other.reviewQueueItem, _this.reviewQueueItem) ||
                other.reviewQueueItem == _this.reviewQueueItem) &&
            (identical(other.reviewQueueItemId, _this.reviewQueueItemId) ||
                other.reviewQueueItemId == _this.reviewQueueItemId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as ModerationFlagResponse;
    return Object.hash(
      runtimeType,
      _this.contentPublishedAt,
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.entityCreatorId,
      _this.entityId,
      _this.entityType,
      _this.id,
      const DeepCollectionEquality().hash(_this.labels),
      _this.moderationPayload,
      _this.reason,
      const DeepCollectionEquality().hash(_this.result),
      _this.reviewQueueItem,
      _this.reviewQueueItemId,
      _this.type,
      _this.updatedAt,
      _this.user,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as ModerationFlagResponse;
    return 'ModerationFlagResponse(contentPublishedAt: ${_this.contentPublishedAt}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, entityCreatorId: ${_this.entityCreatorId}, entityId: ${_this.entityId}, entityType: ${_this.entityType}, id: ${_this.id}, labels: ${_this.labels}, moderationPayload: ${_this.moderationPayload}, reason: ${_this.reason}, result: ${_this.result}, reviewQueueItem: ${_this.reviewQueueItem}, reviewQueueItemId: ${_this.reviewQueueItemId}, type: ${_this.type}, updatedAt: ${_this.updatedAt}, user: ${_this.user}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $ModerationFlagResponseCopyWith<$Res> {
  factory $ModerationFlagResponseCopyWith(
    ModerationFlagResponse value,
    $Res Function(ModerationFlagResponse) _then,
  ) = _$ModerationFlagResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime? contentPublishedAt,
    DateTime createdAt,
    Map<String, Object?>? custom,
    String? entityCreatorId,
    String entityId,
    String entityType,
    String? id,
    List<String>? labels,
    ModerationPayloadResponse? moderationPayload,
    String? reason,
    List<Map<String, Object?>> result,
    ReviewQueueItemResponse? reviewQueueItem,
    String? reviewQueueItemId,
    String type,
    DateTime updatedAt,
    UserResponse? user,
    String userId,
  });
}

/// @nodoc
class _$ModerationFlagResponseCopyWithImpl<$Res>
    implements $ModerationFlagResponseCopyWith<$Res> {
  _$ModerationFlagResponseCopyWithImpl(this._self, this._then);

  final ModerationFlagResponse _self;
  final $Res Function(ModerationFlagResponse) _then;

  /// Create a copy of ModerationFlagResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? contentPublishedAt = freezed,
    Object? createdAt = null,
    Object? custom = freezed,
    Object? entityCreatorId = freezed,
    Object? entityId = null,
    Object? entityType = null,
    Object? id = freezed,
    Object? labels = freezed,
    Object? moderationPayload = freezed,
    Object? reason = freezed,
    Object? result = null,
    Object? reviewQueueItem = freezed,
    Object? reviewQueueItemId = freezed,
    Object? type = null,
    Object? updatedAt = null,
    Object? user = freezed,
    Object? userId = null,
  }) {
    return _then(
      ModerationFlagResponse(
        contentPublishedAt: freezed == contentPublishedAt
            ? _self.contentPublishedAt
            : contentPublishedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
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
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        labels: freezed == labels
            ? _self.labels
            : labels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        moderationPayload: freezed == moderationPayload
            ? _self.moderationPayload
            : moderationPayload // ignore: cast_nullable_to_non_nullable
                  as ModerationPayloadResponse?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        result: null == result
            ? _self.result
            : result // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, Object?>>,
        reviewQueueItem: freezed == reviewQueueItem
            ? _self.reviewQueueItem
            : reviewQueueItem // ignore: cast_nullable_to_non_nullable
                  as ReviewQueueItemResponse?,
        reviewQueueItemId: freezed == reviewQueueItemId
            ? _self.reviewQueueItemId
            : reviewQueueItemId // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
