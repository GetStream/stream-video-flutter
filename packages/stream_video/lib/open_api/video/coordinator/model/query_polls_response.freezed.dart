// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_polls_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryPollsResponse {
  /// Create a copy of QueryPollsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryPollsResponseCopyWith<QueryPollsResponse> get copyWith =>
      _$QueryPollsResponseCopyWithImpl<QueryPollsResponse>(
        this as QueryPollsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryPollsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryPollsResponse &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            const DeepCollectionEquality().equals(other.polls, _this.polls) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev));
  }

  @override
  int get hashCode {
    final _this = this as QueryPollsResponse;
    return Object.hash(
      runtimeType,
      _this.duration,
      _this.next,
      const DeepCollectionEquality().hash(_this.polls),
      _this.prev,
    );
  }

  @override
  String toString() {
    final _this = this as QueryPollsResponse;
    return 'QueryPollsResponse(duration: ${_this.duration}, next: ${_this.next}, polls: ${_this.polls}, prev: ${_this.prev})';
  }
}

/// @nodoc
abstract mixin class $QueryPollsResponseCopyWith<$Res> {
  factory $QueryPollsResponseCopyWith(
    QueryPollsResponse value,
    $Res Function(QueryPollsResponse) _then,
  ) = _$QueryPollsResponseCopyWithImpl;
  @useResult
  $Res call({
    String duration,
    String? next,
    List<PollResponseData> polls,
    String? prev,
  });
}

/// @nodoc
class _$QueryPollsResponseCopyWithImpl<$Res>
    implements $QueryPollsResponseCopyWith<$Res> {
  _$QueryPollsResponseCopyWithImpl(this._self, this._then);

  final QueryPollsResponse _self;
  final $Res Function(QueryPollsResponse) _then;

  /// Create a copy of QueryPollsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? duration = null,
    Object? next = freezed,
    Object? polls = null,
    Object? prev = freezed,
  }) {
    return _then(
      QueryPollsResponse(
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        next: freezed == next
            ? _self.next
            : next // ignore: cast_nullable_to_non_nullable
                  as String?,
        polls: null == polls
            ? _self.polls
            : polls // ignore: cast_nullable_to_non_nullable
                  as List<PollResponseData>,
        prev: freezed == prev
            ? _self.prev
            : prev // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
