import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:logger/logger.dart';

import '../../../stream_webrtc_flutter_audio_only.dart';
import 'native_logs_listener.dart';

class Helper {
  /// Set Logger object for webrtc;
  ///
  /// Params:
  ///
  /// "severity": possible values: ['verbose', 'info', 'warning', 'error', 'none']
  static void setLogger(Logger logger, [String severity = 'none']) {
    NativeLogsListener.instance.setLogger(logger, severity);
  }

  static Future<List<MediaDeviceInfo>> enumerateDevices(String type) async {
    final devices = await navigator.mediaDevices.enumerateDevices();
    return devices.where((d) => d.kind == type).toList();
  }

  /// Return the available cameras
  ///
  /// Note: Make sure to call this gettet after
  /// navigator.mediaDevices.getUserMedia(), otherwise the devices will not be
  /// listed.
  static Future<List<MediaDeviceInfo>> get cameras =>
      enumerateDevices('videoinput');

  /// Return the available audiooutputs
  ///
  /// Note: Make sure to call this gettet after
  /// navigator.mediaDevices.getUserMedia(), otherwise the devices will not be
  /// listed.
  static Future<List<MediaDeviceInfo>> get audiooutputs =>
      enumerateDevices('audiooutput');

  /// For web implementation, make sure to pass the target deviceId
  static Future<bool> switchCamera(
    MediaStreamTrack track, [
    String? deviceId,
    MediaStream? stream,
  ]) async {
    if (track.kind != 'video') {
      throw 'The is not a video track => $track';
    }

    if (!kIsWeb) {
      return WebRTC.invokeMethod(
        'mediaStreamTrackSwitchCamera',
        <String, dynamic>{'trackId': track.id},
      ).then((value) => value ?? false);
    }

    if (deviceId == null) throw 'You need to specify the deviceId';
    if (stream == null) throw 'You need to specify the stream';

    final cams = await cameras;
    if (!cams.any((e) => e.deviceId == deviceId)) {
      throw 'The provided deviceId is not available, make sure to retreive the deviceId from Helper.cammeras()';
    }

    // stop only video tracks
    // so that we can recapture video track
    stream.getVideoTracks().forEach((track) {
      track.stop();
      stream.removeTrack(track);
    });

    final mediaConstraints = {
      'audio': false, // NO need to capture audio again
      'video': {'deviceId': deviceId},
    };

    final newStream = await openCamera(mediaConstraints);
    final newCamTrack = newStream.getVideoTracks()[0];

    await stream.addTrack(newCamTrack);

    return Future.value(true);
  }

  static Future<void> setZoom(MediaStreamTrack videoTrack, double zoomLevel) =>
      CameraUtils.setZoom(videoTrack, zoomLevel);

  static Future<void> setFocusMode(
    MediaStreamTrack videoTrack,
    CameraFocusMode focusMode,
  ) => CameraUtils.setFocusMode(videoTrack, focusMode);

  static Future<void> setFocusPoint(
    MediaStreamTrack videoTrack,
    Point<double>? point,
  ) => CameraUtils.setFocusPoint(videoTrack, point);

  static Future<void> setExposureMode(
    MediaStreamTrack videoTrack,
    CameraExposureMode exposureMode,
  ) => CameraUtils.setExposureMode(videoTrack, exposureMode);

  static Future<void> setExposurePoint(
    MediaStreamTrack videoTrack,
    Point<double>? point,
  ) => CameraUtils.setExposurePoint(videoTrack, point);

  /// Used to select a specific audio output device.
  ///
  /// Note: This method is only used for Flutter native,
  /// supported on iOS/Android/macOS/Windows.
  ///
  /// Android/macOS/Windows: Can be used to switch all output devices.
  /// iOS: you can only switch directly between the
  /// speaker and the preferred device
  /// web: flutter web can use RTCVideoRenderer.audioOutput instead
  static Future<void> selectAudioOutput(String deviceId) async {
    await navigator.mediaDevices.selectAudioOutput(
      AudioOutputOptions(deviceId: deviceId),
    );
  }

  /// Set audio input device for Flutter native
  /// Note: The usual practice in flutter web is to use deviceId as the
  /// `getUserMedia` parameter to get a new audio track and replace it with the
  ///  audio track in the original rtpsender.
  static Future<void> selectAudioInput(String deviceId) =>
      NativeAudioManagement.selectAudioInput(deviceId);

