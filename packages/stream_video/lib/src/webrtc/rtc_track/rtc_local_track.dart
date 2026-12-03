import 'package:collection/collection.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;

import '../../../stream_video.dart';
import '../../exceptions/video_exception.dart';
import '../audio/audio_input_switcher.dart';
import '../rtc_media_device/device_enumeration_trigger.dart';
import '../webrtc_engine.dart';

const kLocalTrackIdPrefix = 'local';

typedef RtcLocalAudioTrack = RtcLocalTrack<AudioConstraints>;
typedef RtcLocalVideoTrack = RtcLocalTrack<VideoConstraints>;
typedef RtcLocalCameraTrack = RtcLocalTrack<CameraConstraints>;
typedef RtcLocalScreenShareTrack = RtcLocalTrack<ScreenShareConstraints>;

const _tag = 'SV:RtcLocalTrack';

class RtcLocalTrack<T extends MediaConstraints> extends RtcTrack {
  const RtcLocalTrack({
    required super.trackIdPrefix,
    required super.trackType,
    required super.mediaStream,
    required super.mediaTrack,
    required this.mediaConstraints,
    this.stopTrackOnMute = true,
    this.clonedTracks = const [],
    this.nativeFactory,
    this.capturedStream,
    super.videoDimension,
  });

  /// The stream captured from the device when [mediaStream] is what the
  /// local media filters made of it. Null when [mediaStream] is the capture
  /// itself.
  ///
  /// [stop] stops it along with [mediaStream].
  final rtc.MediaStream? capturedStream;

  /// The captured track: the first of [capturedStream], or [mediaTrack] when
  /// the track is not filtered into a stream of its own.
  rtc.MediaStreamTrack get capturedTrack {
    final captured = capturedStream;
    if (captured == null) return mediaTrack;
    final tracks = trackType == SfuTrackType.audio
        ? captured.getAudioTracks()
        : captured.getVideoTracks();
    return tracks.firstOrNull ?? mediaTrack;
  }

  /// Per-call native factory the track is pinned to. Carried on the track so
  /// [recreate] can target the same factory. Null on web, which has no
  /// per-call factory concept.
  final rtc.PeerConnectionFactory? nativeFactory;

  static Future<RtcLocalAudioTrack> audio({
    String trackIdPrefix = kLocalTrackIdPrefix,
    AudioConstraints constraints = const AudioConstraints(),
    rtc.PeerConnectionFactory? nativeFactory,
  }) async {
    streamLog.i(_tag, () => 'Creating audio track');

    final stream = await webRtcEngine.mediaDevices.getMedia(
      constraints,
      nativeFactory: nativeFactory,
    );
    final audioTrack = stream.getAudioTracks().firstOrNull;

    if (audioTrack == null) {
      streamLog.w(_tag, () => 'No audio track found');
      throw VideoException('No audio track found');
    }

    final track = RtcLocalTrack(
      trackIdPrefix: trackIdPrefix,
      trackType: SfuTrackType.audio,
      mediaStream: stream,
      mediaTrack: audioTrack,
      mediaConstraints: constraints,
      nativeFactory: nativeFactory,
    );

    return track;
  }

  static Future<RtcLocalCameraTrack> camera({
    String trackIdPrefix = kLocalTrackIdPrefix,
    CameraConstraints constraints = const CameraConstraints(),
    rtc.PeerConnectionFactory? nativeFactory,
  }) async {
    streamLog.i(_tag, () => 'Creating camera track');
    final stream = await webRtcEngine.mediaDevices.getMedia(
      constraints,
      nativeFactory: nativeFactory,
    );
    final videoTrack = stream.getVideoTracks().firstOrNull;

    if (videoTrack == null) {
      streamLog.w(_tag, () => 'No camera track found');
      throw VideoException('No camera track found');
    }

    final detectedFacingMode = _detectFacingModeFromTrack(
      videoTrack,
      fallbackFacingMode: constraints.facingMode,
    );

    final updatedConstraints = constraints.copyWith(
      facingMode: detectedFacingMode,
    );

    final track = RtcLocalTrack(
      trackIdPrefix: trackIdPrefix,
      trackType: SfuTrackType.video,
      mediaStream: stream,
      mediaTrack: videoTrack,
      mediaConstraints: updatedConstraints,
      nativeFactory: nativeFactory,
    );

    return track;
  }

