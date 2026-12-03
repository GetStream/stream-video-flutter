// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stop_live_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StopLiveRequest {
  /// Create a copy of StopLiveRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StopLiveRequestCopyWith<StopLiveRequest> get copyWith =>
      _$StopLiveRequestCopyWithImpl<StopLiveRequest>(
        this as StopLiveRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as StopLiveRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StopLiveRequest &&
            (identical(
                  other.continueClosedCaption,
                  _this.continueClosedCaption,
                ) ||
                other.continueClosedCaption == _this.continueClosedCaption) &&
            (identical(
                  other.continueCompositeRecording,
                  _this.continueCompositeRecording,
                ) ||
                other.continueCompositeRecording ==
                    _this.continueCompositeRecording) &&
            (identical(other.continueHls, _this.continueHls) ||
                other.continueHls == _this.continueHls) &&
            (identical(
                  other.continueIndividualRecording,
                  _this.continueIndividualRecording,
                ) ||
                other.continueIndividualRecording ==
                    _this.continueIndividualRecording) &&
            (identical(
                  other.continueRawRecording,
                  _this.continueRawRecording,
                ) ||
                other.continueRawRecording == _this.continueRawRecording) &&
            (identical(other.continueRecording, _this.continueRecording) ||
                other.continueRecording == _this.continueRecording) &&
            (identical(
                  other.continueRtmpBroadcasts,
                  _this.continueRtmpBroadcasts,
                ) ||
                other.continueRtmpBroadcasts == _this.continueRtmpBroadcasts) &&
            (identical(
                  other.continueTranscription,
                  _this.continueTranscription,
                ) ||
                other.continueTranscription == _this.continueTranscription));
  }

  @override
  int get hashCode {
    final _this = this as StopLiveRequest;
    return Object.hash(
      runtimeType,
      _this.continueClosedCaption,
      _this.continueCompositeRecording,
      _this.continueHls,
      _this.continueIndividualRecording,
      _this.continueRawRecording,
      _this.continueRecording,
      _this.continueRtmpBroadcasts,
      _this.continueTranscription,
    );
  }

  @override
  String toString() {
    final _this = this as StopLiveRequest;
    return 'StopLiveRequest(continueClosedCaption: ${_this.continueClosedCaption}, continueCompositeRecording: ${_this.continueCompositeRecording}, continueHls: ${_this.continueHls}, continueIndividualRecording: ${_this.continueIndividualRecording}, continueRawRecording: ${_this.continueRawRecording}, continueRecording: ${_this.continueRecording}, continueRtmpBroadcasts: ${_this.continueRtmpBroadcasts}, continueTranscription: ${_this.continueTranscription})';
  }
}

/// @nodoc
abstract mixin class $StopLiveRequestCopyWith<$Res> {
  factory $StopLiveRequestCopyWith(
    StopLiveRequest value,
    $Res Function(StopLiveRequest) _then,
  ) = _$StopLiveRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? continueClosedCaption,
    bool? continueCompositeRecording,
    bool? continueHls,
    bool? continueIndividualRecording,
    bool? continueRawRecording,
    bool? continueRecording,
    bool? continueRtmpBroadcasts,
    bool? continueTranscription,
  });
}

/// @nodoc
class _$StopLiveRequestCopyWithImpl<$Res>
    implements $StopLiveRequestCopyWith<$Res> {
  _$StopLiveRequestCopyWithImpl(this._self, this._then);

  final StopLiveRequest _self;
  final $Res Function(StopLiveRequest) _then;

  /// Create a copy of StopLiveRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? continueClosedCaption = freezed,
    Object? continueCompositeRecording = freezed,
    Object? continueHls = freezed,
    Object? continueIndividualRecording = freezed,
    Object? continueRawRecording = freezed,
    Object? continueRecording = freezed,
    Object? continueRtmpBroadcasts = freezed,
    Object? continueTranscription = freezed,
  }) {
    return _then(
      StopLiveRequest(
        continueClosedCaption: freezed == continueClosedCaption
            ? _self.continueClosedCaption
            : continueClosedCaption // ignore: cast_nullable_to_non_nullable
                  as bool?,
        continueCompositeRecording: freezed == continueCompositeRecording
            ? _self.continueCompositeRecording
            : continueCompositeRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        continueHls: freezed == continueHls
            ? _self.continueHls
            : continueHls // ignore: cast_nullable_to_non_nullable
                  as bool?,
        continueIndividualRecording: freezed == continueIndividualRecording
            ? _self.continueIndividualRecording
            : continueIndividualRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        continueRawRecording: freezed == continueRawRecording
            ? _self.continueRawRecording
            : continueRawRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        continueRecording: freezed == continueRecording
            ? _self.continueRecording
            : continueRecording // ignore: cast_nullable_to_non_nullable
                  as bool?,
        continueRtmpBroadcasts: freezed == continueRtmpBroadcasts
            ? _self.continueRtmpBroadcasts
            : continueRtmpBroadcasts // ignore: cast_nullable_to_non_nullable
                  as bool?,
        continueTranscription: freezed == continueTranscription
            ? _self.continueTranscription
            : continueTranscription // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
