// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feeds_feed_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedsFeedResponse {
  /// Create a copy of FeedsFeedResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedsFeedResponseCopyWith<FeedsFeedResponse> get copyWith =>
      _$FeedsFeedResponseCopyWithImpl<FeedsFeedResponse>(
        this as FeedsFeedResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FeedsFeedResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedsFeedResponse &&
            (identical(other.activityCount, _this.activityCount) ||
                other.activityCount == _this.activityCount) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.feed, _this.feed) || other.feed == _this.feed) &&
            const DeepCollectionEquality().equals(
              other.filterTags,
              _this.filterTags,
            ) &&
            (identical(other.followerCount, _this.followerCount) ||
                other.followerCount == _this.followerCount) &&
            (identical(other.followingCount, _this.followingCount) ||
                other.followingCount == _this.followingCount) &&
            (identical(other.groupId, _this.groupId) ||
                other.groupId == _this.groupId) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.location, _this.location) ||
                other.location == _this.location) &&
            (identical(other.memberCount, _this.memberCount) ||
                other.memberCount == _this.memberCount) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.pinCount, _this.pinCount) ||
                other.pinCount == _this.pinCount) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.visibility, _this.visibility) ||
                other.visibility == _this.visibility));
  }

  @override
  int get hashCode {
    final _this = this as FeedsFeedResponse;
    return Object.hash(
      runtimeType,
      _this.activityCount,
      _this.createdAt,
      _this.createdBy,
      const DeepCollectionEquality().hash(_this.custom),
      _this.deletedAt,
      _this.description,
      _this.feed,
      const DeepCollectionEquality().hash(_this.filterTags),
      _this.followerCount,
      _this.followingCount,
      _this.groupId,
      _this.id,
      _this.location,
      _this.memberCount,
      _this.name,
      _this.pinCount,
      _this.updatedAt,
      _this.visibility,
    );
  }

  @override
  String toString() {
    final _this = this as FeedsFeedResponse;
    return 'FeedsFeedResponse(activityCount: ${_this.activityCount}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, custom: ${_this.custom}, deletedAt: ${_this.deletedAt}, description: ${_this.description}, feed: ${_this.feed}, filterTags: ${_this.filterTags}, followerCount: ${_this.followerCount}, followingCount: ${_this.followingCount}, groupId: ${_this.groupId}, id: ${_this.id}, location: ${_this.location}, memberCount: ${_this.memberCount}, name: ${_this.name}, pinCount: ${_this.pinCount}, updatedAt: ${_this.updatedAt}, visibility: ${_this.visibility})';
  }
}

/// @nodoc
abstract mixin class $FeedsFeedResponseCopyWith<$Res> {
  factory $FeedsFeedResponseCopyWith(
    FeedsFeedResponse value,
    $Res Function(FeedsFeedResponse) _then,
  ) = _$FeedsFeedResponseCopyWithImpl;
  @useResult
  $Res call({
    int activityCount,
    DateTime createdAt,
    UserResponse createdBy,
    Map<String, Object?>? custom,
    DateTime? deletedAt,
    String description,
    String feed,
    List<String>? filterTags,
    int followerCount,
    int followingCount,
    String groupId,
    String id,
    FeedsActivityLocation? location,
    int memberCount,
    String name,
    int pinCount,
    DateTime updatedAt,
    FeedVisibility? visibility,
  });
}

/// @nodoc
class _$FeedsFeedResponseCopyWithImpl<$Res>
    implements $FeedsFeedResponseCopyWith<$Res> {
  _$FeedsFeedResponseCopyWithImpl(this._self, this._then);

  final FeedsFeedResponse _self;
  final $Res Function(FeedsFeedResponse) _then;

  /// Create a copy of FeedsFeedResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? activityCount = null,
    Object? createdAt = null,
    Object? createdBy = null,
    Object? custom = freezed,
    Object? deletedAt = freezed,
    Object? description = null,
    Object? feed = null,
    Object? filterTags = freezed,
    Object? followerCount = null,
    Object? followingCount = null,
    Object? groupId = null,
    Object? id = null,
    Object? location = freezed,
    Object? memberCount = null,
    Object? name = null,
    Object? pinCount = null,
    Object? updatedAt = null,
    Object? visibility = freezed,
  }) {
    return _then(
      FeedsFeedResponse(
        activityCount: null == activityCount
            ? _self.activityCount
            : activityCount // ignore: cast_nullable_to_non_nullable
                  as int,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: null == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponse,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        feed: null == feed
            ? _self.feed
            : feed // ignore: cast_nullable_to_non_nullable
                  as String,
        filterTags: freezed == filterTags
            ? _self.filterTags
            : filterTags // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        followerCount: null == followerCount
            ? _self.followerCount
            : followerCount // ignore: cast_nullable_to_non_nullable
                  as int,
        followingCount: null == followingCount
            ? _self.followingCount
            : followingCount // ignore: cast_nullable_to_non_nullable
                  as int,
        groupId: null == groupId
            ? _self.groupId
            : groupId // ignore: cast_nullable_to_non_nullable
                  as String,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        location: freezed == location
            ? _self.location
            : location // ignore: cast_nullable_to_non_nullable
                  as FeedsActivityLocation?,
        memberCount: null == memberCount
            ? _self.memberCount
            : memberCount // ignore: cast_nullable_to_non_nullable
                  as int,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        pinCount: null == pinCount
            ? _self.pinCount
            : pinCount // ignore: cast_nullable_to_non_nullable
                  as int,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        visibility: freezed == visibility
            ? _self.visibility
            : visibility // ignore: cast_nullable_to_non_nullable
                  as FeedVisibility?,
      ),
    );
  }
}