  static Future<RtcLocalScreenShareTrack> screenShare({
    String trackIdPrefix = kLocalTrackIdPrefix,
    ScreenShareConstraints constraints = const ScreenShareConstraints(),
    rtc.PeerConnectionFactory? nativeFactory,
  }) async {
    streamLog.i(_tag, () => 'Creating screen share track');

    final stream = await webRtcEngine.mediaDevices.getMedia(
      constraints,
      nativeFactory: nativeFactory,
    );
    final videoTrack = stream.getVideoTracks().firstOrNull;

    if (videoTrack == null) {
      streamLog.w(_tag, () => 'No video track found');
      throw VideoException('No video track found');
    }

    final track = RtcLocalTrack(
      trackIdPrefix: trackIdPrefix,
      trackType: SfuTrackType.screenShare,
      mediaStream: stream,
      mediaTrack: videoTrack,
      mediaConstraints: constraints,
      nativeFactory: nativeFactory,
    );

    return track;
  }

  final List<rtc.MediaStreamTrack> clonedTracks;

  /// The media constraints used to create this track.
  ///
  /// This is used to recreate the track if needed.
  /// For example, if the user changes the camera.
  final T mediaConstraints;

  /// Whether to stop the track when the user mutes it.
  ///
  /// This is used to avoid the track indicator light remaining on.
  final bool stopTrackOnMute;

  @override
  Future<void> start() async {
    streamLog.i(_tag, () => 'Starting track: $trackId');
    // Enable the track.
    enable();
  }

  @override
  Future<void> stop() async {
    // Disable the track.
    disable();
    await _release();
  }

  /// Stops [mediaTrack], its clones and [mediaStream], leaving `enabled` as
  /// it is.
  Future<void> _release() async {
    streamLog.i(_tag, () => 'Stopping track: $trackId');
    await _stopMediaTracks();

    try {
      await mediaStream.dispose();
    } catch (e) {
      streamLog.w(_tag, () => 'Error disposing mediaStream: $e');
    }

    if (capturedStream case final captured?) {
      try {
        for (final track in captured.getTracks()) {
          await track.stop();
        }
        await captured.dispose();
      } catch (e) {
        streamLog.w(_tag, () => 'Error stopping the captured stream: $e');
      }
    }
  }

  /// Stops [mediaTrack], its clones and the other tracks of [mediaStream],
  /// such as the tab audio a screen share captures alongside its video.
  /// Disposing the stream does not stop those on web.
  Future<void> _stopMediaTracks() async {
    try {
      await mediaTrack.stop();
    } catch (e) {
      streamLog.w(_tag, () => 'Error stopping mediaTrack: $e');
    }

    await _stopClones();

    final List<rtc.MediaStreamTrack> streamTracks;
    try {
      streamTracks = mediaStream.getTracks();
    } catch (e) {
      streamLog.w(_tag, () => 'Error reading the mediaStream tracks: $e');
      return;
    }

    for (final track in streamTracks) {
      if (track.id == mediaTrack.id) continue;
      try {
        await track.stop();
      } catch (e) {
        streamLog.w(_tag, () => 'Error stopping track ${track.id}: $e');
      }
    }
  }

  /// Stops the clones given to senders, but not [mediaTrack] or
  /// [mediaStream], so the device keeps capturing for whoever else holds the
  /// track.
  Future<void> stopClones() async {
    streamLog.i(_tag, () => 'Stopping clones of track: $trackId');
    await _stopClones();
  }

  Future<void> _stopClones() async {
    for (final track in clonedTracks) {
      try {
        await track.stop();
      } catch (e) {
        streamLog.w(_tag, () => 'Error stopping clone ${track.id}: $e');
      }
    }
  }

  @override
  void enable() {
    // Return if the track is already enabled.
    if (mediaTrack.enabled) return;

    streamLog.i(_tag, () => 'Enabling track $trackId');
    try {
      mediaTrack.enabled = true;

      for (final track in clonedTracks) {
        track.enabled = true;
      }
    } catch (_) {
      streamLog.w(_tag, () => 'Failed to enable track $trackId');
    }
  }

  @override
  void disable() {
    // Return if the track is already disabled.
    if (!mediaTrack.enabled) return;

    streamLog.i(_tag, () => 'Disabling track $trackId');
    try {
      mediaTrack.enabled = false;
      for (final track in clonedTracks) {
        track.enabled = false;
      }
    } catch (_) {
      streamLog.w(_tag, () => 'Failed to disable track $trackId');
    }
  }

