// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'action_log_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActionLogResponse {
  /// Create a copy of ActionLogResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ActionLogResponseCopyWith<ActionLogResponse> get copyWith =>
      _$ActionLogResponseCopyWithImpl<ActionLogResponse>(
        this as ActionLogResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ActionLogResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ActionLogResponse &&
            (identical(other.agentRecommendation, _this.agentRecommendation) ||
                other.agentRecommendation == _this.agentRecommendation) &&
            const DeepCollectionEquality().equals(
              other.aiProviders,
              _this.aiProviders,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.reporterType, _this.reporterType) ||
                other.reporterType == _this.reporterType) &&
            (identical(other.reviewQueueItem, _this.reviewQueueItem) ||
                other.reviewQueueItem == _this.reviewQueueItem) &&
            (identical(other.targetUser, _this.targetUser) ||
                other.targetUser == _this.targetUser) &&
            (identical(other.targetUserId, _this.targetUserId) ||
                other.targetUserId == _this.targetUserId) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as ActionLogResponse;
    return Object.hash(
      runtimeType,
      _this.agentRecommendation,
      const DeepCollectionEquality().hash(_this.aiProviders),
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.custom),
      _this.id,
      _this.reason,
      _this.reporterType,
      _this.reviewQueueItem,
      _this.targetUser,
      _this.targetUserId,
      _this.type,
      _this.user,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as ActionLogResponse;
    return 'ActionLogResponse(agentRecommendation: ${_this.agentRecommendation}, aiProviders: ${_this.aiProviders}, createdAt: ${_this.createdAt}, custom: ${_this.custom}, id: ${_this.id}, reason: ${_this.reason}, reporterType: ${_this.reporterType}, reviewQueueItem: ${_this.reviewQueueItem}, targetUser: ${_this.targetUser}, targetUserId: ${_this.targetUserId}, type: ${_this.type}, user: ${_this.user}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $ActionLogResponseCopyWith<$Res> {
  factory $ActionLogResponseCopyWith(
    ActionLogResponse value,
    $Res Function(ActionLogResponse) _then,
  ) = _$ActionLogResponseCopyWithImpl;
  @useResult
  $Res call({
    AgentRecommendationResponse? agentRecommendation,
    List<String> aiProviders,
    DateTime createdAt,
    Map<String, Object?> custom,
    String id,
    String reason,
    String reporterType,
    ReviewQueueItemResponse? reviewQueueItem,
    UserResponse? targetUser,
    String targetUserId,
    String type,
    UserResponse? user,
    String userId,
  });
}

/// @nodoc
class _$ActionLogResponseCopyWithImpl<$Res>
    implements $ActionLogResponseCopyWith<$Res> {
  _$ActionLogResponseCopyWithImpl(this._self, this._then);

  final ActionLogResponse _self;
  final $Res Function(ActionLogResponse) _then;

  /// Create a copy of ActionLogResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? agentRecommendation = freezed,
    Object? aiProviders = null,
    Object? createdAt = null,
    Object? custom = null,
    Object? id = null,
    Object? reason = null,
    Object? reporterType = null,
    Object? reviewQueueItem = freezed,
    Object? targetUser = freezed,
    Object? targetUserId = null,
    Object? type = null,
    Object? user = freezed,
    Object? userId = null,
  }) {
    return _then(
      ActionLogResponse(
        agentRecommendation: freezed == agentRecommendation
            ? _self.agentRecommendation
            : agentRecommendation // ignore: cast_nullable_to_non_nullable
                  as AgentRecommendationResponse?,
        aiProviders: null == aiProviders
            ? _self.aiProviders
            : aiProviders // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
        reporterType: null == reporterType
            ? _self.reporterType
            : reporterType // ignore: cast_nullable_to_non_nullable
                  as String,
        reviewQueueItem: freezed == reviewQueueItem
            ? _self.reviewQueueItem
            : reviewQueueItem // ignore: cast_nullable_to_non_nullable
                  as ReviewQueueItemResponse?,
        targetUser: freezed == targetUser
            ? _self.targetUser
            : targetUser // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        targetUserId: null == targetUserId
            ? _self.targetUserId
            : targetUserId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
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
