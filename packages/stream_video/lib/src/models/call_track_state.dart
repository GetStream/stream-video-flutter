import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../webrtc/media/constraints/camera_position.dart';
import '../webrtc/model/rtc_video_dimension.dart';
import '../webrtc/rtc_media_device/rtc_media_device.dart';

@immutable
abstract class TrackState extends Equatable {
  const TrackState({required this.muted});

  factory TrackState.local({
    bool muted = false,
    RtcMediaDevice? sourceDevice,
    CameraPosition? cameraPosition,
  }) {
    return LocalTrackState._(
      muted: muted,
      sourceDevice: sourceDevice,
      cameraPosition: cameraPosition,
    );
  }

  factory TrackState.remote({
    bool muted = false,
    bool subscribed = false,
    bool received = false,
    RtcMediaDevice? audioSinkDevice,
    RtcVideoDimension? videoDimension,
    @internal String? receivedMediaId,
  }) {
    return RemoteTrackState._(
      muted: muted,
      subscribed: subscribed,
      received: received,
      audioSinkDevice: audioSinkDevice,
      videoDimension: videoDimension,
      receivedMediaId: receivedMediaId,
    );
  }

  factory TrackState.base({
    required bool isLocal,
  }) {
    if (isLocal) {
      return TrackState.local();
    } else {
      return TrackState.remote();
    }
  }

  final bool muted;

  /// Returns a copy of this [TrackState] with the given fields
  /// replaced with the new values.
  TrackState copyWith({
    bool? muted,
  }) {
    if (this is LocalTrackState) {
      return (this as LocalTrackState).copyWith(muted: muted);
    } else if (this is RemoteTrackState) {
      return (this as RemoteTrackState).copyWith(muted: muted);
    }
    throw UnsupportedError('unexpected state: $runtimeType');
  }
}

class LocalTrackState extends TrackState {
  const LocalTrackState._({
    required super.muted,
    this.sourceDevice,
    this.cameraPosition,
    this.mediaTrackId,
  });

  /// The deviceId of the capture device to use.
  final RtcMediaDevice? sourceDevice;

  /// The camera position of the track in case it is a video track.
  final CameraPosition? cameraPosition;

  /// The id of the media track sent, set when a filter change sends another
  /// one.
  ///
  /// Not a value to read: it only changes [props], so the local video rebuilds
  /// with the track sent.
  @internal
  final String? mediaTrackId;

  @override
  List<Object?> get props => [
    muted,
    sourceDevice,
    cameraPosition,
    mediaTrackId,
  ];

  @override
  String toString() {
    final fields = [
      if (muted) 'muted',
      if (sourceDevice != null) 'deviceId($sourceDevice)',
      if (cameraPosition != null) 'camera($cameraPosition)',
      if (mediaTrackId != null) 'mediaTrack($mediaTrackId)',
    ];
    if (fields.isEmpty) {
      return 'published';
    }
    return fields.join(', ');
  }

  /// Returns a copy of this [LocalTrackState] with the given fields
  /// replaced with the new values.
  @override
  LocalTrackState copyWith({
    bool? muted,
    RtcMediaDevice? sourceDevice,
    CameraPosition? cameraPosition,
    @internal String? mediaTrackId,
  }) {
    return LocalTrackState._(
      muted: muted ?? this.muted,
      sourceDevice: sourceDevice ?? this.sourceDevice,
      cameraPosition: cameraPosition ?? this.cameraPosition,
      mediaTrackId: mediaTrackId ?? this.mediaTrackId,
    );
  }
}

class RemoteTrackState extends TrackState {
  const RemoteTrackState._({
    required super.muted,
    this.subscribed = false,
    this.received = false,
    this.mirrorVideo = false,
    this.audioSinkDevice,
    this.videoDimension,
    this.receivedMediaId,
  });

  final bool subscribed;
  final bool received;
  final RtcVideoDimension? videoDimension;

  /// Whether the video should be mirrored.
  final bool mirrorVideo;

  /// The sinkId of the audio output device to use
  /// in case it is an audio track.
  final RtcMediaDevice? audioSinkDevice;

  /// Identifies the media received for the track, which changes when the
  /// track is received again under the same id, such as after the publisher
  /// migrated.
  ///
  /// Not a value to read: it only changes [props], so the remote video
  /// rebuilds with the media received.
  @internal
  final String? receivedMediaId;

  @override
  List<Object?> get props => [
    subscribed,
    received,
    muted,
    mirrorVideo,
    audioSinkDevice,
    videoDimension,
    receivedMediaId,
  ];

  @override
  String toString() {
    final fields = [
      if (subscribed) 'subscribed',
      if (received) 'received',
      if (muted) 'muted',
      if (mirrorVideo) 'mirrorVideo',
      if (audioSinkDevice != null) 'audioSinkDevice($audioSinkDevice)',
      if (videoDimension != null)
        'videoDimension(width: ${videoDimension!.width}, height: ${videoDimension!.height})',
      if (receivedMediaId != null) 'receivedMedia($receivedMediaId)',
    ];

    if (fields.isEmpty) {
      return 'published';
    }

    return fields.join(', ');
  }

  /// Returns a copy of this [RemoteTrackState] with the given fields
  /// replaced with the new values.
  @override
  RemoteTrackState copyWith({
    bool? subscribed,
    bool? received,
    bool? muted,
    bool? mirrorVideo,
    RtcMediaDevice? audioSinkDevice,
    RtcVideoDimension? videoDimension,
    @internal String? receivedMediaId,
  }) {
    return RemoteTrackState._(
      subscribed: subscribed ?? this.subscribed,
      received: received ?? this.received,
      muted: muted ?? this.muted,
      mirrorVideo: mirrorVideo ?? this.mirrorVideo,
      audioSinkDevice: audioSinkDevice ?? this.audioSinkDevice,
      videoDimension: videoDimension ?? this.videoDimension,
      receivedMediaId: receivedMediaId ?? this.receivedMediaId,
    );
  }
}