  @override
  RtcLocalTrack<T> copyWith({
    String? trackIdPrefix,
    SfuTrackType? trackType,
    rtc.MediaStream? mediaStream,
    rtc.MediaStreamTrack? mediaTrack,
    T? mediaConstraints,
    bool? stopTrackOnMute,
    RtcVideoDimension? videoDimension,
    List<rtc.MediaStreamTrack>? clonedTracks,
    rtc.PeerConnectionFactory? nativeFactory,
  }) {
    return RtcLocalTrack(
      trackIdPrefix: trackIdPrefix ?? this.trackIdPrefix,
      trackType: trackType ?? this.trackType,
      mediaStream: mediaStream ?? this.mediaStream,
      mediaTrack: mediaTrack ?? this.mediaTrack,
      mediaConstraints: mediaConstraints ?? this.mediaConstraints,
      stopTrackOnMute: stopTrackOnMute ?? this.stopTrackOnMute,
      videoDimension: videoDimension ?? this.videoDimension,
      clonedTracks: clonedTracks ?? this.clonedTracks,
      nativeFactory: nativeFactory ?? this.nativeFactory,
      capturedStream: capturedStream,
    );
  }

  /// This track sending [stream] and its [track], made of [capturedStream]
  /// by the local media filters. A null [capturedStream] means [stream] is
  /// the capture itself.
  RtcLocalTrack<T> withMedia({
    required rtc.MediaStream stream,
    required rtc.MediaStreamTrack track,
    required rtc.MediaStream? capturedStream,
  }) {
    return RtcLocalTrack(
      trackIdPrefix: trackIdPrefix,
      trackType: trackType,
      mediaStream: stream,
      mediaTrack: track,
      mediaConstraints: mediaConstraints,
      stopTrackOnMute: stopTrackOnMute,
      videoDimension: videoDimension,
      clonedTracks: clonedTracks,
      nativeFactory: nativeFactory,
      capturedStream: capturedStream,
    );
  }

  /// Recreates the track with new [mediaConstraints] and sends the new
  /// capture on [transceivers].
  Future<RtcLocalTrack<T>> recreate(
    List<rtc.RTCRtpTransceiver> transceivers, {
    T? mediaConstraints,
  }) async {
    final captured = await recapture(mediaConstraints: mediaConstraints);
    try {
      return await captured.sendOn(transceivers);
    } catch (_) {
      await captured.stop();
      // This capture is released too, so it reads as muted.
      disable();
      rethrow;
    }
  }

  /// Stops this track and captures it again with [mediaConstraints], or its
  /// own when null, on the same per-call factory. The new capture has no
  /// clones and is on no sender yet.
  ///
  /// The track is replaced, not muted, so it stays enabled while the new
  /// capture is acquired: an announce made meanwhile reads it as enabled and
  /// tells the SFU it is unmuted. If the capture fails nothing replaces it,
  /// and it is disabled like any stopped track. A caller that fails after
  /// the capture succeeded disables it the same way.
  Future<RtcLocalTrack<T>> recapture({T? mediaConstraints}) async {
    streamLog.i(_tag, () => 'Recapturing track: $trackId');

    await _release();

    final constraints = mediaConstraints ?? this.mediaConstraints;
    final newStream = await _captureOrDisable(constraints);

    return withMedia(
      stream: newStream,
      track: newStream.getTracks().first,
      capturedStream: null,
    ).copyWith(mediaConstraints: constraints, clonedTracks: const []);
  }

  /// Captures a stream with [constraints] on the same per-call factory.
  /// When that fails nothing replaces the released capture, so this track
  /// is disabled like any stopped track.
  Future<rtc.MediaStream> _captureOrDisable(T constraints) async {
    try {
      return await webRtcEngine.mediaDevices.getMedia(
        constraints,
        nativeFactory: nativeFactory,
      );
    } catch (_) {
      disable();
      rethrow;
    }
  }

  /// Sends a clone of this track on every one of [transceivers] that is
  /// sending a track, and returns this track carrying those clones. When one
  /// fails, the clones made so far are stopped.
  Future<RtcLocalTrack<T>> sendOn(
    List<rtc.RTCRtpTransceiver> transceivers,
  ) async {
    final clonedTracks = <rtc.MediaStreamTrack>[];

    try {
      for (final transceiver in transceivers) {
        if (transceiver.sender.track == null) continue;

        final clonedTrack = await mediaTrack.clone();
        clonedTracks.add(clonedTrack);

        streamLog.i(_tag, () => 'Replacing track on sender');
        await transceiver.sender.replaceTrack(clonedTrack);
      }
    } catch (_) {
      await copyWith(clonedTracks: clonedTracks).stopClones();
      rethrow;
    }

    return copyWith(clonedTracks: clonedTracks);
  }

  @override
  String toString() {
    return 'RtcLocalTrack{trackIdPrefix: $trackIdPrefix, '
        'trackType: $trackType, stream.id: ${mediaStream.id}';
  }
}

const _cameraTag = 'SV:RtcLocalCameraTrack';

