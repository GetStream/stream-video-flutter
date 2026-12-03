// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_members_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallMembersRequest {
  /// Create a copy of QueryCallMembersRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallMembersRequestCopyWith<QueryCallMembersRequest> get copyWith =>
      _$QueryCallMembersRequestCopyWithImpl<QueryCallMembersRequest>(
        this as QueryCallMembersRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallMembersRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallMembersRequest &&
            const DeepCollectionEquality().equals(
              other.filterConditions,
              _this.filterConditions,
            ) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.limit, _this.limit) ||
                other.limit == _this.limit) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            const DeepCollectionEquality().equals(other.sort, _this.sort) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallMembersRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.filterConditions),
      _this.id,
      _this.limit,
      _this.next,
      _this.prev,
      const DeepCollectionEquality().hash(_this.sort),
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallMembersRequest;
    return 'QueryCallMembersRequest(filterConditions: ${_this.filterConditions}, id: ${_this.id}, limit: ${_this.limit}, next: ${_this.next}, prev: ${_this.prev}, sort: ${_this.sort}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $QueryCallMembersRequestCopyWith<$Res> {
  factory $QueryCallMembersRequestCopyWith(
    QueryCallMembersRequest value,
    $Res Function(QueryCallMembersRequest) _then,
  ) = _$QueryCallMembersRequestCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? filterConditions,
    String id,
    int? limit,
    String? next,
    String? prev,
    List<SortParamRequest>? sort,
    String type,
  });
}

/// @nodoc
class _$QueryCallMembersRequestCopyWithImpl<$Res>
    implements $QueryCallMembersRequestCopyWith<$Res> {
  _$QueryCallMembersRequestCopyWithImpl(this._self, this._then);

  final QueryCallMembersRequest _self;
  final $Res Function(QueryCallMembersRequest) _then;

  /// Create a copy of QueryCallMembersRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filterConditions = freezed,
    Object? id = null,
    Object? limit = freezed,
    Object? next = freezed,
    Object? prev = freezed,
    Object? sort = freezed,
    Object? type = null,
  }) {
    return _then(
      QueryCallMembersRequest(
        filterConditions: freezed == filterConditions
            ? _self.filterConditions
            : filterConditions // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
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
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
