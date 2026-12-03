// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Reaction {
  /// Create a copy of Reaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReactionCopyWith<Reaction> get copyWith =>
      _$ReactionCopyWithImpl<Reaction>(this as Reaction, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Reaction;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Reaction &&
            (identical(other.activityId, _this.activityId) ||
                other.activityId == _this.activityId) &&
            const DeepCollectionEquality().equals(
              other.childrenCounts,
              _this.childrenCounts,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.deletedAt, _this.deletedAt) ||
                other.deletedAt == _this.deletedAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            const DeepCollectionEquality().equals(
              other.latestChildren,
              _this.latestChildren,
            ) &&
            const DeepCollectionEquality().equals(
              other.moderation,
              _this.moderation,
            ) &&
            const DeepCollectionEquality().equals(
              other.ownChildren,
              _this.ownChildren,
            ) &&
            (identical(other.parent, _this.parent) ||
                other.parent == _this.parent) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score) &&
            const DeepCollectionEquality().equals(
              other.targetFeeds,
              _this.targetFeeds,
            ) &&
            const DeepCollectionEquality().equals(
              other.targetFeedsExtraData,
              _this.targetFeedsExtraData,
            ) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as Reaction;
    return Object.hash(
      runtimeType,
      _this.activityId,
      const DeepCollectionEquality().hash(_this.childrenCounts),
      _this.createdAt,
      const DeepCollectionEquality().hash(_this.data),
      _this.deletedAt,
      _this.id,
      _this.kind,
      const DeepCollectionEquality().hash(_this.latestChildren),
      const DeepCollectionEquality().hash(_this.moderation),
      const DeepCollectionEquality().hash(_this.ownChildren),
      _this.parent,
      _this.score,
      const DeepCollectionEquality().hash(_this.targetFeeds),
      const DeepCollectionEquality().hash(_this.targetFeedsExtraData),
      _this.updatedAt,
      _this.user,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as Reaction;
    return 'Reaction(activityId: ${_this.activityId}, childrenCounts: ${_this.childrenCounts}, createdAt: ${_this.createdAt}, data: ${_this.data}, deletedAt: ${_this.deletedAt}, id: ${_this.id}, kind: ${_this.kind}, latestChildren: ${_this.latestChildren}, moderation: ${_this.moderation}, ownChildren: ${_this.ownChildren}, parent: ${_this.parent}, score: ${_this.score}, targetFeeds: ${_this.targetFeeds}, targetFeedsExtraData: ${_this.targetFeedsExtraData}, updatedAt: ${_this.updatedAt}, user: ${_this.user}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $ReactionCopyWith<$Res> {
  factory $ReactionCopyWith(Reaction value, $Res Function(Reaction) _then) =
      _$ReactionCopyWithImpl;
  @useResult
  $Res call({
    String activityId,
    Map<String, Object?>? childrenCounts,
    DateTime createdAt,
    Map<String, Object?>? data,
    DateTime? deletedAt,
    String? id,
    String kind,
    Map<String, List<Reaction>>? latestChildren,
    Map<String, Object?>? moderation,
    Map<String, List<Reaction>>? ownChildren,
    String? parent,
    double? score,
    List<String>? targetFeeds,
    Map<String, Object?>? targetFeedsExtraData,
    DateTime updatedAt,
    User? user,
    String userId,
  });
}

/// @nodoc
class _$ReactionCopyWithImpl<$Res> implements $ReactionCopyWith<$Res> {
  _$ReactionCopyWithImpl(this._self, this._then);

  final Reaction _self;
  final $Res Function(Reaction) _then;

  /// Create a copy of Reaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? activityId = null,
    Object? childrenCounts = freezed,
    Object? createdAt = null,
    Object? data = freezed,
    Object? deletedAt = freezed,
    Object? id = freezed,
    Object? kind = null,
    Object? latestChildren = freezed,
    Object? moderation = freezed,
    Object? ownChildren = freezed,
    Object? parent = freezed,
    Object? score = freezed,
    Object? targetFeeds = freezed,
    Object? targetFeedsExtraData = freezed,
    Object? updatedAt = null,
    Object? user = freezed,
    Object? userId = null,
  }) {
    return _then(
      Reaction(
        activityId: null == activityId
            ? _self.activityId
            : activityId // ignore: cast_nullable_to_non_nullable
                  as String,
        childrenCounts: freezed == childrenCounts
            ? _self.childrenCounts
            : childrenCounts // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        data: freezed == data
            ? _self.data
            : data // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        deletedAt: freezed == deletedAt
            ? _self.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        kind: null == kind
            ? _self.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as String,
        latestChildren: freezed == latestChildren
            ? _self.latestChildren
            : latestChildren // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<Reaction>>?,
        moderation: freezed == moderation
            ? _self.moderation
            : moderation // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        ownChildren: freezed == ownChildren
            ? _self.ownChildren
            : ownChildren // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<Reaction>>?,
        parent: freezed == parent
            ? _self.parent
            : parent // ignore: cast_nullable_to_non_nullable
                  as String?,
        score: freezed == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double?,
        targetFeeds: freezed == targetFeeds
            ? _self.targetFeeds
            : targetFeeds // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        targetFeedsExtraData: freezed == targetFeedsExtraData
            ? _self.targetFeedsExtraData
            : targetFeedsExtraData // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as User?,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
