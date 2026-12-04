// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_count_by_minute_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantCountByMinuteResponse {
  /// Create a copy of ParticipantCountByMinuteResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ParticipantCountByMinuteResponseCopyWith<ParticipantCountByMinuteResponse>
  get copyWith =>
      _$ParticipantCountByMinuteResponseCopyWithImpl<
        ParticipantCountByMinuteResponse
      >(this as ParticipantCountByMinuteResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantCountByMinuteResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantCountByMinuteResponse &&
            (identical(other.first, _this.first) ||
                other.first == _this.first) &&
            (identical(other.last, _this.last) || other.last == _this.last) &&
            (identical(other.max, _this.max) || other.max == _this.max) &&
            (identical(other.min, _this.min) || other.min == _this.min) &&
            (identical(other.startTs, _this.startTs) ||
                other.startTs == _this.startTs));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantCountByMinuteResponse;
    return Object.hash(
      runtimeType,
      _this.first,
      _this.last,
      _this.max,
      _this.min,
      _this.startTs,
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantCountByMinuteResponse;
    return 'ParticipantCountByMinuteResponse(first: ${_this.first}, last: ${_this.last}, max: ${_this.max}, min: ${_this.min}, startTs: ${_this.startTs})';
  }
}

/// @nodoc
abstract mixin class $ParticipantCountByMinuteResponseCopyWith<$Res> {
  factory $ParticipantCountByMinuteResponseCopyWith(
    ParticipantCountByMinuteResponse value,
    $Res Function(ParticipantCountByMinuteResponse) _then,
  ) = _$ParticipantCountByMinuteResponseCopyWithImpl;
  @useResult
  $Res call({int first, int last, int max, int min, DateTime startTs});
}

/// @nodoc
class _$ParticipantCountByMinuteResponseCopyWithImpl<$Res>
    implements $ParticipantCountByMinuteResponseCopyWith<$Res> {
  _$ParticipantCountByMinuteResponseCopyWithImpl(this._self, this._then);

  final ParticipantCountByMinuteResponse _self;
  final $Res Function(ParticipantCountByMinuteResponse) _then;

  /// Create a copy of ParticipantCountByMinuteResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? first = null,
    Object? last = null,
    Object? max = null,
    Object? min = null,
    Object? startTs = null,
  }) {
    return _then(
      ParticipantCountByMinuteResponse(
        first: null == first
            ? _self.first
            : first // ignore: cast_nullable_to_non_nullable
                  as int,
        last: null == last
            ? _self.last
            : last // ignore: cast_nullable_to_non_nullable
                  as int,
        max: null == max
            ? _self.max
            : max // ignore: cast_nullable_to_non_nullable
                  as int,
        min: null == min
            ? _self.min
            : min // ignore: cast_nullable_to_non_nullable
                  as int,
        startTs: null == startTs
            ? _self.startTs
            : startTs // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}
