// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'track_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TrackStatsResponse {
  /// Create a copy of TrackStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrackStatsResponseCopyWith<TrackStatsResponse> get copyWith =>
      _$TrackStatsResponseCopyWithImpl<TrackStatsResponse>(
        this as TrackStatsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as TrackStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrackStatsResponse &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.trackType, _this.trackType) ||
                other.trackType == _this.trackType));
  }

  @override
  int get hashCode {
    final _this = this as TrackStatsResponse;
    return Object.hash(runtimeType, _this.durationSeconds, _this.trackType);
  }

  @override
  String toString() {
    final _this = this as TrackStatsResponse;
    return 'TrackStatsResponse(durationSeconds: ${_this.durationSeconds}, trackType: ${_this.trackType})';
  }
}

/// @nodoc
abstract mixin class $TrackStatsResponseCopyWith<$Res> {
  factory $TrackStatsResponseCopyWith(
    TrackStatsResponse value,
    $Res Function(TrackStatsResponse) _then,
  ) = _$TrackStatsResponseCopyWithImpl;
  @useResult
  $Res call({int durationSeconds, String trackType});
}

/// @nodoc
class _$TrackStatsResponseCopyWithImpl<$Res>
    implements $TrackStatsResponseCopyWith<$Res> {
  _$TrackStatsResponseCopyWithImpl(this._self, this._then);

  final TrackStatsResponse _self;
  final $Res Function(TrackStatsResponse) _then;

  /// Create a copy of TrackStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? durationSeconds = null, Object? trackType = null}) {
    return _then(
      TrackStatsResponse(
        durationSeconds: null == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        trackType: null == trackType
            ? _self.trackType
            : trackType // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
