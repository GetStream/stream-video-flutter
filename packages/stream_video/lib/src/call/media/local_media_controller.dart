import 'dart:async';
import 'dart:math';

import 'package:async/async.dart' show CancelableOperation;
import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:stream_core/stream_core.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart';
import 'package:synchronized/synchronized.dart';

import '../../../open_api/video/coordinator/api.dart' hide User;
import '../../audio/platform_audio_controller.dart';
import '../../call_state.dart';
import '../../errors/stream_video_exception.dart';
import '../../internal/_background_mute_policy.dart';
import '../../logger/impl/tagged_logger.dart';
import '../../models/audio_configuration_policy.dart';
import '../../models/models.dart';
import '../../sfu/data/models/sfu_track_type.dart';
import '../../utils/extensions.dart';
import '../../utils/future.dart';
import '../../utils/none.dart';
import '../../utils/result.dart';
import '../../webrtc/apple_audio_route.dart';
import '../../webrtc/media/media_constraints.dart';
import '../../webrtc/media/screen_share_source.dart';
import '../../webrtc/model/rtc_video_parameters.dart';
import '../../webrtc/rtc_manager.dart';
import '../../webrtc/rtc_media_device/device_enumeration_trigger.dart';
import '../../webrtc/rtc_media_device/rtc_media_device.dart';
import '../../webrtc/rtc_media_device/rtc_media_device_notifier.dart';
import '../../webrtc/rtc_track/rtc_track.dart';
import '../../webrtc/webrtc_engine.dart';
import '../call_connect_options.dart';
import '../call_events.dart';
import '../hls/call_hls_playback.dart';
import '../session/call_session.dart';
import '../state/call_state_notifier.dart';
import '../stats/sfu_stats_reporter.dart';
import 'audio_output_follower.dart';
import 'ios_broadcast_screen_share.dart';
import 'local_media_filters.dart';

/// Owns a call's connect options and its local media: the camera,
/// microphone and screen share, and the audio and video devices.
@internal
class LocalMediaController {
  LocalMediaController({
    required this._stateManager,
    required this._session,
    required this._sfuStatsReporter,
    required this._hasPermission,
    required this._rtcMediaDeviceNotifier,
    required this._audioConfigurationPolicy,
    required this._muteVideoWhenInBackground,
    required this._muteAudioWhenInBackground,
    required this._onMicrophoneMuted,
    required this._onAudioOutputDeviceSet,
    required this._activeCalls,
    required this._onCallEvent,
    required this._logger,
    AudioFilter? Function()? audioProcessorFilter,
    this._hlsPlayback,
    this._supersededSessions,
  }) : _audioProcessorFilter = audioProcessorFilter;

  final CallStateNotifier _stateManager;
  final CallSession? Function() _session;

  /// The sessions the current one replaced, which send until it took over.
  final Iterable<CallSession> Function()? _supersededSessions;
  final SfuStatsReporter? Function() _sfuStatsReporter;
  final bool Function(CallPermission permission) _hasPermission;
  final RtcMediaDeviceNotifier Function() _rtcMediaDeviceNotifier;
  final AudioConfigurationPolicy Function() _audioConfigurationPolicy;
  final bool Function() _muteVideoWhenInBackground;
  final bool Function() _muteAudioWhenInBackground;
  final Future<void> Function(bool muted) _onMicrophoneMuted;

  /// Mirrors an output WebRTC now uses into the system call, whose route can
  /// win over WebRTC's. Not awaited.
  final Future<void> Function(RtcMediaDevice device) _onAudioOutputDeviceSet;

  /// The controllers of the client's active calls, which share an iOS
  /// broadcast no call requested.
  final List<LocalMediaController> Function() _activeCalls;

  /// Delivers an event this controller raises on the call's events.
  final void Function(StreamCallEvent event) _onCallEvent;
  final TaggedLogger _logger;

  /// The filter of the client's audio processor, run after the app's
  /// microphone filter.
  final AudioFilter? Function()? _audioProcessorFilter;

  /// The HLS playback of a call joined over HLS, which plays its audio.
  final CallHlsPlayback? Function()? _hlsPlayback;

  final _multitaskingCameraLock = Lock();
  final _backgroundLock = Lock();
  final _sfuStatsTimers = <CancelableOperation<void>>{};

  /// Whether going to the background turned the camera off, so coming back
  /// turns it on again.
  bool _cameraMutedInBackground = false;

  /// Whether going to the background turned the microphone off, so coming
  /// back turns it on again.
  bool _microphoneMutedInBackground = false;

  /// Whether the app is in the background, between [onAppPaused] and
  /// [onAppResumed].
  bool _isAppPaused = false;

  /// The screen share through the iOS broadcast extension.
  late final IosBroadcastScreenShare _broadcast = IosBroadcastScreenShare(
    stateManager: _stateManager,
    session: _session,
    hasApplied: _hasAppliedInCurrentConnect,
    applyScreenShare: _applyScreenShare,
    readConnectOptions: () => _connectOptions,
    writeConnectOptions: (options) => _connectOptions = options,
    defaultConstraints: _defaultScreenShareConstraints,
    hasPermission: _hasPermission,
    rtcMediaDeviceNotifier: _rtcMediaDeviceNotifier,
    activeCalls: () => [for (final media in _activeCalls()) media._broadcast],
    onCallEvent: _onCallEvent,
    logger: _logger,
  );

  /// Whether the platform interrupts the call's audio with the microphone to
  /// be off for it.
  bool _muteMicrophoneWhileInterrupted = false;

  /// Whether the microphone was turned off for an interruption, and is to be
  /// turned back on when it ends.
  bool _microphoneMutedByInterruption = false;

  CallConnectOptions _connectOptions = const CallConnectOptions();

  /// The options [setConnectOptions] set last. Each join attempt merges them
  /// over the call settings, until a session applies the options.
  CallConnectOptions? _connectOptionsOverride;

  /// Whether the override names an output the app chose, rather than one it
  /// copied from [connectOptions] along with the fields it changed.
  bool _overrideChoosesOutput = false;

  /// The camera resolution [setCameraTargetResolution] asked for. It wins
  /// over the call settings each time they are applied.
  StreamTargetResolution? _requestedTargetResolution;

  /// Whether a join has applied the call settings, after which a change is
  /// also merged into the resolved options.
  bool _joinSettingsApplied = false;

  /// The session that started applying the options. While it is the call's
  /// session, they can only change through the device methods.
  CallSession? _optionsAppliedBy;

  /// The session that last finished applying the options, also when the
  /// apply failed.
  CallSession? _optionsAppliedTo;

  /// How far the running apply is with each device whose option it has yet to
  /// finish. Every apply has its own map, so one that another session overtook
  /// does not touch the newer one's.
  Map<SfuTrackType, _OptionStage> _optionStages = const {};

  /// The camera and microphone turned off while the call was connecting, each
  /// with the option it had. Kept until the device is turned on again or a new
  /// join starts, because a join retry resolves the options from the call
  /// settings again.
  final _turnedOff = <SfuTrackType, TrackOption>{};

  /// The call's status when [_optionsAppliedTo] finished applying them.
  CallStatus? _optionsAppliedDuring;

  /// Whether the connect options' audio output went to the system route on
  /// join. A rejoin or a migration applies it again to WebRTC only: the
  /// system may have moved the route since, to a car or a headset.
  bool _audioOutputRoutedOnJoin = false;

  /// Whether the call settings ask for the speaker over the earpiece, kept
  /// from the join to pick the call's default output again as outputs come
  /// and go.
  bool _speakerPreferredBySettings = false;

  CallState get _state => _stateManager.callState;

  /// The filter chains run on every local capture.
  late final filters = LocalMediaFilters(
    audioProcessorFilter: _audioProcessorFilter,
    logger: _logger,
  )..onOutputChanged = _refilterSent;

  /// Stops [track], a capture the call does not keep, and drops the filter
  /// chain run on it.
  Future<void> _stopAndRelease(RtcLocalTrack track) async {
    await track.stop();
    await filters.release(track);
  }

  Future<Result<None>> _refilterSent(SfuTrackType kind) async {
    final session = _session();
    if (session == null) return const Result.success(none);
    final result = await session.refilterLocalTrack(kind);
    final local = _state.localParticipant;
    if (result.isSuccess && local != null) {
      final sentId = session.getTrack(local.trackIdPrefix, kind)?.mediaTrack.id;
      if (sentId != null) {
        _stateManager.participantSetLocalMediaTrack(
          trackType: kind,
          mediaTrackId: sentId,
        );
      }
    }
    return result;
  }

