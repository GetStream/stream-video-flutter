// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'concurrency_buckets.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConcurrencyBuckets {
  /// Create a copy of ConcurrencyBuckets
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ConcurrencyBucketsCopyWith<ConcurrencyBuckets> get copyWith =>
      _$ConcurrencyBucketsCopyWithImpl<ConcurrencyBuckets>(
        this as ConcurrencyBuckets,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ConcurrencyBuckets;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ConcurrencyBuckets &&
            (identical(other.bucketMinutes, _this.bucketMinutes) ||
                other.bucketMinutes == _this.bucketMinutes) &&
            const DeepCollectionEquality().equals(other.max, _this.max) &&
            (identical(other.start, _this.start) ||
                other.start == _this.start));
  }

  @override
  int get hashCode {
    final _this = this as ConcurrencyBuckets;
    return Object.hash(
      runtimeType,
      _this.bucketMinutes,
      const DeepCollectionEquality().hash(_this.max),
      _this.start,
    );
  }

  @override
  String toString() {
    final _this = this as ConcurrencyBuckets;
    return 'ConcurrencyBuckets(bucketMinutes: ${_this.bucketMinutes}, max: ${_this.max}, start: ${_this.start})';
  }
}

/// @nodoc
abstract mixin class $ConcurrencyBucketsCopyWith<$Res> {
  factory $ConcurrencyBucketsCopyWith(
    ConcurrencyBuckets value,
    $Res Function(ConcurrencyBuckets) _then,
  ) = _$ConcurrencyBucketsCopyWithImpl;
  @useResult
  $Res call({int bucketMinutes, List<int> max, String start});
}

/// @nodoc
class _$ConcurrencyBucketsCopyWithImpl<$Res>
    implements $ConcurrencyBucketsCopyWith<$Res> {
  _$ConcurrencyBucketsCopyWithImpl(this._self, this._then);

  final ConcurrencyBuckets _self;
  final $Res Function(ConcurrencyBuckets) _then;

  /// Create a copy of ConcurrencyBuckets
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bucketMinutes = null,
    Object? max = null,
    Object? start = null,
  }) {
    return _then(
      ConcurrencyBuckets(
        bucketMinutes: null == bucketMinutes
            ? _self.bucketMinutes
            : bucketMinutes // ignore: cast_nullable_to_non_nullable
                  as int,
        max: null == max
            ? _self.max
            : max // ignore: cast_nullable_to_non_nullable
                  as List<int>,
        start: null == start
            ? _self.start
            : start // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
