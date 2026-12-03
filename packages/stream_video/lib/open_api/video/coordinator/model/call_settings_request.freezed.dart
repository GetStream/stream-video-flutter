// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallSettingsRequest {
  /// Create a copy of CallSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallSettingsRequestCopyWith<CallSettingsRequest> get copyWith =>
      _$CallSettingsRequestCopyWithImpl<CallSettingsRequest>(
        this as CallSettingsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallSettingsRequest &&
            (identical(other.audio, _this.audio) ||
                other.audio == _this.audio) &&
            (identical(other.backstage, _this.backstage) ||
                other.backstage == _this.backstage) &&
            (identical(other.broadcasting, _this.broadcasting) ||
                other.broadcasting == _this.broadcasting) &&
            (identical(other.encryption, _this.encryption) ||
                other.encryption == _this.encryption) &&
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
    final _this = this as CallSettingsRequest;
    return Object.hash(
      runtimeType,
      _this.audio,
      _this.backstage,
      _this.broadcasting,
      _this.encryption,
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
    );
  }

  @override
  String toString() {
    final _this = this as CallSettingsRequest;
    return 'CallSettingsRequest(audio: ${_this.audio}, backstage: ${_this.backstage}, broadcasting: ${_this.broadcasting}, encryption: ${_this.encryption}, frameRecording: ${_this.frameRecording}, geofencing: ${_this.geofencing}, individualRecording: ${_this.individualRecording}, ingress: ${_this.ingress}, lifecycle: ${_this.lifecycle}, limits: ${_this.limits}, rawRecording: ${_this.rawRecording}, recording: ${_this.recording}, ring: ${_this.ring}, screensharing: ${_this.screensharing}, session: ${_this.session}, thumbnails: ${_this.thumbnails}, transcription: ${_this.transcription}, video: ${_this.video})';
  }
}

/// @nodoc
abstract mixin class $CallSettingsRequestCopyWith<$Res> {
  factory $CallSettingsRequestCopyWith(
    CallSettingsRequest value,
    $Res Function(CallSettingsRequest) _then,
  ) = _$CallSettingsRequestCopyWithImpl;
  @useResult
  $Res call({
    AudioSettingsRequest? audio,
    BackstageSettingsRequest? backstage,
    BroadcastSettingsRequest? broadcasting,
    EncryptionSettingsRequest? encryption,
    FrameRecordingSettingsRequest? frameRecording,
    GeofenceSettingsRequest? geofencing,
    IndividualRecordingSettingsRequest? individualRecording,
    IngressSettingsRequest? ingress,
    LifecycleSettingsRequest? lifecycle,
    LimitsSettingsRequest? limits,
    RawRecordingSettingsRequest? rawRecording,
    RecordSettingsRequest? recording,
    RingSettingsRequest? ring,
    ScreensharingSettingsRequest? screensharing,
    SessionSettingsRequest? session,
    ThumbnailsSettingsRequest? thumbnails,
    TranscriptionSettingsRequest? transcription,
    VideoSettingsRequest? video,
  });
}

/// @nodoc
class _$CallSettingsRequestCopyWithImpl<$Res>
    implements $CallSettingsRequestCopyWith<$Res> {
  _$CallSettingsRequestCopyWithImpl(this._self, this._then);

  final CallSettingsRequest _self;
  final $Res Function(CallSettingsRequest) _then;

  /// Create a copy of CallSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? audio = freezed,
    Object? backstage = freezed,
    Object? broadcasting = freezed,
    Object? encryption = freezed,
    Object? frameRecording = freezed,
    Object? geofencing = freezed,
    Object? individualRecording = freezed,
    Object? ingress = freezed,
    Object? lifecycle = freezed,
    Object? limits = freezed,
    Object? rawRecording = freezed,
    Object? recording = freezed,
    Object? ring = freezed,
    Object? screensharing = freezed,
    Object? session = freezed,
    Object? thumbnails = freezed,
    Object? transcription = freezed,
    Object? video = freezed,
  }) {
    return _then(
      CallSettingsRequest(
        audio: freezed == audio
            ? _self.audio
            : audio // ignore: cast_nullable_to_non_nullable
                  as AudioSettingsRequest?,
        backstage: freezed == backstage
            ? _self.backstage
            : backstage // ignore: cast_nullable_to_non_nullable
                  as BackstageSettingsRequest?,
        broadcasting: freezed == broadcasting
            ? _self.broadcasting
            : broadcasting // ignore: cast_nullable_to_non_nullable
                  as BroadcastSettingsRequest?,
        encryption: freezed == encryption
            ? _self.encryption
            : encryption // ignore: cast_nullable_to_non_nullable
                  as EncryptionSettingsRequest?,
        frameRecording: freezed == frameRecording
            ? _self.frameRecording
            : frameRecording // ignore: cast_nullable_to_non_nullable
                  as FrameRecordingSettingsRequest?,
        geofencing: freezed == geofencing
            ? _self.geofencing
            : geofencing // ignore: cast_nullable_to_non_nullable
                  as GeofenceSettingsRequest?,
        individualRecording: freezed == individualRecording
            ? _self.individualRecording
            : individualRecording // ignore: cast_nullable_to_non_nullable
                  as IndividualRecordingSettingsRequest?,
        ingress: freezed == ingress
            ? _self.ingress
            : ingress // ignore: cast_nullable_to_non_nullable
                  as IngressSettingsRequest?,
        lifecycle: freezed == lifecycle
            ? _self.lifecycle
            : lifecycle // ignore: cast_nullable_to_non_nullable
                  as LifecycleSettingsRequest?,
        limits: freezed == limits
            ? _self.limits
            : limits // ignore: cast_nullable_to_non_nullable
                  as LimitsSettingsRequest?,
        rawRecording: freezed == rawRecording
            ? _self.rawRecording
            : rawRecording // ignore: cast_nullable_to_non_nullable
                  as RawRecordingSettingsRequest?,
        recording: freezed == recording
            ? _self.recording
            : recording // ignore: cast_nullable_to_non_nullable
                  as RecordSettingsRequest?,
        ring: freezed == ring
            ? _self.ring
            : ring // ignore: cast_nullable_to_non_nullable
                  as RingSettingsRequest?,
        screensharing: freezed == screensharing
            ? _self.screensharing
            : screensharing // ignore: cast_nullable_to_non_nullable
                  as ScreensharingSettingsRequest?,
        session: freezed == session
            ? _self.session
            : session // ignore: cast_nullable_to_non_nullable
                  as SessionSettingsRequest?,
        thumbnails: freezed == thumbnails
            ? _self.thumbnails
            : thumbnails // ignore: cast_nullable_to_non_nullable
                  as ThumbnailsSettingsRequest?,
        transcription: freezed == transcription
            ? _self.transcription
            : transcription // ignore: cast_nullable_to_non_nullable
                  as TranscriptionSettingsRequest?,
        video: freezed == video
            ? _self.video
            : video // ignore: cast_nullable_to_non_nullable
                  as VideoSettingsRequest?,
      ),
    );
  }
}
