// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_appeals_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryAppealsResponse {
  /// Create a copy of QueryAppealsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryAppealsResponseCopyWith<QueryAppealsResponse> get copyWith =>
      _$QueryAppealsResponseCopyWithImpl<QueryAppealsResponse>(
        this as QueryAppealsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryAppealsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryAppealsResponse &&
            (identical(other.capped, _this.capped) ||
                other.capped == _this.capped) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            const DeepCollectionEquality().equals(other.items, _this.items) &&
            (identical(other.next, _this.next) || other.next == _this.next) &&
            (identical(other.prev, _this.prev) || other.prev == _this.prev) &&
            (identical(other.total, _this.total) ||
                other.total == _this.total));
  }

  @override
  int get hashCode {
    final _this = this as QueryAppealsResponse;
    return Object.hash(
      runtimeType,
      _this.capped,
      _this.duration,
      const DeepCollectionEquality().hash(_this.items),
      _this.next,
      _this.prev,
      _this.total,
    );
  }

  @override
  String toString() {
    final _this = this as QueryAppealsResponse;
    return 'QueryAppealsResponse(capped: ${_this.capped}, duration: ${_this.duration}, items: ${_this.items}, next: ${_this.next}, prev: ${_this.prev}, total: ${_this.total})';
  }
}

/// @nodoc
abstract mixin class $QueryAppealsResponseCopyWith<$Res> {
  factory $QueryAppealsResponseCopyWith(
    QueryAppealsResponse value,
    $Res Function(QueryAppealsResponse) _then,
  ) = _$QueryAppealsResponseCopyWithImpl;
  @useResult
  $Res call({
    bool? capped,
    String duration,
    List<AppealItemResponse> items,
    String? next,
    String? prev,
    int? total,
  });
}

/// @nodoc
class _$QueryAppealsResponseCopyWithImpl<$Res>
    implements $QueryAppealsResponseCopyWith<$Res> {
  _$QueryAppealsResponseCopyWithImpl(this._self, this._then);

  final QueryAppealsResponse _self;
  final $Res Function(QueryAppealsResponse) _then;

  /// Create a copy of QueryAppealsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? capped = freezed,
    Object? duration = null,
    Object? items = null,
    Object? next = freezed,
    Object? prev = freezed,
    Object? total = freezed,
  }) {
    return _then(
      QueryAppealsResponse(
        capped: freezed == capped
            ? _self.capped
            : capped // ignore: cast_nullable_to_non_nullable
                  as bool?,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        items: null == items
            ? _self.items
            : items // ignore: cast_nullable_to_non_nullable
                  as List<AppealItemResponse>,
        next: freezed == next
            ? _self.next
            : next // ignore: cast_nullable_to_non_nullable
                  as String?,
        prev: freezed == prev
            ? _self.prev
            : prev // ignore: cast_nullable_to_non_nullable
                  as String?,
        total: freezed == total
            ? _self.total
            : total // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}
