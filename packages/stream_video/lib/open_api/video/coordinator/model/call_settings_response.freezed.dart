// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallSettingsResponse {
  /// Create a copy of CallSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSettingsResponseCopyWith<CallSettingsResponse> get copyWith =>
      _$CallSettingsResponseCopyWithImpl<CallSettingsResponse>(
        this as CallSettingsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSettingsResponse &&
            (identical(other.audio, _this.audio) ||
                other.audio == _this.audio) &&
            (identical(other.backstage, _this.backstage) ||
                other.backstage == _this.backstage) &&
            (identical(other.broadcasting, _this.broadcasting) ||
                other.broadcasting == _this.broadcasting) &&
            (identical(other.encryption, _this.encryption) ||
                other.encryption == _this.encryption) &&
            const DeepCollectionEquality().equals(
              other.extraOpts,
              _this.extraOpts,
            ) &&
            (identical(other.frameRecording, _this.frameRecording) ||
                other.frameRecording == _this.frameRecording) &&
            (identical(other.geofencing, _this.geofencing) ||
                other.geofencing == _this.geofencing) &&
            (identical(other.individualRecording, _this.individualRecording) ||
                other.individualRecording == _this.individualRecording) &&
            (identical(other.ingress, _this.ingress) ||
                other.ingress == _this.ingress) &&
            (identical(other.lifecycle, _this.lifecycle) ||
                other.lifecycle == _this.lifecycle) &&
            (identical(other.limits, _this.limits) ||
                other.limits == _this.limits) &&
            (identical(other.rawRecording, _this.rawRecording) ||
                other.rawRecording == _this.rawRecording) &&
            (identical(other.recording, _this.recording) ||
                other.recording == _this.recording) &&
            (identical(other.ring, _this.ring) || other.ring == _this.ring) &&
            (identical(other.screensharing, _this.screensharing) ||
                other.screensharing == _this.screensharing) &&
            (identical(other.session, _this.session) ||
                other.session == _this.session) &&
            (identical(other.thumbnails, _this.thumbnails) ||
                other.thumbnails == _this.thumbnails) &&
            (identical(other.transcription, _this.transcription) ||
                other.transcription == _this.transcription) &&
            (identical(other.video, _this.video) ||
                other.video == _this.video));
  }

  @override
  int get hashCode {
    final _this = this as CallSettingsResponse;
    return Object.hashAll([
      runtimeType,
      _this.audio,
      _this.backstage,
      _this.broadcasting,
      _this.encryption,
      const DeepCollectionEquality().hash(_this.extraOpts),
      _this.frameRecording,
      _this.geofencing,
      _this.individualRecording,
      _this.ingress,
      _this.lifecycle,
      _this.limits,
      _this.rawRecording,
      _this.recording,
      _this.ring,
      _this.screensharing,
      _this.session,
      _this.thumbnails,
      _this.transcription,
      _this.video,
    ]);
  }

  @override
  String toString() {
    final _this = this as CallSettingsResponse;
    return 'CallSettingsResponse(audio: ${_this.audio}, backstage: ${_this.backstage}, broadcasting: ${_this.broadcasting}, encryption: ${_this.encryption}, extraOpts: ${_this.extraOpts}, frameRecording: ${_this.frameRecording}, geofencing: ${_this.geofencing}, individualRecording: ${_this.individualRecording}, ingress: ${_this.ingress}, lifecycle: ${_this.lifecycle}, limits: ${_this.limits}, rawRecording: ${_this.rawRecording}, recording: ${_this.recording}, ring: ${_this.ring}, screensharing: ${_this.screensharing}, session: ${_this.session}, thumbnails: ${_this.thumbnails}, transcription: ${_this.transcription}, video: ${_this.video})';
  }
}

/// @nodoc
abstract mixin class $CallSettingsResponseCopyWith<$Res> {
  factory $CallSettingsResponseCopyWith(
    CallSettingsResponse value,
    $Res Function(CallSettingsResponse) _then,
  ) = _$CallSettingsResponseCopyWithImpl;
  @useResult
  $Res call({
    AudioSettingsResponse audio,
    BackstageSettingsResponse backstage,
    BroadcastSettingsResponse broadcasting,
    EncryptionSettingsResponse encryption,
    Map<String, Object?>? extraOpts,
    FrameRecordingSettingsResponse frameRecording,
    GeofenceSettingsResponse geofencing,
    IndividualRecordingSettingsResponse individualRecording,
    IngressSettingsResponse? ingress,
    LifecycleSettingsResponse lifecycle,
    LimitsSettingsResponse limits,
    RawRecordingSettingsResponse rawRecording,
    RecordSettingsResponse recording,
    RingSettingsResponse ring,
    ScreensharingSettingsResponse screensharing,
    SessionSettingsResponse session,
    ThumbnailsSettingsResponse thumbnails,
    TranscriptionSettingsResponse transcription,
    VideoSettingsResponse video,
  });
}