  /// The app's camera filter.
  VideoFilter? get videoFilter => filters.videoFilter;

  /// The app's microphone filter.
  AudioFilter? get audioFilter => filters.audioFilter;

  /// Sets the app's camera filter, applied to the camera in use and to every
  /// later capture. Null removes it.
  Future<Result<None>> setVideoFilter(VideoFilter? filter) async {
    final result = await filters.setVideoFilter(filter);
    return result.map((_) => none);
  }

  /// Sets the app's microphone filter, applied to the microphone in use and
  /// to every later capture. Null removes it.
  Future<Result<None>> setAudioFilter(AudioFilter? filter) async {
    final result = await filters.setAudioFilter(filter);
    return result.map((_) => none);
  }

  /// Stops the filters on the local captures, before they are released.
  Future<void> releaseFilters() => filters.stopAll();

  /// The options the next session starts with: an override set before the
  /// join, or the options the call resolved.
  CallConnectOptions get connectOptions => _joinSettingsApplied
      ? _connectOptions
      : _connectOptionsOverride ?? _connectOptions;

  /// Changes the options the pending join applies. Fails once the call's
  /// session has started applying them.
  Result<None> setConnectOptions(CallConnectOptions connectOptions) {
    // A session that failed and was replaced, as by a join retry, leaves the
    // options to the next one.
    final appliedBy = _optionsAppliedBy;
    if (appliedBy != null && identical(appliedBy, _session())) {
      _logger.w(
        () =>
            '[setConnectOptions] rejected (the session already applied the '
            'connect options)',
      );
      return failureWithError(
        'The session already applied the connect options. Change the devices '
        'through the call instead.',
      );
    }

    _logger.d(() => '[setConnectOptions] connectOptions: $connectOptions');
    // A device these options turn on is no longer off by the user's choice.
    _turnedOff.removeWhere(
      (trackType, _) => !_deviceOption(connectOptions, trackType).isDisabled,
    );
    // Options read from the call and written back with another field changed
    // carry its default output along, which is no choice of the app's.
    final output = connectOptions.audioOutputDevice;
    final changesOutput =
        output != null && output != this.connectOptions.audioOutputDevice;
    _overrideChoosesOutput =
        output != null && (changesOutput || _overrideChoosesOutput);
    _connectOptionsOverride = connectOptions;
    if (_joinSettingsApplied) {
      _connectOptions = _connectOptions.merge(connectOptions);
      if (changesOutput) _stateManager.audioOutputSelectedByUser = true;
    }
    return const Result.success(none);
  }

  /// Forgets what was turned off during an earlier join.
  void onJoinStarted() => _turnedOff.clear();

  /// The tracks the app provided for the devices turned off since, which no
  /// session has taken.
  Iterable<RtcLocalTrack> get turnedOffTracks =>
      _turnedOff.values.map((option) => option.trackOrNull).nonNulls;

  /// Resolves the connect options for a join from [settings], then merges
  /// [joinOptions] and an override over them. An iOS broadcast that started
  /// before keeps its screen share option.
  Future<void> applyJoinSettings(
    CallSettings settings, {
    CallConnectOptions? joinOptions,
  }) async {
    await _broadcast.keepBroadcastOptionThrough(() async {
      await applyCallSettings(settings);

      if (joinOptions != null) {
        _connectOptions = _connectOptions.merge(joinOptions);
      }

      if (_connectOptionsOverride case final override?) {
        _connectOptions = _connectOptions.merge(override);
      }
    });

    for (final trackType in [..._turnedOff.keys]) {
      final option = _deviceOption(_connectOptions, trackType);
      if (!option.isDisabled) {
        // The join's options name a provided track again on a retry, also when
        // an earlier attempt already stopped it.
        final stopped = option.isProvided && !_turnedOff[trackType]!.isProvided;
        _turnedOff[trackType] = stopped ? TrackOption.enabled() : option;
      }
      _setDeviceOption(trackType, TrackOption.disabled());
    }

    // An output the app joins with is its choice, which stays as the user's
    // would, also when it is the one the settings ask for.
    _stateManager.audioOutputSelectedByUser =
        joinOptions?.audioOutputDevice != null || _overrideChoosesOutput;
    _joinSettingsApplied = true;
  }

  /// Writes the camera, microphone and camera facing [settings] ask for over
  /// the resolved connect options, without enumerating devices.
  ///
  /// A call built from ringing metadata has not fetched the call, so this lets
  /// the incoming screen show what the join turns on. An override set with
  /// [setConnectOptions] still wins, and [applyCallSettings] writes the same
  /// values again at join.
  void applyRingingSettings(CallSettings settings) {
    _connectOptions = _connectOptions.copyWith(
      camera: TrackOption.fromSetting(
        enabled: settings.video.cameraDefaultOn,
      ),
      microphone: TrackOption.fromSetting(
        enabled: settings.audio.micDefaultOn,
      ),
      cameraFacingMode: settings.video.cameraFacing == CameraFacing.front
          ? FacingMode.user
          : FacingMode.environment,
    );
  }

  /// Writes the camera, microphone, devices and resolutions [settings] and
  /// the devices present ask for over the current connect options. A requested
  /// camera resolution is kept.
  Future<void> applyCallSettings(CallSettings settings) async {
    final mediaDevicesResult = await _rtcMediaDeviceNotifier()
        .enumerateDevicesFor(
          DeviceEnumerationTrigger.callSettings,
        );

    final mediaDevices = mediaDevicesResult.foldResult(
      success: (success) => success.data,
      failure: (failure) => <RtcMediaDevice>[],
    );

    final audioOutputs = mediaDevices
        .where((d) => d.kind == RtcMediaDeviceKind.audioOutput)
        .toList();
    final audioInputs = mediaDevices
        .where((d) => d.kind == RtcMediaDeviceKind.audioInput)
        .toList();

    /// Determines if the speaker should be enabled based on a priority hierarchy of
    /// settings.
    ///
    /// The priority order is as follows:
    /// 1. If the audio policy defaults to the speaker, such as the viewer
    ///    policy, speaker is enabled whatever the settings below say
    /// 2. If video camera is set to be on by default, speaker is enabled
    /// 3. If audio speaker is set to be on by default, speaker is enabled
    /// 4. If the default audio device is set to speaker, speaker is enabled
    final speakerOnWithSettingsPriority =
        _audioConfigurationPolicy().defaultsToSpeaker ||
        settings.video.cameraDefaultOn ||
        settings.audio.speakerDefaultOn ||
        settings.audio.defaultDevice == AudioDefaultDevice.speaker;

    var defaultAudioOutput = _defaultAudioOutputOf(
      audioOutputs,
      speakerPreferred: speakerOnWithSettingsPriority,
    );
    _speakerPreferredBySettings = speakerOnWithSettingsPriority;

    final defaultAudioOutputIsExternal =
        defaultAudioOutput?.isExternal ?? false;

    // iOS doesn't allow implicitly setting the default audio output,
    // if external device is connected we trust the OS to set it as default.
    if (defaultAudioOutputIsExternal && CurrentPlatform.isIos) {
      defaultAudioOutput = null;
    }

    // Match the default audio input with the default audio output if possible
    final defaultAudioInput = audioInputs.firstWhereOrNull(
      (d) => d.label == defaultAudioOutput?.label,
    );

    _connectOptions = connectOptions.copyWith(
      camera: TrackOption.fromSetting(
        enabled: settings.video.cameraDefaultOn,
      ),
      microphone: TrackOption.fromSetting(
        enabled: settings.audio.micDefaultOn,
      ),
      audioInputDevice: defaultAudioInput,
      audioOutputDevice: defaultAudioOutput,
      cameraFacingMode: settings.video.cameraFacing == CameraFacing.front
          ? FacingMode.user
          : FacingMode.environment,
      speakerDefaultOn:
          !defaultAudioOutputIsExternal && speakerOnWithSettingsPriority,
      targetResolution:
          _requestedTargetResolution ?? settings.video.targetResolution,
      screenShareTargetResolution: settings.screenShare.targetResolution,
    );
  }

