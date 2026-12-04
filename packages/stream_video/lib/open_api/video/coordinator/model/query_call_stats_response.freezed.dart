// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallStatsResponse {
  /// Create a copy of QueryCallStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallStatsResponseCopyWith<QueryCallStatsResponse> get copyWith =>
      _$QueryCallStatsResponseCopyWithImpl<QueryCallStatsResponse>(
        this as QueryCallStatsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallStatsResponse &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            const DeepCollectionEquality().equals(
              other.reports,
              _this.reports,
            ));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallStatsResponse;
    return Object.hash(
      runtimeType,
      _this.duration,
      _this.next,
      _this.prev,
      const DeepCollectionEquality().hash(_this.reports),
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallStatsResponse;
    return 'QueryCallStatsResponse(duration: ${_this.duration}, next: ${_this.next}, prev: ${_this.prev}, reports: ${_this.reports})';
  }
}

/// @nodoc
abstract mixin class $QueryCallStatsResponseCopyWith<$Res> {
  factory $QueryCallStatsResponseCopyWith(
    QueryCallStatsResponse value,
    $Res Function(QueryCallStatsResponse) _then,
  ) = _$QueryCallStatsResponseCopyWithImpl;
  @useResult
  $Res call({
    String duration,
    String? next,
    String? prev,
    List<CallStatsReportSummaryResponse> reports,
  });
}

/// @nodoc
class _$QueryCallStatsResponseCopyWithImpl<$Res>
    implements $QueryCallStatsResponseCopyWith<$Res> {
  _$QueryCallStatsResponseCopyWithImpl(this._self, this._then);

  final QueryCallStatsResponse _self;
  final $Res Function(QueryCallStatsResponse) _then;

  /// Create a copy of QueryCallStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? duration = null,
    Object? next = freezed,
    Object? prev = freezed,
    Object? reports = null,
  }) {
    return _then(
      QueryCallStatsResponse(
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
        reports: null == reports
            ? _self.reports
            : reports // ignore: cast_nullable_to_non_nullable
                  as List<CallStatsReportSummaryResponse>,
      ),
    );
  }
}