  /// Enable or disable speakerphone
  /// for iOS/Android only
  static Future<void> setSpeakerphoneOn(bool enable) =>
      NativeAudioManagement.setSpeakerphoneOn(enable);

  /// Ensure audio session
  /// for iOS only
  static Future<void> ensureiOSAudioSession() =>
      IosAudioManagement.ensureAudioSession();

  /// Enable speakerphone, but use bluetooth if audio output device available
  /// for iOS/Android only
  static Future<void> setSpeakerphoneOnButPreferBluetooth() =>
      NativeAudioManagement.setSpeakerphoneOnButPreferBluetooth();

  /// To select a a specific camera, you need to set constraints
  /// eg.
  /// var constraints = {
  ///      'audio': true,
  ///      'video': {
  ///          'deviceId': Helper.cameras[0].deviceId,
  ///          }
  ///      };
  ///
  /// var stream = await Helper.openCamera(constraints);
  ///
  static Future<MediaStream> openCamera(Map<String, dynamic> mediaConstraints) {
    return navigator.mediaDevices.getUserMedia(mediaConstraints);
  }

  /// Set the volume for Flutter native
  static Future<void> setVolume(double volume, MediaStreamTrack track) =>
      NativeAudioManagement.setVolume(volume, track);

  /// Set the microphone mute/unmute for Flutter native
  static Future<void> setMicrophoneMute(bool mute, MediaStreamTrack track) =>
      NativeAudioManagement.setMicrophoneMute(mute, track);

  /// Resume remote audio playout after a pause (iOS/macOS WebRTC ADM, Android track volume restore)
  static Future<void> resumeAudioPlayout() =>
      NativeAudioManagement.resumeAudioPlayout();

  /// Pause remote audio playout (iOS/macOS via ADM, Android by muting remote tracks)
  static Future<void> pauseAudioPlayout() =>
      NativeAudioManagement.pauseAudioPlayout();

  /// Set the audio configuration to for Android.
  /// Must be set before initiating a WebRTC session. Mid session, the audio
  /// mode applies at once and the volume-key stream on the next output
  /// selection; `manageAudioFocus` switches focus handling for the call in
  /// progress as [setAndroidAudioFocusManaged] does, and the focus fields
  /// apply to later focus requests for it.
  static Future<void> setAndroidAudioConfiguration(
    AndroidAudioConfiguration androidAudioConfiguration,
  ) => AndroidNativeAudioManagement.setAndroidAudioConfiguration(
    androidAudioConfiguration,
  );

  /// After Android app finishes a session, on audio focus loss, clear the active communication device.
  static Future<void> clearAndroidCommunicationDevice() =>
      WebRTC.invokeMethod('clearAndroidCommunicationDevice');

  /// Requests Android audio focus again for the call's audio after a loss.
  ///
  /// Does nothing while no call's audio runs or audio focus is not managed.
  /// The request is made asynchronously and its outcome is not returned; a
  /// granted request ends the interruption reported on
  /// `platformEvents.onInterruption`.
  static Future<void> regainAndroidAudioFocus() async {
    if (WebRTC.platformIsAndroid) {
      return WebRTC.invokeMethod('regainAndroidAudioFocus');
    } else {
      throw Exception('regainAndroidAudioFocus is only supported on Android');
    }
  }

  /// Switches whether WebRTC manages Android audio focus, also while a call's
  /// audio runs, such as for a call the system's call framework (Telecom) holds
  /// and manages focus for.
  ///
  /// Switched off while a call's audio runs, the focus held for it is given
  /// up, which ends an interruption a focus loss started; the audio mode and
  /// routing stay. Switched on, focus is requested for it. While no call's
  /// audio runs, it applies to the next call. Done asynchronously.
  static Future<void> setAndroidAudioFocusManaged(bool managed) async {
    if (WebRTC.platformIsAndroid) {
      return WebRTC.invokeMethod(
        'setAndroidAudioFocusManaged',
        <String, dynamic>{'managed': managed},
      );
    } else {
      throw Exception(
        'setAndroidAudioFocusManaged is only supported on Android',
      );
    }
  }