  /// The output a call uses by default among [outputs]: an external one, such
  /// as a headset, when one is listed, else the speaker when
  /// [speakerPreferred], else the first other output.
  static RtcMediaDevice? _defaultAudioOutputOf(
    List<RtcMediaDevice> outputs, {
    required bool speakerPreferred,
  }) {
    final external = outputs.firstWhereOrNull((device) => device.isExternal);
    if (external != null) return external;

    bool isSpeaker(RtcMediaDevice device) =>
        device.id.equalsIgnoreCase(AudioDefaultDevice.speaker);

    final speaker = speakerPreferred
        ? outputs.firstWhereOrNull(isSpeaker)
        : null;

    // Also the first other output when the speaker should be used but there
    // is none: only iOS and Android list one, so web and desktop fall back to
    // their first output.
    return speaker ?? outputs.firstWhereOrNull((device) => !isSpeaker(device));
  }

  /// Applies the connect options to [session], a newly started session.
  ///
  /// [inheritedTracks] are the live local tracks of the session it replaces.
  /// An enabled or provided option publishes its inherited track instead of
  /// opening the device again. Inherited tracks that are not published are
  /// stopped.
  Future<void> applyConnectOptions({
    required CallSession session,
    List<RtcLocalTrack> inheritedTracks = const [],
  }) async {
    _optionsAppliedBy = session;
    final stages = _optionStages = {
      SfuTrackType.video: _OptionStage.waiting,
      SfuTrackType.audio: _OptionStage.waiting,
    };
    _connectOptionsOverride = null;
    _overrideChoosesOutput = false;
    _broadcast.adoptRunningBroadcast();
    _logger.d(
      () =>
          '[applyConnectOptions] connectOptions: $_connectOptions, '
          'inheritedTracks: $inheritedTracks',
    );

    final inherited = <SfuTrackType, RtcLocalTrack>{};
    final duplicates = <RtcLocalTrack>[];
    for (final track in inheritedTracks) {
      final replaced = inherited[track.trackType];
      if (replaced != null) duplicates.add(replaced);
      inherited[track.trackType] = track;
    }

    RtcLocalTrack? take(SfuTrackType trackType, TrackOption option) {
      if (option is! TrackEnabled && option is! TrackProvided) return null;
      return inherited.remove(trackType);
    }

    final camera = take(SfuTrackType.video, _connectOptions.camera);
    final microphone = take(SfuTrackType.audio, _connectOptions.microphone);
    final screenShare = take(
      SfuTrackType.screenShare,
      _connectOptions.screenShare,
    );

    // Taken tracks are stopped if the apply fails before they are published.
    final unpublished = {?camera, ?microphone, ?screenShare};
    Future<Result<None>> adopt(RtcLocalTrack track) {
      unpublished.remove(track);
      return _adoptInheritedTrack(session, track);
    }

    // Applies the option a device has by its turn: it may have been turned off
    // or on while the devices before it were applied.
    Future<Result<None>> applyDevice(
      SfuTrackType trackType, {
      required RtcLocalTrack? inheritedTrack,
      required Future<Result<None>> Function() open,
      required Future<Result<None>> Function() turnOff,
    }) async {
      // The newer session applies the options itself.
      if (!identical(_optionsAppliedBy, session)) {
        return inheritedTrack == null
            ? const Result.success(none)
            : await adopt(inheritedTrack);
      }

      if (_deviceOption(_connectOptions, trackType).isDisabled) {
        stages.remove(trackType);
        final provided = _turnedOff[trackType]?.trackOrNull;
        unpublished.remove(inheritedTrack);
        // Turned on again after this, the device is opened anew.
        if (provided != null) _turnedOff[trackType] = TrackOption.enabled();
        for (final track in {?inheritedTrack, ?provided}) {
          await _stopAndRelease(track);
        }
        return const Result.success(none);
      }

      _turnedOff.remove(trackType);
      stages[trackType] = _OptionStage.opening;
      try {
        final result = inheritedTrack != null
            ? await adopt(inheritedTrack)
            : await open();
        // Gone already when it was turned off right as it opened.
        final opening = stages.remove(trackType) != null;

        return opening && result.isSuccess && _turnedOff.containsKey(trackType)
            ? await turnOff()
            : result;
      } finally {
        stages.remove(trackType);
      }
    }

    // A refused option leaves the device off, so the intent comes down with
    // it: the setters only downgrade `_connectOptions` on success, and a
    // control that reads the intent while no track has been reported would
    // otherwise draw the device as live for the rest of the call — and refuse
    // to toggle, having no track to mute.
    bool failed(String option, Result<None> result) {
      if (result is! Failure) return false;

      _logger.e(
        () =>
            '[applyConnectOptions] $option not applied: '
            '${result.videoError.message}',
      );

      return true;
    }

    var broadcastRanAtScreenShare = false;
    try {
      // Stopped up front: a screen share picker can keep the apply waiting.
      for (final track in [...duplicates, ...inherited.values]) {
        _logger.v(() => '[applyConnectOptions] stopping unused $track');
        await _stopAndRelease(track);
      }

      // iOS: set the session before capture so WebRTC doesn't rebuild the
      // audio engine.
      if (CurrentPlatform.isIos) await _applyAudioOutputOption();

      final cameraFailed = failed(
        'camera',
        await applyDevice(
          SfuTrackType.video,
          inheritedTrack: camera,
          open: () => _applyCameraOption(
            _connectOptions.camera,
            _connectOptions.cameraFacingMode,
            _connectOptions.targetResolution,
            _connectOptions.videoInputDevice?.id,
          ),
          turnOff: () => _setCameraEnabled(enabled: false),
        ),
      );
      if (cameraFailed) {
        await _showDeviceNotOpened(SfuTrackType.video);
      }

      final microphoneFailed = failed(
        'microphone',
        await applyDevice(
          SfuTrackType.audio,
          inheritedTrack: microphone,
          open: () => _applyMicrophoneOption(_connectOptions.microphone),
          turnOff: () => _setMicrophoneEnabled(enabled: false),
        ),
      );
      if (microphoneFailed) {
        await _showDeviceNotOpened(SfuTrackType.audio);
      }

      // A broadcast that starts after this is shared once the apply is done.
      broadcastRanAtScreenShare = _broadcast.isBroadcasting;
      final screenShareFailed = failed(
        'screenShare',
        screenShare != null
            ? await adopt(screenShare)
            : await _applyScreenShareOption(
                session,
                _connectOptions.screenShare,
                _connectOptions.screenShareTargetResolution,
              ),
      );
      if (screenShareFailed) {
        _connectOptions = _connectOptions.copyWith(
          screenShare: TrackOption.disabled(),
        );
      }
    } finally {
      try {
        await _stopUnpublished(unpublished);
      } finally {
        stages.clear();
        _optionsAppliedTo = session;
        _optionsAppliedDuring = _state.status;
      }
    }

    if (!broadcastRanAtScreenShare) {
      await _broadcast.shareRunningBroadcast(session);
    }

    if (_connectOptions.audioInputDevice != null) {
      await setAudioInputDevice(_connectOptions.audioInputDevice!);
    }

    if (!CurrentPlatform.isIos) {
      await _applyAudioOutputOption();
      _outputFollower.start();
    } else if (_connectOptions.audioInputDevice != null &&
        _connectOptions.audioOutputDevice != null) {
      // Picking the input can change the route, which drops the speaker
      // override. The session configuration is unchanged by now, so this only
      // overrides the port again.
      await _setAudioOutputDevice(
        _connectOptions.audioOutputDevice!,
        routeSystem: false,
        selectedByUser: true,
      );
    }

    _logger.v(() => '[applyConnectOptions] finished');
  }

  /// Applies the connect options' audio output, or on iOS when none is set,
  /// the audio session the call settings ask for.
  Future<void> _applyAudioOutputOption() async {
    if (_connectOptions.audioOutputDevice case final device?) {
      final result = await _setAudioOutputDevice(
        device,
        routeSystem: !_audioOutputRoutedOnJoin,
        // Where the call picks its default output again, the one it picked
        // is not the user's choice.
        selectedByUser:
            _stateManager.audioOutputSelectedByUser ||
            !_outputFollower.repicksDefaultOutput,
      );
      if (result.isSuccess) _audioOutputRoutedOnJoin = true;
    } else if (CurrentPlatform.isIos) {
      // Under a policy that defaults to the speaker, keeps the loudspeaker
      // as the built-in output while headphones are connected, so
      // disconnecting them does not fall back to the earpiece.
      final policy = _audioConfigurationPolicy();
      final rtcManager = _session()?.rtcManager;
      final result = rtcManager == null
          ? failureWithError<None>('no RTC manager')
          : await rtcManager.configureAudioSession(
              speakerOn: resolveAppleSpeakerOn(
                policy: policy,
                speakerRequested: _connectOptions.speakerDefaultOn,
              ),
              policy: policy,
            );
      if (result is Failure) {
        _logger.e(
          () =>
              '[applyConnectOptions] appleAudioConfiguration not applied: '
              '${result.videoError.message}',
        );
      }
    }
  }

