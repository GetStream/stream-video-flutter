// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'egress_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EgressResponse {
  /// Create a copy of EgressResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EgressResponseCopyWith<EgressResponse> get copyWith =>
      _$EgressResponseCopyWithImpl<EgressResponse>(
        this as EgressResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as EgressResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EgressResponse &&
            (identical(other.broadcasting, _this.broadcasting) ||
                other.broadcasting == _this.broadcasting) &&
            (identical(other.compositeRecording, _this.compositeRecording) ||
                other.compositeRecording == _this.compositeRecording) &&
            (identical(other.frameRecording, _this.frameRecording) ||
                other.frameRecording == _this.frameRecording) &&
            (identical(other.hls, _this.hls) || other.hls == _this.hls) &&
            (identical(other.individualRecording, _this.individualRecording) ||
                other.individualRecording == _this.individualRecording) &&
            (identical(other.rawRecording, _this.rawRecording) ||
                other.rawRecording == _this.rawRecording) &&
            const DeepCollectionEquality().equals(other.rtmps, _this.rtmps));
  }

  @override
  int get hashCode {
    final _this = this as EgressResponse;
    return Object.hash(
      runtimeType,
      _this.broadcasting,
      _this.compositeRecording,
      _this.frameRecording,
      _this.hls,
      _this.individualRecording,
      _this.rawRecording,
      const DeepCollectionEquality().hash(_this.rtmps),
    );
  }

  @override
  String toString() {
    final _this = this as EgressResponse;
    return 'EgressResponse(broadcasting: ${_this.broadcasting}, compositeRecording: ${_this.compositeRecording}, frameRecording: ${_this.frameRecording}, hls: ${_this.hls}, individualRecording: ${_this.individualRecording}, rawRecording: ${_this.rawRecording}, rtmps: ${_this.rtmps})';
  }
}

/// @nodoc
abstract mixin class $EgressResponseCopyWith<$Res> {
  factory $EgressResponseCopyWith(
    EgressResponse value,
    $Res Function(EgressResponse) _then,
  ) = _$EgressResponseCopyWithImpl;
  @useResult
  $Res call({
    bool broadcasting,
    CompositeRecordingResponse? compositeRecording,
    FrameRecordingResponse? frameRecording,
    EgressHLSResponse? hls,
    IndividualRecordingResponse? individualRecording,
    RawRecordingResponse? rawRecording,
    List<EgressRTMPResponse> rtmps,
  });
}

/// @nodoc
class _$EgressResponseCopyWithImpl<$Res>
    implements $EgressResponseCopyWith<$Res> {
  _$EgressResponseCopyWithImpl(this._self, this._then);

  final EgressResponse _self;
  final $Res Function(EgressResponse) _then;

  /// Create a copy of EgressResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? broadcasting = null,
    Object? compositeRecording = freezed,
    Object? frameRecording = freezed,
    Object? hls = freezed,
    Object? individualRecording = freezed,
    Object? rawRecording = freezed,
    Object? rtmps = null,
  }) {
    return _then(
      EgressResponse(
        broadcasting: null == broadcasting
            ? _self.broadcasting
            : broadcasting // ignore: cast_nullable_to_non_nullable
                  as bool,
        compositeRecording: freezed == compositeRecording
            ? _self.compositeRecording
            : compositeRecording // ignore: cast_nullable_to_non_nullable
                  as CompositeRecordingResponse?,
        frameRecording: freezed == frameRecording
            ? _self.frameRecording
            : frameRecording // ignore: cast_nullable_to_non_nullable
                  as FrameRecordingResponse?,
        hls: freezed == hls
            ? _self.hls
            : hls // ignore: cast_nullable_to_non_nullable
                  as EgressHLSResponse?,
        individualRecording: freezed == individualRecording
            ? _self.individualRecording
            : individualRecording // ignore: cast_nullable_to_non_nullable
                  as IndividualRecordingResponse?,
        rawRecording: freezed == rawRecording
            ? _self.rawRecording
            : rawRecording // ignore: cast_nullable_to_non_nullable
                  as RawRecordingResponse?,
        rtmps: null == rtmps
            ? _self.rtmps
            : rtmps // ignore: cast_nullable_to_non_nullable
                  as List<EgressRTMPResponse>,
      ),
    );
  }
}
