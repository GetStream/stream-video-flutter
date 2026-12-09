// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_core/stream_core.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart';
import 'package:synchronized/synchronized.dart';

import '../../globals.dart';
import '../../open_api/video/coordinator/api.dart' hide RecordingType, User;
import '../../protobuf/video/sfu/event/events.pb.dart' show ReconnectDetails;
import '../audio/platform_audio_controller.dart';
import '../call_state.dart';
import '../coordinator/coordinator_client.dart';
import '../coordinator/models/coordinator_models.dart';
import '../errors/stream_video_exception.dart';
import '../lifecycle/video_lifecycle_state.dart';
import '../logger/impl/tagged_logger.dart';
import '../logger/stream_log.dart';
import '../models/audio_configuration_policy.dart';
import '../models/models.dart';
import '../retry/retry_policy.dart';
import '../sfu/data/events/sfu_events.dart';
import '../sfu/data/models/sfu_audio_bitrate.dart';
import '../sfu/data/models/sfu_client_capability.dart';
import '../sfu/data/models/sfu_error.dart';
import '../sfu/data/models/sfu_goaway_reason.dart';
import '../sfu/data/models/sfu_track_type.dart';
import '../stream_video.dart';
import '../telemetry/client_event_error_mapper.dart';
import '../telemetry/client_event_types.dart';
import '../utils/adaptive_throttle.dart';
import '../utils/cancelable_operation.dart';
import '../utils/cancelables.dart';
import '../utils/future.dart';
import '../utils/none.dart';
import '../utils/result.dart';
import '../utils/subscriptions.dart';
import '../webrtc/e2ee/call_e2ee.dart';
import '../webrtc/e2ee/e2ee_claims.dart';
import '../webrtc/media/media_constraints.dart';
import '../webrtc/model/rtc_video_dimension.dart';
import '../webrtc/peer_connection.dart';
import '../webrtc/peer_connection_factory.dart';
import '../webrtc/peer_type.dart';
import '../webrtc/rtc_media_device/rtc_media_device.dart';
import '../webrtc/rtc_media_device/rtc_media_device_notifier.dart';
import '../webrtc/rtc_track/rtc_track.dart';
import '../webrtc/sdp/editor/sdp_editor_impl.dart';
import '../webrtc/sdp/policy/sdp_policy.dart';
import '../webrtc/webrtc_engine.dart';
import 'call_connect_options.dart';
import 'call_events.dart';
import 'call_host.dart';
import 'call_reject_reason.dart';
import 'call_type.dart';
import 'connection/connection_executor.dart';
import 'connection/connection_phase.dart';
import 'connection/join_outcome.dart';
import 'connection/leave_attribution.dart';
import 'connection/reconnect_trigger.dart';
import 'connection/rejoin_rate_limiter.dart';
import 'events/call_closed_captions.dart';
import 'events/call_coordinator_event_router.dart';
import 'events/call_reactions.dart';
import 'events/call_video_moderation.dart';
import 'media/call_audio_interruptions.dart';
import 'media/local_media_controller.dart';
import 'permissions/permissions_manager.dart';
import 'ringing/call_drop_if_alone.dart';
import 'ringing/call_ringing_controller.dart';
import 'session/call_session.dart';
import 'session/call_session_factory.dart';
import 'session/dynascale_manager.dart';
import 'state/call_state_notifier.dart';
import 'state/call_state_selection.dart';
import 'stats/sfu_stats_reporter.dart';
import 'stats/stats_reporter.dart';
import 'stats/trace_tag.dart';
import 'viewport_visibility_registry.dart';

part 'call_actions.dart';
part 'call_debug.dart';
part 'connection/call_connection_coordinator.dart';

typedef OnCallPermissionRequest =
    void Function(
      StreamCallPermissionRequestEvent,
    );

typedef GetCurrentUserId = String? Function();

typedef SetActiveCall = Future<void> Function(Call?);
typedef SetOutgoingCall = Future<void> Function(Call?);
typedef GetActiveCall = Call? Function();
typedef GetOutgoingCall = Call? Function();
typedef CallStateSelector<T> = T Function(CallState state);
typedef VideoDimension = RtcVideoDimension;

const _idState = 1;
const _idUserId = 2;
const _idCoordEvents = 3;
const _idSessionEvents = 4;
const _idSessionStats = 5;
const _idConnect = 6;
const _idReconnect = 9;
const _idNativeWebRtc = 10;
const _idAudioPlayback = 11;
const _idAppLifecycle = 12;
const _idAudioInterruptions = 13;

const _tag = 'SV:Call';
int _callSeq = 1;

/// Represents a [Call] in which you can connect to.
///
/// A call is joined once. Call [dispose] when it is no longer used, whether it
/// was joined or not.
class Call {
  /// Do not use the factory directly,
  /// use the [StreamVideo.makeCall] method to construct a `Call` instance.
  @internal
  factory Call({
    required StreamCallCid callCid,
    required CoordinatorClient coordinatorClient,
    required CallHost streamVideo,
    required InternetConnection networkMonitor,
    RetryPolicy? retryPolicy,
    SdpPolicy? sdpPolicy,
    CallPreferences? preferences,
    RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
  }) {
    streamLog.i(_tag, () => '<factory> callCid: $callCid');
    return Call._internal(
      callCid: callCid,
      coordinatorClient: coordinatorClient,
      streamVideo: streamVideo,
      networkMonitor: networkMonitor,
      retryPolicy: retryPolicy,
      sdpPolicy: sdpPolicy,
      preferences: preferences,
      rtcMediaDeviceNotifier: rtcMediaDeviceNotifier,
    );
  }

  /// Do not use the factory directly,
  /// use the [StreamVideo.makeCall] method to construct a `Call` instance.
  @internal
  factory Call.fromCreated({
    required CallCreatedData data,
    required CoordinatorClient coordinatorClient,
    required CallHost streamVideo,
    required InternetConnection networkMonitor,
    RetryPolicy? retryPolicy,
    SdpPolicy? sdpPolicy,
    CallPreferences? preferences,
    RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
  }) {
    streamLog.i(_tag, () => '<factory> created: $data');
    return Call._internal(
      callCid: data.callCid,
      coordinatorClient: coordinatorClient,
      streamVideo: streamVideo,
      networkMonitor: networkMonitor,
      retryPolicy: retryPolicy,
      sdpPolicy: sdpPolicy,
      preferences: preferences,
      rtcMediaDeviceNotifier: rtcMediaDeviceNotifier,
    ).also(
      (it) => it._stateManager.updateFromCallCreatedData(
        data,
        callConnectOptions: it.connectOptions,
      ),
    );
  }

  /// Do not use the factory directly,
  /// use the [StreamVideo.makeCall] method to construct a `Call` instance.
  @internal
  factory Call.fromRinging({
    required CallRingingData data,
    required CoordinatorClient coordinatorClient,
    required CallHost streamVideo,
    required InternetConnection networkMonitor,
    RetryPolicy? retryPolicy,
    SdpPolicy? sdpPolicy,
    CallPreferences? preferences,
    RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
  }) {
    streamLog.i(_tag, () => '<factory> created: $data');
    return Call._internal(
      callCid: data.callCid,
      coordinatorClient: coordinatorClient,
      streamVideo: streamVideo,
      networkMonitor: networkMonitor,
      retryPolicy: retryPolicy,
      sdpPolicy: sdpPolicy,
      preferences: preferences,
      rtcMediaDeviceNotifier: rtcMediaDeviceNotifier,
    ).also((it) {
      it._stateManager.lifecycleCallRinging(data);
      // The call is not fetched before the incoming screen shows, so seed the
      // camera and microphone the join will turn on from the ring's settings.
      it._media.applyRingingSettings(data.metadata.settings);
      // Follows its own events and state from the start: an answer on another
      // device, or the backend ending the call, ends the ring here through
      // them. Nothing else would subscribe a ring the app shows no screen for,
      // such as one a background isolate handles. The rest of _init waits for
      // a join.
      it._observeEvents();
      it._connection._observeState();
    });
  }

  factory Call._internal({
    required StreamCallCid callCid,
    required CoordinatorClient coordinatorClient,
    required CallHost streamVideo,
    required InternetConnection networkMonitor,
    RetryPolicy? retryPolicy,
    SdpPolicy? sdpPolicy,
    CallPreferences? preferences,
    CallCredentials? credentials,
    RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
  }) {
    final finalCallPreferences = preferences ?? DefaultCallPreferences();
    final finalRetryPolicy = retryPolicy ?? const RetryPolicy();
    final finalSdpPolicy =
        sdpPolicy ?? const SdpPolicy(spdEditingEnabled: false);

    final stateManager = _makeStateManager(
      callCid,
      coordinatorClient,
      streamVideo.state.user,
      finalCallPreferences,
    );

    final permissionManager = _makePermissionAwareManager(
      callCid,
      coordinatorClient,
      stateManager,
    );

    return Call._(
      coordinatorClient: coordinatorClient,
      streamVideo: streamVideo,
      networkMonitor: networkMonitor,
      stateManager: stateManager,
      credentials: credentials,
      retryPolicy: finalRetryPolicy,
      sdpPolicy: finalSdpPolicy,
      permissionManager: permissionManager,
      rtcMediaDeviceNotifier: rtcMediaDeviceNotifier,
    );
  }

  Call._({
    required CoordinatorClient coordinatorClient,
    required CallHost streamVideo,
    required CallStateNotifier stateManager,
    required PermissionsManager permissionManager,
    required this.networkMonitor,
    required RetryPolicy retryPolicy,
    required SdpPolicy sdpPolicy,
    RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
    CallCredentials? credentials,
    CallSessionFactory? sessionFactory,
  }) : _sessionFactory =
           sessionFactory ??
           CallSessionFactory(
             callCid: stateManager.callState.callCid,
             retryPolicy: retryPolicy,
             sdpEditor: sdpPolicy.spdEditingEnabled
                 ? SdpEditorImpl(sdpPolicy)
                 : NoOpSdpEditor(),
           ),
       _stateManager = stateManager,
       _permissionsManager = permissionManager,
       _coordinatorClient = coordinatorClient,
       _host = streamVideo,
       _retryPolicy = retryPolicy,
       _injectedRtcMediaDeviceNotifier = rtcMediaDeviceNotifier,
       dynascaleManager = DynascaleManager(stateManager: stateManager) {
    _connection._credentials = credentials;
    streamLog.i(_tag, () => '<init> state: ${stateManager.callState}');

    if (stateManager.callState.isRingingFlow) {
      _init();
    }
  }