  Future<Result<None>> _applyCameraOption(
    TrackOption cameraOption,
    FacingMode facingMode,
    StreamTargetResolution? targetResolution,
    String? deviceId,
  ) async {
    if (cameraOption is TrackProvided) {
      return _setLocalTrack(cameraOption.track);
    } else if (cameraOption is TrackEnabled) {
      final constraints = cameraOption.constraints is CameraConstraints
          ? cameraOption.constraints as CameraConstraints?
          : null;

      return _setCameraEnabled(
        enabled: true,
        constraints:
            constraints ??
            CameraConstraints(
              facingMode: facingMode,
              deviceId: deviceId,
              params:
                  targetResolution?.toVideoParams() ??
                  RtcVideoParametersPresets.h720_16x9,
            ),
      );
    }

    return const Result.success(none);
  }

  Future<Result<None>> _applyMicrophoneOption(
    TrackOption microphoneOption,
  ) async {
    if (microphoneOption is TrackProvided) {
      return _setLocalTrack(microphoneOption.track);
    } else if (microphoneOption is TrackEnabled) {
      final constraints = microphoneOption.constraints is AudioConstraints
          ? microphoneOption.constraints as AudioConstraints?
          : null;
      return _setMicrophoneEnabled(enabled: true, constraints: constraints);
    }

    return const Result.success(none);
  }

  Future<void> _stopUnpublished(Set<RtcLocalTrack> unpublished) async {
    for (final track in unpublished) {
      _logger.w(() => '[applyConnectOptions] stopping unpublished $track');
      await _stopAndRelease(track);
    }
  }

  /// Whether [session] applied the connect options, and while a migration or
  /// a rejoin runs, did so during it: a session that applied before is the
  /// one being replaced.
  bool _hasAppliedInCurrentConnect(CallSession session) {
    if (!identical(_optionsAppliedTo, session)) return false;
    final applied = _optionsAppliedDuring;
    return switch (_state.status) {
      CallStatusMigrating() => applied is CallStatusMigrating,
      CallStatusReconnecting(isFastReconnectAttempt: false, :final attempt) =>
        applied is CallStatusReconnecting && applied.attempt == attempt,
      _ => true,
    };
  }

  Future<Result<None>> _applyScreenShareOption(
    CallSession session,
    TrackOption screenShareOption,
    StreamTargetResolution? targetResolution,
  ) async {
    if (screenShareOption is TrackProvided) {
      return setLocalTrack(screenShareOption.track);
    } else if (screenShareOption is TrackEnabled) {
      final constraints =
          screenShareOption.constraints is ScreenShareConstraints
          ? screenShareOption.constraints as ScreenShareConstraints?
          : null;

      if (constraints != null && _broadcast.isRunning(constraints)) {
        // A session replaced meanwhile leaves the broadcast to the next one.
        if (!identical(session, _session())) return const Result.success(none);
        return _broadcast.publish(constraints);
      }

      return setScreenShareEnabled(
        enabled: true,
        constraints:
            constraints ??
            ScreenShareConstraints(
              params:
                  targetResolution?.toVideoParams(
                    defaultBitrate: RtcVideoParametersPresets.k1080pBitrate,
                  ) ??
                  RtcVideoParametersPresets.h1080_16x9,
            ),
      );
    }

    return const Result.success(none);
  }

  /// Publishes [track], taken over from the session [target] replaced, on
  /// [target], while that is still the call's session. A track that is not
  /// published is stopped.
  ///
  /// A screen share is not published through [setScreenShareEnabled], which
  /// always captures a new screen and so asks the user to pick one again.
  Future<Result<None>> _adoptInheritedTrack(
    CallSession target,
    RtcLocalTrack track,
  ) async {
    _logger.d(() => '[adoptInheritedTrack] track: $track');

    final constraints = track.mediaConstraints;
    final String? refused;
    if (track.trackType == SfuTrackType.video) {
      refused = _sendVideoBlockedReason();
    } else if (track.trackType == SfuTrackType.audio) {
      refused = _sendAudioBlockedReason();
    } else if (track.trackType != SfuTrackType.screenShare) {
      refused = 'Unsupported track type: ${track.trackType}';
    } else if (constraints is! ScreenShareConstraints) {
      refused =
          'Unexpected screen share constraints: ${constraints.runtimeType}';
    } else if (!_hasPermission(CallPermission.screenshare)) {
      refused = 'Missing permission to share screen for the user';
    } else {
      refused = null;
    }

    final Result<None> result;
    try {
      if (refused != null) {
        result = failureWithError(refused);
      } else if (!identical(_session(), target)) {
        result = failureWithError('the call moved on to another session');
      } else {
        result = await target.setLocalTrack(track);
      }
    } catch (_) {
      await _stopAndRelease(track);
      rethrow;
    }

    _logger.v(() => '[adoptInheritedTrack] completed: $result');
    if (result.isFailure) {
      await _stopAndRelease(track);
      return result;
    }

    if (constraints is ScreenShareConstraints) {
      _onScreenShareEnabled(
        enabled: true,
        constraints: constraints,
        track: track,
      );
    } else {
      await _onLocalTrackSet(track);
    }

    return result;
  }

  /// Publishes [track] on the current session.
  Future<Result<None>> setLocalTrack(RtcLocalTrack track) async {
    final result = await _setLocalTrack(track);
    if (result.isSuccess) {
      _turnedOff.remove(track.trackType);
      if (track.trackType == SfuTrackType.video) {
        _cameraMutedInBackground = false;
      } else if (track.trackType == SfuTrackType.audio) {
        _clearMicrophoneMutes();
      }
    }
    return result;
  }

  Future<Result<None>> _setLocalTrack(RtcLocalTrack track) async {
    _logger.d(() => '[setLocalTrack] localTrack: $track');
    final session = _session();
    if (session == null) {
      _logger.w(() => '[setLocalTrack] rejected (session is null);');
      return failureWithError('no call session');
    }
    final result = await session.setLocalTrack(track);
    _logger.v(() => '[setLocalTrack] completed: $result');
    if (result.isSuccess) await _onLocalTrackSet(track);
    return result;
  }

  /// Brings the device state in line with [track], just published.
  Future<void> _onLocalTrackSet(RtcLocalTrack track) async {
    final mediaConstraints = track.mediaConstraints;
    if (mediaConstraints is AudioConstraints) {
      _logger.v(() => '[setLocalTrack]: setMicrophoneEnabled true');
      await _setMicrophoneEnabled(
        enabled:
            track.mediaTrack.enabled &&
            !_takeTurnedOffWhileOpening(SfuTrackType.audio),
        constraints: mediaConstraints,
      );
    } else if (mediaConstraints is CameraConstraints) {
      _logger.v(() => '[setLocalTrack]: setCameraEnabled true');
      await _setCameraEnabled(
        enabled:
            track.mediaTrack.enabled &&
            !_takeTurnedOffWhileOpening(SfuTrackType.video),
        constraints: mediaConstraints,
      );
    } else if (mediaConstraints is ScreenShareConstraints) {
      _logger.v(() => '[setLocalTrack] setScreenShareEnabled true');
      await setScreenShareEnabled(
        enabled: track.mediaTrack.enabled,
        constraints: mediaConstraints,
      );
    } else {
      _logger.e(() => '[_setLocalTrack] failed: $mediaConstraints');
    }
  }

