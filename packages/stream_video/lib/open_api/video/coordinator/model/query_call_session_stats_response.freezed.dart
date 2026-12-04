// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_session_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallSessionStatsResponse {
  /// Create a copy of QueryCallSessionStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallSessionStatsResponseCopyWith<QueryCallSessionStatsResponse>
  get copyWith =>
      _$QueryCallSessionStatsResponseCopyWithImpl<
        QueryCallSessionStatsResponse
      >(this as QueryCallSessionStatsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallSessionStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallSessionStatsResponse &&
            const DeepCollectionEquality().equals(
              other.callStats,
              _this.callStats,
            ) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallSessionStatsResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.callStats),
      _this.duration,
      _this.next,
      _this.prev,
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallSessionStatsResponse;
    return 'QueryCallSessionStatsResponse(callStats: ${_this.callStats}, duration: ${_this.duration}, next: ${_this.next}, prev: ${_this.prev})';
  }
}

/// @nodoc
abstract mixin class $QueryCallSessionStatsResponseCopyWith<$Res> {
  factory $QueryCallSessionStatsResponseCopyWith(
    QueryCallSessionStatsResponse value,
    $Res Function(QueryCallSessionStatsResponse) _then,
  ) = _$QueryCallSessionStatsResponseCopyWithImpl;
  @useResult
  $Res call({
    List<CallStatsSessionResponse> callStats,
    String duration,
    String? next,
    String? prev,
  });
}

/// @nodoc
class _$QueryCallSessionStatsResponseCopyWithImpl<$Res>
    implements $QueryCallSessionStatsResponseCopyWith<$Res> {
  _$QueryCallSessionStatsResponseCopyWithImpl(this._self, this._then);

  final QueryCallSessionStatsResponse _self;
  final $Res Function(QueryCallSessionStatsResponse) _then;

  /// Create a copy of QueryCallSessionStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? callStats = null,
    Object? duration = null,
    Object? next = freezed,
    Object? prev = freezed,
  }) {
    return _then(
      QueryCallSessionStatsResponse(
        callStats: null == callStats
            ? _self.callStats
            : callStats // ignore: cast_nullable_to_non_nullable
                  as List<CallStatsSessionResponse>,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        next: freezed == next
            ? _self.next
            : next // ignore: cast_nullable_to_non_nullable
                  as String?,
        prev: freezed == prev
            ? _self.prev
            : prev // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
