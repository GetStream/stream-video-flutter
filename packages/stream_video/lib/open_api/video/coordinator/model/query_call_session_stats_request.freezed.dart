// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_session_stats_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallSessionStatsRequest {
  /// Create a copy of QueryCallSessionStatsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallSessionStatsRequestCopyWith<QueryCallSessionStatsRequest>
  get copyWith =>
      _$QueryCallSessionStatsRequestCopyWithImpl<QueryCallSessionStatsRequest>(
        this as QueryCallSessionStatsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallSessionStatsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallSessionStatsRequest &&
            const DeepCollectionEquality().equals(
              other.filterConditions,
              _this.filterConditions,
            ) &&
            (identical(other.limit, _this.limit) ||
                other.limit == _this.limit) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            const DeepCollectionEquality().equals(other.sort, _this.sort));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallSessionStatsRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.filterConditions),
      _this.limit,
      _this.next,
      _this.prev,
      const DeepCollectionEquality().hash(_this.sort),
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallSessionStatsRequest;
    return 'QueryCallSessionStatsRequest(filterConditions: ${_this.filterConditions}, limit: ${_this.limit}, next: ${_this.next}, prev: ${_this.prev}, sort: ${_this.sort})';
  }
}

/// @nodoc
abstract mixin class $QueryCallSessionStatsRequestCopyWith<$Res> {
  factory $QueryCallSessionStatsRequestCopyWith(
    QueryCallSessionStatsRequest value,
    $Res Function(QueryCallSessionStatsRequest) _then,
  ) = _$QueryCallSessionStatsRequestCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? filterConditions,
    int? limit,
    String? next,
    String? prev,
    List<SortParamRequest>? sort,
  });
}

/// @nodoc
class _$QueryCallSessionStatsRequestCopyWithImpl<$Res>
    implements $QueryCallSessionStatsRequestCopyWith<$Res> {
  _$QueryCallSessionStatsRequestCopyWithImpl(this._self, this._then);

  final QueryCallSessionStatsRequest _self;
  final $Res Function(QueryCallSessionStatsRequest) _then;

  /// Create a copy of QueryCallSessionStatsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filterConditions = freezed,
    Object? limit = freezed,
    Object? next = freezed,
    Object? prev = freezed,
    Object? sort = freezed,
  }) {
    return _then(
      QueryCallSessionStatsRequest(
        filterConditions: freezed == filterConditions
            ? _self.filterConditions
            : filterConditions // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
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