  /// Follows the screen share and audio route changes the platform reports.
  StreamSubscription<NativeWebRtcEvent> observeNativeWebRtcEvents() {
    return PlatformAudioController.instance.nativeWebRtcEventsStream().listen((
      event,
    ) {
      _logger.d(() => '[_onNativeWebRtcEvent] event: $event');

      switch (event) {
        case ScreenSharingStoppedEvent _:
          if (CurrentPlatform.isIos) {
            _broadcast.onStopped();
            // On iOS only one broadcast extension can be active at a time
            unawaited(_disableScreenShareOnStop());
          } else {
            final trackId = event.trackId;
            final localParticipant = _state.localParticipant;
            if (trackId != null && localParticipant != null) {
              final track = _session()?.getTrack(
                localParticipant.trackIdPrefix,
                SfuTrackType.screenShare,
              );

              if (track?.mediaTrack.id == trackId) {
                unawaited(_disableScreenShareOnStop());
              }
            }
          }
          break;
        case ScreenSharingStartedEvent _:
          unawaited(_broadcast.onStarted());
          break;
        case AudioRouteChangedEvent _:
          onAudioRouteChanged(event);
          break;
      }
    });
  }

  /// Turns the screen share off after the platform stopped it.
  Future<void> _disableScreenShareOnStop() async {
    final result = await setScreenShareEnabled(enabled: false);
    if (result case Failure(:final error)) {
      _logger.w(() => '[onScreenSharingStopped] disable failed: $error');
    }
  }

  /// Whether [setAudioOutputDevice] is applying an output. The system
  /// re-routes while it does, which says nothing about where audio ends up.
  ///
  /// Best effort: the WebRTC engine delivers route changes asynchronously, so
  /// the ones an output change causes usually arrive after it returned, when
  /// this is false again. One that names the other built-in output then puts
  /// the selection back once more, and the last one names the output that
  /// was set, so the selection still ends up where the user put it.
  bool _isSettingAudioOutput = false;

  /// Follows an iOS audio route change, unless the system moved audio between
  /// the speaker and the receiver on its own and the user had chosen one of
  /// them: that output is put back instead. While an output is being set, the
  /// system's own re-routing is ignored.
  @visibleForTesting
  void onAudioRouteChanged(AudioRouteChangedEvent event) {
    if (!CurrentPlatform.isIos) return;

    final device = event.device;
    final selected = _state.audioOutputDevice;
    _logger.d(
      () =>
          '[onAudioRouteChanged] route: ${device.id}, reason: '
          '${event.reason.name}, selected: ${selected?.id}, '
          'byUser: ${_stateManager.audioOutputSelectedByUser}',
    );
    if (selected?.id.equalsIgnoreCase(device.id) ?? false) {
      return;
    }

    if (event.reason.isSystemReconfiguration) {
      if (_isSettingAudioOutput) return;
      if (_stateManager.audioOutputSelectedByUser &&
          selected != null &&
          _isBuiltInOutput(selected) &&
          _isBuiltInOutput(device)) {
        unawaited(_putBackSelectedOutput(selected, route: device));
        return;
      }
    }

    _followAudioRoute(device);
  }

  static bool _isBuiltInOutput(RtcMediaDevice device) =>
      device.isBuiltInSpeaker || device.isBuiltInEarpiece;

  /// Puts [selected], the output the user chose, back, and follows [route]
  /// when that fails, unless another output was selected in the meantime.
  Future<void> _putBackSelectedOutput(
    RtcMediaDevice selected, {
    required RtcMediaDevice route,
  }) async {
    final result = await _session()?.applyCurrentAudioOutputDevice();
    if (result is Success) return;

    final current = _state.audioOutputDevice;
    if (!(current?.id.equalsIgnoreCase(selected.id) ?? false)) {
      _logger.d(
        () =>
            '[onAudioRouteChanged] chosen output not put back, but '
            '${current?.id} was selected since; keeping it',
      );
      return;
    }

    _logger.w(
      () =>
          '[onAudioRouteChanged] chosen output not put back, following '
          '${route.id}',
    );
    _followAudioRoute(route);
  }

  /// Moves the call's output as the platform's outputs change, on Android.
  late final AudioOutputFollower _outputFollower =
      AudioOutputFollower.forPlatform(
        stateManager: _stateManager,
        rtcMediaDeviceNotifier: _rtcMediaDeviceNotifier,
        setOutput: _setAudioOutputDevice,
        nameOutput: _followAudioRoute,
        defaultOutputOf: (outputs) => _defaultAudioOutputOf(
          outputs,
          speakerPreferred: _speakerPreferredBySettings,
        ),
        outputSet: () => _audioOutputSet,
        logger: _logger,
      );

  /// Follows [device], the output the system routed the call to on Android,
  /// such as one the user picked in Telecom's output switcher. See
  /// [AudioOutputFollower.followSystemOutput].
  Future<void> followSystemAudioOutput(RtcMediaDevice device) =>
      _outputFollower.followSystemOutput(device);

  /// Stops following the platform's outputs, as the call leaves.
  void stopFollowingAudioOutputs() => _outputFollower.stop();

  void _followAudioRoute(RtcMediaDevice device) {
    _connectOptions = connectOptions.copyWith(audioOutputDevice: device);
    _stateManager.participantSetAudioOutputDevice(device: device);
    _stateManager.audioOutputSelectedByUser = false;
  }

  Future<Result<None>> setCameraPosition(CameraPosition cameraPosition) async {
    final result =
        await _session()?.setCameraPosition(cameraPosition) ??
        failureWithError('Session is null');

    if (result.isSuccess) {
      _stateManager.participantUpdateCameraPosition(
        cameraPosition: cameraPosition,
      );
    }

    return result;
  }

  Future<Result<None>> flipCamera() async {
    final result =
        await _session()?.flipCamera() ?? failureWithError('Session is null');

    await result.foldResult(
      success: (success) async {
        final mediaDevicesResult = await _rtcMediaDeviceNotifier()
            .enumerateDevicesFor(DeviceEnumerationTrigger.flipCamera);

        final mediaDevices = mediaDevicesResult.foldResult(
          success: (success) => success.data,
          failure: (failure) => <RtcMediaDevice>[],
        );

        final currentInput = mediaDevices
            .where((d) => d.id == success.data.mediaConstraints.deviceId)
            .firstOrNull;

        _connectOptions = connectOptions.copyWith(
          cameraFacingMode: success.data.mediaConstraints.facingMode,
          videoInputDevice: currentInput,
        );

        _stateManager.participantFlipCamera(
          currentInput,
          track: success.data,
        );
      },
      failure: (failure) {},
    );

    return result.map((_) => none);
  }

  Future<Result<bool>> setMultitaskingCameraAccessEnabled(bool enabled) async {
    return _multitaskingCameraLock.synchronized(() async {
      if (CurrentPlatform.isIos) {
        try {
          final result = await webRtcEngine.camera.setMultitaskingAccessEnabled(
            enabled,
          );
          return Result.success(result);
        } catch (error, stackTrace) {
          _logger.e(() => 'Failed to set multitasking camera access: $error');
          return failureWithError<bool>(
            'Failed to set multitasking camera access',
            stackTrace: stackTrace,
          );
        }
      }

      return const Result.success(false);
    });
  }

  Future<Result<None>> setZoom({
    required double zoomLevel,
  }) async {
    _logger.d(() => '[setZoom] zoomLevel: $zoomLevel');

    final localTrackIdPrefix = _state.localParticipant?.trackIdPrefix;

    if (localTrackIdPrefix == null) {
      _logger.w(() => '[setZoom] local participant not found');
      return failureWithError('Local participant not found');
    }
    final localTrack = _session()?.getTrack(
      localTrackIdPrefix,
      SfuTrackType.video,
    );

    if (localTrack == null) {
      _logger.w(() => '[setZoom] local track not found');
      return failureWithError('Local track not found');
    }

    try {
      await webRtcEngine.camera.setZoom(_cameraTrackOf(localTrack), zoomLevel);
      return const Result.success(none);
    } catch (error, stackTrace) {
      _logger.e(() => '[setZoom] Failed to set zoom: $error');
      return failureWithError('Failed to set zoom', stackTrace: stackTrace);
    }
  }