  /// Tells WebRTC whether the system manages Android audio focus for the call
  /// in progress, such as Telecom for a call it holds.
  ///
  /// While it does, WebRTC manages no audio focus, whatever
  /// `manageAudioFocus` or [setAndroidAudioFocusManaged] say, and gives up
  /// focus it holds for the call; once it no longer does, those apply again.
  /// Done asynchronously.
  static Future<void> setAndroidAudioFocusHandledBySystem(
    bool handledBySystem,
  ) async {
    if (WebRTC.platformIsAndroid) {
      return WebRTC.invokeMethod(
        'setAndroidAudioFocusHandledBySystem',
        <String, dynamic>{'handledBySystem': handledBySystem},
      );
    } else {
      throw Exception(
        'setAndroidAudioFocusHandledBySystem is only supported on Android',
      );
    }
  }

  /// Set the audio configuration for iOS
  static Future<void> setAppleAudioConfiguration(
    AppleAudioConfiguration appleAudioConfiguration,
  ) => AppleNativeAudioManagement.setAppleAudioConfiguration(
    appleAudioConfiguration,
  );

  /// Set the audio configuration for iOS
  static Future<void> setAppleAudioIOMode(
    AppleAudioIOMode mode, {
    bool preferSpeakerOutput = false,
  }) => AppleNativeAudioManagement.setAppleAudioConfiguration(
    AppleNativeAudioManagement.getAppleAudioConfigurationForMode(
      mode,
      preferSpeakerOutput: preferSpeakerOutput,
    ),
  );

  /// Request capture permission for Android.
  ///
  /// When [fullScreenOnly] is true and running on Android 14+ (API 34), the
  /// MediaProjection consent dialog only offers entire-screen capture and the
  /// single-app option is removed (via
  /// `MediaProjectionConfig.createConfigForDefaultDisplay()`). Has no effect on
  /// older Android versions. Defaults to false, which keeps the platform's
  /// default user-choice dialog.
  static Future<bool> requestCapturePermission({
    bool fullScreenOnly = false,
  }) async {
    if (WebRTC.platformIsAndroid) {
      return await WebRTC.invokeMethod(
        'requestCapturePermission',
        <String, dynamic>{'fullScreenOnly': fullScreenOnly},
      );
    } else {
      throw Exception('requestCapturePermission only support for Android');
    }
  }

  /// Enable or disable iOS multitasking camera access (iOS only).
  static Future<bool> enableIOSMultitaskingCameraAccess(bool enable) =>
      IosAudioManagement.enableMultitaskingCameraAccess(enable);

  /// Whether the capture session in use supports camera access while
  /// multitasking (iOS only).
  ///
  /// Returns `null` when there is no capture session to ask, which is the case
  /// until the camera is started.
  static Future<bool?> isIOSMultitaskingCameraAccessSupported() =>
      IosAudioManagement.isMultitaskingCameraAccessSupported();

  /// Trigger the iOS audio route selection UI (iOS only).
  static Future<void> triggeriOSAudioRouteSelectionUI() =>
      IosAudioManagement.triggerAudioRouteSelectionUI();

  /// Set whether stereo playout is preferred (iOS only).
  ///
  /// When enabled, the native layer configures the ADM for stereo playout,
  /// bypasses voice processing, and monitors audio route changes.
  ///
  /// Mutually exclusive with "speaking while muted" detection: bypassing voice
  /// processing moves the ADM's mute to the input mixer, so
  /// `NativePeerConnectionFactory.setMicrophoneMuted` still mutes capture but
  /// emits no `onSpeechActivityChanged` events while muted.
  static Future<void> setiOSStereoPlayoutPreferred(bool preferred) =>
      IosAudioManagement.setStereoPlayoutPreferred(preferred);

  /// Returns whether stereo playout is currently enabled (iOS only).
  static Future<bool> isiOSStereoPlayoutEnabled() =>
      IosAudioManagement.isStereoPlayoutEnabled();

  /// Refreshes the stereo playout state on the ADM (iOS only).
  ///
  /// Re-evaluates whether stereo playout should be active based on the
  /// current audio route and device capabilities.
  static Future<void> refreshiOSStereoPlayoutState() =>
      IosAudioManagement.refreshStereoPlayoutState();
}