  late final _logger = taggedLogger(tag: '$_tag-${_callSeq++}');
  late final _subscriptions = Subscriptions();
  late final _callInitLock = Lock();
  late final _audioBitrateProfileLock = Lock();

  /// The noise cancellation notifications to the SFU, sent one after the
  /// other in the order audio processing was started and stopped.
  Future<void> _sfuNotifications = Future.value();

  /// Runs the starts and stops of audio processing one at a time, across
  /// every call, since they share the client's audio processor.
  static final _audioProcessingLock = Lock();

  final CoordinatorClient _coordinatorClient;
  final CallHost _host;
  final RetryPolicy _retryPolicy;
  final CallSessionFactory _sessionFactory;
  final CallStateNotifier _stateManager;
  final PermissionsManager _permissionsManager;
  final DynascaleManager dynascaleManager;

  /// What each viewport drawing a participant measures for it, and the one
  /// answer per track the call acts on.
  late final viewportVisibility = ViewportVisibilityRegistry(
    onAggregate: _applyViewportAggregate,
  );
  final InternetConnection networkMonitor;
  final RtcMediaDeviceNotifier? _injectedRtcMediaDeviceNotifier;

  /// Created on first use, so a call that sets up no media never creates it.
  late final _rtcMediaDeviceNotifier =
      _injectedRtcMediaDeviceNotifier ?? RtcMediaDeviceNotifier.instance;

  /// Joins, reconnects and leaves this call, and owns its SFU session.
  late final _connection = CallConnectionCoordinator(this);

  /// Owns the connect options and the local camera, microphone and screen
  /// share.
  late final LocalMediaController _media = LocalMediaController(
    stateManager: _stateManager,
    session: () => _session,
    sfuStatsReporter: () => _sfuStatsReporter,
    hasPermission: hasPermission,
    rtcMediaDeviceNotifier: () => _rtcMediaDeviceNotifier,
    audioConfigurationPolicy: () => _audioConfigurationPolicy,
    muteVideoWhenInBackground: () => _host.options.muteVideoWhenInBackground,
    muteAudioWhenInBackground: () => _host.options.muteAudioWhenInBackground,
    onMicrophoneMuted: (muted) async =>
        _host.pushNotificationManager?.setCallMutedByCid(callCid.value, muted),
    onAudioOutputDeviceSet: (device) async => _host.pushNotificationManager
        ?.setCallAudioOutputDeviceByCid(callCid.value, device),
    activeCalls: () => [
      for (final call in _host.state.activeCalls.value) call._media,
    ],
    onCallEvent: (event) {
      if (!_callEvents.isClosed) _callEvents.emit(event);
    },
    logger: _logger,
    audioProcessorFilter: () => _host.options.audioProcessor?.toFilter(),
  );

  /// Accepts and rejects this call's ring, and waits for it to be answered.
  late final _ringing = CallRingingController(
    call: this,
    stateManager: _stateManager,
    coordinatorClient: _coordinatorClient,
    clientState: _host.state,
    pushNotificationManager: () => _host.pushNotificationManager,
    prepareToAccept: () => _host.prepareToAccept(this),
    pollingSettings: () => _host.options.ringStatePolling,
    trace: (tag, data) => _session?.trace(tag, data),
    logger: _logger,
  );

  /// Attaches, resolves and releases this call's [rtc.EncryptionManager].
  late final _e2ee = CallE2ee(
    callCid: callCid,
    state: () => state.value,
    session: () => _session,
    logger: _logger,
  );

  /// Drops every recorded claim. Tests share one cid across cases, and the
  /// registry outlives them.
  @visibleForTesting
  static void resetE2EEClaims() => E2eeClaims.instance.reset();

  CallSession? get callSession => _session;

  // Connection state owned by [_connection].
  CallSession? get _session => _connection._session;
  SfuStatsReporter? get _sfuStatsReporter => _connection._sfuStatsReporter;
  Set<SfuClientCapability> get _sfuClientCapabilities =>
      _connection._sfuClientCapabilities;
  StreamPeerConnectionFactory? get _pcFactory => _connection._pcFactory;
  set _pcFactory(StreamPeerConnectionFactory? value) =>
      _connection._pcFactory = value;

  /// Audio track states captured at suspension time.
  final _suspendedTrackStates = <String, SuspendedTrackState>{};

  /// Whether noise cancellation was on when the microphone switched to
  /// [SfuAudioBitrateProfile.musicHighQuality], so leaving music restores
  /// exactly that. Null while not in music.
  bool? _audioProcessingBeforeMusic;

  /// Whether the restore when leaving music stands in for the autoOn start
  /// skipped on join, and so keeps autoOn's device-capability check.
  bool _audioProcessingRestoreIsAutoOn = false;

  // The audio policy set for this call: the one in its preferences, else
  // the client's ringing policy for a ringing call, else the client's policy.
  // Used to build the call's peer connection factory.
  AudioConfigurationPolicy get _preferredAudioConfigurationPolicy {
    final callState = _stateManager.callState;
    final options = _host.options;
    return callState.preferences.audioConfigurationPolicy ??
        (callState.isRingingFlow
            ? options.resolvedRingingAudioConfigurationPolicy
            : options.audioConfigurationPolicy);
  }

  // The audio policy in effect for this call: once the call's peer connection
  // factory exists, the policy it was built with, which stays fixed for its
  // lifetime; before that, _preferredAudioConfigurationPolicy.
  AudioConfigurationPolicy get _audioConfigurationPolicy =>
      _pcFactory?.resolvedAudioConfigurationPolicy ??
      _preferredAudioConfigurationPolicy;

  /// The audio policy in effect for this call.
  ///
  /// Once the call has set up its media, at the join or for a lobby preview,
  /// the policy it set it up with, which it keeps. Before that, the policy in
  /// its [CallPreferences.audioConfigurationPolicy], else
  /// [StreamVideoOptions.ringingAudioConfigurationPolicy] for a ringing call,
  /// else [StreamVideoOptions.audioConfigurationPolicy].
  AudioConfigurationPolicy get audioConfigurationPolicy =>
      _audioConfigurationPolicy;

  /// Whether this call wants stereo playout: its audio policy bypasses voice
  /// processing (for example [HiFiAudioPolicy] or [ViewerAudioPolicy]), or the
  /// microphone uses [SfuAudioBitrateProfile.musicHighQuality].
  @visibleForTesting
  bool get prefersStereoPlayout =>
      _audioConfigurationPolicy.bypassVoiceProcessing ||
      _stateManager.callState.audioBitrateProfile ==
          SfuAudioBitrateProfile.musicHighQuality;

  /// Applies [prefersStereoPlayout] to the iOS audio device modules.
  ///
  /// The native preference is process-wide and outlives the call, and it also
  /// bypasses voice processing. It is therefore set explicitly, true or false,
  /// every time a session starts, so a call never inherits it from an earlier
  /// one.
  Future<void> _applyStereoPlayoutPreference() async {
    if (!CurrentPlatform.isIos) return;

    final preferred = prefersStereoPlayout;
    _logger.d(() => '[applyStereoPlayoutPreference] preferred: $preferred');
    _stereoPlayoutPreferredByThisCall = preferred;
    try {
      await webRtcEngine.audio.setStereoPlayoutPreferred(preferred);
    } catch (e) {
      _logger.w(() => '[applyStereoPlayoutPreference] failed: $e');
    }
  }

  /// Whether this call last turned the iOS stereo playout preference on.
  bool _stereoPlayoutPreferredByThisCall = false;

  /// Turns the iOS stereo playout preference off when this call turned it on
  /// and no other active call prefers stereo.
  ///
  /// The native preference is process-wide and is replayed onto every
  /// factory created afterwards, so leaving it on would build the next
  /// call's lobby preview with voice processing bypassed.
  void _resetStereoPlayoutPreference() {
    if (!_stereoPlayoutPreferredByThisCall) return;
    _stereoPlayoutPreferredByThisCall = false;

    final anotherCallPrefersStereo = _host.state.activeCalls.value.any(
      (other) =>
          other.callCid != callCid &&
          other.state.value.status is! CallStatusDisconnected &&
          other.prefersStereoPlayout,
    );
    if (anotherCallPrefersStereo) {
      _logger.d(
        () =>
            '[clear] keeping stereo playout preferred '
            '(another active call prefers it)',
      );
      return;
    }

    unawaited(
      webRtcEngine.audio.setStereoPlayoutPreferred(false).catchError((
        Object e,
      ) {
        _logger.w(() => '[clear] resetting stereo playout failed: $e');
      }),
    );
  }

  /// The audio policy the call's current peer connection factory was built
  /// with, or null when no factory exists yet.
  @visibleForTesting
  AudioConfigurationPolicy? get pcFactoryAudioConfigurationPolicy =>
      _pcFactory?.audioConfigurationPolicy;

  StreamPeerConnectionFactory _ensurePcFactory() {
    return _pcFactory ??= StreamPeerConnectionFactory(
      callCid: callCid,
      audioConfigurationPolicy: _preferredAudioConfigurationPolicy,
    );
  }

  Future<rtc.PeerConnectionFactory?> ensureNativeFactory() {
    return _ensurePcFactory().ensureNativeFactory();
  }