  Future<Result<None>> focus({Point<double>? focusPoint}) async {
    _logger.d(() => '[focus] focusPoint: $focusPoint');

    final localTrackIdPrefix = _state.localParticipant?.trackIdPrefix;

    if (localTrackIdPrefix == null) {
      _logger.w(() => '[focus] local participant not found');
      return failureWithError('Local participant not found');
    }

    final localTrack = _session()?.getTrack(
      localTrackIdPrefix,
      SfuTrackType.video,
    );
    if (localTrack == null) {
      _logger.w(() => '[focus] local track not found');
      return failureWithError('Local track not found');
    }

    try {
      final camera = _cameraTrackOf(localTrack);
      await webRtcEngine.camera.setFocusPoint(camera, focusPoint);
      await webRtcEngine.camera.setExposurePoint(camera, focusPoint);
    } catch (error, stackTrace) {
      _logger.e(() => '[focus] Failed to set focus: $error');
      return failureWithError('Failed to set focus', stackTrace: stackTrace);
    }

    return const Result.success(none);
  }

  Future<Result<None>> setVideoInputDevice(RtcMediaDevice device) async {
    final result =
        await _session()?.setVideoInputDevice(device) ??
        failureWithError('Session is null');

    if (result.isSuccess) {
      final track = result.getDataOrNull()!;

      _connectOptions = connectOptions.copyWith(
        videoInputDevice: device,
        cameraFacingMode: track.mediaConstraints.facingMode,
      );

      _stateManager.participantSetVideoInputDevice(
        device: device,
        track: track,
      );
    }

    return result.map((_) => none);
  }

  /// Why the camera may not be turned on, or null when it may.
  String? _sendVideoBlockedReason() {
    if (_state.isVideoModerated &&
        _state.preferences.videoModerationConfig.muteVideo) {
      return 'Blocked by video moderation';
    }
    if (!_hasPermission(CallPermission.sendVideo)) {
      return 'Missing permission to send video';
    }
    return null;
  }

  /// Why the microphone may not be turned on, or null when it may.
  String? _sendAudioBlockedReason() {
    if (_state.isVideoModerated &&
        _state.preferences.videoModerationConfig.muteAudio) {
      return 'Blocked by video moderation';
    }
    if (!_hasPermission(CallPermission.sendAudio)) {
      return 'Missing permission to send audio';
    }
    return null;
  }

  /// Sends the SFU stats 3 seconds after [track] was turned on, if it still
  /// is.
  void _sendSfuStatsSoon(RtcLocalTrack track) {
    late final CancelableOperation<void> operation;
    operation = Future<void>.delayed(const Duration(seconds: 3)).then((_) {
      _sfuStatsTimers.remove(operation);
      if (track.mediaTrack.enabled) {
        _sfuStatsReporter()?.sendSfuStats();
      }
    }).asCancelable();
    _sfuStatsTimers.add(operation);
  }

  /// Cancels the SFU stats sends that are still waiting.
  Future<void> cancelSfuStatsTimers() async {
    final operations = [..._sfuStatsTimers];
    _sfuStatsTimers.clear();
    for (final operation in operations) {
      await operation.cancel();
    }
  }

  /// Turns the camera on or off, and cancels turning it back on after the
  /// background.
  Future<Result<None>> setCameraEnabled({
    required bool enabled,
    CameraConstraints? constraints,
  }) {
    _cameraMutedInBackground = false;
    return _requestCamera(enabled: enabled, constraints: constraints);
  }

  Future<Result<None>> _requestCamera({
    required bool enabled,
    CameraConstraints? constraints,
  }) => _requestDevice(
    SfuTrackType.video,
    enabled: enabled,
    set: () => _setCameraEnabled(enabled: enabled, constraints: constraints),
  );

  /// Turns the camera or microphone on or off through [set]. While the call is
  /// connecting, there may be no track to act on yet, so the choice also goes
  /// to the connect options, which the session applies when it gets to the
  /// device.
  Future<Result<None>> _requestDevice(
    SfuTrackType trackType, {
    required bool enabled,
    required Future<Result<None>> Function() set,
  }) async {
    final stage = _optionStageOf(trackType);
    if (stage == null && _state.status is! CallStatusConnecting) {
      if (enabled) _turnedOff.remove(trackType);
      return set();
    }

    if (!enabled) {
      final option = _deviceOption(connectOptions, trackType);
      if (!option.isDisabled) _turnedOff[trackType] = option;
      _setDeviceOption(trackType, TrackOption.disabled());
      for (final session in _supersededSessions?.call() ?? <CallSession>[]) {
        session.silence(trackType);
      }
      await _showDevice(trackType, enabled: false);

      // The apply turns it off as soon as it is open.
      if (stage == _OptionStage.opening) return const Result.success(none);

      // It has a track already when it was turned on before its turn, or when
      // no new session has replaced this one yet.
      final result = await set();
      if (result case Failure(:final error)) {
        _logger.d(() => '[requestDevice] $trackType had no track: $error');
      }
      return const Result.success(none);
    }

    final option = _turnedOff[trackType];
    final blocked = trackType == SfuTrackType.video
        ? _sendVideoBlockedReason()
        : _sendAudioBlockedReason();
    if (option == null || blocked != null) return set();

    // Turned off and on again: the session opens it as it would have.
    if (stage == null) {
      final result = await set();
      if (result.isSuccess) _turnedOff.remove(trackType);
      if (result.isSuccess || !_awaitsNextSession) return result;
    }
    _turnedOff.remove(trackType);
    _setDeviceOption(trackType, option);
    await _showDevice(trackType, enabled: true);
    return const Result.success(none);
  }

  /// Whether a session that has yet to start will apply the connect options:
  /// the first one, or the one a rejoin or a migration connects.
  bool get _awaitsNextSession {
    final session = _session();
    return session == null ||
        (identical(_optionsAppliedTo, session) &&
            !_hasAppliedInCurrentConnect(session));
  }

  /// How far the call's session is with the connect option of [trackType], or
  /// null once it applied it. A session that has yet to start applying is
  /// waiting with all of them.
  _OptionStage? _optionStageOf(SfuTrackType trackType) {
    final session = _session();
    if (session != null && identical(_optionsAppliedBy, session)) {
      return _optionStages[trackType];
    }
    return session != null && _state.status is CallStatusConnecting
        ? _OptionStage.waiting
        : null;
  }

  static TrackOption _deviceOption(
    CallConnectOptions options,
    SfuTrackType trackType,
  ) => trackType == SfuTrackType.video ? options.camera : options.microphone;

  void _setDeviceOption(SfuTrackType trackType, TrackOption option) {
    CallConnectOptions write(CallConnectOptions options) =>
        trackType == SfuTrackType.video
        ? options.copyWith(camera: option)
        : options.copyWith(microphone: option);

    _connectOptions = write(_connectOptions);
    // A join attempt merges the override over the options again.
    if (_connectOptionsOverride case final override?) {
      _connectOptionsOverride = write(override);
    }
  }

  /// Takes the choice down of a device the session could not open, and shows it
  /// as off if it was shown as on ahead of that.
  Future<void> _showDeviceNotOpened(SfuTrackType trackType) async {
    _setDeviceOption(trackType, TrackOption.disabled());
    final participant = _state.localParticipant;
    final shownOn = trackType == SfuTrackType.video
        ? participant?.isVideoEnabled
        : participant?.isAudioEnabled;
    if (shownOn ?? false) {
      await _showDevice(trackType, enabled: false);
    }
  }

  /// Shows a device as on or off before the session has a track for it.
  Future<void> _showDevice(
    SfuTrackType trackType, {
    required bool enabled,
  }) async {
    if (trackType == SfuTrackType.video) {
      _stateManager.participantSetCameraEnabled(
        enabled: enabled,
        iOSMultitaskingCameraAccessEnabled:
            _state.iOSMultitaskingCameraAccessEnabled,
      );
    } else {
      _stateManager.participantSetMicrophoneEnabled(enabled: enabled);
      await _onMicrophoneMuted(!enabled);
    }
  }

  /// Whether [trackType] was turned off while the session was opening it. If
  /// so, its option counts as applied and the caller turns it off, so turning
  /// it on again meanwhile acts on the track.
  bool _takeTurnedOffWhileOpening(SfuTrackType trackType) {
    if (_optionStageOf(trackType) != _OptionStage.opening ||
        !_turnedOff.containsKey(trackType)) {
      return false;
    }
    _optionStages.remove(trackType);
    return true;
  }

