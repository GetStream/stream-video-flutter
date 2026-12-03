// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_by_histogram_bucket.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportByHistogramBucket {
  /// Create a copy of ReportByHistogramBucket
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReportByHistogramBucketCopyWith<ReportByHistogramBucket> get copyWith =>
      _$ReportByHistogramBucketCopyWithImpl<ReportByHistogramBucket>(
        this as ReportByHistogramBucket,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ReportByHistogramBucket;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReportByHistogramBucket &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.count, _this.count) ||
                other.count == _this.count) &&
            (identical(other.lowerBound, _this.lowerBound) ||
                other.lowerBound == _this.lowerBound) &&
            (identical(other.sum, _this.sum) || other.sum == _this.sum) &&
            (identical(other.upperBound, _this.upperBound) ||
                other.upperBound == _this.upperBound));
  }

  @override
  int get hashCode {
    final _this = this as ReportByHistogramBucket;
    return Object.hash(
      runtimeType,
      _this.category,
      _this.count,
      _this.lowerBound,
      _this.sum,
      _this.upperBound,
    );
  }

  @override
  String toString() {
    final _this = this as ReportByHistogramBucket;
    return 'ReportByHistogramBucket(category: ${_this.category}, count: ${_this.count}, lowerBound: ${_this.lowerBound}, sum: ${_this.sum}, upperBound: ${_this.upperBound})';
  }
}

/// @nodoc
abstract mixin class $ReportByHistogramBucketCopyWith<$Res> {
  factory $ReportByHistogramBucketCopyWith(
    ReportByHistogramBucket value,
    $Res Function(ReportByHistogramBucket) _then,
  ) = _$ReportByHistogramBucketCopyWithImpl;
  @useResult
  $Res call({
    String category,
    int count,
    Bound? lowerBound,
    double sum,
    Bound? upperBound,
  });
}

/// @nodoc
class _$ReportByHistogramBucketCopyWithImpl<$Res>
    implements $ReportByHistogramBucketCopyWith<$Res> {
  _$ReportByHistogramBucketCopyWithImpl(this._self, this._then);

  final ReportByHistogramBucket _self;
  final $Res Function(ReportByHistogramBucket) _then;

  /// Create a copy of ReportByHistogramBucket
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? category = null,
    Object? count = null,
    Object? lowerBound = freezed,
    Object? sum = null,
    Object? upperBound = freezed,
  }) {
    return _then(
      ReportByHistogramBucket(
        category: null == category
            ? _self.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        count: null == count
            ? _self.count
            : count // ignore: cast_nullable_to_non_nullable
                  as int,
        lowerBound: freezed == lowerBound
            ? _self.lowerBound
            : lowerBound // ignore: cast_nullable_to_non_nullable
                  as Bound?,
        sum: null == sum
            ? _self.sum
            : sum // ignore: cast_nullable_to_non_nullable
                  as double,
        upperBound: freezed == upperBound
            ? _self.upperBound
            : upperBound // ignore: cast_nullable_to_non_nullable
                  as Bound?,
      ),
    );
  }
}
