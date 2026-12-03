// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'published_track_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PublishedTrackMetrics {
  /// Create a copy of PublishedTrackMetrics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PublishedTrackMetricsCopyWith<PublishedTrackMetrics> get copyWith =>
      _$PublishedTrackMetricsCopyWithImpl<PublishedTrackMetrics>(
        this as PublishedTrackMetrics,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PublishedTrackMetrics;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PublishedTrackMetrics &&
            (identical(other.bitrate, _this.bitrate) ||
                other.bitrate == _this.bitrate) &&
            (identical(other.codec, _this.codec) ||
                other.codec == _this.codec) &&
            (identical(other.framerate, _this.framerate) ||
                other.framerate == _this.framerate) &&
            (identical(other.resolution, _this.resolution) ||
                other.resolution == _this.resolution) &&
            (identical(other.trackId, _this.trackId) ||
                other.trackId == _this.trackId) &&
            (identical(other.trackType, _this.trackType) ||
                other.trackType == _this.trackType) &&
            const DeepCollectionEquality().equals(
              other.warnings,
              _this.warnings,
            ));
  }

  @override
  int get hashCode {
    final _this = this as PublishedTrackMetrics;
    return Object.hash(
      runtimeType,
      _this.bitrate,
      _this.codec,
      _this.framerate,
      _this.resolution,
      _this.trackId,
      _this.trackType,
      const DeepCollectionEquality().hash(_this.warnings),
    );
  }

  @override
  String toString() {
    final _this = this as PublishedTrackMetrics;
    return 'PublishedTrackMetrics(bitrate: ${_this.bitrate}, codec: ${_this.codec}, framerate: ${_this.framerate}, resolution: ${_this.resolution}, trackId: ${_this.trackId}, trackType: ${_this.trackType}, warnings: ${_this.warnings})';
  }
}

/// @nodoc
abstract mixin class $PublishedTrackMetricsCopyWith<$Res> {
  factory $PublishedTrackMetricsCopyWith(
    PublishedTrackMetrics value,
    $Res Function(PublishedTrackMetrics) _then,
  ) = _$PublishedTrackMetricsCopyWithImpl;
  @useResult
  $Res call({
    MetricTimeSeries? bitrate,
    String? codec,
    MetricTimeSeries? framerate,
    ResolutionMetricsTimeSeries? resolution,
    String? trackId,
    String? trackType,
    List<SessionWarningResponse>? warnings,
  });
}

/// @nodoc
class _$PublishedTrackMetricsCopyWithImpl<$Res>
    implements $PublishedTrackMetricsCopyWith<$Res> {
  _$PublishedTrackMetricsCopyWithImpl(this._self, this._then);

  final PublishedTrackMetrics _self;
  final $Res Function(PublishedTrackMetrics) _then;

  /// Create a copy of PublishedTrackMetrics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bitrate = freezed,
    Object? codec = freezed,
    Object? framerate = freezed,
    Object? resolution = freezed,
    Object? trackId = freezed,
    Object? trackType = freezed,
    Object? warnings = freezed,
  }) {
    return _then(
      PublishedTrackMetrics(
        bitrate: freezed == bitrate
            ? _self.bitrate
            : bitrate // ignore: cast_nullable_to_non_nullable
                  as MetricTimeSeries?,
        codec: freezed == codec
            ? _self.codec
            : codec // ignore: cast_nullable_to_non_nullable
                  as String?,
        framerate: freezed == framerate
            ? _self.framerate
            : framerate // ignore: cast_nullable_to_non_nullable
                  as MetricTimeSeries?,
        resolution: freezed == resolution
            ? _self.resolution
            : resolution // ignore: cast_nullable_to_non_nullable
                  as ResolutionMetricsTimeSeries?,
        trackId: freezed == trackId
            ? _self.trackId
            : trackId // ignore: cast_nullable_to_non_nullable
                  as String?,
        trackType: freezed == trackType
            ? _self.trackType
            : trackType // ignore: cast_nullable_to_non_nullable
                  as String?,
        warnings: freezed == warnings
            ? _self.warnings
            : warnings // ignore: cast_nullable_to_non_nullable
                  as List<SessionWarningResponse>?,
      ),
    );
  }
}