  Future<Result<None>> _setCameraEnabled({
    required bool enabled,
    CameraConstraints? constraints,
  }) async {
    final blocked = enabled ? _sendVideoBlockedReason() : null;
    if (blocked != null) {
      _logger.w(() => '[setCameraEnabled] rejected: $blocked');
      return failureWithError(blocked);
    }
    final result =
        await _session()?.setCameraEnabled(enabled, constraints: constraints) ??
        failureWithError('Session is null');

    if (enabled &&
        result.isSuccess &&
        _takeTurnedOffWhileOpening(SfuTrackType.video)) {
      return _setCameraEnabled(enabled: false);
    }

    if (result.isSuccess) {
      _sendSfuStatsSoon(result.getDataOrNull()!);

      var multitaskingEnabled = _state.iOSMultitaskingCameraAccessEnabled;
      if (enabled && !multitaskingEnabled) {
        // Set multitasking camera access for iOS
        final multitaskingResult = await setMultitaskingCameraAccessEnabled(
          enabled && !_muteVideoWhenInBackground(),
        );

        multitaskingEnabled = multitaskingResult.getDataOrNull() ?? false;
      }

      _stateManager.participantSetCameraEnabled(
        enabled: enabled,
        iOSMultitaskingCameraAccessEnabled: multitaskingEnabled,
      );

      var facingMode = constraints?.facingMode;
      if (facingMode == null && result.getDataOrNull() is RtcLocalCameraTrack) {
        final track = result.getDataOrNull()! as RtcLocalCameraTrack;
        facingMode = track.mediaConstraints.facingMode;
      }

      _connectOptions = _connectOptions.copyWith(
        camera: enabled
            ? TrackOption.enabled(constraints: constraints)
            : TrackOption.disabled(),
        cameraFacingMode: facingMode ?? _connectOptions.cameraFacingMode,
      );
    }

    return result.map((_) => none);
  }

  Future<Result<None>> setCameraTargetResolution(
    StreamTargetResolution targetResolution,
  ) async {
    _requestedTargetResolution = targetResolution;
    _connectOptions = _connectOptions.copyWith(
      targetResolution: targetResolution,
    );
    // A join attempt merges the override over the options again.
    if (_connectOptionsOverride case final override?) {
      _connectOptionsOverride = override.copyWith(
        targetResolution: targetResolution,
      );
    }

    final rtcManager = _session()?.rtcManager;
    if (rtcManager == null) {
      return const Result.success(none);
    }

    final params = targetResolution.toVideoParams();
    final result = await rtcManager.setCameraVideoParameters(
      params: params,
    );

    return result.map((_) => none);
  }

  /// Turns the microphone on or off, and cancels turning it back on after
  /// the background or an interruption.
  Future<Result<None>> setMicrophoneEnabled({
    required bool enabled,
    AudioConstraints? constraints,
    bool? stopTrackOnMute,
  }) {
    _clearMicrophoneMutes();
    return _requestMicrophone(
      enabled: enabled,
      constraints: constraints,
      stopTrackOnMute: stopTrackOnMute,
    );
  }

  void _clearMicrophoneMutes() {
    _microphoneMutedInBackground = false;
    _microphoneMutedByInterruption = false;
    _muteMicrophoneWhileInterrupted = false;
  }

  Future<Result<None>> _requestMicrophone({
    required bool enabled,
    AudioConstraints? constraints,
    bool? stopTrackOnMute,
  }) => _requestDevice(
    SfuTrackType.audio,
    enabled: enabled,
    set: () => _setMicrophoneEnabled(
      enabled: enabled,
      constraints: constraints,
      stopTrackOnMute: stopTrackOnMute,
    ),
  );

  Future<Result<None>> _setMicrophoneEnabled({
    required bool enabled,
    AudioConstraints? constraints,
    bool? stopTrackOnMute,
  }) async {
    final blocked = enabled ? _sendAudioBlockedReason() : null;
    if (blocked != null) {
      _logger.w(() => '[setMicrophoneEnabled] rejected: $blocked');
      return failureWithError(blocked);
    }

    final result =
        await _session()?.setMicrophoneEnabled(
          enabled,
          constraints: constraints,
          stopTrackOnMute: stopTrackOnMute,
        ) ??
        failureWithError('Session is null');

    // Mute right away, before the rest of turning it on.
    if (enabled &&
        result.isSuccess &&
        _takeTurnedOffWhileOpening(SfuTrackType.audio)) {
      return _setMicrophoneEnabled(enabled: false);
    }

    if (result.isSuccess) {
      // Make sure the audio input device is set
      if (enabled && _connectOptions.audioInputDevice != null) {
        await setAudioInputDevice(_connectOptions.audioInputDevice!);
      }

      _sendSfuStatsSoon(result.getDataOrNull()!);

      await _onMicrophoneMuted(!enabled);

      _stateManager.participantSetMicrophoneEnabled(
        enabled: enabled,
      );

      _connectOptions = _connectOptions.copyWith(
        microphone: enabled
            ? TrackOption.enabled(constraints: constraints)
            : TrackOption.disabled(),
      );
    }

    return result.map((_) => none);
  }

  Future<bool> requestScreenSharePermission() async {
    // Request screen share permission from the native factory if available
    final nativeFactory = await _session()?.rtcManager?.pcFactory
        .ensureNativeFactory();

    if (nativeFactory != null) {
      return nativeFactory.requestCapturePermission();
    }

    return webRtcEngine.requestCapturePermission();
  }

  Future<Result<None>> setScreenShareEnabled({
    required bool enabled,
    ScreenShareConstraints? constraints,
  }) async {
    // Checks to ensure the user can share their screen.
    final canShare = _hasPermission(CallPermission.screenshare);
    if (enabled && !canShare) {
      return failureWithError(
        'Missing permission to share screen for the user',
      );
    }

    final updatedConstraints = constraints ?? _defaultScreenShareConstraints();

    if (!enabled) releaseBroadcastRequest();

    if (enabled &&
        ScreenShareSource.forPlatform().usesBroadcastExtension(
          updatedConstraints,
        )) {
      return _broadcast.request(updatedConstraints);
    }

    return _applyScreenShare(enabled: enabled, constraints: updatedConstraints);
  }

  /// Screen share constraints at the call's screen share resolution.
  ScreenShareConstraints _defaultScreenShareConstraints() {
    return const ScreenShareConstraints().copyWith(
      params: _connectOptions.screenShareTargetResolution?.toVideoParams(
        defaultBitrate: RtcVideoParametersPresets.k1080pBitrate,
      ),
    );
  }

  Future<Result<None>> _applyScreenShare({
    required bool enabled,
    required ScreenShareConstraints constraints,
  }) async {
    final result =
        await _session()?.setScreenShareEnabled(
          enabled,
          constraints: constraints,
        ) ??
        failureWithError('Call session is null, cannot start screen share');

    if (result.isSuccess) {
      _onScreenShareEnabled(
        enabled: enabled,
        constraints: constraints,
        track: result.getDataOrNull(),
      );
    }

    return result.map((_) => none);
  }

  /// Forgets this call's request for an iOS broadcast, so a broadcast that
  /// starts later is not shared with its constraints, and another call can
  /// take a broadcast nobody requested.
  void releaseBroadcastRequest() => _broadcast.releaseRequest();

  void _onScreenShareEnabled({
    required bool enabled,
    required ScreenShareConstraints constraints,
    RtcLocalTrack? track,
  }) {
    _stateManager.participantSetScreenShareEnabled(
      enabled: enabled,
    );

    // The system picker's choice cannot be replayed; keeping it would show
    // the picker again whenever the connect options are re-applied.
    final replayable =
        enabled &&
        constraints.deviceId != ScreenShareConstraints.systemPickerSourceId;

    _connectOptions = _connectOptions.copyWith(
      screenShare: replayable
          ? TrackOption.enabled(constraints: constraints)
          : TrackOption.disabled(),
    );

    if (enabled) {
      // [web only] Automatically stop screen share when the track ends
      track?.mediaTrack.onEnded = () {
        setScreenShareEnabled(enabled: false);
      };
    }
  }

  Future<Result<None>> setAudioInputDevice(RtcMediaDevice device) async {
    final result =
        await _session()?.setAudioInputDevice(device) ??
        failureWithError('Session is null');

    _connectOptions = _connectOptions.copyWith(audioInputDevice: device);

    if (result.isSuccess) {
      _stateManager.participantSetAudioInputDevice(device: device);
      return const Result.success(none);
    } else {
      final error = result.getErrorOrNull();
      if (error is StreamVideoException &&
          error.rawCause is TrackMissingException) {
        // If the track is null, it most probably means that the user
        // joined the call muted and the audio track was not created.
        // We will set the audio input device when the user unmutes.
        return const Result.success(none);
      } else {
        return result;
      }
    }
  }

