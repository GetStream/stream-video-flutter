// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_review_queue_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryReviewQueueRequest {
  /// Create a copy of QueryReviewQueueRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryReviewQueueRequestCopyWith<QueryReviewQueueRequest> get copyWith =>
      _$QueryReviewQueueRequestCopyWithImpl<QueryReviewQueueRequest>(
        this as QueryReviewQueueRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryReviewQueueRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryReviewQueueRequest &&
            (identical(
                  other.excludeDefaultActionConfig,
                  _this.excludeDefaultActionConfig,
                ) ||
                other.excludeDefaultActionConfig ==
                    _this.excludeDefaultActionConfig) &&
            const DeepCollectionEquality().equals(other.filter, _this.filter) &&
            (identical(other.limit, _this.limit) ||
                other.limit == _this.limit) &&
            (identical(other.lockCount, _this.lockCount) ||
                other.lockCount == _this.lockCount) &&
            (identical(other.lockDuration, _this.lockDuration) ||
                other.lockDuration == _this.lockDuration) &&
            (identical(other.lockItems, _this.lockItems) ||
                other.lockItems == _this.lockItems) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            const DeepCollectionEquality().equals(other.sort, _this.sort) &&
            (identical(other.statsOnly, _this.statsOnly) ||
                other.statsOnly == _this.statsOnly));
  }

  @override
  int get hashCode {
    final _this = this as QueryReviewQueueRequest;
    return Object.hash(
      runtimeType,
      _this.excludeDefaultActionConfig,
      const DeepCollectionEquality().hash(_this.filter),
      _this.limit,
      _this.lockCount,
      _this.lockDuration,
      _this.lockItems,
      _this.next,
      _this.prev,
      const DeepCollectionEquality().hash(_this.sort),
      _this.statsOnly,
    );
  }

  @override
  String toString() {
    final _this = this as QueryReviewQueueRequest;
    return 'QueryReviewQueueRequest(excludeDefaultActionConfig: ${_this.excludeDefaultActionConfig}, filter: ${_this.filter}, limit: ${_this.limit}, lockCount: ${_this.lockCount}, lockDuration: ${_this.lockDuration}, lockItems: ${_this.lockItems}, next: ${_this.next}, prev: ${_this.prev}, sort: ${_this.sort}, statsOnly: ${_this.statsOnly})';
  }
}

/// @nodoc
abstract mixin class $QueryReviewQueueRequestCopyWith<$Res> {
  factory $QueryReviewQueueRequestCopyWith(
    QueryReviewQueueRequest value,
    $Res Function(QueryReviewQueueRequest) _then,
  ) = _$QueryReviewQueueRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? excludeDefaultActionConfig,
    Map<String, Object?>? filter,
    int? limit,
    int? lockCount,
    int? lockDuration,
    bool? lockItems,
    String? next,
    String? prev,
    List<SortParamRequest>? sort,
    bool? statsOnly,
  });
}

/// @nodoc
class _$QueryReviewQueueRequestCopyWithImpl<$Res>
    implements $QueryReviewQueueRequestCopyWith<$Res> {
  _$QueryReviewQueueRequestCopyWithImpl(this._self, this._then);

  final QueryReviewQueueRequest _self;
  final $Res Function(QueryReviewQueueRequest) _then;

  /// Create a copy of QueryReviewQueueRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? excludeDefaultActionConfig = freezed,
    Object? filter = freezed,
    Object? limit = freezed,
    Object? lockCount = freezed,
    Object? lockDuration = freezed,
    Object? lockItems = freezed,
    Object? next = freezed,
    Object? prev = freezed,
    Object? sort = freezed,
    Object? statsOnly = freezed,
  }) {
    return _then(
      QueryReviewQueueRequest(
        excludeDefaultActionConfig: freezed == excludeDefaultActionConfig
            ? _self.excludeDefaultActionConfig
            : excludeDefaultActionConfig // ignore: cast_nullable_to_non_nullable
                  as bool?,
        filter: freezed == filter
            ? _self.filter
            : filter // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        limit: freezed == limit
            ? _self.limit
            : limit // ignore: cast_nullable_to_non_nullable
                  as int?,
        lockCount: freezed == lockCount
            ? _self.lockCount
            : lockCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        lockDuration: freezed == lockDuration
            ? _self.lockDuration
            : lockDuration // ignore: cast_nullable_to_non_nullable
                  as int?,
        lockItems: freezed == lockItems
            ? _self.lockItems
            : lockItems // ignore: cast_nullable_to_non_nullable
                  as bool?,
        next: freezed == next
            ? _self.next
            : next // ignore: cast_nullable_to_non_nullable
                  as String?,
        prev: freezed == prev
            ? _self.prev
            : prev // ignore: cast_nullable_to_non_nullable
                  as String?,
        sort: freezed == sort
            ? _self.sort
            : sort // ignore: cast_nullable_to_non_nullable
                  as List<SortParamRequest>?,
        statsOnly: freezed == statsOnly
            ? _self.statsOnly
            : statsOnly // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