  Future<void> suspendAudio() async {
    final factory = _pcFactory;
    if (factory == null) {
      _logger.w(() => '[suspendAudio] no factory yet');
      return;
    }

    if (_stateManager.callState.isAudioSuspended) {
      _logger.d(() => '[suspendAudio] already suspended');
      return;
    }

    _suspendedTrackStates.clear();
    _stateManager.state = _stateManager.callState.copyWith(
      isAudioSuspended: true,
    );

    try {
      await factory.suspendAudio();
    } catch (e, stk) {
      _logger.e(() => '[suspendAudio] native suspend failed: $e\n$stk');
      _suspendedTrackStates.clear();
      _stateManager.state = _stateManager.callState.copyWith(
        isAudioSuspended: false,
      );
      return;
    }

    final rtcManager = _session?.rtcManager;
    if (rtcManager != null) {
      final tracks = <String, RtcTrack>{
        ...rtcManager.localTracks,
        ...rtcManager.remoteTracks,
      };
      for (final entry in tracks.entries) {
        final track = entry.value;
        if (track.isAudioTrack) {
          final wasEnabled = track.mediaTrack.enabled;
          _suspendedTrackStates[entry.key] = wasEnabled
              ? SuspendedTrackState.wasEnabled
              : SuspendedTrackState.wasDisabled;

          track.disable();

          _logger.d(
            () =>
                '[suspendAudio] disabled track ${entry.key} '
                '(was enabled: $wasEnabled)',
          );
        }
      }
    }
  }

  Future<void> resumeAudio() async {
    final factory = _pcFactory;
    if (factory == null) {
      _logger.w(() => '[resumeAudio] no factory yet');
      return;
    }
    await factory.resumeAudio();

    // On iOS the factory restores the audio session configuration it was
    // built with. Bring back the one applied since, such as the loudspeaker
    // the call settings asked for, and then an output the user picked, such
    // as the earpiece.
    if (CurrentPlatform.isIos) {
      final result =
          await _session?.restoreAudioSession() ??
          failureWithError('no session');
      if (result is Failure) {
        _logger.e(
          () =>
              '[resumeAudio] audio session configuration not restored: '
              '${result.videoError.message}',
        );
      }
      await _session?.applyCurrentAudioOutputDevice();
    }

    await _session?.resumeSuspendedAudioTracks(_suspendedTrackStates);
    _suspendedTrackStates.clear();

    // Resuming restarts recording, which clears the native ADM's microphone
    // mute, and re-enables tracks from a snapshot taken before the suspension.
    // Reconcile once the tracks have settled.
    await _session?.rtcManager?.reconcileAppleAdmMicrophoneMute();

    _stateManager.state = _stateManager.callState.copyWith(
      isAudioSuspended: false,
    );
  }

  bool _initialized = false;

  String get id => state.value.callId;
  StreamCallCid get callCid => state.value.callCid;
  StreamCallType get type => state.value.callType;
  bool get isActiveCall => _host.state.activeCalls.value.any(
    (call) => call.callCid == callCid,
  );

  StateEmitter<CallState> get state => _stateManager.callStateStream;
  Stream<Duration> get callDurationStream => _stateManager.durationStream;

  /// How long the call has been live: from [CallState.liveStartedAt] to
  /// [CallState.liveEndedAt], or to now while it is live.
  ///
  /// Emits the current value on listen, then once a second while live. When
  /// the live ends it emits the final length and stops, and it starts again
  /// from zero when the call goes live again.
  Stream<Duration> get liveDurationStream =>
      _stateManager.liveDurationStream.distinct();
  StatsReporter? get statsReporter => _session?.statsReporter;

  /// Emits the value [selector] returns from the call state: the current value
  /// when listened to, then each value that differs from the one before, as
  /// compared by [isSameCallStateSelection].
  ///
  /// Each listener runs its own [selector] until it cancels.
  Stream<T> partialState<T>(CallStateSelector<T> selector) {
    return _stateManager.partialCallStateStream(selector);
  }

  /// The participants in this call, rate-limited by
  /// [CallPreferences.participantsThrottleIntervalResolver], which by default
  /// returns a longer interval the more participants there are.
  ///
  /// Prefer this over `partialState((state) => state.callParticipants)` for
  /// anything that renders the list: in a large call the raw state emits far
  /// faster than a screen can usefully repaint. [CallState.callParticipants]
  /// stays immediate, so a lookup that has to see a participant the moment
  /// they join keeps working.
  ///
  /// One window is shared by every listener, so two widgets rendering the same
  /// call always show the same list. A new listener starts from the current
  /// [CallState.callParticipants] rather than from the last window, so it never
  /// begins on a list older than the state it was built against.
  ///
  /// The interval comes from
  /// [CallPreferences.participantsThrottleIntervalResolver], read the first
  /// time this is used; set it to null to emit every change.
  late final Stream<List<CallParticipantState>> participantsStream =
      _buildParticipantsStream();

  /// Each listener is given the live participant list first, then the shared
  /// throttled ones.
  ///
  /// The subject replays the list the last window closed on, which can be older
  /// than the state a listener is starting from — forwarding it would walk the
  /// list backwards for up to one interval. That replay is dropped, and so is
  /// any later value the listener has already been given.
  Stream<List<CallParticipantState>> _buildParticipantsStream() {
    return Stream<List<CallParticipantState>>.multi(
      (controller) {
        var latest = _stateManager.callState.callParticipants;
        controller.add(latest);

        // The subject opens with whatever it currently holds, which is a value
        // or — since it caches the latest error too — an error.
        var replayed = false;
        final subscription = _participantsSubject.stream.listen(
          (value) {
            if (!replayed) {
              replayed = true;
              return;
            }
            if (identical(value, latest)) return;
            latest = value;
            controller.add(value);
          },
          onError: (Object error, StackTrace stackTrace) {
            replayed = true;
            controller.addError(error, stackTrace);
          },
          onDone: controller.close,
        );

        controller.onCancel = subscription.cancel;
      },
      isBroadcast: true,
    );
  }

  /// Built the first time it is read. [dispose] closes it.
  BehaviorSubject<List<CallParticipantState>> get _participantsSubject =>
      _participantsSubjectOrNull ??= _buildParticipantsSubject();
  BehaviorSubject<List<CallParticipantState>>? _participantsSubjectOrNull;

  BehaviorSubject<List<CallParticipantState>> _buildParticipantsSubject() {
    final subject = BehaviorSubject<List<CallParticipantState>>.seeded(
      _stateManager.callState.callParticipants,
    );

    final participants = partialState((state) => state.callParticipants);
    final interval = _stateManager
        .callState
        .preferences
        .participantsThrottleIntervalResolver;

    // Ends when [dispose] closes the state it reads from.
    // ignore: cancel_subscriptions
    (interval == null
            ? participants
            : participants.throttleByCollectionSize(interval: interval))
        .listen(
          (value) {
            // The seed and the state's own replay are the same list, so the
            // first window would otherwise repeat it.
            if (subject.isClosed || identical(subject.valueOrNull, value)) {
              return;
            }
            subject.add(value);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!subject.isClosed) subject.addError(error, stackTrace);
          },
          onDone: subject.close,
        );