/// @nodoc
class _$CallSettingsResponseCopyWithImpl<$Res>
    implements $CallSettingsResponseCopyWith<$Res> {
  _$CallSettingsResponseCopyWithImpl(this._self, this._then);

  final CallSettingsResponse _self;
  final $Res Function(CallSettingsResponse) _then;

  /// Create a copy of CallSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? audio = null,
    Object? backstage = null,
    Object? broadcasting = null,
    Object? encryption = null,
    Object? extraOpts = freezed,
    Object? frameRecording = null,
    Object? geofencing = null,
    Object? individualRecording = null,
    Object? ingress = freezed,
    Object? lifecycle = null,
    Object? limits = null,
    Object? rawRecording = null,
    Object? recording = null,
    Object? ring = null,
    Object? screensharing = null,
    Object? session = null,
    Object? thumbnails = null,
    Object? transcription = null,
    Object? video = null,
  }) {
    return _then(
      CallSettingsResponse(
        audio: null == audio
            ? _self.audio
            : audio // ignore: cast_nullable_to_non_nullable
                  as AudioSettingsResponse,
        backstage: null == backstage
            ? _self.backstage
            : backstage // ignore: cast_nullable_to_non_nullable
                  as BackstageSettingsResponse,
        broadcasting: null == broadcasting
            ? _self.broadcasting
            : broadcasting // ignore: cast_nullable_to_non_nullable
                  as BroadcastSettingsResponse,
        encryption: null == encryption
            ? _self.encryption
            : encryption // ignore: cast_nullable_to_non_nullable
                  as EncryptionSettingsResponse,
        extraOpts: freezed == extraOpts
            ? _self.extraOpts
            : extraOpts // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        frameRecording: null == frameRecording
            ? _self.frameRecording
            : frameRecording // ignore: cast_nullable_to_non_nullable
                  as FrameRecordingSettingsResponse,
        geofencing: null == geofencing
            ? _self.geofencing
            : geofencing // ignore: cast_nullable_to_non_nullable
                  as GeofenceSettingsResponse,
        individualRecording: null == individualRecording
            ? _self.individualRecording
            : individualRecording // ignore: cast_nullable_to_non_nullable
                  as IndividualRecordingSettingsResponse,
        ingress: freezed == ingress
            ? _self.ingress
            : ingress // ignore: cast_nullable_to_non_nullable
                  as IngressSettingsResponse?,
        lifecycle: null == lifecycle
            ? _self.lifecycle
            : lifecycle // ignore: cast_nullable_to_non_nullable
                  as LifecycleSettingsResponse,
        limits: null == limits
            ? _self.limits
            : limits // ignore: cast_nullable_to_non_nullable
                  as LimitsSettingsResponse,
        rawRecording: null == rawRecording
            ? _self.rawRecording
            : rawRecording // ignore: cast_nullable_to_non_nullable
                  as RawRecordingSettingsResponse,
        recording: null == recording
            ? _self.recording
            : recording // ignore: cast_nullable_to_non_nullable
                  as RecordSettingsResponse,
        ring: null == ring
            ? _self.ring
            : ring // ignore: cast_nullable_to_non_nullable
                  as RingSettingsResponse,
        screensharing: null == screensharing
            ? _self.screensharing
            : screensharing // ignore: cast_nullable_to_non_nullable
                  as ScreensharingSettingsResponse,
        session: null == session
            ? _self.session
            : session // ignore: cast_nullable_to_non_nullable
                  as SessionSettingsResponse,
        thumbnails: null == thumbnails
            ? _self.thumbnails
            : thumbnails // ignore: cast_nullable_to_non_nullable
                  as ThumbnailsSettingsResponse,
        transcription: null == transcription
            ? _self.transcription
            : transcription // ignore: cast_nullable_to_non_nullable
                  as TranscriptionSettingsResponse,
        video: null == video
            ? _self.video
            : video // ignore: cast_nullable_to_non_nullable
                  as VideoSettingsResponse,
      ),
    );
  }
}
