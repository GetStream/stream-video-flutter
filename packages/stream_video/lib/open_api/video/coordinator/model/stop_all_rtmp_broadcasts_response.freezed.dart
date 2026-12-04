// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stop_all_rtmp_broadcasts_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StopAllRTMPBroadcastsResponse {
  /// Create a copy of StopAllRTMPBroadcastsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StopAllRTMPBroadcastsResponseCopyWith<StopAllRTMPBroadcastsResponse>
  get copyWith =>
      _$StopAllRTMPBroadcastsResponseCopyWithImpl<
        StopAllRTMPBroadcastsResponse
      >(this as StopAllRTMPBroadcastsResponse, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as StopAllRTMPBroadcastsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StopAllRTMPBroadcastsResponse &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration));
  }

  @override
  int get hashCode {
    final _this = this as StopAllRTMPBroadcastsResponse;
    return Object.hash(runtimeType, _this.duration);
  }

  @override
  String toString() {
    final _this = this as StopAllRTMPBroadcastsResponse;
    return 'StopAllRTMPBroadcastsResponse(duration: ${_this.duration})';
  }
}

/// @nodoc
abstract mixin class $StopAllRTMPBroadcastsResponseCopyWith<$Res> {
  factory $StopAllRTMPBroadcastsResponseCopyWith(
    StopAllRTMPBroadcastsResponse value,
    $Res Function(StopAllRTMPBroadcastsResponse) _then,
  ) = _$StopAllRTMPBroadcastsResponseCopyWithImpl;
  @useResult
  $Res call({String duration});
}

/// @nodoc
class _$StopAllRTMPBroadcastsResponseCopyWithImpl<$Res>
    implements $StopAllRTMPBroadcastsResponseCopyWith<$Res> {
  _$StopAllRTMPBroadcastsResponseCopyWithImpl(this._self, this._then);

  final StopAllRTMPBroadcastsResponse _self;
  final $Res Function(StopAllRTMPBroadcastsResponse) _then;

  /// Create a copy of StopAllRTMPBroadcastsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? duration = null}) {
    return _then(
      StopAllRTMPBroadcastsResponse(
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