    return subject;
  }

  SharedEmitter<
    ({
      PeerConnectionStatsBundle publisherStatsBundle,
      PeerConnectionStatsBundle subscriberStatsBundle,
    })
  >
  get stats => _stats;
  late final _stats =
      MutableSharedEmitter<
        ({
          PeerConnectionStatsBundle publisherStatsBundle,
          PeerConnectionStatsBundle subscriberStatsBundle,
        })
      >();

  SharedEmitter<StreamCallEvent> get callEvents => _callEvents;
  final _callEvents = MutableSharedEmitter<StreamCallEvent>();

  /// The closed captions currently on screen, oldest first. Each emitted
  /// list is unmodifiable.
  Stream<List<StreamClosedCaption>> get closedCaptions =>
      _closedCaptions.closedCaptions;

  /// Holds the closed captions, and removes them once they expire.
  late final _closedCaptions = CallClosedCaptions(
    stateManager: _stateManager,
    logger: _logger,
  );

  /// Sets reactions on participants, and clears them after a while.
  late final _reactions = CallReactions(stateManager: _stateManager);

  /// Applies the platform's interruptions of this call's audio.
  late final _audioInterruptions = CallAudioInterruptions(
    stateManager: _stateManager,
    // A suspended call's audio does not run while another call's does.
    isActive: () =>
        isActiveCall &&
        _stateManager.callState.status.isAlreadyJoined &&
        !_stateManager.callState.isAudioSuspended,
    reaction: () =>
        _stateManager.callState.preferences.audioInterruptionReaction,
    onStarted: _media.onAudioInterruptionStarted,
    onEnded: _media.onAudioInterruptionEnded,
    logger: _logger,
  );

  /// Applies and clears video moderation.
  late final _moderation = CallVideoModeration(
    stateManager: _stateManager,
    setModerationFilter: _media.filters.setModerationFilter,
    currentUserId: () => _host.currentUser.id,
    setMicrophoneEnabled: setMicrophoneEnabled,
    setCameraEnabled: setCameraEnabled,
    logger: _logger,
  );

  /// Ends the call once the current user is left alone in a ringing flow.
  late final _dropIfAlone = CallDropIfAlone(
    stateManager: _stateManager,
    currentUserId: () => _host.currentUser.id,
    isLeftOrLeaving: () => _connection._isLeftOrLeaving,
    end: end,
    leave: leave,
    logger: _logger,
  );

  /// Applies coordinator events for this call to its state.
  late final _eventRouter = CallCoordinatorEventRouter(
    stateManager: _stateManager,
    reactions: _reactions,
    closedCaptions: _closedCaptions,
    moderation: _moderation,
    onPermissionRequest: (event) => onPermissionRequest?.call(event),
    onAccepted: _ringing.onCallAccepted,
    onRejected: _ringing.onCallRejected,
    onRingActivity: _ringing.onRingActivity,
    onNoParticipantsLeft: _ringing.onNoParticipantsLeft,
  );

  OnCallPermissionRequest? onPermissionRequest;

  @override
  String toString() {
    return 'Call{cid: $callCid}';
  }

  CallConnectOptions get connectOptions => _media.connectOptions;

  /// Changes the options the pending join applies, for example while an
  /// outgoing call rings. Prefer passing them to [join].
  ///
  /// Fails once the call's session has started applying them, so also while
  /// the call is connected. Change the devices through
  /// [setCameraEnabled], [setMicrophoneEnabled] and the other device methods
  /// from then on.
  @useResult
  Result<None> setConnectOptions(CallConnectOptions connectOptions) =>
      _media.setConnectOptions(connectOptions);

  /// Ignored, with a warning, once the call's session has started applying
  /// the options.
  @Deprecated(
    'Use setConnectOptions instead, which reports whether the options were '
    'applied. This setter will be removed in the next major release.',
  )
  set connectOptions(CallConnectOptions connectOptions) =>
      _media.setConnectOptions(connectOptions);

  /// The user this call is being watched or joined by.
  UserInfo get currentUser => _host.currentUser;

  Future<void> _init() {
    return _callInitLock.synchronized(() async {
      _logger.v(() => '[_init] no args');

      if (_initialized || _isDisposed) return;
      _logger.d(() => '[_init] initializing');

      _observeEvents();
      _connection._observeState();
      _connection._observeReconnectEvents();
      _observeUserId();
      if (_host.setsUpMedia) {
        _observeNativeWebRtcEventStream();
        _observeWebAudioPlaybackBlocked();
        _observeAudioInterruptions();
      }
      _observeAppLifecycle();

      _logger.v(() => '[_init] initialized');
      _initialized = true;
    });
  }

  void _observeNativeWebRtcEventStream() {
    _subscriptions.add(
      _idNativeWebRtc,
      _media.observeNativeWebRtcEvents(),
    );
  }

  /// Mirrors the browser's autoplay-policy blocking, reported by the web audio
  /// layer, into [CallState] — so the app can show a "tap to enable sound"
  /// affordance and call
  /// `PlatformAudioController.instance.resumeWebAudioPlayback()` from the
  /// gesture.
  void _observeWebAudioPlaybackBlocked() {
    _subscriptions.add(
      _idAudioPlayback,
      PlatformAudioController.instance.webAudioPlaybackBlockedChanges.listen((
        blocked,
      ) {
        _stateManager.rtcSetWebAudioPlaybackBlocked(isBlocked: blocked);
      }),
    );
  }

  /// Keeps [CallState.isAudioInterrupted] up to date and reacts to the
  /// platform's interruptions of this call's audio.
  void _observeAudioInterruptions() {
    _subscriptions.add(
      _idAudioInterruptions,
      PlatformAudioController.instance.audioInterruptions.listen((
        interrupted,
      ) {
        unawaited(
          _audioInterruptions.onInterruption(interrupted: interrupted),
        );
      }),
    );
  }

  /// Mutes and restores this call's media as the app goes to the background
  /// and comes back, while the call is active.
  void _observeAppLifecycle() {
    _subscriptions.add(
      _idAppLifecycle,
      _host.state.appLifecycleState.listen(_onAppLifecycleState),
    );
  }

  Future<void> _onAppLifecycleState(VideoLifecycleState? state) async {
    if (state == null || !isActiveCall) return;
    try {
      if (state.isPaused) {
        traceSessionLog('device.stateChange', 'paused');
        await _media.onAppPaused();
      } else if (state.isResumed) {
        traceSessionLog('device.stateChange', 'resumed');
        await _media.onAppResumed();
      }
    } catch (e, stk) {
      _logger.e(() => '[onAppLifecycleState] $state failed: $e\n$stk');
    }
  }

  void _observeEvents() {
    _subscriptions.cancel(_idCoordEvents);
    _subscriptions.add(
      _idCoordEvents,
      _coordinatorClient.events.on<StreamCallEvent>((event) {
        // The coordinator delivers the events of every call the user is
        // involved in. This call's stream carries only its own.
        if (event.callCid != state.value.callCid) return;

        _callEvents.emit(event);
        unawaited(
          _onCoordinatorEvent(event).catchError(
            (Object error, StackTrace stackTrace) {
              _logger.e(
                () =>
                    '[onCoordinatorEvent] failed to handle ${event.runtimeType}: '
                    '$error, stackTrace: $stackTrace',
              );
            },
          ),
        );
      }),
    );
  }

  void _observeUserId() {
    _subscriptions.add(
      _idUserId,
      _host.state.user.map((u) => u.id).distinct().listen((
        userId,
      ) {
        final stateUserId = _stateManager.callState.currentUserId;
        if (userId == stateUserId) {
          _logger.v(() => '[observeUserId] rejected (same userId): $userId');
          return;
        }

        _logger.d(() => '[observeUserId] userId: $userId');
        _stateManager.lifecycleUpdateUserId(userId);
      }),
    );
  }

  Future<void> _onCoordinatorEvent(StreamCallEvent event) async {
    _logger.v(
      () =>
          '[onCoordinatorEvent] event.type: ${event.runtimeType}, calStatus: ${state.value.status}',
    );

    await _eventRouter.route(event);
  }

  /// Clears the moderation action, restoring normal operation.
  ///
  /// When [VideoModerationConfig.muteAudio] / [VideoModerationConfig.muteVideo]
  /// were active, re-enabling mic/camera is allowed again but they stay off
  /// until the user manually re-enables them.
  void clearModerationBlur() => _moderation.clear();

  /// The filter applied to the camera, set through [setVideoFilter].
  VideoFilter? get videoFilter => _media.videoFilter;

  /// Applies [filter] to the camera, to the capture in use and to every later
  /// one, before it is sent. Null removes it.
  ///
  /// With the camera off, the filter is applied when it is next turned on.
  /// Fails when a filter on the camera fails to apply, and the previous
  /// filter stays in place.
  ///
  /// A moderation blur set through [VideoModerationConfig.blur] runs after
  /// it while active.
  Future<Result<None>> setVideoFilter(VideoFilter? filter) =>
      _media.setVideoFilter(filter);

  /// The filter applied to the microphone, set through [setAudioFilter].
  AudioFilter? get audioFilter => _media.audioFilter;

  /// Applies [filter] to the microphone, to the capture in use and to every
  /// later one, before it is sent. Null removes it.
  ///
  /// With the microphone off, the filter is applied when it is next turned
  /// on. Fails when a filter on the microphone fails to apply, and the
  /// previous filter stays in place.
  Future<Result<None>> setAudioFilter(AudioFilter? filter) =>
      _media.setAudioFilter(filter);

  /// Runs this call's filters on [track], a capture made outside the call,
  /// such as a lobby preview, returning the track to show and send. Publishing
  /// that track later does not filter it again.
  @internal
  Future<RtcLocalTrack> applyLocalFilters(RtcLocalTrack track) =>
      _media.filters.apply(track);

  /// Stops the filters run on [track] by [applyLocalFilters]. Call it before
  /// stopping the capture, so a filter can still detach from it.
  @internal
  Future<void> releaseLocalFilters(RtcLocalTrack track) =>
      _media.filters.release(track);

  @internal
  void traceSessionLog(String tag, dynamic data) {
    _session?.trace(tag, data);
  }

  void updateCallPreferences(CallPreferences preferences) {
    _logger.i(() => '[updateCallPreferences] $preferences');
    _stateManager.updateCallPreferences(preferences);
  }

  /// Sets the audio configuration policy for this call, keeping every other
  /// preference as it is. Pass null to fall back to the client default,
  /// [StreamVideoOptions.ringingAudioConfigurationPolicy] for a ringing call
  /// and [StreamVideoOptions.audioConfigurationPolicy] otherwise.
  ///
  /// Call this before [join]: the policy is applied when the call's peer
  /// connection factory is built. A factory built earlier by a lobby preview
  /// with a different policy is discarded, so stop any preview tracks first.
  /// A policy equal to the current one keeps the factory. While a join is
  /// pending or the call is joining or joined, the policy can no longer
  /// change and this returns a failure.
  ///
  /// Unlike this method, [updateCallPreferences] never discards the factory,
  /// so a policy it sets after a lobby preview started only takes effect on
  /// the next call.
  ///
  /// The policy is stored in the call's preferences, so a later
  /// [updateCallPreferences] replaces it along with every other preference.
  ///
  /// ```dart
  /// call.setAudioConfigurationPolicy(const AudioConfigurationPolicy.hiFi());
  /// await call.join();
  /// ```
  Result<None> setAudioConfigurationPolicy(AudioConfigurationPolicy? policy) {
    _logger.i(() => '[setAudioConfigurationPolicy] policy: $policy');

    // A pending join is checked too: join() can still be waiting (for
    // example on the encryption key) before the status moves on.
    final status = state.value.status;
    final joinPending = _connection._phase.value is ConnectionJoining;
    if (joinPending ||
        status is CallStatusConnecting ||
        status is CallStatusConnected ||
        status is CallStatusJoining ||
        status is CallStatusJoined) {
      _logger.w(
        () =>
            '[setAudioConfigurationPolicy] rejected: call status is $status, '
            'join pending: $joinPending',
      );
      return failureWithError(
        'The audio configuration policy can only be changed before joining.',
      );
    }

    updateCallPreferences(
      _stateManager.callState.preferences.withAudioConfigurationPolicy(policy),
    );
    _discardPcFactoryWithOtherPolicy();
    return const Result.success(none);
  }

  /// Discards a factory built before joining (for example by a lobby
  /// preview) whose policy no longer matches the call's, so the next one is
  /// built with the new policy.
  void _discardPcFactoryWithOtherPolicy() {
    final pcFactory = _pcFactory;
    if (pcFactory == null ||
        _session != null ||
        pcFactory.resolvedAudioConfigurationPolicy ==
            _preferredAudioConfigurationPolicy) {
      return;
    }

    _logger.i(
      () =>
          '[setAudioConfigurationPolicy] audio policy changed, '
          'discarding the pre-join factory',
    );
    _pcFactory = null;
    unawaited(
      pcFactory.dispose().catchError((Object e) {
        _logger.w(
          () => '[setAudioConfigurationPolicy] pcFactory dispose failed: $e',
        );
      }),
    );
  }

  /// Enables the given SFU client capabilities for this call.
  ///
  /// Should be configured before `call.join()` is called. Changes made after
  /// joining will not affect the current session until the next join/reconnect.
  void enableClientCapabilities(
    List<SfuClientCapability> capabilities,
  ) {
    _logger.i(() => '[enableClientCapabilities] $capabilities');
    capabilities.forEach(_sfuClientCapabilities.add);
  }

  /// Disables the given SFU client capabilities for this call.
  ///
  /// Should be configured before `call.join()` is called. Changes made after
  /// joining will not affect the current session until the next join/reconnect.
  void disableClientCapabilities(
    List<SfuClientCapability> capabilities,
  ) {
    _logger.i(() => '[disableClientCapabilities] $capabilities');
    capabilities.forEach(_sfuClientCapabilities.remove);
  }

  /// Accepts the incoming call.
  ///
  /// Cancels the current user's outgoing ring of another call and, unless
  /// several calls may be active, leaves the active call first.
  Future<Result<None>> accept() => _ringing.accept();

  /// The result of the accept in progress on this call, or `null` when none
  /// is.
  @internal
  Future<Result<None>>? get acceptInProgress => _ringing.acceptInProgress;

  /// Rejects the incoming call, then leaves it.
  ///
  /// - [reason]: optional reason for rejecting the call
  /// - [initiator]: what made this user reject. Defaults to what [reason]
  ///   implies, for example [LeaveInitiator.sdkError] for a ring timeout and
  ///   [LeaveInitiator.user] for a decline.
  Future<Result<None>> reject({
    CallRejectReason? reason,
    LeaveInitiator? initiator,
  }) => _ringing.reject(reason: reason, initiator: initiator);

  /// Ends the call for all participants.
  ///
  /// The server ends the call first, and the call then leaves and
  /// disconnects with a [DisconnectReasonEnded] that carries [initiator] and
  /// [reason], which tells it apart from a call ended elsewhere.
  ///
  /// If the server refuses, for example for a user without the end-call
  /// permission, the failure is returned and the call carries on. If it never
  /// decides, because the device is offline, the request times out or the
  /// server fails, the failure is returned and this side leaves anyway, with a
  /// [DisconnectReasonLeft].
  ///
  /// - [reason]: why the call ends, told to the SFU. Only this side's
  ///   disconnect carries it; other participants are not told it.
  /// - [initiator]: what made the call end. Pass [LeaveInitiator.user] for
  ///   an end the user asked for.
  Future<Result<None>> end({
    String? reason,
    LeaveInitiator initiator = LeaveInitiator.unknown,
  }) {
    return _connection.end(reason: reason, initiator: initiator);
  }

  /// The end-to-end encryption manager attached via [setE2EEManager].
  /// `null` when the call is unencrypted.
  rtc.EncryptionManager? get e2eeManager => _e2ee.manager;

  /// Turns on end-to-end encryption for this call.
  /// Must run **before** [join]. The call's encryption mode must allow it.
  ///
  /// [rtc.EncryptionManager] takes raw key bytes — 16 for AES-128, 32 for
  /// AES-256 — and has no opinion on how participants agreed on them. Deriving
  /// them from a passphrase, or distributing them over your own channel, is up
  /// to the app.
  ///
  /// ```dart
  /// final e2ee = EncryptionManager.create(userId: client.currentUser.id);
  /// await e2ee.setSharedKey(0, sharedKeyBytes);
  ///
  /// await call.setE2EEManager(e2ee);
  /// await call.join(create: true);
  /// ```
  ///
  /// The manager is released and disposed when the call is left, so a fresh
  /// one is needed per call.
  Future<void> setE2EEManager(rtc.EncryptionManager manager) =>
      _e2ee.attach(manager);

  /// Detaches the E2EE manager and releases it, so later joins are unencrypted
  /// again.
  ///
  /// [leave] does this for you. Call it directly only to undo a
  /// [setE2EEManager] on a call you are not going to join after all, such as
  /// backing out of a lobby screen.
  ///
  /// The manager is always disposed: its keys live in a native store, and a
  /// manager is not reusable across calls, so there is nothing to keep it alive
  /// for. Give the next call its own manager. To skip deriving a key twice,
  /// hold on to the derived bytes rather than to the manager, and import them
  /// again with `setSharedKey`.
  ///
  /// Does nothing when no manager is attached.
  Future<void> clearE2EEManager() => _e2ee.clear();

  /// Joins the call.
  ///
  /// - [connectOptions]: optional initial call configuration
  /// - [membersLimit]: Sets the maximum number of members to return as part of the response.
  /// - [hintHighScaleLivestreamPublisher]: Whether the local user is a high-scale livestream publisher.
  ///
  /// Calling [join] again while a join on this call is still in flight
  /// returns the same result as that join instead of starting another one.
  ///
  /// A call is joined once. After it is left or ended, including after a
  /// failed join or reconnect, [join] fails with [CallLeftException]; use
  /// [StreamVideo.makeCall] to create a new [Call] for the same call.
  ///
  /// A call whose client was built inside [StreamVideo.runWithoutMedia]
  /// cannot be joined: [join] fails with [CallWithoutMediaException].
  Future<Result<None>> join({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    int maxJoinRetries = 3,
    bool? hintHighScaleLivestreamPublisher,
  }) {
    if (!_host.setsUpMedia) {
      _logger.e(() => '[join] rejected (the client sets up no media)');
      return Future.value(const Result.failure(CallWithoutMediaException()));
    }
    return _connection.join(
      connectOptions: connectOptions,
      membersLimit: membersLimit,
      maxJoinRetries: maxJoinRetries,
      hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
    );
  }

  /// Leaves the call.
  ///
  /// The call cannot be joined again. Its [state] stays readable, also after
  /// [dispose].
  ///
  /// Leaving an outgoing call this user created while it still rings, with
  /// nobody accepted or joined, cancels the ring for the callees.
  ///
  /// - [reason]: why the call leaves. Defaults to
  ///   [DisconnectReason.left] with [LeaveInitiator.unknown]; pass
  ///   `DisconnectReason.left(initiator: LeaveInitiator.user)` for a leave
  ///   the user asked for, and a `message` to report why.
  Future<Result<None>> leave({DisconnectReason? reason}) {
    return _connection.leave(reason: reason);
  }

  /// Leaves the call if it joined and has not been left, then closes its
  /// streams:
  /// [state], [partialState], [participantsStream], [callEvents], [stats],
  /// [closedCaptions], [callDurationStream] and [liveDurationStream] complete,
  /// and later state changes are dropped. [state] keeps its last value.
  ///
  /// A call that is still ringing is reported disconnected and its native
  /// call ends. An outgoing ring is cancelled as by [leave]; an incoming ring
  /// is not rejected, use [reject] for that.
  ///
  /// Calling it again does nothing.
  Future<void> dispose() => _disposed ??= _dispose();
  Future<void>? _disposed;
  bool get _isDisposed => _disposed != null;

  Future<void> _dispose() async {
    _logger.i(() => '[dispose]');
    await _connection.dispose();

    // A leave can end without this teardown, when the call was already
    // disconnected.
    _subscriptions.cancelAll();
    _reactions.cancelTimers();
    _moderation.cancelTimer();
    _ringing.stopRingStatePolling();
    await _media.cancelSfuStatsTimers();

    // First, so the participants subject gets the last list before it closes.
    _stateManager.dispose();
    await _closedCaptions.dispose();
    await _callEvents.close();
    await _stats.close();
    await _participantsSubjectOrNull?.close();
  }

  /// Updates the configuration of the call.
  ///
  /// - [startsAt]: The date and time when the call is scheduled to start.
  /// - [custom]: Custom metadata for the call. Null leaves it as it is.
  /// - [ring]: Ring settings for the call.
  /// - [audio]: Audio settings for the call.
  /// - [video]: Video settings for the call.
  /// - [screenShare]: Screen share settings for the call.
  /// - [recording]: Recording settings for the call.
  /// - [transcription]: Transcription settings for the call.
  /// - [backstage]: Backstage settings for the call.
  /// - [geofencing]: Geofencing settings for the call.
  /// - [limits]: Limits settings for the call.
  /// - [broadcasting]: Broadcasting settings for the call.
  /// - [session]: Session settings for the call.
  /// - [frameRecording]: Frame recording settings for the call.
  /// - [individualRecording]: Individual recording settings for the call.
  /// - [rawRecording]: Raw recording settings for the call.
  /// - [encryption]: Whether the call permits end-to-end encryption.
  Future<Result<CallMetadata>> update({
    Map<String, Object>? custom,
    DateTime? startsAt,
    StreamRingSettings? ring,
    StreamAudioSettings? audio,
    StreamVideoSettings? video,
    StreamScreenShareSettings? screenShare,
    StreamRecordingSettings? recording,
    StreamTranscriptionSettings? transcription,
    StreamBackstageSettings? backstage,
    StreamGeofencingSettings? geofencing,
    StreamLimitsSettings? limits,
    StreamBroadcastingSettings? broadcasting,
    StreamSessionSettings? session,
    StreamFrameRecordingSettings? frameRecording,
    StreamIndividualRecordingSettings? individualRecording,
    StreamRawRecordingSettings? rawRecording,
    StreamIngressSettings? ingress,
    StreamEncryptionSettings? encryption,
  }) {
    return _coordinatorClient.updateCall(
      callCid: callCid,
      custom: custom,
      startsAt: startsAt,
      ring: ring,
      audio: audio,
      video: video,
      screenShare: screenShare,
      recording: recording,
      transcription: transcription,
      backstage: backstage,
      geofencing: geofencing,
      limits: limits,
      broadcasting: broadcasting,
      session: session,
      frameRecording: frameRecording,
      individualRecording: individualRecording,
      rawRecording: rawRecording,
      ingress: ingress,
      encryption: encryption,
    );
  }

  /// Handles [sfuEvent], sent by [session].
  Future<void> _onSfuEvent(
    SfuEvent sfuEvent, {
    required CallSession session,
  }) async {
    if (sfuEvent is SfuParticipantLeftEvent) {
      if (sfuEvent.callCid != callCid.value) return;

      _dropIfAlone.onParticipantLeft(sfuEvent.participant);
    } else if (sfuEvent is SfuHealthCheckResponseEvent) {
      _stateManager.setParticipantsCount(
        totalCount: sfuEvent.participantCount.total,
        anonymousCount: sfuEvent.participantCount.anonymous,
      );
    } else if (sfuEvent is SfuCallEndedEvent) {
      unawaited(_sfuStatsReporter?.sendSfuStats());
      _stateManager.sfuCallEnded(sfuEvent);
    }

    await _connection._onSfuConnectionEvent(sfuEvent, session: session);
  }

  Future<Result<None>> setLocalTrack(RtcLocalTrack track) =>
      _media.setLocalTrack(track);

  RtcTrack? getTrack(String trackIdPrefix, SfuTrackType trackType) {
    return _session?.getTrack(trackIdPrefix, trackType);
  }

  List<RtcTrack> getTracks(String trackIdPrefix) {
    return [...?_session?.getTracks(trackIdPrefix)];
  }

  /// Takes a picture of a VideoTrack at highest possible resolution
  ///
  /// - [participant]: the participant whose track to take a screenshot of
  /// - [trackType]: optional type of track to take a screenshot of, defaults to [SfuTrackType.video]
  Future<ByteBuffer?> takeScreenshot(
    CallParticipantState participant, {
    SfuTrackType? trackType,
  }) async {
    final track = getTrack(
      participant.trackIdPrefix,
      trackType ?? SfuTrackType.video,
    );

    return track?.captureScreenshot();
  }

  Future<Result<T>> _performGetOperation<T>({
    required bool watch,
    required Future<Result<T>> Function() coordinatorCall,
    required CallMetadata Function(T data) onSuccess,
  }) async {
    if (watch && !_isDisposed) {
      _observeEvents();
      _host.state.setWatchedCall(this);
    }

    final response = await coordinatorCall();

    return response.foldResult(
      success: (success) async {
        _logger.v(() => '[performGetOperation] success: $success');

        final callMetadata = onSuccess(success.data);
        // Awaited so the connect options are settled when the caller gets the
        // call back: the outgoing screen reads the camera preference as soon
        // as it opens, and the call's defaults would otherwise leave it dark.
        await _media.applyCallSettings(callMetadata.settings).catchError(
          (dynamic error, StackTrace stackTrace) {
            _logger.e(
              () =>
                  '[performGetOperation] failed to apply call settings: $error, stackTrace: $stackTrace',
            );
          },
        );

        return success;
      },
      failure: (error) {
        _logger.e(() => '[performGetOperation] failed: $error');
        return error;
      },
    );
  }

  /// Loads the information about the call.
  ///
  /// - [ringing]: If `true`, sends a VoIP notification, triggering the native call screen on iOS and Android.
  /// - [notify]: If `true`, sends a standard push notification.
  /// - [video]: Marks the call as a video call if `true`; otherwise, audio-only.
  /// - [watch]:  If `true`, listens to coordinator events and updates call state accordingly.
  /// - [membersLimit]: Sets the total number of members to return as part of the response.
  Future<Result<CallReceivedData>> get({
    int? membersLimit,
    bool ringing = false,
    bool notify = false,
    bool video = false,
    bool watch = true,
  }) async {
    _logger.d(
      () =>
          '[get] callCid: $callCid, membersLimit: $membersLimit, '
          'ringing: $ringing, notify: $notify, video: $video, watch: $watch',
    );

    return _performGetOperation<CallReceivedData>(
      watch: watch,
      coordinatorCall: () => _coordinatorClient.getCall(
        callCid: callCid,
        membersLimit: membersLimit,
        ringing: ringing,
        notify: notify,
        video: video,
      ),
      onSuccess: (data) {
        _stateManager.updateFromCallReceivedData(
          data,
          ringing: ringing,
          notify: notify,
          video: video,
        );
        _ringing.startRingStatePollingIfNeeded(data.metadata);

        return data.metadata;
      },
    );
  }

  /// Loads the information about the call and creates it if it doesn't exist.
  ///
  /// - [ringing]: If `true`, sends a VoIP notification, triggering the native call screen on iOS and Android.
  /// - [notify]: If `true`, sends a standard push notification.
  /// - [video]: Marks the call as a video call if `true`; otherwise, audio-only.
  /// - [watch]:  If `true`, listens to coordinator events and updates call state accordingly.
  /// - [members]:An optional list of `MemberRequest` objects to add to the call.
  /// - [memberIds]: An optional list of member IDs to add to the call.
  /// - [membersLimit]: Sets the total number of members to return as part of the response.
  /// - [ring]: Ring settings for the call.
  /// - [audio]: Audio settings for the call.
  /// - [videoSettings]: Video settings for the call.
  /// - [screenShare]: Screen share settings for the call.
  /// - [recording]: Recording settings for the call.
  /// - [transcription]: Transcription settings for the call.
  /// - [backstage]: Backstage settings for the call.
  /// - [geofencing]: Geofencing settings for the call.
  /// - [limits]: Limits settings for the call.
  /// - [broadcasting]: Broadcasting settings for the call.
  /// - [session]: Session settings for the call.
  /// - [frameRecording]: Frame recording settings for the call.
  /// - [individualRecording]: Individual recording settings for the call.
  /// - [rawRecording]: Raw recording settings for the call.
  Future<Result<CallReceivedOrCreatedData>> getOrCreate({
    List<String> memberIds = const [],
    List<MemberRequest> members = const [],
    bool ringing = false,
    bool video = false,
    bool watch = true,
    bool? notify,
    String? team,
    DateTime? startsAt,
    int? membersLimit,
    StreamRingSettings? ring,
    StreamAudioSettings? audio,
    StreamVideoSettings? videoSettings,
    StreamScreenShareSettings? screenShare,
    StreamBackstageSettings? backstage,
    StreamLimitsSettings? limits,
    StreamRecordingSettings? recording,
    StreamTranscriptionSettings? transcription,
    StreamBroadcastingSettings? broadcasting,
    StreamGeofencingSettings? geofencing,
    StreamSessionSettings? session,
    StreamIngressSettings? ingress,
    StreamFrameRecordingSettings? frameRecording,
    StreamIndividualRecordingSettings? individualRecording,
    StreamRawRecordingSettings? rawRecording,
    StreamEncryptionSettings? encryption,
    Map<String, Object> custom = const {},
  }) async {
    final settingsOverride = CallSettingsRequest(
      audio: audio?.toOpenDto(),
      video: videoSettings?.toOpenDto(),
      screensharing: screenShare?.toOpenDto(),
      ring: ring?.toOpenDto(),
      backstage: backstage?.toOpenDto(),
      limits: limits?.toOpenDto(),
      transcription: transcription?.toOpenDto(),
      recording: recording?.toOpenDto(),
      broadcasting: broadcasting?.toOpenDto(),
      geofencing: geofencing?.toOpenDto(),
      session: session?.toOpenDto(),
      ingress: ingress?.toOpenDto(),
      frameRecording: frameRecording?.toOpenDto(),
      individualRecording: individualRecording?.toOpenDto(),
      rawRecording: rawRecording?.toOpenDto(),
      encryption: encryption?.toOpenDto(),
    );

    final aggregatedMembers = [
      ...memberIds.map(
        (id) => MemberRequest(
          userId: id,
        ),
      ),
      ...members,
    ];

    if (ringing) {
      await _host.state.setOutgoingCall(this);
    }

    return _performGetOperation<CallReceivedOrCreatedData>(
      watch: watch,
      coordinatorCall: () => _coordinatorClient.getOrCreateCall(
        callCid: callCid,
        ringing: ringing,
        members: aggregatedMembers,
        team: team,
        notify: notify,
        video: video,
        startsAt: startsAt,
        membersLimit: membersLimit,
        settingsOverride: settingsOverride,
        custom: custom,
      ),
      onSuccess: (data) {
        _stateManager.updateFromCallCreatedData(
          data.data,
          ringing: ringing,
          video: video,
          callConnectOptions: connectOptions,
        );

        _ringing.startRingStatePollingIfNeeded(data.data.metadata);
        return data.data.metadata;
      },
    );
  }

  /// Sends a ring notification to the provided users who are not already in the call.
  /// All users should be members of the call.
  /// If you want to ring user who are not members yet, use [addMembers] first.
  ///
  /// - [userIds]: List of user IDs to ring. If empty, rings all members who are not in the call.
  /// - [video]: Whether to indicate it's a video call.
  Future<Result<List<String>>> ring({
    List<String> userIds = const [],
    bool video = false,
  }) {
    return _coordinatorClient.ringCall(
      callCid: callCid,
      membersIds: userIds,
      video: video,
    );
  }

  /// Whether the client was given an audio processor, without which
  /// [startAudioProcessing] fails.
  bool get isAudioProcessorConfigured => _host.isAudioProcessorConfigured();

  /// Starts audio processing for the call, after the start or stop that is
  /// running.
  Future<Result<None>> startAudioProcessing({
    bool requireAdvancedAudioProcessingSupport = false,
  }) {
    return _audioProcessingLock.synchronized(
      () => _startAudioProcessing(
        requireAdvancedAudioProcessingSupport:
            requireAdvancedAudioProcessingSupport,
      ),
    );
  }

  Future<Result<None>> _startAudioProcessing({
    required bool requireAdvancedAudioProcessingSupport,
  }) async {
    if (!_host.isAudioProcessorConfigured()) {
      _logger.w(() => '[startAudioProcessing] rejected (not configured)');
      return failureWithError(
        'Cannot start audio processing (not configured)',
      );
    }

    if (!_permissionsManager.hasPermission(
      CallPermission.enableNoiseCancellation,
    )) {
      _logger.w(() => '[startAudioProcessing] rejected (no permission)');
      return failureWithError(
        'Cannot start audio processing (no permission)',
      );
    }

    if (requireAdvancedAudioProcessingSupport) {
      final supportResult = await _host.deviceSupportsAdvancedAudioProcessing();

      if (supportResult.isFailure) {
        return failureWithError(
          'Cannot start audio processing (faild to check advanced audio processing support)',
        );
      } else {
        if (!(supportResult.getDataOrNull() ?? false)) {
          return failureWithError(
            'Cannot start audio processing (device does not support required advanced audio processing)',
          );
        }
      }
    }

    final result = await _host.setAudioProcessingEnabled(true);

    if (result.isSuccess) {
      _stateManager.setCallAudioProcessing(isAudioProcessing: true);
      _notifySfu(
        _session?.notifyNoiseCancellationStarted,
        label: 'startAudioProcessing',
      );
    }

    return result;
  }

  /// Stops audio processing for the call, after the start or stop that is
  /// running. The SFU is told only when the call was processing audio.
  Future<Result<None>> stopAudioProcessing() {
    return _audioProcessingLock.synchronized(_stopAudioProcessing);
  }

  /// Stops audio processing as this call leaves, unless another active call
  /// is processing audio or is set to start it automatically.
  Future<Result<None>> _stopAudioProcessingOnLeave() {
    return _audioProcessingLock.synchronized(() {
      final shared = _host.state.activeCalls.value.any(
        (other) =>
            other.callCid != callCid &&
            other.state.value.status is! CallStatusDisconnected &&
            (other.state.value.isAudioProcessing ||
                other.state.value.settings.audio.noiseCancellation?.mode ==
                    FeatureActivationMode.autoOn),
      );
      if (shared) {
        _logger.d(
          () =>
              '[clear] keeping audio processing on '
              '(another active call uses it)',
        );
        return Future.value(const Result.success(none));
      }
      return _stopAudioProcessing();
    });
  }

  Future<Result<None>> _stopAudioProcessing() async {
    if (!_host.isAudioProcessorConfigured()) {
      _logger.w(() => '[stopAudioProcessing] rejected (not configured)');
      return failureWithError(
        'Cannot stop audio processing (not configured)',
      );
    }

    final wasProcessing = _stateManager.callState.isAudioProcessing;
    final result = await _host.setAudioProcessingEnabled(false);

    if (result.isSuccess) {
      _stateManager.setCallAudioProcessing(isAudioProcessing: false);
      if (wasProcessing) {
        _notifySfu(
          _session?.notifyNoiseCancellationStopped,
          label: 'stopAudioProcessing',
        );
      }
    }

    return result;
  }

  /// Sends [notify] to the SFU after the notifications sent before it,
  /// without waiting for it, and logs a failure.
  void _notifySfu(
    Future<Result<None>> Function()? notify, {
    required String label,
  }) {
    if (notify == null) return;
    _sfuNotifications = _sfuNotifications.then((_) async {
      try {
        if (await notify() case Failure(:final error)) {
          _logger.w(() => '[$label] SFU not notified: $error');
        }
      } catch (e, stk) {
        _logger.e(() => '[$label] SFU not notified: $e\n$stk');
      }
    });
  }

  Future<Result<None>> setCameraPosition(CameraPosition cameraPosition) =>
      _media.setCameraPosition(cameraPosition);

  Future<Result<None>> flipCamera() => _media.flipCamera();

  Future<Result<bool>> setMultitaskingCameraAccessEnabled(bool enabled) =>
      _media.setMultitaskingCameraAccessEnabled(enabled);

  Future<Result<None>> setZoom({required double zoomLevel}) =>
      _media.setZoom(zoomLevel: zoomLevel);

  Future<Result<None>> focus({Point<double>? focusPoint}) =>
      _media.focus(focusPoint: focusPoint);

  Future<Result<None>> setVideoInputDevice(RtcMediaDevice device) =>
      _media.setVideoInputDevice(device);

  Future<Result<None>> setCameraEnabled({
    required bool enabled,
    CameraConstraints? constraints,
  }) => _media.setCameraEnabled(enabled: enabled, constraints: constraints);

  /// Changes the camera capture target resolution. It applies to the live
  /// camera, and every later session opens the camera at it, over the call
  /// settings.
  Future<Result<None>> setCameraTargetResolution(
    StreamTargetResolution targetResolution,
  ) => _media.setCameraTargetResolution(targetResolution);

  /// Enables or disables the microphone for this call.
  ///
  /// [stopTrackOnMute] controls whether muting disables and stops (default: `true`)
  /// or keeps the audio track alive but silent (`false`). On iOS/macOS, `false` keeps
  /// muted-talker detection active but leaves the mic indicator on. When null, keeps default behavior.
  Future<Result<None>> setMicrophoneEnabled({
    required bool enabled,
    AudioConstraints? constraints,
    bool? stopTrackOnMute,
  }) => _media.setMicrophoneEnabled(
    enabled: enabled,
    constraints: constraints,
    stopTrackOnMute: stopTrackOnMute,
  );

  Future<bool> requestScreenSharePermission() =>
      _media.requestScreenSharePermission();

  /// Enables or disables the screen share for this call.
  ///
  /// With the iOS broadcast extension, enabling returns once the broadcast
  /// picker is shown, and a later failure to share the broadcast is reported
  /// as a [StreamCallScreenShareFailedEvent] on [callEvents].
  Future<Result<None>> setScreenShareEnabled({
    required bool enabled,
    ScreenShareConstraints? constraints,
  }) => _media.setScreenShareEnabled(
    enabled: enabled,
    constraints: constraints,
  );

  Future<Result<None>> setAudioInputDevice(RtcMediaDevice device) =>
      _media.setAudioInputDevice(device);

  /// Sets the audio output device for the call.
  /// - [device]: The audio output device to set.
  /// Returns a [Result] indicating the success or failure of the operation.
  ///
  /// On web platforms, this method may return an error if the browser does not support
  /// setting audio output devices programmatically.
  Future<Result<None>> setAudioOutputDevice(RtcMediaDevice device) =>
      _media.setAudioOutputDevice(device);

  /// Follows [device], the output the system routed this call to, such as one
  /// the user picked in Android Telecom's output switcher; see
  /// `PushNotificationManager.systemAudioOutputs`. The system is not asked
  /// to route the call again.
  @internal
  Future<void> followSystemAudioOutput(RtcMediaDevice device) =>
      _media.followSystemAudioOutput(device);

  /// Sets the audio bitrate profile used to publish the microphone, and
  /// captures the live microphone again to match it.
  ///
  /// [SfuAudioBitrateProfile.musicHighQuality] turns voice processing and
  /// noise cancellation off; leaving it turns noise cancellation back on only
  /// if it was on before.
  ///
  /// The profiles other than [SfuAudioBitrateProfile.voiceStandard] require
  /// HiFi audio to be enabled for the call. Going back to
  /// [SfuAudioBitrateProfile.voiceStandard] is always allowed.
  ///
  /// Fails when the microphone could not be captured again; it is then
  /// reported muted, and the new profile applies when it is unmuted.
  Future<Result<None>> setAudioBitrateProfile(
    SfuAudioBitrateProfile profile,
  ) async {
    if (profile != SfuAudioBitrateProfile.voiceStandard &&
        !state.value.settings.audio.hifiAudioEnabled) {
      return failureWithError(
        'High Fidelity audio is not enabled for this call',
      );
    }

    _stateManager.setAudioBitrateProfile(profile);
    return _audioBitrateProfileLock.synchronized(
      () => _switchAudioBitrateProfile(profile),
    );
  }

  /// Applies [profile] step by step, and stops once the call is left or
  /// leaving, so nothing is turned back on after the leave reset it.
  Future<Result<None>> _switchAudioBitrateProfile(
    SfuAudioBitrateProfile profile,
  ) async {
    const skipped = Result<None>.success(none);
    if (_connection._isLeftOrLeaving) return skipped;
    await _applyNoiseCancellationForProfile(profile);
    if (_connection._isLeftOrLeaving) return skipped;
    await _applyStereoPlayoutPreference();
    if (_connection._isLeftOrLeaving) return skipped;

    final rtcManager = _session?.rtcManager;
    if (rtcManager == null) return const Result.success(none);

    return rtcManager.changeDefaultAudioConstraints(
      AudioConstraints.forBitrateProfile(profile),
    );
  }

  /// Turns noise cancellation off when entering music, and back to what it
  /// was before when leaving it. A call that never entered music keeps
  /// whatever the app or the user chose.
  Future<void> _applyNoiseCancellationForProfile(
    SfuAudioBitrateProfile profile,
  ) async {
    if (!_host.isAudioProcessorConfigured()) return;

    if (profile == SfuAudioBitrateProfile.musicHighQuality) {
      _audioProcessingBeforeMusic ??= state.value.isAudioProcessing;
      _logAudioProcessingFailure(await stopAudioProcessing());
      return;
    }

    final restore = _audioProcessingBeforeMusic;
    final restoreIsAutoOn = _audioProcessingRestoreIsAutoOn;
    _audioProcessingBeforeMusic = null;
    _audioProcessingRestoreIsAutoOn = false;
    if (restore ?? false) {
      _logAudioProcessingFailure(
        await startAudioProcessing(
          requireAdvancedAudioProcessingSupport: restoreIsAutoOn,
        ),
      );
    }
  }

  void _logAudioProcessingFailure(Result<None> result) {
    if (result case Failure(:final error)) {
      _logger.w(
        () => '[setAudioBitrateProfile] audio processing not toggled: $error',
      );
    }
  }

  /// Whether [setAudioOutputDevice] can route audio on this platform. See
  /// [RtcMediaDeviceNotifier.isAudioOutputSelectionSupported].
  bool checkIfAudioOutputChangeSupported() {
    return webRtcEngine.capabilities.supportsAudioOutputSelection;
  }

  /// Sets the mirror state for a remote participant's video track.
  ///
  /// - [sessionId]: The session ID of the participant.
  /// - [userId]: The user ID of the participant.
  /// - [mirrorVideo]: Whether to mirror the participant's video.
  Result<None> setMirrorVideo({
    required String sessionId,
    required String userId,
    required bool mirrorVideo,
  }) {
    _stateManager.participantMirrorVideo(
      sessionId: sessionId,
      userId: userId,
      mirrorVideo: mirrorVideo,
    );

    return const Result.success(none);
  }

  /// Acts on a track's aggregate, and answers whether it landed: the registry
  /// forgets one that did not, so the next measurement drives it again.
  Future<bool> _applyViewportAggregate(ViewportAggregate aggregate) async {
    final track = aggregate.track;

    if (state.value.status.isDisconnected) {
      _logger.d(() => '[applyViewportAggregate] rejected (disconnected)');
      return false;
    }

    // One failing does not stop the other being tried; either means the
    // aggregate did not land.
    var applied = true;

    final visibilityResult = await updateViewportVisibility(
      sessionId: track.sessionId,
      userId: track.userId,
      visibility: aggregate.visibility,
      trackType: track.trackType,
    );

    if (visibilityResult.isFailure) {
      _logger.w(
        () => '[applyViewportAggregate] visibility failed: $visibilityResult',
      );
      applied = false;
    }

    // A viewport can measure a track for somebody the call does not have yet,
    // or has already lost. Not applied, so it is driven again.
    final participant = _participantBySessionId(track.sessionId);
    if (participant == null) {
      _logger.w(() => '[applyViewportAggregate] no participant for $track');
      return false;
    }

    // Only a remote track is subscribed to: a local one is already coming out
    // of the camera, and an unpublished one has nothing to ask for.
    final trackState = participant.publishedTracks[track.trackType];
    if (trackState is! RemoteTrackState) return applied;

    // Dropped on the track being hidden, not on an empty size: a viewport
    // drawing a sliver of one still wants it.
    final Result<None> subscriptionResult;
    if (!aggregate.visibility.isVisible && !aggregate.persistWhenHidden) {
      subscriptionResult = await removeSubscription(
        userId: track.userId,
        sessionId: track.sessionId,
        trackIdPrefix: track.trackIdPrefix,
        trackType: track.trackType,
      );
    } else {
      subscriptionResult = await updateSubscription(
        userId: track.userId,
        sessionId: track.sessionId,
        trackIdPrefix: track.trackIdPrefix,
        trackType: track.trackType,
        videoDimension: aggregate.dimension,
      );
    }

    if (subscriptionResult.isFailure) {
      _logger.w(
        () =>
            '[applyViewportAggregate] subscription failed: $subscriptionResult',
      );
      applied = false;
    }

    return applied;
  }

  CallParticipantState? _participantBySessionId(String sessionId) {
    for (final participant in _stateManager.callState.callParticipants) {
      if (participant.sessionId == sessionId) return participant;
    }

    return null;
  }

  /// Records a track's viewport visibility.
  ///
  /// Driven by [viewportVisibility], which every viewport reports to; a
  /// viewport writing here directly is back to overwriting the others.
  @internal
  Future<Result<None>> updateViewportVisibility({
    required String sessionId,
    required String userId,
    required ViewportVisibility visibility,
    required SfuTrackTypeVideo trackType,
  }) async {
    if (state.value.status.isDisconnected) {
      _logger.d(() => '[updateViewportVisibility] rejected (disconnected)');
      return const Result.success(none);
    }

    if (trackType.isScreenShare) {
      _stateManager.participantUpdateScreenShareViewportVisibility(
        sessionId: sessionId,
        userId: userId,
        visibility: visibility,
      );
      return const Result.success(none);
    }

    _stateManager.participantUpdateViewportVisibility(
      sessionId: sessionId,
      userId: userId,
      visibility: visibility,
    );

    // Not applied without a session, so the viewport registry drives it again
    // once the call has one.
    if (_session == null) return failureWithError('Session is null');

    return const Result.success(none);
  }

  Future<Result<None>> setSubscriptions(
    List<SubscriptionChange> changes,
  ) async {
    final result = await dynascaleManager.setSubscriptions(changes);
    return result;
  }

  Future<Result<None>> setSubscription({
    required String userId,
    required String sessionId,
    required String trackIdPrefix,
    required Map<SfuTrackTypeVideo, RtcVideoDimension> trackTypes,
  }) async {
    final change = SubscriptionChange.set(
      userId: userId,
      sessionId: sessionId,
      trackIdPrefix: trackIdPrefix,
      trackTypes: trackTypes,
    );

    final result = await dynascaleManager.setSubscriptions([
      change,
    ]);

    return result;
  }

  /// Moves a track's subscription to [videoDimension].
  ///
  /// Driven by [viewportVisibility], which sizes a track for the largest
  /// viewport showing it.
  @internal
  Future<Result<None>> updateSubscription({
    required String userId,
    required String sessionId,
    required String trackIdPrefix,
    required SfuTrackTypeVideo trackType,
    RtcVideoDimension? videoDimension,
  }) async {
    if (state.value.status.isDisconnected) {
      _logger.d(() => '[updateSubscription] rejected (disconnected)');
      return const Result.success(none);
    }

    final result = await dynascaleManager.updateSubscription(
      SubscriptionChange.update(
        userId: userId,
        sessionId: sessionId,
        trackIdPrefix: trackIdPrefix,
        trackType: trackType,
        videoDimension: videoDimension,
      ),
    );

    if (result.isSuccess) {
      _stateManager.participantUpdateSubscription(
        userId: userId,
        sessionId: sessionId,
        trackIdPrefix: trackIdPrefix,
        trackType: trackType,
        videoDimension: videoDimension,
      );
    }

    return result;
  }

  /// Drops a track's subscription.
  ///
  /// Driven by [viewportVisibility], which removes a track once no viewport
  /// shows it and none asked to keep it.
  @internal
  Future<Result<None>> removeSubscription({
    required String userId,
    required String sessionId,
    required String trackIdPrefix,
    required SfuTrackTypeVideo trackType,
    RtcVideoDimension? videoDimension,
  }) async {
    if (state.value.status.isDisconnected) {
      _logger.d(() => '[removeSubscription] rejected (disconnected)');
      return const Result.success(none);
    }

    final result = await dynascaleManager.updateSubscription(
      SubscriptionChange.update(
        userId: userId,
        sessionId: sessionId,
        trackIdPrefix: trackIdPrefix,
        trackType: trackType,
      ),
    );

    if (result.isSuccess) {
      _stateManager.participantRemoveSubscription(
        userId: userId,
        sessionId: sessionId,
        trackIdPrefix: trackIdPrefix,
        trackType: trackType,
      );
    }

    return result;
  }

  /// Specifies the preference for incoming video resolution. The preference will
  /// be matched as closely as possible, but the actual resolution will depend
  /// on the video source quality and client network conditions. This will enable
  /// incoming video if it was previously disabled.
  ///
  /// [resolution] is the preferred resolution, or `null` to clear the preference.
  /// [sessionIds] optionally specifies the session IDs of the participants this
  /// preference affects. By default, it affects all participants.
  Future<Result<None>> setPreferredIncomingVideoResolution(
    VideoDimension? resolution, {
    List<String>? sessionIds,
  }) async {
    dynascaleManager.setVideoTrackSubscriptionOverrides(
      override: resolution != null
          ? VideoTrackSubscriptionOverride(
              dimension: RtcVideoDimension(
                width: resolution.width,
                height: resolution.height,
              ),
            )
          : null,
      sessionIds: sessionIds,
    );

    return dynascaleManager.applyTrackSubscriptions();
  }

  /// Enables or disables incoming video from all remote call participants,
  /// and removes any preference for preferred resolution.
  Future<Result<None>> setIncomingVideoEnabled(bool enabled) async {
    dynascaleManager.setVideoTrackSubscriptionOverrides(
      override: VideoTrackSubscriptionOverride(enabled: enabled),
    );

    return dynascaleManager.applyTrackSubscriptions();
  }

  void resetReaction({
    required String userId,
  }) {
    return _stateManager.resetCallReaction(userId);
  }

  List<CallReaction> getCurrentReactions() {
    return _stateManager.callState.callParticipants.fold([], (
      previousValue,
      e,
    ) {
      if (e.reaction != null) {
        return [...previousValue, e.reaction!];
      } else {
        return previousValue;
      }
    });
  }
}

