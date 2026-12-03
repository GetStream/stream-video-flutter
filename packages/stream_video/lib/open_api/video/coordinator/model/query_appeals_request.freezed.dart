// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_appeals_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryAppealsRequest {
  /// Create a copy of QueryAppealsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryAppealsRequestCopyWith<QueryAppealsRequest> get copyWith =>
      _$QueryAppealsRequestCopyWithImpl<QueryAppealsRequest>(
        this as QueryAppealsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryAppealsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryAppealsRequest &&
            const DeepCollectionEquality().equals(other.filter, _this.filter) &&
            (identical(other.includeCount, _this.includeCount) ||
                other.includeCount == _this.includeCount) &&
            (identical(other.limit, _this.limit) ||
                other.limit == _this.limit) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            const DeepCollectionEquality().equals(other.sort, _this.sort));
  }

  @override
  int get hashCode {
    final _this = this as QueryAppealsRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.filter),
      _this.includeCount,
      _this.limit,
      _this.next,
      _this.prev,
      const DeepCollectionEquality().hash(_this.sort),
    );
  }

  @override
  String toString() {
    final _this = this as QueryAppealsRequest;
    return 'QueryAppealsRequest(filter: ${_this.filter}, includeCount: ${_this.includeCount}, limit: ${_this.limit}, next: ${_this.next}, prev: ${_this.prev}, sort: ${_this.sort})';
  }
}

/// @nodoc
abstract mixin class $QueryAppealsRequestCopyWith<$Res> {
  factory $QueryAppealsRequestCopyWith(
    QueryAppealsRequest value,
    $Res Function(QueryAppealsRequest) _then,
  ) = _$QueryAppealsRequestCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? filter,
    bool? includeCount,
    int? limit,
    String? next,
    String? prev,
    List<SortParamRequest>? sort,
  });
}

/// @nodoc
class _$QueryAppealsRequestCopyWithImpl<$Res>
    implements $QueryAppealsRequestCopyWith<$Res> {
  _$QueryAppealsRequestCopyWithImpl(this._self, this._then);

  final QueryAppealsRequest _self;
  final $Res Function(QueryAppealsRequest) _then;

  /// Create a copy of QueryAppealsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filter = freezed,
    Object? includeCount = freezed,
    Object? limit = freezed,
    Object? next = freezed,
    Object? prev = freezed,
    Object? sort = freezed,
  }) {
    return _then(
      QueryAppealsRequest(
        filter: freezed == filter
            ? _self.filter
            : filter // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        includeCount: freezed == includeCount
            ? _self.includeCount
            : includeCount // ignore: cast_nullable_to_non_nullable
                  as bool?,
        limit: freezed == limit
            ? _self.limit
            : limit // ignore: cast_nullable_to_non_nullable
                  as int?,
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
      ),
    );
  }
}