/// Detects the facing mode from a video track.
FacingMode _detectFacingModeFromTrack(
  rtc.MediaStreamTrack videoTrack, {
  required FacingMode fallbackFacingMode,
  String? deviceLabel,
}) {
  try {
    final settings = videoTrack.getSettings();
    final settingsFacingMode = settings['facingMode'];

    if (settingsFacingMode != null) {
      return FacingMode.fromAlias(settingsFacingMode);
    } else {
      // Try to infer from device label if available
      if (deviceLabel != null) {
        return _inferFacingModeFromLabel(deviceLabel, fallbackFacingMode);
      }
    }
  } catch (e) {
    if (deviceLabel != null) {
      return _inferFacingModeFromLabel(deviceLabel, fallbackFacingMode);
    }
  }

  return fallbackFacingMode;
}

FacingMode _inferFacingModeFromLabel(String label, FacingMode fallback) {
  final lowerLabel = label.toLowerCase();
  if (lowerLabel.contains('back') ||
      lowerLabel.contains('rear') ||
      lowerLabel.contains('environment')) {
    return FacingMode.environment;
  } else if (lowerLabel.contains('front')) {
    return FacingMode.user;
  }

  return fallback;
}

extension RtcLocalCameraTrackHardwareExt on RtcLocalCameraTrack {
  Future<RtcLocalCameraTrack> flipCamera() async {
    streamLog.i(_cameraTag, () => 'Flipping camera');

    final capabilities = webRtcEngine.capabilities;
    if (!capabilities.supportsCameraSwitch) {
      streamLog.w(
        _cameraTag,
        () => 'Flipping camera is not supported by $capabilities',
      );
      throw UnsupportedError(
        'Flipping camera is not supported on this platform',
      );
    }

    final isFrontCamera = await webRtcEngine.camera.switchCamera(
      capturedTrack,
    );

    final mediaDevicesResult = await RtcMediaDeviceNotifier.instance
        .enumerateDevicesFor(
          DeviceEnumerationTrigger.flipCamera,
          kind: RtcMediaDeviceKind.videoInput,
        );

    final mediaDevices = mediaDevicesResult.foldResult(
      success: (success) => success.data,
      failure: (failure) => <RtcMediaDevice>[],
    );

    final currentCamera = mediaDevices
        .where(
          (d) =>
              d.label.toLowerCase().contains(isFrontCamera ? 'front' : 'back'),
        )
        .firstOrNull;

    return copyWith(
      mediaConstraints: mediaConstraints.copyWith(
        facingMode: isFrontCamera ? FacingMode.user : FacingMode.environment,
        deviceId: currentCamera?.id,
      ),
    );
  }

  Future<RtcLocalCameraTrack> selectVideoInput(
    RtcMediaDevice device,
    List<rtc.RTCRtpTransceiver> transceivers,
  ) async {
    streamLog.i(_cameraTag, () => 'Selecting camera input: $device');

    final currentDeviceId = mediaConstraints.deviceId;
    // Check if the device is already selected.
    if (currentDeviceId == device.id) {
      streamLog.i(_cameraTag, () => 'Video input already selected: $device');
      return this;
    }

    // recreate the track with new deviceId.
    final updatedTrack = await recreate(
      transceivers,
      mediaConstraints: mediaConstraints.copyWith(
        deviceId: device.id,
      ),
    );

    return updatedTrack.withFacingModeOf(
      device,
      fallback: mediaConstraints.facingMode,
    );
  }

  /// This track with the facing mode its capture reports. When it reports
  /// none, the facing mode is inferred from [device]'s label, and is
  /// [fallback] when the label does not tell either.
  RtcLocalCameraTrack withFacingModeOf(
    RtcMediaDevice device, {
    required FacingMode fallback,
  }) {
    final facingMode = _detectFacingModeFromTrack(
      capturedTrack,
      fallbackFacingMode: fallback,
      deviceLabel: device.label,
    );

    return copyWith(
      mediaConstraints: mediaConstraints.copyWith(facingMode: facingMode),
    );
  }
}

const _audioTag = 'SV:RtcLocalAudioTrack';

extension RtcLocalAudioTrackHardwareExt on RtcLocalAudioTrack {
  Future<RtcLocalAudioTrack> selectAudioInput(
    List<rtc.RTCRtpTransceiver> transceivers,
    RtcMediaDevice device,
  ) async {
    streamLog.i(_audioTag, () => 'Selecting audio input: $device');

    final currentDeviceId = mediaConstraints.deviceId;
    // Check if the device is already selected.
    if (currentDeviceId == device.id) {
      streamLog.i(_audioTag, () => 'Audio input already selected: $device');
      return this;
    }

    return AudioInputSwitcher.forPlatform().switchTrack(
      this,
      transceivers,
      device,
    );
  }
}