CallStateNotifier _makeStateManager(
  StreamCallCid callCid,
  CoordinatorClient coordinatorClient,
  StateEmitter<User?> currentUser,
  CallPreferences callPreferences,
) {
  final currentUserId = currentUser.value?.id ?? '';

  return CallStateNotifier(
    CallState(
      preferences: callPreferences,
      currentUserId: currentUserId,
      callCid: callCid,
    ),
  );
}

PermissionsManager _makePermissionAwareManager(
  StreamCallCid callCid,
  CoordinatorClient coordinatorClient,
  CallStateNotifier stateManager,
) {
  return PermissionsManager(
    callCid: callCid,
    coordinatorClient: coordinatorClient,
    stateManager: stateManager,
  );
}

enum TrackType {
  audio,
  video,
  screenshare,
  all;

  @override
  String toString() {
    return name;
  }

  SfuTrackType toSFUTrackType() {
    switch (this) {
      case TrackType.audio:
        return SfuTrackType.audio;
      case TrackType.video:
        return SfuTrackType.video;
      case TrackType.screenshare:
        return SfuTrackType.screenShare;
      //ignore:no_default_cases
      default:
        throw Exception('Unknown mute type: $this');
    }
  }
}

extension FutureStartWithEx<T> on Stream<T> {
  Stream<T> startWithFuture(Future<T> futureValue) async* {
    yield await futureValue;
    yield* this;
  }
}

/// Call factory to create a [Call] instance.
/// Only meant for testing purposes.
@visibleForTesting
// ignore: avoid_classes_with_only_static_members
class BaseCallFactory {
  static Call makeCall({
    required CoordinatorClient coordinatorClient,
    required CallHost streamVideo,
    required CallStateNotifier stateManager,
    required PermissionsManager permissionManager,
    required InternetConnection networkMonitor,
    required RetryPolicy retryPolicy,
    required SdpPolicy sdpPolicy,
    required RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
    required CallCredentials? credentials,
    required CallSessionFactory? sessionFactory,
  }) => Call._(
    coordinatorClient: coordinatorClient,
    streamVideo: streamVideo,
    stateManager: stateManager,
    permissionManager: permissionManager,
    networkMonitor: networkMonitor,
    retryPolicy: retryPolicy,
    sdpPolicy: sdpPolicy,
    rtcMediaDeviceNotifier: rtcMediaDeviceNotifier,
    credentials: credentials,
    sessionFactory: sessionFactory,
  );
}

class SessionConnectionFailure {
  SessionConnectionFailure({
    required this.error,
  });

  final StreamVideoException error;
}
