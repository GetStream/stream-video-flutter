// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_users_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryUsersPayload {
  /// Create a copy of QueryUsersPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryUsersPayloadCopyWith<QueryUsersPayload> get copyWith =>
      _$QueryUsersPayloadCopyWithImpl<QueryUsersPayload>(
        this as QueryUsersPayload,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryUsersPayload;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryUsersPayload &&
            const DeepCollectionEquality().equals(
              other.filterConditions,
              _this.filterConditions,
            ) &&
            (identical(other.idGt, _this.idGt) || other.idGt == _this.idGt) &&
            (identical(other.idGte, _this.idGte) ||
                other.idGte == _this.idGte) &&
            (identical(other.idLt, _this.idLt) || other.idLt == _this.idLt) &&
            (identical(other.idLte, _this.idLte) ||
                other.idLte == _this.idLte) &&
            (identical(
                  other.includeDeactivatedUsers,
                  _this.includeDeactivatedUsers,
                ) ||
                other.includeDeactivatedUsers ==
                    _this.includeDeactivatedUsers) &&
            (identical(other.limit, _this.limit) ||
                other.limit == _this.limit) &&
            (identical(other.offset, _this.offset) ||
                other.offset == _this.offset) &&
            (identical(other.presence, _this.presence) ||
                other.presence == _this.presence) &&
            const DeepCollectionEquality().equals(other.sort, _this.sort));
  }

  @override
  int get hashCode {
    final _this = this as QueryUsersPayload;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.filterConditions),
      _this.idGt,
      _this.idGte,
      _this.idLt,
      _this.idLte,
      _this.includeDeactivatedUsers,
      _this.limit,
      _this.offset,
      _this.presence,
      const DeepCollectionEquality().hash(_this.sort),
    );
  }

  @override
  String toString() {
    final _this = this as QueryUsersPayload;
    return 'QueryUsersPayload(filterConditions: ${_this.filterConditions}, idGt: ${_this.idGt}, idGte: ${_this.idGte}, idLt: ${_this.idLt}, idLte: ${_this.idLte}, includeDeactivatedUsers: ${_this.includeDeactivatedUsers}, limit: ${_this.limit}, offset: ${_this.offset}, presence: ${_this.presence}, sort: ${_this.sort})';
  }
}

/// @nodoc
abstract mixin class $QueryUsersPayloadCopyWith<$Res> {
  factory $QueryUsersPayloadCopyWith(
    QueryUsersPayload value,
    $Res Function(QueryUsersPayload) _then,
  ) = _$QueryUsersPayloadCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?> filterConditions,
    String? idGt,
    String? idGte,
    String? idLt,
    String? idLte,
    bool? includeDeactivatedUsers,
    int? limit,
    int? offset,
    bool? presence,
    List<SortParamRequest>? sort,
  });
}

/// @nodoc
class _$QueryUsersPayloadCopyWithImpl<$Res>
    implements $QueryUsersPayloadCopyWith<$Res> {
  _$QueryUsersPayloadCopyWithImpl(this._self, this._then);

  final QueryUsersPayload _self;
  final $Res Function(QueryUsersPayload) _then;

  /// Create a copy of QueryUsersPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? filterConditions = null,
    Object? idGt = freezed,
    Object? idGte = freezed,
    Object? idLt = freezed,
    Object? idLte = freezed,
    Object? includeDeactivatedUsers = freezed,
    Object? limit = freezed,
    Object? offset = freezed,
    Object? presence = freezed,
    Object? sort = freezed,
  }) {
    return _then(
      QueryUsersPayload(
        filterConditions: null == filterConditions
            ? _self.filterConditions
            : filterConditions // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        idGt: freezed == idGt
            ? _self.idGt
            : idGt // ignore: cast_nullable_to_non_nullable
                  as String?,
        idGte: freezed == idGte
            ? _self.idGte
            : idGte // ignore: cast_nullable_to_non_nullable
                  as String?,
        idLt: freezed == idLt
            ? _self.idLt
            : idLt // ignore: cast_nullable_to_non_nullable
                  as String?,
        idLte: freezed == idLte
            ? _self.idLte
            : idLte // ignore: cast_nullable_to_non_nullable
                  as String?,
        includeDeactivatedUsers: freezed == includeDeactivatedUsers
            ? _self.includeDeactivatedUsers
            : includeDeactivatedUsers // ignore: cast_nullable_to_non_nullable
                  as bool?,
        limit: freezed == limit
            ? _self.limit
            : limit // ignore: cast_nullable_to_non_nullable
                  as int?,
        offset: freezed == offset
            ? _self.offset
            : offset // ignore: cast_nullable_to_non_nullable
                  as int?,
        presence: freezed == presence
            ? _self.presence
            : presence // ignore: cast_nullable_to_non_nullable
                  as bool?,
        sort: freezed == sort
            ? _self.sort
            : sort // ignore: cast_nullable_to_non_nullable
                  as List<SortParamRequest>?,
      ),
    );
  }
}
