// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'publisher_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PublisherStatsResponse {
  /// Create a copy of PublisherStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PublisherStatsResponseCopyWith<PublisherStatsResponse> get copyWith =>
      _$PublisherStatsResponseCopyWithImpl<PublisherStatsResponse>(
        this as PublisherStatsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PublisherStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PublisherStatsResponse &&
            const DeepCollectionEquality().equals(
              other.byTrack,
              _this.byTrack,
            ) &&
            (identical(other.total, _this.total) ||
                other.total == _this.total) &&
            (identical(other.unique, _this.unique) ||
                other.unique == _this.unique));
  }

  @override
  int get hashCode {
    final _this = this as PublisherStatsResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.byTrack),
      _this.total,
      _this.unique,
    );
  }

  @override
  String toString() {
    final _this = this as PublisherStatsResponse;
    return 'PublisherStatsResponse(byTrack: ${_this.byTrack}, total: ${_this.total}, unique: ${_this.unique})';
  }
}

/// @nodoc
abstract mixin class $PublisherStatsResponseCopyWith<$Res> {
  factory $PublisherStatsResponseCopyWith(
    PublisherStatsResponse value,
    $Res Function(PublisherStatsResponse) _then,
  ) = _$PublisherStatsResponseCopyWithImpl;
  @useResult
  $Res call({List<TrackStatsResponse>? byTrack, int total, int unique});
}

/// @nodoc
class _$PublisherStatsResponseCopyWithImpl<$Res>
    implements $PublisherStatsResponseCopyWith<$Res> {
  _$PublisherStatsResponseCopyWithImpl(this._self, this._then);

  final PublisherStatsResponse _self;
  final $Res Function(PublisherStatsResponse) _then;

  /// Create a copy of PublisherStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? byTrack = freezed,
    Object? total = null,
    Object? unique = null,
  }) {
    return _then(
      PublisherStatsResponse(
        byTrack: freezed == byTrack
            ? _self.byTrack
            : byTrack // ignore: cast_nullable_to_non_nullable
                  as List<TrackStatsResponse>?,
        total: null == total
            ? _self.total
            : total // ignore: cast_nullable_to_non_nullable
                  as int,
        unique: null == unique
            ? _self.unique
            : unique // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