  Future<Result<None>> setAudioOutputDevice(RtcMediaDevice device) =>
      _setAudioOutputDevice(device, routeSystem: true, selectedByUser: true);

  /// Completes once the output set last is set, whether that worked or not.
  Future<void> _audioOutputSet = Future.value();

  /// Switches WebRTC to [device] and, with [routeSystem], asks the system
  /// route to follow. With [selectedByUser], the call takes it for an output
  /// the user chose.
  Future<Result<None>> _setAudioOutputDevice(
    RtcMediaDevice device, {
    required bool routeSystem,
    required bool selectedByUser,
  }) {
    final set = _switchAudioOutputDevice(
      device,
      routeSystem: routeSystem,
      selectedByUser: selectedByUser,
    );
    _audioOutputSet = set.then<void>((_) {}, onError: (Object _) {});
    return set;
  }

  Future<Result<None>> _switchAudioOutputDevice(
    RtcMediaDevice device, {
    required bool routeSystem,
    required bool selectedByUser,
  }) async {
    _isSettingAudioOutput = true;
    final Result<None> result;
    try {
      final session = _session();
      final hls = _hlsPlayback?.call();
      result = session != null
          ? await session.setAudioOutputDevice(device)
          // An HLS call has no session; its player plays the audio.
          : hls != null
          ? await _setHlsAudioOutput(hls, device)
          : failureWithError('Session is null');
    } finally {
      _isSettingAudioOutput = false;
    }

    if (result.isSuccess) {
      _connectOptions = connectOptions.copyWith(audioOutputDevice: device);

      _stateManager.participantSetAudioOutputDevice(device: device);
      _stateManager.audioOutputSelectedByUser = selectedByUser;

      // Not awaited: the system can wait seconds for the output to appear,
      // and this also runs while joining.
      if (routeSystem) {
        unawaited(
          _onAudioOutputDeviceSet(device).catchError((
            Object e,
            StackTrace stk,
          ) {
            _logger.w(
              () => '[setAudioOutputDevice] system route failed: $e\n$stk',
            );
          }),
        );
      }
    }

    return result;
  }

  Future<Result<None>> _setHlsAudioOutput(
    CallHlsPlayback hls,
    RtcMediaDevice device,
  ) async {
    try {
      await hls.setAudioOutput(device.id);
      return const Result.success(none);
    } catch (e, stk) {
      _logger.w(() => '[setAudioOutputDevice] HLS player failed: $e\n$stk');
      return failureWithError(
        'the HLS player did not switch the audio output: $e',
        cause: e,
        stackTrace: stk,
      );
    }
  }

  /// Whether the capture session in use supports camera access while
  /// multitasking, or `null` off iOS or when it could not be read.
  Future<bool?> _multitaskingCameraAccessSupported() async {
    if (!CurrentPlatform.isIos) return null;

    try {
      return await webRtcEngine.camera.isMultitaskingAccessSupported();
    } catch (e, stk) {
      _logger.w(() => '[multitaskingCameraAccessSupported] failed: $e\n$stk');
      return null;
    }
  }

  /// Turns the camera off as the app goes to the background when
  /// `muteVideoWhenInBackground` is set or iOS can't keep capturing while
  /// multitasking, and the microphone when `muteAudioWhenInBackground` is
  /// set. Runs after any [onAppResumed] still in progress.
  Future<void> onAppPaused() => _backgroundLock.synchronized(() async {
    _isAppPaused = true;
    final localParticipant = _state.localParticipant;
    final isVideoEnabled = localParticipant?.isVideoEnabled ?? false;
    final isAudioEnabled = localParticipant?.isAudioEnabled ?? false;

    final muteCamera = shouldMuteCameraInBackground(
      isVideoEnabled: isVideoEnabled,
      muteVideoWhenInBackground: _muteVideoWhenInBackground(),
      multitaskingCameraAccessSupported: isVideoEnabled
          ? await _multitaskingCameraAccessSupported()
          : null,
      platform: CurrentPlatform.type,
    );

    if (muteCamera) {
      if (await _backgroundStep(
        'onAppPaused camera',
        () => _requestCamera(enabled: false),
      )) {
        _cameraMutedInBackground = true;
      }
    }
    if (_muteAudioWhenInBackground() && isAudioEnabled) {
      if (await _backgroundStep(
        'onAppPaused microphone',
        () => _requestMicrophone(enabled: false),
      )) {
        _microphoneMutedInBackground = true;
      }
    }
  });

  /// Turns on again what [onAppPaused] turned off. What fails to turn on is
  /// tried again on the next resume, unless it is set explicitly before
  /// then. Runs after any [onAppPaused] still in progress.
  Future<void> onAppResumed() => _backgroundLock.synchronized(() async {
    _isAppPaused = false;
    if (_cameraMutedInBackground &&
        await _backgroundStep(
          'onAppResumed camera',
          () => _requestCamera(enabled: true),
        )) {
      _cameraMutedInBackground = false;
    }
    if (_microphoneMutedInBackground && _muteMicrophoneWhileInterrupted) {
      // The interruption turns it back on when it ends.
      _microphoneMutedInBackground = false;
      _microphoneMutedByInterruption = true;
    } else if (_microphoneMutedInBackground &&
        await _backgroundStep(
          'onAppResumed microphone',
          () => _requestMicrophone(enabled: true),
        )) {
      _microphoneMutedInBackground = false;
    }
  });

  /// The platform started interrupting the call's audio. With
  /// [muteMicrophone], turns the microphone off until the interruption ends.
  /// Runs after any background mute or restore still in progress.
  Future<void> onAudioInterruptionStarted({required bool muteMicrophone}) =>
      _backgroundLock.synchronized(() async {
        _muteMicrophoneWhileInterrupted = muteMicrophone;
        if (!muteMicrophone) return;

        if (_microphoneMutedInBackground) {
          // Already off for the background; the interruption decides when
          // it comes back.
          _microphoneMutedInBackground = false;
          _microphoneMutedByInterruption = true;
          return;
        }

        final isAudioEnabled = _state.localParticipant?.isAudioEnabled ?? false;
        if (isAudioEnabled &&
            await _backgroundStep(
              'onAudioInterruptionStarted microphone',
              () => _requestMicrophone(enabled: false),
            )) {
          _microphoneMutedByInterruption = true;
        }
      });

  /// The interruption ended. With [restore], turns back on the microphone it
  /// turned off: right away in the foreground, or on [onAppResumed] while
  /// the app is in the background and the microphone is muted there. A
  /// microphone that cannot be turned on now, such as during a reconnect, is
  /// turned on by the next session.
  Future<void> onAudioInterruptionEnded({required bool restore}) =>
      _backgroundLock.synchronized(() async {
        _muteMicrophoneWhileInterrupted = false;
        if (!_microphoneMutedByInterruption) return;
        _microphoneMutedByInterruption = false;
        if (!restore) return;

        if (_isAppPaused && _muteAudioWhenInBackground()) {
          _microphoneMutedInBackground = true;
          return;
        }

        if (!await _backgroundStep(
          'onAudioInterruptionEnded microphone',
          () => _requestMicrophone(enabled: true),
        )) {
          _connectOptions = _connectOptions.copyWith(
            microphone: TrackOption.enabled(),
          );
        }
      });

  /// Runs one background mute or restore, and answers whether it succeeded.
  /// A failure is logged, and the next step still runs.
  Future<bool> _backgroundStep(
    String tag,
    Future<Result<None>> Function() step,
  ) async {
    try {
      final result = await step();
      if (result case Failure(:final error)) {
        _logger.w(() => '[$tag] failed: $error');
        return false;
      }
      _logger.v(() => '[$tag] done');
      return true;
    } catch (e, stk) {
      _logger.e(() => '[$tag] failed: $e\n$stk');
      return false;
    }
  }
}

/// The track the camera captures for [track], before any filter.
rtc.MediaStreamTrack _cameraTrackOf(RtcTrack track) {
  return track is RtcLocalTrack ? track.capturedTrack : track.mediaTrack;
}

/// How far a session is with applying a device's connect option.
enum _OptionStage {
  /// The device's turn has not come. Its option can still change.
  waiting,

  /// The device is being opened, or its inherited track published.
  opening,
}
