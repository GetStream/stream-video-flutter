// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:async/async.dart' show CancelableOperation;
import 'package:collection/collection.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart';
import 'package:synchronized/synchronized.dart';
import 'package:uuid/uuid.dart';

import '../../globals.dart';
import '../../open_api/video/coordinator/api.dart';
import '../../protobuf/video/sfu/event/events.pb.dart' show ReconnectDetails;
import '../call_state.dart';
import '../coordinator/coordinator_client.dart';
import '../coordinator/models/coordinator_events.dart';
import '../coordinator/models/coordinator_models.dart';
import '../coordinator/open_api/error/open_api_error.dart';
import '../errors/video_error.dart';
import '../errors/video_error_composer.dart';
import '../logger/impl/tagged_logger.dart';
import '../logger/stream_log.dart';
import '../models/audio_configuration_policy.dart';
import '../models/call_received_data.dart';
import '../models/models.dart';
import '../platform_detector/platform_detector.dart';
import '../retry/retry_policy.dart';
import '../sfu/data/events/sfu_events.dart';
import '../sfu/data/models/sfu_audio_bitrate.dart';
import '../sfu/data/models/sfu_client_capability.dart';
import '../sfu/data/models/sfu_error.dart';
import '../sfu/data/models/sfu_participant.dart';
import '../sfu/data/models/sfu_track_type.dart';
import '../shared_emitter.dart';
import '../state_emitter.dart';
import '../stream_video.dart';
import '../telemetry/client_event_types.dart';
import '../utils/adaptive_throttle.dart';
import '../utils/cancelable_operation.dart';
import '../utils/cancelables.dart';
import '../utils/extensions.dart';
import '../utils/future.dart';
import '../utils/none.dart';
import '../utils/result.dart';
import '../utils/standard.dart';
import '../utils/subscriptions.dart';
import '../webrtc/apple_audio_route.dart';
import '../webrtc/e2ee/call_encryption_key.dart';
import '../webrtc/media/media_constraints.dart';
import '../webrtc/model/rtc_video_dimension.dart';
import '../webrtc/model/rtc_video_parameters.dart';
import '../webrtc/peer_connection_factory.dart';
import '../webrtc/rtc_audio_api/rtc_audio_api.dart' as rtc_audio;
import '../webrtc/rtc_manager.dart';
import '../webrtc/rtc_media_device/device_enumeration_trigger.dart';
import '../webrtc/rtc_media_device/rtc_media_device.dart';
import '../webrtc/rtc_media_device/rtc_media_device_notifier.dart';
import '../webrtc/rtc_track/rtc_track.dart';
import '../webrtc/sdp/editor/sdp_editor_impl.dart';
import '../webrtc/sdp/policy/sdp_policy.dart';
import '../ws/ws.dart';
import 'call_connect_options.dart';
import 'call_events.dart';
import 'call_reject_reason.dart';
import 'call_type.dart';
import 'permissions/permissions_manager.dart';
import 'hls/call_hls_playback.dart';
import 'hls/hls_player.dart';
import 'hls/hls_stats_reporter.dart';
import 'session/call_session.dart';
import 'session/call_session_factory.dart';
import 'session/dynascale_manager.dart';
import 'state/call_state_notifier.dart';
import 'state/call_state_selection.dart';
import 'stats/sfu_stats_reporter.dart';
import 'stats/stats_reporter.dart';
import 'stats/trace_tag.dart';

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
const _idAwait = 7;
const _idFastReconnectTimeout = 8;
const _idReconnect = 9;
const _idNativeWebRtc = 10;
const _idAudioPlayback = 11;

const _tag = 'SV:Call';
int _callSeq = 1;

/// Represents a [Call] in which you can connect to.
class Call {
  /// Do not use the factory directly,
  /// use the [StreamVideo.makeCall] method to construct a `Call` instance.
  @internal
  factory Call({
    required StreamCallCid callCid,
    required CoordinatorClient coordinatorClient,
    required StreamVideo streamVideo,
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
    required StreamVideo streamVideo,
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
    required StreamVideo streamVideo,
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
    ).also((it) => it._stateManager.lifecycleCallRinging(data));
  }

  factory Call._internal({
    required StreamCallCid callCid,
    required CoordinatorClient coordinatorClient,
    required StreamVideo streamVideo,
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
      rtcMediaDeviceNotifier:
          rtcMediaDeviceNotifier ?? RtcMediaDeviceNotifier.instance,
    );
  }

  Call._({
    required CoordinatorClient coordinatorClient,
    required StreamVideo streamVideo,
    required CallStateNotifier stateManager,
    required PermissionsManager permissionManager,
    required this.networkMonitor,
    required RetryPolicy retryPolicy,
    required SdpPolicy sdpPolicy,
    required RtcMediaDeviceNotifier rtcMediaDeviceNotifier,
    CallCredentials? credentials,
    CallSessionFactory? sessionFactory,
  }) : _sessionFactory =
           sessionFactory ??
           CallSessionFactory(
             callCid: stateManager.callState.callCid,
             sdpEditor: sdpPolicy.spdEditingEnabled
                 ? SdpEditorImpl(sdpPolicy)
                 : NoOpSdpEditor(),
           ),
       _stateManager = stateManager,
       _permissionsManager = permissionManager,
       _coordinatorClient = coordinatorClient,
       _streamVideo = streamVideo,
       _retryPolicy = retryPolicy,
       _credentials = credentials,
       _rtcMediaDeviceNotifier = rtcMediaDeviceNotifier,
       dynascaleManager = DynascaleManager(stateManager: stateManager) {
    streamLog.i(_tag, () => '<init> state: ${stateManager.callState}');

    if (stateManager.callState.isRingingFlow) {
      _init();
    }
  }

  late final _logger = taggedLogger(tag: '$_tag-${_callSeq++}');
  late final _subscriptions = Subscriptions();
  late final _cancelables = Cancelables();
  late final _callInitLock = Lock();
  late final _callJoinLock = Lock();
  late final _callReconnectLock = Lock();
  late final _callClosedCaptionsLock = Lock();
  late final _multitaskingCameraLock = Lock();

  final CoordinatorClient _coordinatorClient;
  final StreamVideo _streamVideo;
  final RetryPolicy _retryPolicy;
  final CallSessionFactory _sessionFactory;
  final CallStateNotifier _stateManager;
  final PermissionsManager _permissionsManager;
  final DynascaleManager dynascaleManager;
  final InternetConnection networkMonitor;
  final RtcMediaDeviceNotifier _rtcMediaDeviceNotifier;

  CallCredentials? _credentials;
  CallSession? _session;

  /// End-to-end encryption for this call, set via [setE2EEManager].
  EncryptionManager? _e2eeManager;

  /// Logs `e2ee.*` diagnostics for [_e2eeManager].
  StreamSubscription<E2eeEvent>? _e2eeEventsSubscription;

  /// Tracks which [EncryptionManager] is attached to which [Call] via `callCid`.
  /// Each manager must be mapped to just one call, and vice versa; both mappings are weak to allow cleanup.
  static final Map<String, _E2eeClaim> _e2eeClaims = <String, _E2eeClaim>{};

  /// Drops every recorded claim. Tests share one cid across cases, and the
  /// registry outlives them.
  @visibleForTesting
  static void resetE2EEClaims() => _e2eeClaims.clear();

  CallSession? get callSession => _session;
  CallSession? _previousSession;

  // The session being replaced, kept until the call connects on another one.
  CallSession? _replacedSession;
  StreamPeerConnectionFactory? _pcFactory;

  Future<Result<None>>? _pendingJoin;

  /// Audio track states captured at suspension time.
  final _suspendedTrackStates = <String, SuspendedTrackState>{};

  /// Whether noise cancellation was on when the microphone switched to
  /// [SfuAudioBitrateProfile.musicHighQuality], so leaving music restores
  /// exactly that. Null while not in music.
  bool? _audioProcessingBeforeMusic;

  /// Whether the restore when leaving music stands in for the autoOn start
  /// skipped on join, and so keeps autoOn's device-capability check.
  bool _audioProcessingRestoreIsAutoOn = false;

  /// The audio policy set for this call: the one in its preferences, else the
  /// client default. Used to build the call's peer connection factory.
  AudioConfigurationPolicy get _preferredAudioConfigurationPolicy =>
      _stateManager.callState.preferences.audioConfigurationPolicy ??
      _streamVideo.options.audioConfigurationPolicy;

  /// The audio policy in effect for this call.
  ///
  /// Once the call's peer connection factory exists, the policy it was built
  /// with, which stays fixed for its lifetime. Before that,
  /// [_preferredAudioConfigurationPolicy].
  AudioConfigurationPolicy get _audioConfigurationPolicy =>
      _pcFactory?.resolvedAudioConfigurationPolicy ??
      _preferredAudioConfigurationPolicy;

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
      await rtc.Helper.setiOSStereoPlayoutPreferred(preferred);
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

    final anotherCallPrefersStereo = _streamVideo.state.activeCalls.value.any(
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
      rtc.Helper.setiOSStereoPlayoutPreferred(false).catchError((Object e) {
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

  Future<rtc.NativePeerConnectionFactory?> ensureNativeFactory() {
    return _ensurePcFactory().ensureNativeFactory();
  }

  Future<void> suspendAudio() async {
    _setAudioSuspended(true);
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

    final tracks = _session?.rtcManager?.tracks;
    if (tracks != null) {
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
    _setAudioSuspended(false);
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
          await _session?.restoreAppleAudioConfiguration() ??
          Result.error('no session');
      if (result is Failure) {
        _logger.e(
          () =>
              '[resumeAudio] audio session configuration not restored: '
              '${result.error.message}',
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

  StatsOptions? _sfuStatsOptions;
  SfuStatsReporter? _sfuStatsReporter;
  String? _unifiedSessionId;

  /// The HLS playback of a call the coordinator sent to HLS at join.
  CallHlsPlayback? _hls;

  /// How long the leave waits for the HLS player to be released.
  static const _hlsDisposeTimeout = Duration(seconds: 5);

  /// Whether the call's audio is suspended, such as while another call is
  /// active. Kept apart from the call state, which only records a suspension
  /// once WebRTC is set up, so an HLS player created later starts muted.
  bool _audioSuspended = false;

  void _setAudioSuspended(bool suspended) {
    _audioSuspended = suspended;
    _hls?.setAudioSuspended(suspended);
  }

  int _reconnectAttempts = 0;
  Duration _fastReconnectDeadline = Duration.zero;
  SfuReconnectionStrategy _reconnectStrategy =
      SfuReconnectionStrategy.unspecified;
  bool _isRejoinPending = false;
  Future<InternetStatus>? _awaitNetworkAvailableFuture;
  Future<Result<None>>? _awaitMigrationCompleteFuture;
  bool _initialized = false;
  bool _leaveCallTriggered = false;

  // Completes when the [leave] or [end] that owns the running disconnect
  // finishes, so concurrent callers can wait for its cleanup.
  Completer<void>? _disconnectCompleter;

  // Completer that will be completed when call lifecycle ends (call leave is called)
  final Completer<void> _callLifecycleCompleter = Completer<void>();

  // Whether the call was left or is disconnected.
  //
  // A call that is joined again starts out disconnected, so a join reads this
  // only after it has changed the status.
  bool get _isLeftOrEnded =>
      _callLifecycleCompleter.isCompleted ||
      state.value.status is CallStatusDisconnected;

  final Map<String, Timer> _reactionTimers = {};
  final Map<String, Timer> _captionsTimers = {};
  Timer? _videoModerationTimer;
  void Function()? _onModerationBlurApply;
  void Function()? _onModerationBlurClear;
  final List<CancelableOperation<void>> _sfuStatsTimers = [];
  final Set<SfuClientCapability> _sfuClientCapabilities = {
    SfuClientCapability.subscriberVideoPause, // on by default
  };

  String get id => state.value.callId;
  StreamCallCid get callCid => state.value.callCid;
  StreamCallType get type => state.value.callType;
  bool get isActiveCall => _streamVideo.state.activeCalls.value.any(
    (call) => call.callCid == callCid,
  );

  StateEmitter<CallState> get state => _stateManager.callStateStream;
  Stream<Duration> get callDurationStream => _stateManager.durationStream;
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

  // Lives as long as this call: nothing closes `callStateStream` today, so the
  // `onDone` below is a teardown path rather than one that runs in practice.
  // ignore: close_sinks
  late final BehaviorSubject<List<CallParticipantState>> _participantsSubject =
      _buildParticipantsSubject();

  BehaviorSubject<List<CallParticipantState>> _buildParticipantsSubject() {
    final subject = BehaviorSubject<List<CallParticipantState>>.seeded(
      _stateManager.callState.callParticipants,
    );

    final participants = partialState((state) => state.callParticipants);
    final interval = _stateManager
        .callState
        .preferences
        .participantsThrottleIntervalResolver;

    // Kept for the lifetime of the call, like the state it reads from.
    // ignore: cancel_subscriptions
    (interval == null
            ? participants
            : participants.throttleByCollectionSize(interval: interval))
        .listen(
          (value) {
            // The seed and the state's own replay are the same list, so the
            // first window would otherwise repeat it.
            if (identical(subject.valueOrNull, value)) return;
            subject.add(value);
          },
          onError: subject.addError,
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
      MutableSharedEmitterImpl<
        ({
          PeerConnectionStatsBundle publisherStatsBundle,
          PeerConnectionStatsBundle subscriberStatsBundle,
        })
      >();

  SharedEmitter<StreamCallEvent> get callEvents => _callEvents;
  final _callEvents = MutableSharedEmitterImpl<StreamCallEvent>();

  Stream<List<StreamClosedCaption>> get closedCaptions =>
      _closedCaptions.asStream();
  final _closedCaptions = MutableStateEmitterImpl<List<StreamClosedCaption>>(
    [],
  );

  OnCallPermissionRequest? onPermissionRequest;

  CallConnectOptions _connectOptions = const CallConnectOptions();
  CallConnectOptions? _connectOptionsOverride;

  @override
  String toString() {
    return 'Call{cid: $callCid}';
  }

  CallConnectOptions get connectOptions {
    return _connectOptionsOverride ?? _connectOptions;
  }

  /// It is better to pass the [connectOptions] to [join] method,
  /// setting it directly has to be done carefully. Depending on the moment in the call lifecycle,
  /// it might be overwritten by default configuration or it might be too late to apply the changes.
  set connectOptions(CallConnectOptions connectOptions) {
    if (state.value.status is CallStatusConnected) {
      _logger.w(
        () =>
            '[setConnectOptions] rejected (connectOptions must be'
            ' set before invoking `connect`)',
      );

      return;
    }

    _logger.d(() => '[setConnectOptions] connectOptions: $connectOptions)');
    _connectOptionsOverride = connectOptions;
  }

  Future<void> _init() {
    return _callInitLock.synchronized(() async {
      _logger.v(() => '[_init] no args');

      if (_initialized) return;
      _logger.d(() => '[_init] initializing');

      _observeEvents();
      _observeState();
      _observeReconnectEvents();
      _observeUserId();
      _observeNativeWebRtcEventStream();
      _observeWebAudioPlaybackBlocked();

      _logger.v(() => '[_init] initialized');
      _initialized = true;
    });
  }

  void _observeNativeWebRtcEventStream() {
    _subscriptions.add(
      _idNativeWebRtc,
      _onNativeWebRtcEvent(),
    );
  }

  /// Mirrors the browser's autoplay-policy blocking, reported by the web audio
  /// layer, into [CallState] — so the app can show a "tap to enable sound"
  /// affordance and call
  /// `RtcMediaDeviceNotifier.instance.resumeWebAudioPlayback()` from the
  /// gesture.
  void _observeWebAudioPlaybackBlocked() {
    _subscriptions.add(
      _idAudioPlayback,
      _rtcMediaDeviceNotifier.webAudioPlaybackBlockedChanges.listen((blocked) {
        _stateManager.rtcSetWebAudioPlaybackBlocked(isBlocked: blocked);
      }),
    );
  }

  void _observeState() {
    _subscriptions.add(
      _idState,
      _stateManager.callStateStream.listen(
        (state) async => _onStateChanged(state),
      ),
    );
  }

  void _observeEvents() {
    _subscriptions.cancel(_idCoordEvents);
    _subscriptions.add(
      _idCoordEvents,
      _coordinatorClient.events.on<CoordinatorCallEvent>((event) async {
        event
            .mapToCallEvent(state.value)
            .emitIfNotNull(_callEvents)
            ?.also(_onCoordinatorEvent);
      }),
    );
  }

  void _observeReconnectEvents() {
    _subscriptions.add(
      _idReconnect,
      networkMonitor.onStatusChange.listen(
        (status) {
          if (status == InternetStatus.disconnected) {
            _logger.d(() => '[observeReconnectEvents] network disconnected');
            _reconnect(
              SfuReconnectionStrategy.fast,
              reconnectReason: 'network disconnected',
              triggeredByNetwork: true,
            );
          }
        },
      ),
    );
  }

  void _observeUserId() {
    _subscriptions.add(
      _idUserId,
      _streamVideo.state.user.asStream().map((u) => u.id).distinct().listen((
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

  Future<void> _onStateChanged(CallState state) async {
    final status = state.status;

    if (status is CallStatusReconnectionFailed) {
      await leave(reason: DisconnectReason.reconnectionFailed());
    }

    if (status is CallStatusDisconnected) {
      await _clear('status-disconnected');
    }
  }

  StreamSubscription<NativeWebRtcEvent> _onNativeWebRtcEvent() {
    return RtcMediaDeviceNotifier.instance.nativeWebRtcEventsStream().listen((
      event,
    ) {
      _logger.d(
        () => '[_onNativeWebRtcEvent] event: $event',
      );

      switch (event) {
        case ScreenSharingStoppedEvent _:
          if (CurrentPlatform.isIos) {
            // On iOS only one broadcast extension can be active at a time
            setScreenShareEnabled(enabled: false);
          } else {
            final trackId = event.data?['trackId'] as String?;
            if (trackId != null && state.value.localParticipant != null) {
              final track = getTrack(
                state.value.localParticipant!.trackIdPrefix,
                SfuTrackType.screenShare,
              );

              if (track?.mediaTrack.id == trackId) {
                setScreenShareEnabled(enabled: false);
              }
            }
          }
          break;
        case ScreenSharingStartedEvent _:
          _stateManager.participantSetScreenShareEnabled(
            enabled: true,
          );

          _connectOptions = _connectOptions.copyWith(
            screenShare: TrackOption.enabled(
              constraints: const ScreenShareConstraints(
                useiOSBroadcastExtension: true,
              ),
            ),
          );
          break;
        case AudioRouteChangedEvent _:
          if (!CurrentPlatform.isIos) break;

          final device = event.device;
          if (state.value.audioOutputDevice?.id.equalsIgnoreCase(device.id) ??
              false) {
            break;
          }

          _connectOptions = connectOptions.copyWith(audioOutputDevice: device);
          _stateManager.participantSetAudioOutputDevice(device: device);
          _stateManager.audioOutputSelectedByUser = false;
          break;
        default:
          return;
      }
    });
  }

  Future<void> _onCoordinatorEvent(StreamCallEvent event) async {
    // Return if the event is not for this call.
    if (event.callCid != state.value.callCid) return;

    _logger.v(
      () =>
          '[onCoordinatorEvent] event.type: ${event.runtimeType}, calStatus: ${state.value.status}',
    );

    switch (event) {
      case StreamCallPermissionRequestEvent _:
        // Notify the client about the permission request.
        return onPermissionRequest?.call(event);
      case StreamCallRejectedEvent _:
        await _handleCoordinatorCallRejected(event);
        return;
      case StreamCallAcceptedEvent _:
        await _handleCoordinatorCallAccepted(event);
        return;
      case StreamCallEndedEvent _:
        return _stateManager.coordinatorCallEnded(event);
      case StreamCallPermissionsUpdatedEvent _:
        return _stateManager.coordinatorCallPermissionsUpdated(event);
      case StreamCallRecordingStartedEvent _:
        return _stateManager.coordinatorCallRecordingStarted(event);
      case StreamCallRecordingStoppedEvent _:
        return _stateManager.coordinatorCallRecordingStopped(event);
      case StreamCallRecordingFailedEvent _:
        return _stateManager.coordinatorCallRecordingFailed(event);
      case StreamCallTranscriptionStartedEvent _:
        return _stateManager.coordinatorCallTranscriptionStarted(event);
      case StreamCallTranscriptionStoppedEvent _:
        return _stateManager.coordinatorCallTranscriptionStopped(event);
      case StreamCallTranscriptionFailedEvent _:
        return _stateManager.coordinatorCallTranscriptionFailed(event);
      case StreamCallClosedCaptionsStartedEvent _:
        return _stateManager.coordinatorCallClosedCaptionsStarted(event);
      case StreamCallClosedCaptionsStoppedEvent _:
        return _stateManager.coordinatorCallClosedCaptionsStopped(event);
      case StreamCallClosedCaptionsFailedEvent _:
        return _stateManager.coordinatorCallClosedCaptionsFailed(event);
      case StreamCallBroadcastingStartedEvent _:
        return _stateManager.coordinatorCallBroadcastingStarted(event);
      case StreamCallBroadcastingStoppedEvent _:
        return _stateManager.coordinatorCallBroadcastingStopped(event);
      case StreamCallBroadcastingFailedEvent _:
        return _stateManager.coordinatorCallBroadcastingFailed(event);
      case StreamCallRtmpBroadcastStartedEvent _:
        return _stateManager.coordinatorCallRtmpBroadcastStarted(event);
      case StreamCallRtmpBroadcastStoppedEvent _:
        return _stateManager.coordinatorCallRtmpBroadcastStopped(event);
      case StreamCallRtmpBroadcastFailedEvent _:
        return _stateManager.coordinatorCallRtmpBroadcastFailed(event);
      case StreamCallDeletedEvent _:
        return _stateManager.coordinatorCallDeleted(event);
      case StreamCallClosedCaptionsEvent _:
        return _handleClosedCaptionEvent(event);
      case StreamCallReactionEvent _:
        _reactionTimers[event.user.id]?.cancel();

        _reactionTimers[event.user.id] = Timer(
          _stateManager.callState.preferences.reactionAutoDismissTime,
          () {
            _stateManager.resetCallReaction(event.user.id);
            _reactionTimers.remove(event.user.id);
          },
        );
        return _stateManager.coordinatorCallReaction(event);
      case StreamCallSessionParticipantCountUpdatedEvent _:
        // Once joined, the SFU reports the counts. An HLS viewer has no SFU.
        if (state.value.status.isAlreadyJoined &&
            !state.value.playbackType.isHls) {
          return;
        }

        return _stateManager.setParticipantsCount(
          totalCount: event.participantsCountByRole.values.fold(
            0,
            (a, b) => a + b,
          ),
          anonymousCount: event.anonymousParticipantCount,
        );
      case StreamCallMemberAddedEvent _:
        return _stateManager.coordinatorCallMemberAdded(event);
      case StreamCallMemberRemovedEvent _:
        return _stateManager.coordinatorCallMemberRemoved(event);
      case StreamCallMemberUpdatedEvent _:
        return _stateManager.coordinatorCallMemberUpdated(event.members);
      case StreamCallMemberUpdatedPermissionEvent _:
        return _stateManager.coordinatorCallMemberUpdated(
          event.updatedMembers,
          capabilitiesByRole: event.capabilitiesByRole,
        );
      case StreamCallUserBlockedEvent _:
        return _stateManager.coordinatorCallUserBlocked(event);
      case StreamCallUserUnblockedEvent _:
        return _stateManager.coordinatorCallUserUnblocked(event);
      case StreamCallUpdatedEvent _:
        return _stateManager.callMetadataChanged(
          event.metadata,
          capabilitiesByRole: event.capabilitiesByRole,
        );
      case StreamCallLiveStartedEvent _:
        return _stateManager.callMetadataChanged(event.metadata);
      case StreamCallRingingEvent _:
        _stateManager.updateRingIdFromRing(event.ringId);
        return _stateManager.callMetadataChanged(event.metadata);
      case StreamCallMissedEvent _:
        return _stateManager.callMetadataChanged(event.metadata);
      case StreamCallSessionEndedEvent _:
        return _stateManager.callMetadataChanged(
          event.metadata,
          updateMembers: false,
        );
      case StreamCallSessionStartedEvent _:
        return _stateManager.callMetadataChanged(
          event.metadata,
          updateMembers: false,
        );
      case StreamCallModerationWarningEvent _:
        return _handleModerationWarningEvent(event);
      case StreamCallModerationBlurEvent _:
        return _handleModerationBlurEvent(event);
      default:
        break;
    }
  }

  Future<void> _handleCoordinatorCallAccepted(
    StreamCallAcceptedEvent event,
  ) async {
    final currentUserId = _stateManager.callState.currentUserId;
    final status = state.value.status;

    if (event.acceptedByUserId == currentUserId &&
        status is CallStatusIncoming &&
        !status.acceptedByMe) {
      _logger.i(
        () =>
            '[onCoordinatorEvent] call accepted on another device, '
            'rejecting locally with userRespondedElsewhere',
      );
      await reject(reason: CallRejectReason.userRespondedElsewhere());
      return;
    }

    _stateManager.coordinatorCallAccepted(event);
  }

  Future<void> _handleCoordinatorCallRejected(
    StreamCallRejectedEvent event,
  ) async {
    final currentUserId = _stateManager.callState.currentUserId;
    final status = state.value.status;

    if (event.rejectedByUserId == currentUserId &&
        status is CallStatusIncoming &&
        !status.acceptedByMe) {
      _logger.i(
        () =>
            '[onCoordinatorEvent] call rejected on another device, '
            'rejecting locally with userRespondedElsewhere',
      );
      await reject(reason: CallRejectReason.userRespondedElsewhere());
      return;
    }

    _stateManager.coordinatorCallRejected(event);
  }

  void _handleModerationWarningEvent(
    StreamCallModerationWarningEvent event,
  ) {
    final config = state.value.preferences.videoModerationConfig;
    if (config.isDisabled || event.userId != _streamVideo.currentUser.id) {
      return;
    }

    config.onWarning?.call(event.message);
  }

  Future<void> _handleModerationBlurEvent(
    StreamCallModerationBlurEvent event,
  ) async {
    final config = state.value.preferences.videoModerationConfig;
    if (config.isDisabled || event.userId != _streamVideo.currentUser.id) {
      return;
    }

    _stateManager.coordinatorCallModerationBlur(event.userId);

    _videoModerationTimer?.cancel();
    _videoModerationTimer = null;
    if (config.duration != null) {
      _videoModerationTimer = Timer(config.duration!, clearModerationBlur);
    }

    if (config.muteAudio) await setMicrophoneEnabled(enabled: false);
    if (config.muteVideo) await setCameraEnabled(enabled: false);
    if (config.applyBlur) _onModerationBlurApply?.call();
    config.onApply?.call();
  }

  /// Clears the moderation action, restoring normal operation.
  ///
  /// When [VideoModerationConfig.muteAudio] / [VideoModerationConfig.muteVideo]
  /// were active, re-enabling mic/camera is allowed again but they stay off
  /// until the user manually re-enables them.
  void clearModerationBlur() {
    _videoModerationTimer?.cancel();
    _videoModerationTimer = null;

    if (!state.value.isVideoModerated) return;

    final config = state.value.preferences.videoModerationConfig;
    _stateManager.clearModerationBlur();

    if (config.applyBlur) _onModerationBlurClear?.call();
    config.onClear?.call();
  }

  /// Registers handlers for the native blur effect pipeline.
  ///
  /// Called automatically by `StreamVideoEffectsManager` from
  /// `stream_video_filters` when [VideoModerationConfig.applyBlur] is true.
  @internal
  void setModerationBlurEffectHandlers({
    required void Function() onApply,
    required void Function() onClear,
  }) {
    _onModerationBlurApply = onApply;
    _onModerationBlurClear = onClear;
  }

  @internal
  void traceSessionLog(String tag, dynamic data) {
    _session?.trace(tag, data);
  }

  /// Keeps [ringId] as the id of this call's latest ring, as
  /// [CallState.ringId]; a null [ringId] keeps the one held.
  @internal
  void updateRingId(String? ringId) => _stateManager.updateRingId(ringId);

  /// Takes the id of a newer ring of this call from a ring event; a ring
  /// without one clears the id held.
  @internal
  void updateRingIdFromRing(String? ringId) =>
      _stateManager.updateRingIdFromRing(ringId);

  /// Catches an HLS viewer up with [metadata], the call as the coordinator
  /// returned it after its socket reconnected. Without an SFU session, nothing
  /// else tells the viewer about events missed while the socket was down.
  @internal
  void onRewatched(CallMetadata metadata) {
    final hls = _hls;
    if (hls == null) return;

    _logger.d(() => '[onRewatched] no args');
    _stateManager.callMetadataChanged(metadata);
    hls.endIfEnded(metadata);
  }

  void updateCallPreferences(CallPreferences preferences) {
    _logger.i(() => '[updateCallPreferences] $preferences');
    _stateManager.updateCallPreferences(preferences);
  }

  /// Sets the audio configuration policy for this call, keeping every other
  /// preference as it is. Pass null to fall back to the client default,
  /// `StreamVideoOptions.audioConfigurationPolicy`.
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
    if (_pendingJoin != null ||
        status is CallStatusConnecting ||
        status is CallStatusConnected ||
        status is CallStatusJoining ||
        status is CallStatusJoined) {
      _logger.w(
        () =>
            '[setAudioConfigurationPolicy] rejected: call status is $status, '
            'join pending: ${_pendingJoin != null}',
      );
      return Result.error(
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
  Future<Result<None>> accept() async {
    final state = this.state.value;
    _logger.i(() => '[accept] state: $state');

    final status = state.status;
    if (status is! CallStatusIncoming || status.acceptedByMe) {
      _logger.w(() => '[accept] rejected (invalid status): $status');
      return Result.error('invalid status: $status');
    }

    final outgoingCall = _streamVideo.state.outgoingCall.valueOrNull;
    if (outgoingCall != null && outgoingCall.callCid != callCid) {
      _logger.i(() => '[accept] canceling outgoing call: $outgoingCall');
      await outgoingCall.reject(reason: CallRejectReason.cancel());
      await _streamVideo.state.setOutgoingCall(null);
    }

    if (!_streamVideo.options.allowMultipleActiveCalls) {
      final activeCall = _streamVideo.activeCall;
      if (activeCall != null && activeCall.callCid != callCid) {
        _logger.i(() => '[accept] canceling another active call: $activeCall');
        await activeCall.leave(reason: DisconnectReason.replaced());
        await _streamVideo.state.removeActiveCall(activeCall);
      }
    }

    _session?.trace(TraceTag.callAccept, null);

    // Optimistically mark the call as accepted
    _stateManager.lifecycleCallAccepted();
    _streamVideo.markCallAcceptedOnThisDevice(callCid, this);

    final result = await _coordinatorClient.acceptCall(
      cid: state.callCid,
      ringId: state.ringId,
    );
    if (result is Failure) {
      // Revert the optimistic acceptance so the user can retry or reject.
      _stateManager.lifecycleCallAccepted(accepted: false);
      _streamVideo.clearCallAcceptedOnThisDevice(callCid, this);
    }

    return result;
  }

  /// Rejects the incoming call.
  Future<Result<None>> reject({CallRejectReason? reason}) async {
    final state = this.state.value;
    _logger.i(() => '[reject] reason: $reason');

    _session?.trace(TraceTag.callReject, reason?.value);
    final result = await _coordinatorClient.rejectCall(
      cid: state.callCid,
      reason: reason?.value,
      ringId: state.ringId,
    );

    // Always leave the call after rejecting it.
    await leave(
      reason: result is Success<None>
          ? DisconnectReason.rejected(
              byUserId: state.currentUserId,
              reason: reason,
            )
          : null,
    );

    return result;
  }

  /// Ends the call for all participants.
  Future<Result<None>> end({String? reason}) async {
    _logger.d(() => '[end] status: ${state.value.status}');

    if (state.value.status is! CallStatusActive) {
      _logger.w(() => '[end] rejected (invalid status): ${state.value.status}');
      return Result.error('invalid status: ${state.value.status}');
    }

    final ownsDisconnect = !_leaveCallTriggered;
    try {
      final didDisconnect = await _disconnect(
        sfuLeaveReason: reason ?? 'user is ending the call',
      );

      // If another disconnect already ran (or is running), don't fire the
      // server-side endCall a second time and don't re-emit the lifecycle
      // event.
      if (!didDisconnect) {
        _logger.v(() => '[end] disconnect short-circuited');
        return const Result.success(none);
      }

      final result = await _permissionsManager.endCall();
      _stateManager.lifecycleCallEnded();

      _logger.v(() => '[end] completed: $result');
      return result;
    } finally {
      if (ownsDisconnect) _finishDisconnect();
    }
  }

  /// The end-to-end encryption manager attached via [setE2EEManager].
  /// `null` when the call is unencrypted.
  EncryptionManager? get e2eeManager => _e2eeManager;

  /// Turns on end-to-end encryption for this call.
  /// Must run **before** [join]. The call's encryption mode must allow it.
  ///
  /// [EncryptionManager] takes raw key bytes — 16 for AES-128, 32 for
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
  Future<void> setE2EEManager(EncryptionManager manager) async {
    final status = state.value.status;
    final joinUnderWay =
        status is CallStatusConnecting || // and Reconnecting, Migrating
        status is CallStatusJoining ||
        status is CallStatusConnected ||
        status is CallStatusJoined;

    if (joinUnderWay || _session?.rtcManager != null) {
      throw StateError(
        'setE2EEManager must be called before join(): this call is already '
        'connecting, so its session and its join request were built without '
        'the manager and its tracks would publish unencrypted.',
      );
    }

    if (manager.isDisposed) {
      throw StateError(
        'setE2EEManager was given a disposed EncryptionManager; it can no '
        'longer hold keys or attach transforms. Create a new one.',
      );
    }

    final current = _e2eeManager;
    if (current != null && !identical(current, manager)) {
      throw StateError(
        'This call already has a different EncryptionManager. Overwriting it '
        'would drop the current one while it still holds a native key store, '
        'so release it first with clearE2EEManager().',
      );
    }

    final claimant = _e2eeClaims[callCid.value]?.call.target;
    if (claimant != null && !identical(claimant, this)) {
      throw StateError(
        'Another Call instance for $callCid already has an EncryptionManager. '
        'A manager belongs to one call, because its key store has to have one '
        'owner. Reuse that Call, or release its manager with '
        'clearE2EEManager() (or leave()) and give this one its own.',
      );
    }

    _e2eeClaims.removeWhere((_, claim) => claim.call.target == null);
    for (final entry in _e2eeClaims.entries) {
      if (entry.key == callCid.value) continue;
      if (identical(entry.value.manager.target, manager)) {
        throw StateError(
          'This EncryptionManager is already attached to call ${entry.key}. '
          'Keys live on the manager, so sharing one between calls makes them '
          'overwrite each other. Create a separate manager for $callCid.',
        );
      }
    }

    _logger.i(() => '[setE2EEManager] userId: ${manager.userId}');
    _e2eeClaims[callCid.value] = _E2eeClaim(this, manager);
    _e2eeManager = manager;

    await _e2eeEventsSubscription?.cancel();
    _e2eeEventsSubscription = manager.events.listen(
      _onE2eeEvent,
      onError: (Object e) => _logger.w(() => '[e2ee] event stream error: $e'),
    );
  }

  /// Builds and attaches an [EncryptionManager] from the app's key resolver,
  /// for a call that does not have one yet.
  Future<Result<None>> _resolveE2EEManager() async {
    // An explicitly attached manager wins.
    if (_e2eeManager != null) return const Result.success(none);

    final resolve = state.value.preferences.encryptionKeyResolver;

    if (resolve == null) return const Result.success(none);

    final CallEncryptionKey? key;
    try {
      key = await resolve(CallEncryptionKeyRequest(callCid: callCid));
    } catch (e, stk) {
      _logger.e(() => '[resolveE2EE] resolver threw: $e; $stk');
      return Result.error('The encryption key resolver failed: $e');
    }

    if (key == null) {
      _logger.d(() => '[resolveE2EE] no key, joining unencrypted');
      return const Result.success(none);
    }

    if (!EncryptionManager.isSupported) {
      return Result.error(
        'A key was provided for $callCid, but end-to-end encryption is not '
        'available on this platform.',
      );
    }

    final userId = _stateManager.callState.currentUserId;

    try {
      final manager = EncryptionManager.create(
        userId: userId,
        algorithm: key.algorithm,
      );

      try {
        switch (key) {
          case SharedCallEncryptionKey(:final keyIndex, :final bytes):
            await manager.setSharedKey(keyIndex, bytes);
        }

        // A concurrent join, or a setE2EEManager the app made while the
        // resolver was still running, may have attached one already. That one
        // holds the keys the session will use, so this is the surplus manager
        // and it is the one that has to give its handle back.
        if (_e2eeManager != null) {
          _logger.d(() => '[resolveE2EE] a manager was attached meanwhile');
          await manager.dispose().catchError((Object e) {
            _logger.w(() => '[resolveE2EE] surplus dispose failed: $e');
          });
          return const Result.success(none);
        }

        await setE2EEManager(manager);
      } catch (_) {
        await manager.dispose().catchError((Object e) {
          _logger.w(() => '[resolveE2EE] rollback dispose failed: $e');
        });
        rethrow;
      }

      _logger.i(
        () =>
            '[resolveE2EE] attached, keyIndex: ${key!.keyIndex}, '
            'algorithm: ${key.algorithm.name}',
      );
      return const Result.success(none);
    } catch (e, stk) {
      _logger.e(() => '[resolveE2EE] failed: $e; $stk');
      return Result.error('Could not set up end-to-end encryption: $e');
    }
  }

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
  Future<void> clearE2EEManager() async {
    final manager = _e2eeManager;
    if (manager == null) return;

    // `isDisposed` matters: leave() tears the session down and then calls this,
    // and a disposed CallSession still holds its RtcManager, so without it
    // every encrypted call would warn on the way out.
    final session = _session;
    if (session != null && !session.isDisposed && session.rtcManager != null) {
      _logger.w(
        () =>
            '[clearE2EEManager] disposing while peer connections are still '
            'up; this call will stop decrypting. Leave first.',
      );
    }

    _logger.i(() => '[clearE2EEManager] releasing');

    _e2eeManager = null;

    if (identical(_e2eeClaims[callCid.value]?.call.target, this)) {
      _e2eeClaims.remove(callCid.value);
    }

    await _e2eeEventsSubscription?.cancel();
    _e2eeEventsSubscription = null;

    await manager.dispose().catchError((Object e) {
      _logger.w(() => '[clearE2EEManager] dispose failed: $e');
    });
  }

  void _onE2eeEvent(E2eeEvent event) {
    switch (event.type) {
      case E2eeEventType.missingKey:
      case E2eeEventType.decryptionFailed:
      case E2eeEventType.encryptionFailed:
      case E2eeEventType.unsupportedVersion:
      case E2eeEventType.decryptionStalled:
        _logger.e(() => '[e2ee] $event');
      case E2eeEventType.unencryptedFrame:
        _logger.w(() => '[e2ee] $event');
      case E2eeEventType.decryptionResumed:
      case E2eeEventType.keyState:
      case E2eeEventType.perfReport:
      case null:
        _logger.d(() => '[e2ee] $event');
    }
  }

  /// Joins the call.
  ///
  /// - [connectOptions]: optional initial call configuration
  /// - [membersLimit]: Sets the maximum number of members to return as part of the response.
  /// - [hintHighScaleLivestreamPublisher]: Whether the local user is a high-scale livestream publisher.
  /// - [enableHlsPlayback]: Whether the coordinator may send this viewer to
  ///   HLS instead of WebRTC. Takes effect only with a
  ///   [StreamVideoOptions.hlsPlayerFactory]. When it does, the call joins
  ///   without an SFU: [CallState.playbackType] is [PlaybackTypeHls], and
  ///   the call shows the HLS video instead of participants. Rejoins and
  ///   migrations never switch between WebRTC and HLS.
  ///
  /// Calling [join] again while a join on this call is still in flight
  /// returns the same result as that join instead of starting another one.
  Future<Result<None>> join({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    int maxJoinRetries = 3,
    bool? hintHighScaleLivestreamPublisher,
    bool enableHlsPlayback = false,
  }) {
    final pendingJoin = _pendingJoin;
    if (pendingJoin != null) {
      _logger.d(() => '[join] awaiting the join already in progress');
      return pendingJoin;
    }

    if (enableHlsPlayback) _warnIfHlsUnavailable();
    final joinFuture = _joinOnce(
      connectOptions: connectOptions,
      membersLimit: membersLimit,
      maxJoinRetries: maxJoinRetries,
      hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
      enableHlsPlayback: enableHlsPlayback,
    );

    _pendingJoin = joinFuture;
    return joinFuture.whenComplete(() {
      if (identical(_pendingJoin, joinFuture)) _pendingJoin = null;
    });
  }

  /// Logs that a join asking for HLS will stay on WebRTC: there is no
  /// supported HLS player.
  void _warnIfHlsUnavailable() {
    final factory = _streamVideo.options.hlsPlayerFactory;
    if (factory == null) {
      _logger.w(
        () => '[join] enableHlsPlayback is ignored: no hlsPlayerFactory',
      );
    } else if (!factory.isSupported) {
      _logger.w(
        () =>
            '[join] enableHlsPlayback is ignored: the hlsPlayerFactory does '
            'not support this platform',
      );
    }
  }

  /// Pauses or resumes the HLS playback of a call joined over HLS. Resuming
  /// jumps to the live edge. Does nothing when the call is not on HLS.
  ///
  /// [CallState.hlsPlaybackState] reports [HlsPlaybackState.paused] once the
  /// player paused. Fails when the player could not pause or resume.
  Future<Result<None>> setHlsPlaybackPaused(bool paused) async {
    try {
      await _hls?.setPaused(paused);
      return const Result.success(none);
    } catch (error, stackTrace) {
      _logger.e(
        () => '[setHlsPlaybackPaused] failed: $error\n$stackTrace',
      );
      return Result.failure(VideoErrors.compose(error, stackTrace));
    }
  }

  /// Plays the HLS stream again with a new player after its playback
  /// failed, as [CallState.hlsPlaybackError] reports. Does nothing when the
  /// call is not on HLS or its playback has not failed.
  ///
  /// A failure to play again shows in [CallState.hlsPlaybackError].
  Future<void> retryHlsPlayback() async {
    await _hls?.retry();
  }

  /// The HLS player of a call joined over HLS, for the HLS renderer.
  @internal
  HlsPlayer? get hlsPlayer => _hls?.player;

  Future<Result<None>> _joinOnce({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    int maxJoinRetries = 3,
    bool? hintHighScaleLivestreamPublisher,
    bool enableHlsPlayback = false,
  }) async {
    await _init();

    if (state.value.status is CallStatusConnected) {
      _logger.w(() => '[join] rejected (connected)');
      return const Result.success(none);
    }

    if (_streamVideo.state.activeCalls.value.any(
      (call) => call.callCid == callCid,
    )) {
      _logger.w(
        () => '[join] rejected (a call with the same cid is in progress)',
      );

      return Result.error('a call with the same cid is in progress');
    }

    if (state.value.status is CallStatusConnecting ||
        state.value.status is CallStatusJoining) {
      _logger.v(() => '[join] await ongoing connect to resolve');

      try {
        final currentState = await state.firstWhere(
          (it) =>
              it.status is! CallStatusConnecting &&
              it.status is! CallStatusJoining,
          timeLimit: _stateManager.callState.preferences.connectTimeout,
        );

        if (currentState.status is CallStatusConnected ||
            currentState.status is CallStatusJoined) {
          _logger.v(() => '[join] ongoing connect succeeded');
          return const Result.success(none);
        } else {
          _logger.e(
            () => '[join] ongoing connect failed: ${currentState.status}',
          );
          return Result.error(
            'ongoing connect failed: ${currentState.status}',
          );
        }
      } on TimeoutException {
        _logger.e(() => '[join] timed out waiting for ongoing connect');
        return Result.error('timed out waiting for ongoing connect');
      }
    }

    // Before the call is marked active, because a call that cannot get its key
    // is not going to be joined and should not look like it is being.
    final e2eeResult = await _resolveE2EEManager();
    if (e2eeResult is Failure) {
      _logger.e(() => '[join] rejected: ${e2eeResult.error.message}');
      return e2eeResult;
    }

    await _streamVideo.state.setActiveCall(this);

    _streamVideo.clientEventReporter
      ..registerCall(callCid)
      ..reportEvent(callCid, ClientEventStage.joinInitiated);

    final result =
        await _join(
              connectOptions: connectOptions,
              membersLimit: membersLimit,
              maxJoinRetries: maxJoinRetries,
              hintHighScaleLivestreamPublisher:
                  hintHighScaleLivestreamPublisher,
              enableHlsPlayback: enableHlsPlayback,
            )
            .asCancelable()
            .storeIn(_idConnect, _cancelables)
            .valueOrDefault(Result.error('connect cancelled'));

    if (result.isSuccess) {
      _logger.v(() => '[join] finished: $result');
    } else {
      _logger.e(() => '[join] failed: $result');
      final videoError = result.getErrorOrNull();
      await leave(
        reason: videoError != null
            ? DisconnectReason.failure(videoError)
            : null,
      );
    }

    return result;
  }

  Future<Result<None>> _join({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    int maxJoinRetries = 3,
    String? reconnectReason,
    bool? hintHighScaleLivestreamPublisher,
    bool disconnectOnMaxRetries = true,
    bool enableHlsPlayback = false,
  }) async {
    if (_callJoinLock.locked) {
      _logger.w(() => '[join] rejected (already joining)');
      return Result.error('already joining');
    }

    return _callJoinLock.synchronized(() async {
      final sfuJoinFailures = <String, int>{};
      String? sfuToForceExclude;
      final sfusToExclude = <String>[];

      for (var attempt = 0; attempt < max(maxJoinRetries, 1); attempt++) {
        final result = await runCatchingResult(
          () => _doJoin(
            connectOptions: connectOptions,
            membersLimit: membersLimit,
            sfuToForceExclude: sfuToForceExclude,
            sfusToExclude: List.unmodifiable(sfusToExclude),
            reconnectReason: reconnectReason,
            hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
            joinAttempt: attempt,
            enableHlsPlayback: enableHlsPlayback,
          ),
        );

        // The attempt may have created or connected a session after the call
        // was cleaned up.
        if (_isLeftOrEnded) {
          _logger.w(() => '[join] stopped (call was left)');
          await _disposeSessions();
          return result.isFailure ? result : Result.error('call was left');
        }

        if (result.isSuccess) {
          _logger.v(() => '[join] attempt $attempt, cid: $callCid, success');
          sfuToForceExclude = null;
          return result;
        } else {
          _logger.e(
            () => '[join] attempt $attempt, cid: $callCid, failed: $result',
          );

          final error = result.getErrorOrNull();

          if (error is UnsupportedPlaybackException) {
            _logger.e(() => '[join] unusable playback grant, not retrying');
            await leave(reason: DisconnectReason.failure(error));
            return result;
          }

          if (_isUnrecoverableCoordinatorError(error)) {
            _logger.e(
              () => '[join] unrecoverable coordinator error, not retrying',
            );
            await leave(reason: DisconnectReason.failure(error!));
            return result;
          }

          if (error is VideoErrorWithCause &&
              error.cause is SessionConnectionFailure) {
            final connectionFailure = error.cause as SessionConnectionFailure;

            if (_isUnrecoverableSfuError(connectionFailure)) {
              _logger.e(
                () => '[join] unrecoverable SFU error, not retrying',
              );
              await leave(
                reason: DisconnectReason.failure(error),
              );
              return result;
            }

            final switchSfu = _isJoinErrorCode(connectionFailure);
            final sfuName = _credentials?.sfuServer.name ?? '';

            sfuJoinFailures.update(
              sfuName,
              (value) => value + 1,
              ifAbsent: () => 1,
            );

            if (switchSfu || sfuJoinFailures[sfuName]! >= 2) {
              final sfuMigrateReason = switchSfu
                  ? 'join error code'
                  : 'too many failures';

              _logger.e(
                () =>
                    '[join] $sfuMigrateReason for SFU: $sfuName, migrating...',
              );

              _session?.trace(TraceTag.callJoinMigrate, {
                'migrateFrom': sfuName,
                'reason': sfuMigrateReason,
              });

              sfuToForceExclude = sfuName;
              sfusToExclude
                ..clear()
                ..addAll(sfuJoinFailures.keys);
            }
          }
        }

        await Future<void>.delayed(
          _retryPolicy.backoff(attempt),
        );

        if (_isLeftOrEnded) {
          _logger.w(() => '[join] stopped (call was left before a retry)');
          return Result.error('call was left');
        }
      }

      if (disconnectOnMaxRetries) {
        await leave(
          reason: DisconnectReason.failure(
            VideoError(
              message: 'failed to join after $maxJoinRetries attempts',
            ),
          ),
        );
      }

      return Result.error(
        'failed to join after $maxJoinRetries attempts',
      );
    });
  }

  SfuError? _extractSfuError(SessionConnectionFailure failure) {
    final innerError = failure.error;
    if (innerError is VideoErrorWithCause && innerError.cause is SfuError) {
      return innerError.cause as SfuError;
    }
    return null;
  }

  bool _isJoinErrorCode(SessionConnectionFailure failure) {
    return _extractSfuError(failure)?.code.isJoinErrorCode ?? false;
  }

  bool _isUnrecoverableSfuError(SessionConnectionFailure failure) {
    return _extractSfuError(failure)?.reconnectStrategy ==
        SfuReconnectionStrategy.disconnect;
  }

  /// Whether the coordinator refused the join in a way that will not change.
  bool _isUnrecoverableCoordinatorError(VideoError? error) {
    if (error is! VideoErrorWithCause) return false;

    final cause = error.cause;
    if (cause is! ApiException) return false;

    final unrecoverable = error.apiError?.unrecoverable;
    if (unrecoverable != null) return unrecoverable;

    final status = cause.code;
    if (status < 400 || status >= 500) return false;

    return status != 401 && status != 408 && status != 429;
  }

  /// Retry count attached to client-event stage completions.
  int _clientEventRetryCount(int joinAttempt) {
    return _reconnectStrategy == SfuReconnectionStrategy.unspecified
        ? joinAttempt
        : _reconnectAttempts;
  }

  Future<Result<None>> _doJoin({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    String? sfuToForceExclude,
    List<String> sfusToExclude = const [],
    String? reconnectReason,
    bool? hintHighScaleLivestreamPublisher,
    int joinAttempt = 0,
    bool enableHlsPlayback = false,
  }) async {
    _logger.d(() => '[join] options: $_connectOptions');
    final connectionTimeStopwatch = Stopwatch()..start();

    final validation = await _stateManager.validateUserId(
      _streamVideo.currentUser.id,
    );

    if (validation.isFailure) {
      _logger.w(() => '[join] rejected (validation): $validation');
      return validation;
    }

    _logger.v(() => '[join] validated');

    final performingMigration =
        _reconnectStrategy == SfuReconnectionStrategy.migrate;
    final performingRejoin =
        _reconnectStrategy == SfuReconnectionStrategy.rejoin;
    final performingFastReconnect =
        _reconnectStrategy == SfuReconnectionStrategy.fast;

    final result = await _awaitIfNeeded();
    if (result.isFailure) {
      _logger.e(() => '[join] waiting failed: $result');

      await reject(reason: CallRejectReason.timeout());

      return result;
    }

    if (_callLifecycleCompleter.isCompleted) {
      _logger.w(() => '[join] rejected (call was left)');
      return Result.error('call was left');
    }

    _stateManager.lifecycleCallConnecting(
      attempt: _reconnectAttempts,
      strategy: _reconnectStrategy,
    );

    final clientEventRetryCount = _clientEventRetryCount(joinAttempt);

    final joinedResult = await _joinIfNeeded(
      connectOptions: connectOptions,
      membersLimit: membersLimit,
      forceMigratingFrom: sfuToForceExclude,
      migratingFromList: sfusToExclude,
      hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
      clientEventRetryCount: clientEventRetryCount,
      enableHlsPlayback: enableHlsPlayback,
    );

    if (joinedResult is! Success<_CoordinatorJoinResult>) {
      _logger.e(() => '[join] coordinator joining failed: $joinedResult');

      final error = (joinedResult as Failure).error;
      await leave(reason: DisconnectReason.failure(error));
      return joinedResult;
    }

    if (_isLeftOrEnded) {
      _logger.w(() => '[join] rejected (call was left during joining)');
      return Result.error('call was left');
    }

    switch (joinedResult.data) {
      case final _HlsGrant grant:
        return _joinHls(grant);
      case _SfuJoin(:final credentials):
        _credentials = credentials;
    }
    _previousSession = _session;

    final reconnectDetails =
        _reconnectStrategy == SfuReconnectionStrategy.unspecified
        ? null
        : await _previousSession?.getReconnectDetails(
            _reconnectStrategy,
            reconnectAttempts: _reconnectAttempts,
            reason: reconnectReason,
          );

    if (!performingFastReconnect) {
      _logger.v(
        () =>
            '[join] creating new sfu session (rejoin: $performingRejoin, migration: $performingMigration)',
      );

      _session = await _sessionFactory.makeCallSession(
        // a new session_id is necessary for the REJOIN strategy.
        // we use the previous session_id if available
        // The first session takes the unified session id the coordinator
        // join sent.
        sessionId: performingRejoin
            ? null
            : _previousSession?.sessionId ?? _unifiedSessionId,
        sessionSeq: _reconnectAttempts,
        credentials: _credentials!,
        stateManager: _stateManager,
        dynascaleManager: dynascaleManager,
        networkMonitor: networkMonitor,
        streamVideo: _streamVideo,
        statsOptions: _sfuStatsOptions!,
        pcFactory: _ensurePcFactory(),
        e2eeManager: _e2eeManager,
        leftoverTraceRecords:
            _previousSession
                ?.getTrace()
                .expand((slice) => slice.snapshot)
                .toList() ??
            const [],
        onSuspendedAudioTrackRecorded: (trackId) {
          _suspendedTrackStates[trackId] = SuspendedTrackState.neverStarted;
        },
        onReconnectionNeeded: (pc, strategy) {
          _session?.trace(TraceTag.pcReconnectionNeeded, {
            'peerConnectionId': pc.type.name,
            'reconnectionStrategy': strategy.name,
          });

          _reconnect(
            strategy,
            reconnectReason: '${pc.type.name} pc disconnected',
          );
        },
        clientPublishOptions:
            _stateManager.callState.preferences.clientPublishOptions,
      );

      if (_previousSession case final previous?) {
        if (_replacedSession == null) {
          _replacedSession = previous;
        } else {
          // A session is already being replaced, so this one is an attempt
          // that failed.
          await _releaseSession(
            previous,
            leaveReason: performingRejoin
                ? 'Closing a failed rejoin attempt'
                : null,
          );
        }
      }

      if (performingMigration) {
        _awaitMigrationCompleteFuture = _session!.waitForMigrationComplete();
      }

      dynascaleManager.init(
        sfuClient: _session!.sfuClient,
        sessionId: _session!.sessionId,
      );

      if (_isLeftOrEnded) {
        _logger.w(
          () => '[join] rejected (call was left during session creation)',
        );
        return Result.error('call was left');
      }

      _logger.d(() => '[join] starting sfu session');

      final sessionResult = await _startSession(
        _session!,
        reconnectDetails: reconnectDetails,
        clientEventRetryCount: clientEventRetryCount,
      );

      if (sessionResult is! Success<None>) {
        _logger.e(() => '[join] sfu session start failed: $sessionResult');

        final error = (sessionResult as Failure).error;
        return Result.errorWithCause(
          error.message,
          SessionConnectionFailure(error: error),
        );
      }
    } else {
      _logger.v(
        () =>
            '[join] reusing previous sfu session (rejoin: $performingRejoin, migration: $performingMigration)',
      );

      _session = _previousSession;

      _logger.d(() => '[join] fast reconnecting');
      final result = await _session!.fastReconnect(
        reconnectDetails: reconnectDetails!,
        capabilities: _sfuClientCapabilities,
        unifiedSessionId: _unifiedSessionId,
      );

      if (_isLeftOrEnded) {
        _logger.w(
          () => '[join] rejected (call was left during fast reconnect)',
        );
        return Result.error('call was left');
      }

      if (result.isFailure) {
        _logger.e(() => '[join] fast reconnecting failed: $result');
        return Result.error('fast reconnecting failed');
      }

      _logger.v(() => '[join] fast reconnecting success');
      _fastReconnectDeadline =
          result.getDataOrNull()?.fastReconnectDeadline ??
          _fastReconnectDeadline;
    }

    _session?.startPublisherConnectionCheck();

    // make sure we only track connection timing if we are not calling this method as part of a migration flow
    connectionTimeStopwatch.stop();
    if (!performingMigration) {
      unawaited(
        _sfuStatsReporter?.sendSfuStats(
          reconnectionStrategy: _reconnectStrategy,
          connectionTimeMs: connectionTimeStopwatch.elapsedMilliseconds,
        ),
      );
    }

    // A migration still needs the session it moves off.
    if (!performingMigration) {
      await _releaseReplacedSession(
        leaveReason: performingRejoin
            ? 'Closing previous WS after reconnect with strategy: ${_reconnectStrategy.name}'
            : null,
      );

      if (_isLeftOrEnded) {
        _logger.w(
          () => '[join] rejected (call was left while replacing the session)',
        );
        return Result.error('call was left');
      }
    }

    // For migration we have to wait for confirmation before we can complete the flow
    if (_reconnectStrategy != SfuReconnectionStrategy.migrate) {
      _logger.v(() => '[join] connected');
      _previousSession = null;
      _stateManager.lifecycleCallConnected();
    }

    // Re-bind audio filter after rejoin/migrate, as iOS may drop it.
    if ((performingRejoin || performingMigration) &&
        _streamVideo.isAudioProcessorConfigured() &&
        state.value.isAudioProcessing) {
      unawaited(
        _streamVideo.setAudioProcessingEnabled(true).then((result) {
          if (result.isFailure) {
            _logger.w(
              () =>
                  '[join] re-binding audio processing after reconnect failed: $result',
            );
          }
        }),
      );
    }
    _logger.v(() => '[join] completed');
    return const Result.success(none);
  }

  // Disposes the current session and the one it replaces. Safe to call again
  // for a session already disposed.
  Future<void> _disposeSessions() async {
    for (final session in {?_session, ?_replacedSession}) {
      await _releaseSession(session);
    }
    _replacedSession = null;
  }

  // Disposes the session the current one replaced.
  Future<void> _releaseReplacedSession({String? leaveReason}) async {
    final replaced = _replacedSession;
    if (replaced == null) return;
    await _releaseSession(replaced, leaveReason: leaveReason);
    _replacedSession = null;
  }

  // Disposes [session], after sending a leave with [leaveReason] when one is
  // given.
  Future<void> _releaseSession(
    CallSession session, {
    String? leaveReason,
  }) async {
    if (leaveReason != null) session.leave(reason: leaveReason);
    try {
      await session.dispose();
    } catch (e, stk) {
      _logger.w(() => '[disposeSession] failed: $e, stackTrace: $stk');
    }
  }

  Future<Result<_CoordinatorJoinResult>> _joinIfNeeded({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    String? forceMigratingFrom,
    List<String> migratingFromList = const [],
    bool? hintHighScaleLivestreamPublisher,
    int clientEventRetryCount = 0,
    bool enableHlsPlayback = false,
  }) async {
    _logger.d(
      () =>
          '[joinIfNeeded] options: $connectOptions, '
          'reconnectionStrategy: $_reconnectStrategy',
    );

    final credentials = _credentials;
    final prevState = _stateManager.callState;

    if (credentials == null ||
        _sfuStatsOptions == null ||
        forceMigratingFrom != null ||
        _reconnectStrategy == SfuReconnectionStrategy.rejoin ||
        _reconnectStrategy == SfuReconnectionStrategy.migrate) {
      _logger.d(() => '[joinIfNeeded] joining');

      final migratingFrom =
          forceMigratingFrom ??
          (_reconnectStrategy == SfuReconnectionStrategy.migrate
              ? _session?.config.sfuName
              : null);

      // When migrating, include the current SFU in the exclusion list
      // so the coordinator picks a different SFU.
      final effectiveMigratingFromList = [
        ...migratingFromList,
        if (migratingFrom != null && !migratingFromList.contains(migratingFrom))
          migratingFrom,
      ];

      final joinedResult = await _performJoinCallRequest(
        create: true,
        connectOptions: connectOptions,
        migratingFrom: migratingFrom,
        migratingFromList: effectiveMigratingFromList,
        membersLimit: membersLimit,
        hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
        clientEventRetryCount: clientEventRetryCount,
        enableHlsPlayback: enableHlsPlayback,
      );

      return joinedResult.fold(
        success: (success) {
          _sfuStatsOptions = success.data.statsOptions;

          // A grant comes with blank credentials.
          final playback = success.data.playback;
          if (playback != null) {
            return Result.success(
              _HlsGrant(
                playback: playback,
                callSession: success.data.metadata.session,
              ),
            );
          }
          _credentials = success.data.credentials;

          _session?.rtcManager?.subscriber.tracer.setEnabled(
            _sfuStatsOptions!.enableRtcStats,
          );
          _session?.rtcManager?.publisher?.tracer.setEnabled(
            _sfuStatsOptions!.enableRtcStats,
          );
          _session?.setTraceEnabled(_sfuStatsOptions!.enableRtcStats);

          return Result.success(_SfuJoin(success.data.credentials));
        },
        failure: (failure) {
          _logger.e(() => '[joinIfNeeded] failed: $failure');
          _stateManager.state = prevState;
          return failure;
        },
      );
    }

    _logger.w(() => '[joinIfNeeded] rejected (already joined): $_credentials');
    return Result.success(_SfuJoin(credentials));
  }

  Future<Result<CallJoinedData>> _performJoinCallRequest({
    bool create = false,
    bool video = false,
    String? migratingFrom,
    List<String> migratingFromList = const [],
    int? membersLimit,
    CallConnectOptions? connectOptions,
    bool? hintHighScaleLivestreamPublisher,
    int clientEventRetryCount = 0,
    bool enableHlsPlayback = false,
  }) async {
    _logger.d(
      () =>
          '[joinCall] cid: $callCid, migratingFrom: $migratingFrom, migratingFromList: $migratingFromList',
    );

    if (_callLifecycleCompleter.isCompleted) {
      _logger.w(() => '[joinCall] rejected (call was left)');
      return Result.error('call was left');
    }

    final allowHlsPlayback = _allowsHlsPlayback(enabled: enableHlsPlayback);
    _unifiedSessionId ??= const Uuid().v4();

    final reporter = _streamVideo.clientEventReporter;
    final joinStageId = reporter.beginStage(
      callCid,
      ClientEventStage.coordinatorJoin,
    );

    final joinResult = await _coordinatorClient.joinCall(
      callCid: callCid,
      create: create,
      migratingFrom: migratingFrom,
      migratingFromList: migratingFromList,
      video: video,
      membersLimit: membersLimit,
      hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
      e2ee: _e2eeManager != null,
      ringId: state.value.ringId,
      enableHlsPlayback: allowHlsPlayback,
      unifiedSessionId: _unifiedSessionId,
    );

    if (joinResult is! Success<CoordinatorJoined>) {
      final failure = joinResult as Failure;
      reporter.failStageWithError(
        joinStageId,
        failure.error,
        retryCount: clientEventRetryCount,
      );
      _logger.e(() => '[joinCall] join failed: $joinResult');
      return failure;
    }

    // A leave during the request has cleared the ring id: keep it cleared.
    if (!_callLifecycleCompleter.isCompleted) {
      _stateManager.updateRingId(joinResult.data.ringId);
    }

    final playback = joinResult.data.playback;
    final playbackError = playback == null
        ? null
        : _validatePlayback(playback, allowed: allowHlsPlayback);
    if (playbackError != null) {
      _logger.e(() => '[joinCall] ${playbackError.message}');
      reporter.failStageWithError(
        joinStageId,
        playbackError,
        retryCount: clientEventRetryCount,
      );
      return Result.failure(playbackError);
    }

    // Server call_session_id is now known; stamp it on subsequent stages.
    reporter
      ..setCallSessionId(callCid, joinResult.data.metadata.session.id)
      ..completeStage(
        joinStageId,
        outcome: ClientEventOutcome.success,
        retryCount: clientEventRetryCount,
      );

    final receivedOrCreated = CallReceivedOrCreatedData(
      wasCreated: joinResult.data.wasCreated,
      data: CallCreatedData(
        callCid: callCid,
        metadata: joinResult.data.metadata,
      ),
    );

    // Apply call settings to connect options only when not reconnecting. An
    // HLS viewer publishes nothing, so its devices are left alone.
    if (_reconnectStrategy == SfuReconnectionStrategy.unspecified &&
        playback == null) {
      await _applyCallSettingsToConnectOptions(
        receivedOrCreated.data.metadata.settings,
      );

      if (connectOptions != null) {
        _connectOptions = _connectOptions.merge(connectOptions);
      }

      if (_connectOptionsOverride != null) {
        _connectOptions = _connectOptions.merge(_connectOptionsOverride!);
        _connectOptionsOverride = null;
      }
    }

    _logger.v(() => '[joinCall] joinedMetadata: ${joinResult.data.metadata}');

    final joined = CallJoinedData(
      callCid: callCid,
      wasCreated: joinResult.data.wasCreated,
      metadata: joinResult.data.metadata,
      credentials: joinResult.data.credentials,
      statsOptions: joinResult.data.statsOptions,
      playback: playback,
    );

    _stateManager.lifecycleCallJoined(
      joined,
      callConnectOptions: connectOptions,
    );

    // An HLS viewer sends no audio, so noise cancellation stays off.
    if (playback == null &&
        _streamVideo.isAudioProcessorConfigured() &&
        joinResult.data.metadata.settings.audio.noiseCancellation?.mode ==
            NoiseCancellationSettingsMode.autoOn) {
      if (_stateManager.callState.audioBitrateProfile ==
          SfuAudioBitrateProfile.musicHighQuality) {
        // Music keeps noise cancellation off. On the first join, leaving
        // music starts it, as autoOn would have; this overrides the `false`
        // recorded when music was chosen before joining. On a rejoin or
        // migration, what was recorded before music stands.
        if (_reconnectStrategy == SfuReconnectionStrategy.unspecified) {
          _logger.d(() => '[joinCall] autoOn deferred (music profile)');
          _audioProcessingBeforeMusic = true;
          _audioProcessingRestoreIsAutoOn = true;
        }
      } else {
        // AutoOn will enable noise cancellation if the device has sufficient processing power
        unawaited(
          startAudioProcessing(
            requireAdvancedAudioProcessingSupport: true,
          ),
        );
      }
    }

    _logger.v(() => '[joinCall] completed: $joined');
    return Result.success(joined);
  }

  /// Whether this join may ask for HLS: when [enabled], with a supported HLS
  /// player. Only a first join may move the viewer to HLS, and only before it
  /// set up an SFU session: a retry after a failed SFU connection, a rejoin
  /// and a migration stay on WebRTC.
  bool _allowsHlsPlayback({required bool enabled}) =>
      enabled &&
      _reconnectStrategy == SfuReconnectionStrategy.unspecified &&
      _session == null &&
      (_streamVideo.options.hlsPlayerFactory?.isSupported ?? false);

  /// Why the join cannot use [playback], or null when it can. A grant comes
  /// without SFU credentials, so the join cannot fall back to WebRTC.
  UnsupportedPlaybackException? _validatePlayback(
    PlaybackResponse playback, {
    required bool allowed,
  }) {
    if (!allowed || playback.type != PlaybackResponseTypeEnum.hls) {
      return UnsupportedPlaybackException(
        message:
            'received a ${playback.type} playback grant that this join did '
            'not ask for',
      );
    }
    // The message does not echo the URL: it may carry a signature.
    if (!isHttpsUrl(playback.playlistUrl)) {
      return const UnsupportedPlaybackException(
        message: 'received an HLS playback grant without an https URL',
      );
    }
    return null;
  }

  /// Completes a join the coordinator sent to HLS: no SFU session, peer
  /// connections, local media or RTC stats. The coordinator socket keeps
  /// delivering the call's events.
  Result<None> _joinHls(_HlsGrant grant) {
    _logger.i(
      () => '[join] joined over HLS (reason: ${grant.playback.reason})',
    );

    CallHlsPlayback? hls;
    try {
      hls = CallHlsPlayback(
        stateManager: _stateManager,
        playerFactory: _streamVideo.options.hlsPlayerFactory!,
        playlistUrl: grant.playback.playlistUrl,
        callSession: grant.callSession,
        callEvents: _callEvents.asStream(),
        audioPlayoutPaused: _rtcMediaDeviceNotifier.audioPlayoutPausedChanges,
        createStatsReporter: _hlsStatsReporterFactory(grant),
      );
      // Set before starting: the state stream is synchronous, so a listener
      // that reacts to the first status reads the player through `_hls`.
      _hls = hls;
      // A call joined while another one is active may already be suspended.
      hls
        ..setAudioSuspended(_audioSuspended)
        ..start();
    } catch (error, stackTrace) {
      final message = 'creating the HLS player failed: ${redactUrls(error)}';
      _logger.e(() => '[join] $message\n$stackTrace');
      _hls = null;
      if (hls != null) unawaited(hls.dispose());
      // The grant comes without SFU credentials, so there is nothing to
      // retry with. No cause: the error itself may print the playlist URL.
      return Result.failure(
        UnsupportedPlaybackException(message: message, stackTrace: stackTrace),
      );
    }

    _stateManager.lifecycleCallConnected();
    return const Result.success(none);
  }

  /// Creates the `hls_stats` reporter of each player, or null when the call
  /// sends no HLS stats.
  HlsStatsReporterFactory? _hlsStatsReporterFactory(_HlsGrant grant) {
    final statsOptions = _sfuStatsOptions;
    final unifiedSessionId = _unifiedSessionId;
    if (statsOptions == null || unifiedSessionId == null) {
      _logger.w(
        () => '[join] no stats options or session id, not reporting HLS stats',
      );
      return null;
    }
    final environment = videoEnvironmentManager.environment;
    return HlsStatsReporter.factoryFor(
      send: (request) => _coordinatorClient.reportHlsStats(
        callCid: callCid,
        request: request,
      ),
      statsOptions: statsOptions,
      statsToken: grant.playback.statsToken,
      callSessionId: grant.callSession.id,
      unifiedSessionId: unifiedSessionId,
      client: (
        sdk: streamSdkName,
        sdkVersion: environment.sdkVersion,
        os: environment.osName,
        osVersion: environment.osVersion,
        browser: environment.browserName,
        browserVersion: environment.browserVersion,
      ),
    );
  }

  /// Releases the HLS player, if any, waiting at most
  /// [_hlsDisposeTimeout] so a stuck player cannot hold up the leave.
  Future<void> _disposeHls() async {
    final hls = _hls;
    _hls = null;
    if (hls == null) return;
    try {
      await hls.dispose().timeout(_hlsDisposeTimeout);
    } catch (e, stk) {
      _logger.w(() => '[clear] HLS dispose failed: $e\n$stk');
    }
  }

  /// Updates the configuration of the call.
  ///
  /// - [startsAt]: The date and time when the call is scheduled to start.
  /// - [custom]: Custom metadata to be added to the call.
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
      custom: custom ?? {},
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

  Future<Result<None>> _startSession(
    CallSession session, {
    ReconnectDetails? reconnectDetails,
    int clientEventRetryCount = 0,
  }) async {
    _logger.d(
      () => '[startSession] sessionId: $session',
    );

    _session = session;
    _unifiedSessionId ??= _session?.sessionId;

    await _flushAndStopSfuStatsReporter();
    _subscriptions.cancel(_idSessionStats);
    _subscriptions.cancel(_idSessionEvents);

    _subscriptions.add(
      _idSessionEvents,
      session.events.listen((event) {
        event.mapToCallEvent(state.value).emitIfNotNull(_callEvents);
        _onSfuEvent(event);
      }),
    );

    _stateManager.lifecycleCallSessionStart(
      sessionId: session.sessionId,
    );

    if (_isLeftOrEnded) {
      _logger.w(() => '[startSession] rejected (call was left)');
      return Result.error('call was left');
    }

    await _applyStereoPlayoutPreference();

    // Checked again: the call can be left while the stereo request is
    // pending, and a torn-down session must not be started.
    if (_isLeftOrEnded) {
      _logger.w(() => '[startSession] rejected (call was left)');
      return Result.error('call was left');
    }

    final result = await session.start(
      reconnectDetails: reconnectDetails,
      capabilities: _sfuClientCapabilities,
      clientEventRetryCount: clientEventRetryCount,
      onRtcManagerCreatedCallback: (_) async {
        _logger.v(() => '[startSession] applying connect options');
        unawaited(
          _applyConnectOptions().catchError((
            dynamic error,
            StackTrace stackTrace,
          ) {
            _logger.e(
              () =>
                  '[startSession] failed to apply connect options: $error, stackTrace: $stackTrace',
            );
          }),
        );
      },
      isAnonymousUser:
          _streamVideo.state.currentUser.type == UserType.anonymous,
      unifiedSessionId: _unifiedSessionId,
    );

    // Nothing would stop the reporters below once the call was cleaned up.
    if (_isLeftOrEnded) {
      _logger.w(() => '[startSession] rejected (call was left)');
      return Result.error('call was left');
    }

    if (session.statsReporter != null) {
      _subscriptions.add(
        _idSessionStats,
        session.statsReporter!
            .run(
              interval: _stateManager
                  .callState
                  .preferences
                  .callStatsReportingInterval,
            )
            .listen(
              (stats) {
                _stats.emit(stats);
                // Telemetry: feed subscriber stats for first-frame detection.
                session.rtcManager?.onSubscriberStats(
                  stats.subscriberStatsBundle.stats,
                );
              },
            ),
      );
    }

    if (_sfuStatsOptions != null) {
      _sfuStatsReporter =
          SfuStatsReporter(
            callSession: session,
            statsOptions: _sfuStatsOptions!,
            unifiedSessionId: _unifiedSessionId,
          )..run(
            interval: Duration(
              milliseconds: _sfuStatsOptions!.reportingIntervalMs,
            ),
          );
    }

    return result.fold(
      success: (success) {
        _logger.v(() => '[startSession] success: $success');
        _fastReconnectDeadline = success.data.fastReconnectDeadline;
        return const Result.success(none);
      },
      failure: (failure) {
        _logger.e(() => '[startSession] failed: $failure');
        return failure;
      },
    );
  }

  /// Whether exactly one participant, a session of the current user, remains
  /// once [leaving] is removed.
  bool _isAloneAfterLeave(SfuParticipant leaving) {
    final currentUserId = _streamVideo.currentUser.id;
    var remaining = 0;

    for (final participant in state.value.callParticipants) {
      if (participant.userId == leaving.userId &&
          participant.sessionId == leaving.sessionId) {
        continue;
      }
      if (participant.userId != currentUserId || ++remaining > 1) {
        return false;
      }
    }

    return remaining == 1;
  }

  Future<void> _onSfuEvent(SfuEvent sfuEvent) async {
    if (sfuEvent is SfuParticipantLeftEvent) {
      if (sfuEvent.callCid != callCid.value) return;

      if (state.value.isRingingFlow &&
          _stateManager.callState.preferences.dropIfAloneInRingingFlow &&
          _isAloneAfterLeave(sfuEvent.participant)) {
        final endResult = await end(
          reason: 'last participant left the call (ringing flow)',
        );

        if (endResult.isFailure) {
          _logger.w(
            () =>
                '[onSfuEvent] auto-end failed while alone in ringing flow: $endResult',
          );
          await leave(reason: DisconnectReason.lastParticipantLeft());
        }
      }
    } else if (sfuEvent is SfuHealthCheckResponseEvent) {
      _stateManager.setParticipantsCount(
        totalCount: sfuEvent.participantCount.total,
        anonymousCount: sfuEvent.participantCount.anonymous,
      );
    } else if (sfuEvent is SfuCallEndedEvent) {
      unawaited(_sfuStatsReporter?.sendSfuStats());
      _stateManager.sfuCallEnded(sfuEvent);
    }

    if (sfuEvent is SfuSocketDisconnected) {
      await _sfuStatsReporter?.sendSfuStats();
      // Don't attempt reconnection if leaving the call was triggered
      if (!_leaveCallTriggered &&
          !StreamWebSocketCloseCode.isIntentionalClosure(
            sfuEvent.reason.closeCode,
          )) {
        _logger.w(() => '[onSfuEvent] socket disconnected');

        _session?.trace(TraceTag.sfuSocketDisconnected, {
          'closeCode': sfuEvent.reason.closeCode,
          'closeReason': sfuEvent.reason.closeReason,
        });
        await _reconnect(
          SfuReconnectionStrategy.fast,
          reconnectReason:
              'sfu socket disconnected, closeCode: ${sfuEvent.reason.closeCode}, closeReason: ${sfuEvent.reason.closeReason}',
        );
      } else if (_leaveCallTriggered) {
        _logger.d(
          () =>
              '[onSfuEvent] socket disconnected, leaving call was triggered - no reconnection',
        );
      }
    } else if (sfuEvent is SfuSocketFailed) {
      _logger.w(() => '[onSfuEvent] socket failed');
      _session?.trace(TraceTag.sfuSocketFailed, {
        'error': sfuEvent.error.message,
      });
      await _reconnect(
        SfuReconnectionStrategy.fast,
        reconnectReason: 'sfu socket failed: ${sfuEvent.error.message}',
      );
    } else if (sfuEvent is SfuGoAwayEvent) {
      _logger.w(() => '[onSfuEvent] go away, migrating sfu');
      _session?.trace(TraceTag.sfuSocketGoAway, {
        'reason': sfuEvent.goAwayReason.name,
      });
      await _reconnect(
        SfuReconnectionStrategy.migrate,
        reconnectReason: 'go away',
      );
    }
    // error event
    else if (sfuEvent is SfuErrorEvent) {
      _session?.trace(TraceTag.sfuSocketError, {
        'code': sfuEvent.error.code.name,
        'error': sfuEvent.error.message,
        'strategy': sfuEvent.error.reconnectStrategy.name,
      });

      // SFU_FULL, SFU_SHUTTING_DOWN, CALL_PARTICIPANT_LIMIT_REACHED are join
      // errors. Although they may specify a `migrate` strategy, they should be
      // handled by the join retry logic in the join flow with a REJOIN to a new SFU instead.
      if (sfuEvent.error.code.isJoinErrorCode) {
        _logger.w(
          () => '[onSfuEvent] skipping join error code: ${sfuEvent.error.code}',
        );
        return;
      }

      switch (sfuEvent.error.reconnectStrategy) {
        case SfuReconnectionStrategy.rejoin:
        case SfuReconnectionStrategy.fast:
        case SfuReconnectionStrategy.migrate:
          _logger.w(
            () =>
                '[onSfuEvent] SFU error: ${sfuEvent.error}, reconnect strategy: ${sfuEvent.error.reconnectStrategy}',
          );

          await _reconnect(
            sfuEvent.error.reconnectStrategy,
            reconnectReason: 'sfu error: ${sfuEvent.error.message}',
          );
          break;
        case SfuReconnectionStrategy.disconnect:
          _logger.w(
            () => '[onSfuEvent] SFU error: ${sfuEvent.error}, leaving call',
          );
          await leave(reason: DisconnectReason.sfuError(sfuEvent.error));
          break;
        case SfuReconnectionStrategy.unspecified:
          _logger.w(() => '[onSfuEvent] SFU error: ${sfuEvent.error}');
          break;
      }
    }
  }

  Future<void> _reconnect(
    SfuReconnectionStrategy strategy, {
    String? reconnectReason,
    bool triggeredByNetwork = false,
  }) async {
    // An HLS viewer has no SFU session; its player retries on its own.
    if (_hls != null) {
      _logger.v(() => '[reconnect] rejected $strategy (HLS playback)');
      return;
    }

    if (_callJoinLock.locked) {
      if (strategy == SfuReconnectionStrategy.rejoin) _isRejoinPending = true;
      _logger.w(() => '[_reconnect] skipping reconnect (join in progress)');
      return;
    }

    if (state.value.status is CallStatusDisconnected) {
      _logger.w(() => '[reconnect] rejected (call is already disconnected)');
      return;
    }

    if (_callReconnectLock.locked) {
      if (strategy == SfuReconnectionStrategy.rejoin) _isRejoinPending = true;
      _logger.w(
        () =>
            '[reconnect] rejected $strategy (reconnect in progress: $_reconnectStrategy)',
      );
      return;
    }

    var runPendingRejoin = false;

    await _callReconnectLock.synchronized(() async {
      _reconnectAttempts = 0;
      _reconnectStrategy = strategy;
      _isRejoinPending = false;

      final reconnectStartTime = DateTime.now();
      var fastReconnectAttemptsCount = 0;

      // Counts consecutive unexpected throws. The per-strategy counters only
      // advance when a strategy actually runs, so a throw raised before the
      // dispatch (telemetry, network wait, stats) would otherwise keep the
      // backoff pinned at zero. Reset as soon as an attempt completes without
      // throwing.
      var unexpectedErrorCount = 0;

      // Shared post-failure handling: back off, then decide whether to
      // escalate to `rejoin` or retry with `fast`.
      Future<void> handleReconnectFailure({required bool wasMigrating}) async {
        final strategyAttempt =
            _reconnectStrategy == SfuReconnectionStrategy.fast
            ? fastReconnectAttemptsCount
            : _reconnectAttempts;
        await Future<void>.delayed(
          _retryPolicy.backoff(max(strategyAttempt, unexpectedErrorCount)),
        );

        final mustPerformRejoin =
            DateTime.now().difference(reconnectStartTime) >
            _fastReconnectDeadline;

        final hasPendingRejoin = _isRejoinPending;
        _isRejoinPending = false;

        final hasClosedPeerConnection =
            (_session?.rtcManager?.publisher?.isClosed() ?? false) ||
            (_session?.rtcManager?.subscriber.isClosed() ?? false);

        final hasReachedFastReconnectLimit = fastReconnectAttemptsCount >= 2;

        final isAlreadyRejoining =
            _reconnectStrategy == SfuReconnectionStrategy.rejoin;

        final shouldRejoin =
            isAlreadyRejoining ||
            hasPendingRejoin ||
            mustPerformRejoin ||
            wasMigrating ||
            hasReachedFastReconnectLimit ||
            hasClosedPeerConnection;

        if (!shouldRejoin) {
          fastReconnectAttemptsCount++;
        }

        _reconnectStrategy = shouldRejoin
            ? SfuReconnectionStrategy.rejoin
            : SfuReconnectionStrategy.fast;
      }

      do {
        // Wait for a stable network before reconnecting with rejoin/migrate
        // to prevent starting an SDP exchange on a transient connection that drops before the answer arrives.
        final stabilityWindow =
            (_reconnectStrategy == SfuReconnectionStrategy.rejoin ||
                _reconnectStrategy == SfuReconnectionStrategy.migrate)
            ? const Duration(seconds: 3)
            : Duration.zero;

        _awaitNetworkAvailableFuture = _awaitNetworkAvailable(
          stabilityWindow: stabilityWindow,
        );

        if (state.value.preferences.reconnectTimeout > Duration.zero) {
          final elapsed = DateTime.now().difference(reconnectStartTime);
          if (elapsed > state.value.preferences.reconnectTimeout) {
            _logger.w(() => '[reconnect] reconnection timeout');
            _stateManager.lifecycleCallReconnectingFailed();
            return;
          }
        }

        if (_callLifecycleCompleter.isCompleted) {
          _logger.w(() => '[reconnect] rejected (call was left)');
          return;
        }

        _session?.trace(TraceTag.callReconnect, {
          'strategy': strategy.name,
          'reason': reconnectReason,
        });

        _stateManager.lifecycleCallConnecting(
          attempt: _reconnectAttempts,
          strategy: _reconnectStrategy,
        );

        _logger.d(
          () =>
              '[reconnect] strategy: $_reconnectStrategy, attempt: $_reconnectAttempts',
        );

        // capture BEFORE dispatch — strategy may change inside the helper
        final wasMigrating =
            _reconnectStrategy == SfuReconnectionStrategy.migrate;

        try {
          final networkStatus = await _awaitNetworkAvailableFuture;
          _logger.v(() => '[reconnect] network: $networkStatus');

          if (_isLeftOrEnded) {
            _logger.w(
              () => '[reconnect] rejected (call was left during network wait)',
            );
            _session?.trace(TraceTag.callReconnectFailed, {
              'strategy': strategy.name,
              'error': 'call was left',
            });
            _reconnectStrategy = SfuReconnectionStrategy.unspecified;
            return;
          }

          if (networkStatus == InternetStatus.disconnected) {
            _logger.w(() => '[reconnect] reconnection timeout');
            _session?.trace(TraceTag.callReconnectFailed, {
              'strategy': strategy.name,
              'error': 'reconnection timeout',
            });
            _stateManager.lifecycleCallReconnectingFailed();
            return;
          }

          // The network wait outlasted the fast-reconnect deadline, so the
          // SFU has dropped this session and a fast reconnect can only time
          // out. Rejoin instead, starting over so the rejoin waits for a
          // stable network first. The deadline runs from when the reconnect
          // started; a zero deadline means the SFU never sent one.
          final elapsed = DateTime.now().difference(reconnectStartTime);
          if (_reconnectStrategy == SfuReconnectionStrategy.fast &&
              _fastReconnectDeadline > Duration.zero &&
              elapsed > _fastReconnectDeadline) {
            _logger.i(
              () =>
                  '[reconnect] past the fast-reconnect deadline '
                  '(elapsed: $elapsed, deadline: $_fastReconnectDeadline), '
                  'rejoining',
            );
            _reconnectStrategy = SfuReconnectionStrategy.rejoin;
            continue;
          }

          unawaited(_sfuStatsReporter?.sendSfuStats());

          final joinReason = triggeredByNetwork
              ? JoinReason.networkAvailable
              : _reconnectStrategy.joinReason;
          if (joinReason != null) {
            _streamVideo.clientEventReporter.reportJoinAttempt(
              callCid,
              reason: joinReason,
            );
          }

          final reconnectResult = switch (_reconnectStrategy) {
            SfuReconnectionStrategy.fast => await _reconnectFast(
              reason: reconnectReason,
            ),
            SfuReconnectionStrategy.rejoin => await _reconnectRejoin(
              reason: reconnectReason,
            ),
            SfuReconnectionStrategy.migrate => await _reconnectMigrate(
              reason: reconnectReason,
            ),
            _ => const Result.success(none),
          };

          // The attempt ran to completion, so the throw counter no longer
          // applies to the backoff.
          unexpectedErrorCount = 0;

          if (reconnectResult.isSuccess) {
            _session?.trace(TraceTag.callReconnectSuccess, {
              'strategy': strategy.name,
            });
          } else {
            _logger.w(
              () =>
                  '[reconnect] failed: ${reconnectResult.getErrorOrNull()}, '
                  'strategy: $_reconnectStrategy, attempt: $_reconnectAttempts',
            );

            await handleReconnectFailure(wasMigrating: wasMigrating);
          }
        } catch (error) {
          switch (error) {
            case OpenApiError() when error.apiError.unrecoverable ?? false:
            case APIError() when error.unrecoverable ?? false:
              _logger.w(() => '[reconnect] unrecoverable error');
              _stateManager.lifecycleCallReconnectingFailed();

              _session?.trace(TraceTag.callReconnectFailed, {
                'strategy': strategy.name,
                'error': error.toString(),
              });

              return;
            default:
              _logger.e(
                () =>
                    '[reconnect] unexpected error: $error, strategy: $_reconnectStrategy, attempt: $_reconnectAttempts',
              );

              // Treat an unexpected throw like a failed reconnect result.
              // Without this the loop retries the same strategy with no delay
              // and no escalation, and since `reconnectTimeout` defaults to
              // zero it spins until the call is left.
              unexpectedErrorCount++;
              await handleReconnectFailure(wasMigrating: wasMigrating);
          }
        }
      } while (state.value.status is! CallStatusConnected &&
          state.value.status is! CallStatusDisconnected &&
          state.value.status is! CallStatusReconnectionFailed);

      // A fast reconnect keeps the session, so it does not cover a rejoin that
      // was asked for meanwhile. A rejoin or migration replaces the session.
      runPendingRejoin =
          _isRejoinPending &&
          _reconnectStrategy == SfuReconnectionStrategy.fast;

      // reset the reconnect strategy to unspecified after a successful reconnection
      _reconnectStrategy = SfuReconnectionStrategy.unspecified;
    });

    if (runPendingRejoin) {
      _logger.i(() => '[reconnect] running the rejoin asked for meanwhile');
      await _reconnect(
        SfuReconnectionStrategy.rejoin,
        reconnectReason: 'rejoin requested during fast reconnect',
      );
    }
  }

  Future<Result<None>> _reconnectFast({String? reason}) async {
    _reconnectStrategy = SfuReconnectionStrategy.fast;
    return _join(
      reconnectReason: reason,
      maxJoinRetries: 1,
      disconnectOnMaxRetries: false,
    );
  }

  Future<Result<None>> _reconnectRejoin({String? reason}) async {
    _reconnectAttempts++;
    _reconnectStrategy = SfuReconnectionStrategy.rejoin;
    return _join(reconnectReason: reason, disconnectOnMaxRetries: false);
  }

  Future<Result<None>> _reconnectMigrate({String? reason}) async {
    final migrateTimeStopwatch = Stopwatch()..start();

    _reconnectAttempts++;
    _reconnectStrategy = SfuReconnectionStrategy.migrate;
    final joinResult = await _join(
      reconnectReason: reason,
      disconnectOnMaxRetries: false,
    );

    if (joinResult.isFailure) {
      _logger.e(() => '[reconnectMigrate] join failed: $joinResult');
      return joinResult;
    }

    await _previousSession?.close(StreamWebSocketCloseCode.disposeOldSocket);
    await _releaseReplacedSession();

    final migrationResult = await _awaitMigrationCompleteFuture;
    if (migrationResult == null) {
      _logger.e(() => '[reconnectMigrate] migration failed');
      return Result.error('migration failed');
    }

    if (_isLeftOrEnded) {
      _logger.w(() => '[reconnectMigrate] rejected (call was left)');
      return Result.error('call was left');
    }

    return migrationResult.fold<Result<None>>(
      success: (_) {
        _stateManager.lifecycleCallConnected();
        migrateTimeStopwatch.stop();
        unawaited(
          _sfuStatsReporter?.sendSfuStats(
            connectionTimeMs: migrateTimeStopwatch.elapsedMilliseconds,
            reconnectionStrategy: _reconnectStrategy,
          ),
        );
        return const Result.success(none);
      },
      failure: (_) {
        _logger.e(
          () => '[reconnectMigrate] migration did not complete correctly',
        );
        return Result.error('migration did not complete correctly');
      },
    );
  }

  /// Waits until the network becomes available **and** stays connected for
  /// [stabilityWindow]. When [stabilityWindow] is [Duration.zero] (the
  /// default), the method returns as soon as connectivity is detected.
  ///
  /// The total time spent in this method is bounded by
  /// [CallPreferences.networkAvailabilityTimeout]. If the network keeps
  /// flickering (connecting then dropping within the stability window),
  /// the remaining budget shrinks on each iteration until it is exhausted.
  Future<InternetStatus> _awaitNetworkAvailable({
    Duration stabilityWindow = Duration.zero,
  }) async {
    final previousCheckInterval = networkMonitor.checkInterval;
    final budget = state.value.preferences.networkAvailabilityTimeout;
    final deadline = Stopwatch()..start();

    try {
      networkMonitor.setIntervalAndResetTimer(
        _streamVideo.options.networkMonitorSettings.offlineCheckInterval,
      );

      while (true) {
        final remaining = budget - deadline.elapsed;
        if (remaining <= Duration.zero) {
          _logger.w(
            () => '[_awaitNetworkAvailable] total budget exhausted',
          );
          return InternetStatus.disconnected;
        }

        final networkFuture = networkMonitor.onStatusChange
            .startWithFuture(networkMonitor.internetStatus)
            .firstWhere((status) => status == InternetStatus.connected)
            .timeout(
              remaining,
              onTimeout: () {
                _logger.w(() => '[_awaitNetworkAvailable] timeout');
                return InternetStatus.disconnected;
              },
            );

        final lifecycleFuture = _callLifecycleCompleter.future.then((_) {
          _logger.w(() => '[_awaitNetworkAvailable] call was left');
          return InternetStatus.disconnected;
        });

        // Race the network future against the call lifecycle cancellable
        // to ensure we don't wait for the network if the call was left
        final connectionStatus =
            await Future.any([
                  networkFuture,
                  lifecycleFuture,
                ])
                .asCancelable()
                .storeIn(_idFastReconnectTimeout, _cancelables)
                .valueOrDefault(InternetStatus.disconnected);

        if (connectionStatus == InternetStatus.disconnected) {
          return connectionStatus;
        }

        if (stabilityWindow <= Duration.zero) {
          return connectionStatus;
        }

        // Verify the connection holds for the full stability window.
        try {
          await networkMonitor.onStatusChange
              .where((s) => s == InternetStatus.disconnected)
              .first
              .timeout(stabilityWindow);

          // Stream emitted before timeout → network dropped during window.
          _logger.w(
            () =>
                '[_awaitNetworkAvailable] network dropped during '
                '${stabilityWindow.inSeconds}s stability window, retrying',
          );
          _session?.trace(TraceTag.awaitNetworkUnstable, {
            'stabilityWindowSeconds': stabilityWindow.inSeconds,
          });
        } on TimeoutException {
          // No drop detected within the window — network is stable.
          _logger.v(
            () =>
                '[_awaitNetworkAvailable] network stable for '
                '${stabilityWindow.inSeconds}s',
          );
          return InternetStatus.connected;
        } catch (_) {
          // Stream closed or unexpected error — treat as disconnected so the
          // reconnect loop exits rather than spinning on a dead stream.
          return InternetStatus.disconnected;
        }
      }
    } finally {
      networkMonitor.setIntervalAndResetTimer(previousCheckInterval);
    }
  }

  Future<Result<None>> _awaitIfNeeded() async {
    final state = this.state.value;
    final status = state.status;
    final settings = state.settings;

    Future<Result<None>>? futureResult;
    if (status is CallStatusOutgoing && !status.acceptedByCallee) {
      final timeout = settings.ring.autoCancelTimeout;
      _logger.d(() => '[awaitIfNeeded] outgoing timeout: $timeout');
      futureResult = _awaitOutgoingToBeAccepted(timeout);
    } else if (status is CallStatusIncoming && !status.acceptedByMe) {
      final timeout = settings.ring.autoRejectTimeout;
      _logger.d(() => '[awaitIfNeeded] incoming timeout: $timeout');
      futureResult = _awaitIncomingToBeAccepted(timeout);
    } else if (status is CallStatusJoining) {
      // TODO we don't need this case, since we no longer join from LobbyView
      _logger.d(() => '[awaitIfNeeded] joining to become joined');
      futureResult = _awaitCallToBeJoined();
    }

    if (futureResult != null) {
      _logger.v(() => '[awaitIfNeeded] return cancelable');

      final lifecycleFuture = _callLifecycleCompleter.future.then<Result<None>>(
        (_) {
          _logger.w(() => '[awaitIfNeeded] call was left');
          return Result.error('call was left');
        },
      );

      // Race the await future against the call lifecycle cancellable
      // to ensure we don't wait for the call status change if it was left
      return Future.any([
        futureResult,
        lifecycleFuture,
      ]).asCancelable().storeIn(_idAwait, _cancelables).value;
    }

    return const Result.success(none);
  }

  /// Leaves the call.
  ///
  /// - [reason]: optional reason for leaving the call
  Future<Result<None>> leave({DisconnectReason? reason}) async {
    _logger.i(() => '[leave] reason: $reason');

    final abortCode = switch (reason) {
      DisconnectReasonEnded() ||
      DisconnectReasonCallEnded() => ClientEventStandardCode.backendLeave,
      // Reconnection gave up — treat as a device-offline
      DisconnectReasonReconnectionFailed() =>
        ClientEventStandardCode.networkOffline,
      _ => ClientEventStandardCode.clientAborted,
    };
    _streamVideo.clientEventReporter
      ..abort(callCid, abortCode)
      ..unregisterCall(callCid);

    final ownsDisconnect = !_leaveCallTriggered;
    try {
      final didDisconnect = await _disconnect(
        sfuLeaveReason: _sfuLeaveReason(reason),
      );

      if (didDisconnect) {
        _stateManager.lifecycleCallDisconnected(reason: reason);
      }

      _logger.v(() => '[leave] finished');
      return const Result.success(none);
    } finally {
      if (ownsDisconnect) _finishDisconnect();
    }
  }

  /// Shared cleanup sequence for [leave] and [end].
  ///
  /// Sets [_leaveCallTriggered], completes [_callLifecycleCompleter], sends
  /// the SFU leave message, and runs [_clear]. Returns `true` when the
  /// cleanup actually ran; `false` if the call was already disconnected or
  /// another disconnect was already in flight. In the latter case it first
  /// waits for that disconnect to finish, so the caller never returns while
  /// the call is still publishing.
  ///
  /// The caller that found [_leaveCallTriggered] unset owns this disconnect
  /// and must call [_finishDisconnect] once it is done.
  Future<bool> _disconnect({required String sfuLeaveReason}) async {
    if (_leaveCallTriggered) {
      _logger.i(() => '[disconnect] waiting for the in-flight disconnect');
      await _disconnectCompleter?.future;
      return false;
    }

    _leaveCallTriggered = true;
    _disconnectCompleter = Completer<void>();

    // Complete the lifecycle completer to cancel ongoing operations awaiting
    // it (e.g. _startSession). This must run regardless of whether the
    // disconnect proceeds further so that nothing gets stuck waiting.
    if (!_callLifecycleCompleter.isCompleted) {
      _callLifecycleCompleter.complete();
    }

    if (state.value.status.isDisconnected) {
      _logger.d(() => '[disconnect] rejected (status is disconnected)');
      return false;
    }

    try {
      _session?.leave(reason: sfuLeaveReason);
    } finally {
      await _clear('disconnect');
    }

    return true;
  }

  /// Ends the disconnect started by [_disconnect] and releases any callers
  /// waiting on it.
  void _finishDisconnect() {
    _leaveCallTriggered = false;
    final completer = _disconnectCompleter;
    _disconnectCompleter = null;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  Future<void> _flushAndStopSfuStatsReporter() async {
    final reporter = _sfuStatsReporter;
    if (reporter == null) return;

    final status = state.value.status;
    if (status is CallStatusDisconnected) {
      _session?.trace(
        'call.leaveReason',
        _sfuLeaveReason(status.reason),
      );
    }

    await reporter.flush();
    reporter.stop();
    _sfuStatsReporter = null;
  }

  String _sfuLeaveReason(DisconnectReason? reason) {
    if (reason == null) return 'user is leaving the call';

    return switch (reason) {
      final DisconnectReasonRejected rejected =>
        'rejected: ${rejected.reason?.value ?? 'unspecified'}',
      final DisconnectReasonFailure failure => 'failure: ${failure.error}',
      final DisconnectReasonSfuError sfuError => 'sfu error: ${sfuError.error}',
      final DisconnectReasonCancelled cancelled =>
        'cancelled: ${cancelled.byUserId}',
      DisconnectReasonReplaced _ => 'replaced by another call',
      DisconnectReasonReconnectionFailed _ => 'reconnection failed',
      DisconnectReasonLastParticipantLeft _ => 'last participant left',
      DisconnectReasonCallEnded _ => 'call ended externally',
      DisconnectReasonEnded _ => 'call ended',
      DisconnectReasonTimeout _ => 'timeout',
      DisconnectReasonManuallyClosed _ => 'manually closed',
      DisconnectReasonBlocked _ => 'blocked',
      _ => 'user is leaving the call',
    };
  }

  Future<void> _clear(String src) async {
    _logger.d(() => '[clear] src: $src');

    for (final timer in [
      ..._reactionTimers.values,
      ..._captionsTimers.values,
    ]) {
      timer.cancel();
    }

    _videoModerationTimer?.cancel();
    _videoModerationTimer = null;

    for (final operation in _sfuStatsTimers) {
      await operation.cancel();
    }

    await _flushAndStopSfuStatsReporter();
    _subscriptions.cancelAll();
    _cancelables.cancelAll();
    // Awaited last, so a slow player does not keep the call active and block
    // joining it again.
    final hlsDisposed = _disposeHls();

    // These emit a state, and `_clear` can run from a listener of that state,
    // so they wait for that emit to finish and for the call to stop listening.
    _stateManager
      ..clearRingId()
      ..clearHlsPlayback();

    // The audio processor is owned by StreamVideo, not by an individual
    // Call, so stopping it on this call's teardown would silently drop noise
    // cancellation on any other still-active call that also wants it. Only
    // stop the global processor when no other active call is configured for
    if (_streamVideo.isAudioProcessorConfigured() &&
        state.value.settings.audio.noiseCancellation?.mode ==
            NoiseCancellationSettingsMode.autoOn) {
      final anotherCallWantsAutoOn = _streamVideo.state.activeCalls.value.any(
        (other) =>
            other.callCid != callCid &&
            other.state.value.status is! CallStatusDisconnected &&
            other.state.value.settings.audio.noiseCancellation?.mode ==
                NoiseCancellationSettingsMode.autoOn,
      );
      if (!anotherCallWantsAutoOn) {
        unawaited(
          stopAudioProcessing().catchError((Object e) {
            _logger.w(() => '[clear] stopAudioProcessing failed: $e');
            return const Result.success(none);
          }),
        );
      } else {
        _logger.d(
          () =>
              '[clear] keeping audio processor running '
              '(another active call has autoOn)',
        );
      }
    }

    _resetStereoPlayoutPreference();

    await _disposeSessions();

    final pcFactory = _pcFactory;
    _pcFactory = null;
    if (pcFactory != null) {
      unawaited(
        pcFactory.dispose().catchError((Object e) {
          _logger.w(() => '[clear] pcFactory dispose failed: $e');
        }),
      );
    }

    await dynascaleManager.dispose();
    await clearE2EEManager();

    _streamVideo.clearCallAcceptedOnThisDevice(callCid, this);
    _streamVideo.releaseRingingCall(callCid, this);
    await _streamVideo.state.removeActiveCall(this);
    if (_streamVideo.state.outgoingCall.valueOrNull?.callCid == callCid) {
      await _streamVideo.state.setOutgoingCall(null);
    }

    if (identical(_streamVideo.state.incomingCall.valueOrNull, this)) {
      await _streamVideo.state.setIncomingCall(null);
    }

    await hlsDisposed;

    _logger.v(() => '[clear] completed');
  }

  Future<Result<None>> setLocalTrack(RtcLocalTrack track) async {
    return _setLocalTrack(track);
  }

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

  Future<void> _applyCallSettingsToConnectOptions(CallSettings settings) async {
    final mediaDevicesResult = await _rtcMediaDeviceNotifier
        .enumerateDevicesFor(
          DeviceEnumerationTrigger.callSettings,
        );

    final mediaDevices = mediaDevicesResult.fold(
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
        _audioConfigurationPolicy.defaultsToSpeaker ||
        settings.video.cameraDefaultOn ||
        settings.audio.speakerDefaultOn ||
        settings.audio.defaultDevice ==
            AudioSettingsRequestDefaultDeviceEnum.speaker;

    // Determine default audio output with priority:
    // 1. External device (if available)
    var defaultAudioOutput = audioOutputs.firstWhereOrNull(
      (device) => device.isExternal,
    );

    if (defaultAudioOutput == null) {
      bool isSpeaker(RtcMediaDevice device) => device.id.equalsIgnoreCase(
        AudioSettingsRequestDefaultDeviceEnum.speaker.value,
      );

      // 2. Speaker (if settings indicate it should be used)
      if (speakerOnWithSettingsPriority) {
        defaultAudioOutput = audioOutputs.firstWhereOrNull(isSpeaker);
      }

      // 3. First non-speaker device. Also when the speaker should be used
      // but there is none: only iOS and Android list one, so web and desktop
      // fall back to their first output.
      defaultAudioOutput ??= audioOutputs.firstWhereOrNull(
        (device) => !isSpeaker(device),
      );
    }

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
      cameraFacingMode:
          settings.video.cameraFacing ==
              VideoSettingsRequestCameraFacingEnum.front
          ? FacingMode.user
          : FacingMode.environment,
      speakerDefaultOn:
          !defaultAudioOutputIsExternal && speakerOnWithSettingsPriority,
      targetResolution: settings.video.targetResolution,
      screenShareTargetResolution: settings.screenShare.targetResolution,
    );
  }

  Future<void> _applyConnectOptions() async {
    _logger.d(() => '[applyConnectOptions] connectOptions: $_connectOptions');

    void report(String option, Result<None> result) {
      if (result is Failure) {
        _logger.e(
          () =>
              '[applyConnectOptions] $option not applied: '
              '${result.error.message}',
        );
      }
    }

    report(
      'camera',
      await _applyCameraOption(
        _connectOptions.camera,
        _connectOptions.cameraFacingMode,
        _connectOptions.targetResolution,
        _connectOptions.videoInputDevice?.id,
      ),
    );

    report(
      'microphone',
      await _applyMicrophoneOption(_connectOptions.microphone),
    );
    report(
      'screenShare',
      await _applyScreenShareOption(
        _connectOptions.screenShare,
        _connectOptions.screenShareTargetResolution,
      ),
    );

    if (_connectOptions.audioInputDevice != null) {
      await setAudioInputDevice(_connectOptions.audioInputDevice!);
    }

    if (_connectOptions.audioOutputDevice != null) {
      await setAudioOutputDevice(_connectOptions.audioOutputDevice!);
    } else if (CurrentPlatform.isIos) {
      // Under a policy that defaults to the speaker, keeps the loudspeaker
      // as the built-in output while headphones are connected, so
      // disconnecting them does not fall back to the earpiece.
      final policy = _audioConfigurationPolicy;
      final rtcManager = _session?.rtcManager;
      report(
        'appleAudioConfiguration',
        rtcManager == null
            ? Result.error('no RTC manager')
            : await rtcManager.setAppleAudioConfiguration(
                speakerOn: resolveAppleSpeakerOn(
                  policy: policy,
                  speakerRequested: _connectOptions.speakerDefaultOn,
                ),
                policy: policy,
              ),
      );
    }

    _logger.v(() => '[applyConnectOptions] finished');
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

      return setCameraEnabled(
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
      return setMicrophoneEnabled(enabled: true, constraints: constraints);
    }

    return const Result.success(none);
  }

  Future<Result<None>> _applyScreenShareOption(
    TrackOption screenShareOption,
    StreamTargetResolution? targetResolution,
  ) async {
    if (screenShareOption is TrackProvided) {
      return _setLocalTrack(screenShareOption.track);
    } else if (screenShareOption is TrackEnabled) {
      final constraints =
          screenShareOption.constraints is ScreenShareConstraints
          ? screenShareOption.constraints as ScreenShareConstraints?
          : null;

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

  Future<Result<None>> _setLocalTrack(RtcLocalTrack track) async {
    _logger.d(() => '[setLocalTrack] localTrack: $track');
    final session = _session;
    if (session == null) {
      _logger.w(() => '[setLocalTrack] rejected (session is null);');
      return Result.error('no call session');
    }
    final result = await session.setLocalTrack(track);
    _logger.v(() => '[setLocalTrack] completed: $result');
    if (result.isSuccess) {
      final mediaConstraints = track.mediaConstraints;
      if (mediaConstraints is AudioConstraints) {
        _logger.v(() => '[setLocalTrack]: setMicrophoneEnabled true');
        await setMicrophoneEnabled(
          enabled: track.mediaTrack.enabled,
          constraints: mediaConstraints,
        );
      } else if (mediaConstraints is CameraConstraints) {
        _logger.v(() => '[setLocalTrack]: setCameraEnabled true');
        await setCameraEnabled(
          enabled: track.mediaTrack.enabled,
          constraints: mediaConstraints,
        );
      } else if (mediaConstraints is ScreenShareConstraints) {
        _logger.v(() => '[setLocalTrack] setScreenShareEnabled true');
        await setScreenShareEnabled(
          enabled: track.mediaTrack.enabled,
          constraints: mediaConstraints,
        );
      } else {
        streamLog.e(
          _tag,
          () => '[_setLocalTrack] failed: $mediaConstraints',
        );
      }
    }
    return result;
  }

  Future<Result<None>> _awaitIncomingToBeAccepted(Duration timeLimit) async {
    return state
        .firstWhere(
          (state) {
            final status = state.status;
            return status is CallStatusIncoming && status.acceptedByMe;
          },
          timeLimit: timeLimit,
        )
        .then((value) {
          _logger.i(() => '[awaitIncomingToBeAccepted] completed');
          return const Result.success(none);
        })
        .onError((e, stk) {
          _logger.e(() => '[awaitIncomingToBeAccepted] failed: $e');
          return Result.failure(VideoErrors.compose(e, stk));
        });
  }

  Future<Result<None>> _awaitOutgoingToBeAccepted(Duration timeLimit) async {
    return state
        .firstWhere(
          (state) {
            final status = state.status;
            return status is CallStatusOutgoing && status.acceptedByCallee;
          },
          timeLimit: timeLimit,
        )
        .then((value) {
          _logger.i(() => '[awaitOutgoingToBeAccepted] completed');
          return const Result.success(none);
        })
        .onError((e, stk) {
          _logger.e(() => '[awaitOutgoingToBeAccepted] failed: $e');
          return Result.failure(VideoErrors.compose(e, stk));
        });
  }

  Future<Result<None>> _awaitCallToBeJoined() async {
    return state
        .firstWhere(
          (state) {
            return state.status is CallStatusJoined;
          },
          timeLimit: const Duration(seconds: 60),
        )
        .then((value) {
          _logger.d(() => '[awaitCallToBeJoined] completed');
          return const Result.success(none);
        })
        .onError((e, stk) {
          _logger.e(() => '[awaitCallToBeJoined] failed: $e');
          return Result.failure(VideoErrors.compose(e, stk));
        });
  }

  void _handleClosedCaptionEvent(StreamCallClosedCaptionsEvent event) {
    _callClosedCaptionsLock.synchronized(() {
      _logger.v(() => '[handleClosedCaptionEvent] event: $event');

      String keyFor(StreamClosedCaption caption) {
        return '${caption.speakerId}_${caption.startTime}';
      }

      final queue = _closedCaptions.value;
      final currentCaption = StreamClosedCaption.fromEvent(event);
      final currentKey = keyFor(currentCaption);

      // Ignore duplicates from backend
      if (queue.any((caption) => keyFor(caption) == currentKey)) {
        return;
      }

      final newQueue = [...queue, currentCaption];

      final visibilityDurationMs = _stateManager
          .callState
          .preferences
          .closedCaptionsVisibilityDurationMs;
      final visibileCaptions =
          _stateManager.callState.preferences.closedCaptionsVisibleCaptions;

      try {
        // schedule the removal of the closed caption after the retention time
        if (visibilityDurationMs > 0) {
          final timer = Timer(Duration(milliseconds: visibilityDurationMs), () {
            _removeExpiredCaption(keyFor, currentCaption);
            _captionsTimers.remove(currentKey);
          });

          _captionsTimers[currentKey] = timer;

          // cancel the cleanup tasks for the closed captions that are no longer in the queue
          if (newQueue.length > visibileCaptions) {
            for (var i = 0; i < newQueue.length - visibileCaptions; i++) {
              final key = keyFor(newQueue[i]);
              final timer = _captionsTimers[key];

              timer?.cancel();
              _captionsTimers.remove(key);
            }
          }

          _closedCaptions.value = newQueue.length > visibileCaptions
              ? newQueue.sublist(newQueue.length - visibileCaptions)
              : newQueue;
        }
      } catch (error) {
        _logger.e(() => '[handleClosedCaptionEvent] failed: $error');
      }
    });
  }

  Future<void> _removeExpiredCaption(
    String Function(StreamClosedCaption) keyFor,
    StreamClosedCaption caption,
  ) async {
    return _callClosedCaptionsLock.synchronized(() {
      _closedCaptions.value = _closedCaptions.value.where((c) {
        return keyFor(c) != keyFor(caption);
      }).toList();
    });
  }

  /// Adds members to the current call.
  Future<Result<None>> addMembers(List<UserInfo> users) {
    return _coordinatorClient.addMembers(
      callCid: callCid,
      members: users.map((user) {
        return MemberRequest(userId: user.id, role: user.role);
      }).toList(),
    );
  }

  /// Removes members from the current call.
  Future<Result<None>> removeMembers(List<String> userIds) {
    return _coordinatorClient.removeMembers(
      callCid: callCid,
      removeIds: userIds,
    );
  }

  Future<Result<None>> updateCallMembers({
    List<UserInfo> updateMembers = const [],
    List<String> removeIds = const [],
  }) {
    return _coordinatorClient.updateCallMembers(
      callCid: callCid,
      updateMembers: updateMembers.map((user) {
        return MemberRequest(userId: user.id, role: user.role);
      }).toList(),
      removeIds: removeIds,
    );
  }

  Future<Result<T>> _performGetOperation<T>({
    required bool watch,
    required Future<Result<T>> Function() coordinatorCall,
    required CallMetadata Function(T data) onSuccess,
  }) async {
    if (watch) {
      _observeEvents();
      _streamVideo.state.setWatchedCall(this);
    }

    final response = await coordinatorCall();

    return response.fold(
      success: (success) async {
        _logger.v(() => '[performGetOperation] success: $success');

        final callMetadata = onSuccess(success.data);
        unawaited(
          _applyCallSettingsToConnectOptions(
            callMetadata.settings,
          ).catchError(
            (dynamic error, StackTrace stackTrace) {
              _logger.e(
                () =>
                    '[performGetOperation] failed to apply call settings: $error, stackTrace: $stackTrace',
              );
            },
          ),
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
        );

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
      await _streamVideo.state.setOutgoingCall(this);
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
        _stateManager
          ..updateFromCallCreatedData(
            data.data,
            ringing: ringing,
            callConnectOptions: connectOptions,
          )
          ..updateRingId(data.ringId);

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
  }) async {
    final result = await _coordinatorClient.ringCall(
      callCid: callCid,
      membersIds: userIds,
      video: video,
    );
    if (result case Success(:final data)) {
      _stateManager.updateRingId(data.ringId);
      return Result.success(data.membersIds);
    }
    return result as Failure;
  }

  /// Returns true if the current user has the [CallPermission] supplied.
  bool hasPermission(CallPermission permission) {
    return _permissionsManager.hasPermission(permission);
  }

  Future<Result<None>> requestPermissions(List<CallPermission> permissions) {
    return _permissionsManager.request(permissions);
  }

  Future<Result<None>> grantPermissions({
    required String userId,
    List<CallPermission> permissions = const [],
  }) {
    return _permissionsManager.grant(userId: userId, permissions: permissions);
  }

  Future<Result<None>> revokePermissions({
    required String userId,
    List<CallPermission> permissions = const [],
  }) {
    return _permissionsManager.revoke(userId: userId, permissions: permissions);
  }

  Future<Result<None>> blockUser(String userId) {
    return _permissionsManager.blockUser(userId);
  }

  Future<Result<None>> unblockUser(String userId) {
    return _permissionsManager.unblockUser(userId);
  }

  /// Kicks a user from the call.
  /// Set [block] to true to also block the user from rejoining.
  Future<Result<None>> kickUser(
    String userId, {
    bool block = false,
  }) {
    return _permissionsManager.kickUser(userId, block: block);
  }

  Future<Result<None>> startRecording({
    RecordingType recordingType = RecordingType.composite,
    String? recordingExternalStorage,
  }) async {
    final result = await _permissionsManager.startRecording(
      recordingType: recordingType,
      recordingExternalStorage: recordingExternalStorage,
    );

    if (result.isSuccess) {
      _stateManager.setCallRecording(isRecording: true);
    }

    return result;
  }

  Future<Result<List<CallRecording>>> listRecordings() async {
    return _permissionsManager.listRecordings();
  }

  Future<Result<None>> stopRecording({
    RecordingType recordingType = RecordingType.composite,
  }) async {
    final result = await _permissionsManager.stopRecording(
      recordingType: recordingType,
    );

    if (result.isSuccess) {
      _stateManager.setCallRecording(isRecording: false);
    }

    return result;
  }

  /// Starts transcription for the call.
  /// If [enableClosedCaptions] Enable closed captions along with transcriptions
  /// [language] The spoken language in the call, if not provided the language defined in the transcription settings will be used
  /// [transcriptionExternalStorage] Store transcriptions in this external storage
  Future<Result<None>> startTranscription({
    bool? enableClosedCaptions,
    TranscriptionSettingsLanguage? language,
    String? transcriptionExternalStorage,
  }) async {
    final result = await _permissionsManager.startTranscription(
      enableClosedCaptions: enableClosedCaptions,
      language: language,
      transcriptionExternalStorage: transcriptionExternalStorage,
    );

    if (result.isSuccess) {
      _stateManager.setCallTranscribing(isTranscribing: true);
    }

    return result;
  }

  Future<Result<List<CallTranscription>>> listTranscriptions() async {
    return _permissionsManager.listTranscriptions();
  }

  Future<Result<None>> stopTranscription() async {
    final result = await _permissionsManager.stopTranscription();

    if (result.isSuccess) {
      _stateManager.setCallTranscribing(isTranscribing: false);
    }

    return result;
  }

  /// Starts close captions for the call.
  /// If [enableTranscription] is set to `true`, it will also enable transcription.
  /// [language] The spoken language in the call, if not provided the language defined in the transcription settings will be used
  /// [transcriptionExternalStorage] Which external storage to use for transcriptions (only applicable if enable_transcription is true)
  Future<Result<None>> startClosedCaptions({
    bool? enableTranscription,
    TranscriptionSettingsLanguage? language,
    String? transcriptionExternalStorage,
  }) async {
    final result = await _permissionsManager.startClosedCaptions(
      enableTranscription: enableTranscription,
      language: language,
      transcriptionExternalStorage: transcriptionExternalStorage,
    );

    if (result.isSuccess) {
      _stateManager.setCallClosedCaptioning(isCaptioning: true);
    }

    return result;
  }

  /// Stops close captions for the call.
  Future<Result<None>> stopClosedCaptions() async {
    final result = await _permissionsManager.stopClosedCaptions();

    if (result.isSuccess) {
      _stateManager.setCallClosedCaptioning(isCaptioning: false);
    }

    return result;
  }

  /// Starts audio processing for the call.
  Future<Result<None>> startAudioProcessing({
    bool requireAdvancedAudioProcessingSupport = false,
  }) async {
    if (!_streamVideo.isAudioProcessorConfigured()) {
      _logger.w(() => '[startAudioProcessing] rejected (not configured)');
      return Result.error('Cannot start audio processing (not configured)');
    }

    if (!_permissionsManager.hasPermission(
      CallPermission.enableNoiseCancellation,
    )) {
      _logger.w(() => '[startAudioProcessing] rejected (no permission)');
      return Result.error('Cannot start audio processing (no permission)');
    }

    if (requireAdvancedAudioProcessingSupport) {
      final supportResult = await _streamVideo
          .deviceSupportsAdvancedAudioProcessing();

      if (supportResult.isFailure) {
        return Result.error(
          'Cannot start audio processing (faild to check advanced audio processing support)',
        );
      } else {
        if (!(supportResult.getDataOrNull() ?? false)) {
          return const Result.failure(
            VideoError(
              message:
                  'Cannot start audio processing (device does not support required advanced audio processing)',
            ),
          );
        }
      }
    }

    final result = await _streamVideo.setAudioProcessingEnabled(true);

    if (result.isSuccess) {
      await _session?.notifyNoiseCancellationStarted();
      _stateManager.setCallAudioProcessing(isAudioProcessing: true);
    }

    return result;
  }

  /// Stops audio processing for the call.
  Future<Result<None>> stopAudioProcessing() async {
    if (!_streamVideo.isAudioProcessorConfigured()) {
      _logger.w(() => '[stopAudioProcessing] rejected (not configured)');
      return Result.error('Cannot stop audio processing (not configured)');
    }

    final result = await _streamVideo.setAudioProcessingEnabled(false);

    if (result.isSuccess) {
      await _session?.notifyNoiseCancellationStopped();
      _stateManager.setCallAudioProcessing(isAudioProcessing: false);
    }

    return result;
  }

  /// Starts the broadcasting of the call.
  Future<Result<String?>> startHLS() async {
    final result = await _permissionsManager.startBroadcasting();

    if (result.isSuccess) {
      _stateManager.setCallBroadcasting(
        isBroadcasting: true,
        hlsPlaylistUrl: result.getDataOrNull(),
      );
    }
    return result;
  }

  /// Stops the broadcasting of the call.
  Future<Result<None>> stopHLS() async {
    final result = await _permissionsManager.stopBroadcasting();

    if (result.isSuccess) {
      _stateManager.setCallBroadcasting(isBroadcasting: false);
    }

    return result;
  }

  /// Starts RTMP broadcasts for the call to the provided [broadcasts]
  /// destinations.
  Future<Result<None>> startRtmpBroadcasts({
    required List<StreamRtmpBroadcastRequest> broadcasts,
  }) {
    return _coordinatorClient.startRtmpBroadcasts(
      state.value.callCid,
      broadcasts: broadcasts,
    );
  }

  /// Stops a single RTMP broadcast identified by [name].
  Future<Result<None>> stopRtmpBroadcast({required String name}) {
    return _coordinatorClient.stopRtmpBroadcast(
      state.value.callCid,
      name: name,
    );
  }

  /// Stops all RTMP broadcasts for this call.
  Future<Result<None>> stopAllRtmpBroadcasts() {
    return _coordinatorClient.stopAllRtmpBroadcasts(
      state.value.callCid,
    );
  }

  /// Allows for the muting of a or group of users as indicated by [userIds].
  /// By default the function will mute the audio tracks of the user but this
  /// can be override by passing a [track] to the function.
  ///
  /// Note: The user calling this function must have permission to perform the
  /// action else it will result in an error.
  Future<Result<None>> muteUsers({
    required List<String> userIds,
    TrackType track = TrackType.audio,
  }) {
    return _permissionsManager.muteUsers(userIds: userIds, track: track);
  }

  /// Allows for the muting of the current user.
  ///
  /// By default the function will mute the audio tracks of the user but this
  /// can be override by passing a [track] to the function.
  Future<Result<None>> muteSelf({TrackType track = TrackType.audio}) {
    return _permissionsManager.muteSelf(track: track);
  }

  /// Allows for the muting of all users except current user calling the function.
  ///
  /// By default the function will mute the audio tracks of the user but this
  /// can be override by passing a [track] to the function.
  ///
  /// Note: The user calling this function must have permission to perform the
  /// action else it will result in an error.
  Future<Result<None>> muteOthers({TrackType track = TrackType.audio}) {
    return _permissionsManager.muteOthers(track: track);
  }

  /// Allows for the muting of all users on a call including the current user
  /// calling the function.
  ///
  /// By default the function will mute all the tracks (audio and video) of the users but this
  /// can be override by passing a [track] to the function.
  ///
  /// Note: The user calling this function must have permission to perform the
  /// action else it will result in an error.
  Future<Result<None>> muteAllUsers({TrackType track = TrackType.all}) {
    return _permissionsManager.muteAllUsers(track: track);
  }

  Future<Result<None>> setCameraPosition(CameraPosition cameraPosition) async {
    final result =
        await _session?.setCameraPosition(cameraPosition) ??
        Result.error('Session is null');

    if (result.isSuccess) {
      _stateManager.participantUpdateCameraPosition(
        cameraPosition: cameraPosition,
      );
    }

    return result;
  }

  Future<Result<None>> flipCamera() async {
    final result =
        await _session?.flipCamera() ?? Result.error('Session is null');

    await result.fold(
      success: (success) async {
        final mediaDevicesResult = await _rtcMediaDeviceNotifier
            .enumerateDevicesFor(DeviceEnumerationTrigger.flipCamera);

        final mediaDevices = mediaDevicesResult.fold(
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
          final result = await rtc.Helper.enableIOSMultitaskingCameraAccess(
            enabled,
          );
          return Result.success(result);
        } catch (error, stackTrace) {
          _logger.e(() => 'Failed to set multitasking camera access: $error');
          return Result.error(
            'Failed to set multitasking camera access',
            stackTrace,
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

    final localTrackIdPrefix = state.value.localParticipant?.trackIdPrefix;

    if (localTrackIdPrefix == null) {
      _logger.w(() => '[setZoom] local participant not found');
      return Result.error('Local participant not found');
    }
    final localTrack = _session?.getTrack(
      localTrackIdPrefix,
      SfuTrackType.video,
    );

    if (localTrack == null) {
      _logger.w(() => '[setZoom] local track not found');
      return Result.error('Local track not found');
    }

    try {
      await rtc.Helper.setZoom(localTrack.mediaTrack, zoomLevel);
      return const Result.success(none);
    } catch (error, stackTrace) {
      _logger.e(() => '[setZoom] Failed to set zoom: $error');
      return Result.error('Failed to set zoom', stackTrace);
    }
  }

  Future<Result<None>> focus({Point<double>? focusPoint}) async {
    _logger.d(() => '[focus] focusPoint: $focusPoint');

    final localTrackIdPrefix = state.value.localParticipant?.trackIdPrefix;

    if (localTrackIdPrefix == null) {
      _logger.w(() => '[focus] local participant not found');
      return Result.error('Local participant not found');
    }

    final localTrack = _session?.getTrack(
      localTrackIdPrefix,
      SfuTrackType.video,
    );
    if (localTrack == null) {
      _logger.w(() => '[focus] local track not found');
      return Result.error('Local track not found');
    }

    try {
      await Helper.setFocusPoint(localTrack.mediaTrack, focusPoint);
      await Helper.setExposurePoint(localTrack.mediaTrack, focusPoint);
    } catch (error, stackTrace) {
      _logger.e(() => '[focus] Failed to set focus: $error');
      return Result.error('Failed to set focus', stackTrace);
    }

    return const Result.success(none);
  }

  Future<Result<None>> setVideoInputDevice(RtcMediaDevice device) async {
    final result =
        await _session?.setVideoInputDevice(device) ??
        Result.error('Session is null');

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

  Future<Result<None>> setCameraEnabled({
    required bool enabled,
    CameraConstraints? constraints,
  }) async {
    if (enabled &&
        state.value.isVideoModerated &&
        state.value.preferences.videoModerationConfig.muteVideo) {
      _logger.w(() => '[setCameraEnabled] blocked by video moderation');
      return Result.error('Blocked by video moderation');
    }
    if (enabled && !hasPermission(CallPermission.sendVideo)) {
      return Result.error('Missing permission to send video');
    }
    final result =
        await _session?.setCameraEnabled(enabled, constraints: constraints) ??
        Result.error('Session is null');

    if (result.isSuccess) {
      _sfuStatsTimers.add(
        Future<void>.delayed(const Duration(seconds: 3)).then((_) {
          if (result.getDataOrNull()!.mediaTrack.enabled) {
            _sfuStatsReporter?.sendSfuStats();
          }
        }).asCancelable(),
      );

      var multitaskingEnabled = state.value.iOSMultitaskingCameraAccessEnabled;
      if (enabled && !multitaskingEnabled) {
        // Set multitasking camera access for iOS
        final multitaskingResult = await setMultitaskingCameraAccessEnabled(
          enabled && !_streamVideo.options.muteVideoWhenInBackground,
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

  /// Changes the camera capture target resolution during an active call.
  Future<Result<None>> setCameraTargetResolution(
    StreamTargetResolution targetResolution,
  ) async {
    connectOptions = _connectOptions.copyWith(
      targetResolution: targetResolution,
    );

    if (_session?.rtcManager == null) {
      return const Result.success(none);
    }

    final params = targetResolution.toVideoParams();
    final result = await _session!.rtcManager!.setCameraVideoParameters(
      params: params,
    );

    if (result.isSuccess) {
      return const Result.success(none);
    } else {
      return result.map((_) => none);
    }
  }

  /// Enables or disables the microphone for this call.
  ///
  /// [stopTrackOnMute] controls whether muting disables and stops (default: `true`)
  /// or keeps the audio track alive but silent (`false`). On iOS/macOS, `false` keeps
  /// muted-talker detection active but leaves the mic indicator on. When null, keeps default behavior.
  Future<Result<None>> setMicrophoneEnabled({
    required bool enabled,
    AudioConstraints? constraints,
    bool? stopTrackOnMute,
  }) async {
    if (enabled &&
        state.value.isVideoModerated &&
        state.value.preferences.videoModerationConfig.muteAudio) {
      _logger.w(() => '[setMicrophoneEnabled] blocked by video moderation');
      return Result.error('Blocked by video moderation');
    }
    if (enabled && !hasPermission(CallPermission.sendAudio)) {
      return Result.error('Missing permission to send audio');
    }

    final result =
        await _session?.setMicrophoneEnabled(
          enabled,
          constraints: constraints,
          stopTrackOnMute: stopTrackOnMute,
        ) ??
        Result.error('Session is null');

    if (result.isSuccess) {
      // Make sure the audio input device is set
      if (enabled && _connectOptions.audioInputDevice != null) {
        await setAudioInputDevice(_connectOptions.audioInputDevice!);
      }

      _sfuStatsTimers.add(
        Future<void>.delayed(const Duration(seconds: 3)).then((_) {
          if (result.getDataOrNull()!.mediaTrack.enabled) {
            _sfuStatsReporter?.sendSfuStats();
          }
        }).asCancelable(),
      );

      await _streamVideo.pushNotificationManager?.setCallMutedByCid(
        callCid.value,
        !enabled,
      );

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
    final nativeFactory = await _session?.rtcManager?.pcFactory
        .ensureNativeFactory();

    if (nativeFactory != null) {
      return nativeFactory.requestCapturePermission();
    }

    return Helper.requestCapturePermission();
  }

  Future<Result<None>> setScreenShareEnabled({
    required bool enabled,
    ScreenShareConstraints? constraints,
  }) async {
    // Checks to ensure the user can share their screen.
    final canShare = hasPermission(CallPermission.screenshare);
    if (enabled && !canShare) {
      return Result.error('Missing permission to share screen for the user');
    }

    final updatedConstraints = (constraints ?? const ScreenShareConstraints())
        .copyWith(
          params:
              constraints?.params ??
              _connectOptions.screenShareTargetResolution?.toVideoParams(
                defaultBitrate: RtcVideoParametersPresets.k1080pBitrate,
              ),
        );

    final result =
        await _session?.setScreenShareEnabled(
          enabled,
          constraints: updatedConstraints,
        ) ??
        Result.error('Call session is null, cannot start screen share');

    // In case of iOS Broadcast Extension, we don't update the state here
    // We listen to the ScreenShareStarted event instead
    if (CurrentPlatform.isIos &&
        constraints is ScreenShareConstraints &&
        constraints.useiOSBroadcastExtension) {
      return result.map((_) => none);
    }

    if (result.isSuccess) {
      _stateManager.participantSetScreenShareEnabled(
        enabled: enabled,
      );

      _connectOptions = _connectOptions.copyWith(
        screenShare: enabled
            ? TrackOption.enabled(constraints: updatedConstraints)
            : TrackOption.disabled(),
      );

      if (enabled) {
        // [web only] Automatically stop screen share when the track ends
        result.getDataOrNull()?.mediaTrack.onEnded = () {
          setScreenShareEnabled(enabled: false);
        };
      }
    }

    return result.map((_) => none);
  }

  Future<Result<None>> setAudioInputDevice(RtcMediaDevice device) async {
    final result =
        await _session?.setAudioInputDevice(device) ??
        Result.error('Session is null');

    _connectOptions = _connectOptions.copyWith(audioInputDevice: device);

    if (result.isSuccess) {
      _stateManager.participantSetAudioInputDevice(device: device);
      return const Result.success(none);
    } else {
      if (result.getErrorOrNull() case VideoErrorWithCause(
        cause: TrackMissingException(),
      )) {
        // If the track is null, it most probably means that the user
        // joined the call muted and the audio track was not created.
        // We will set the audio input device when the user unmutes.
        return const Result.success(none);
      } else {
        return result;
      }
    }
  }

  /// Sets the audio output device for the call.
  /// - [device]: The audio output device to set.
  /// Returns a [Result] indicating the success or failure of the operation.
  ///
  /// On web platforms, this method may return an error if the browser does not support
  /// setting audio output devices programmatically.
  Future<Result<None>> setAudioOutputDevice(RtcMediaDevice device) async {
    final result =
        await _session?.setAudioOutputDevice(device) ??
        Result.error('Session is null');

    if (result.isSuccess) {
      _connectOptions = connectOptions.copyWith(audioOutputDevice: device);

      _stateManager.participantSetAudioOutputDevice(device: device);
      _stateManager.audioOutputSelectedByUser = true;
    }

    return result;
  }

  /// Sets the audio bitrate profile used to publish the microphone.
  ///
  /// [SfuAudioBitrateProfile.musicHighQuality] turns voice processing and
  /// noise cancellation off; leaving it turns noise cancellation back on only
  /// if it was on before.
  ///
  /// The profiles other than [SfuAudioBitrateProfile.voiceStandard] require
  /// HiFi audio to be enabled for the call. Going back to
  /// [SfuAudioBitrateProfile.voiceStandard] is always allowed.
  Result<None> setAudioBitrateProfile(SfuAudioBitrateProfile profile) {
    if (profile != SfuAudioBitrateProfile.voiceStandard &&
        !state.value.settings.audio.hifiAudioEnabled) {
      return Result.error('High Fidelity audio is not enabled for this call');
    }

    _applyNoiseCancellationForProfile(profile);
    _stateManager.setAudioBitrateProfile(profile);
    unawaited(_applyStereoPlayoutPreference());

    _session?.rtcManager?.changeDefaultAudioConstraints(
      AudioConstraints.forBitrateProfile(profile),
    );

    return const Result.success(none);
  }

  /// Turns noise cancellation off when entering music, and back to what it
  /// was before when leaving it. A call that never entered music keeps
  /// whatever the app or the user chose.
  void _applyNoiseCancellationForProfile(SfuAudioBitrateProfile profile) {
    if (!_streamVideo.isAudioProcessorConfigured()) return;

    if (profile == SfuAudioBitrateProfile.musicHighQuality) {
      _audioProcessingBeforeMusic ??= state.value.isAudioProcessing;
      unawaited(stopAudioProcessing());
      return;
    }

    final restore = _audioProcessingBeforeMusic;
    final restoreIsAutoOn = _audioProcessingRestoreIsAutoOn;
    _audioProcessingBeforeMusic = null;
    _audioProcessingRestoreIsAutoOn = false;
    if (restore ?? false) {
      unawaited(
        startAudioProcessing(
          requireAdvancedAudioProcessingSupport: restoreIsAutoOn,
        ),
      );
    }
  }

  bool checkIfAudioOutputChangeSupported() {
    return rtc_audio.checkIfAudioOutputChangeSupported();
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

  /// Pins/unpins the given session to the top of the participants list.
  /// The change is done locally and won't affect other participants.
  void setParticipantPinnedLocally({
    required String sessionId,
    required String userId,
    required bool pinned,
  }) {
    _stateManager.setParticipantPinned(
      sessionId: sessionId,
      userId: userId,
      pinned: pinned,
    );
  }

  /// Pins/unpins the given session to the top of the participants list for everyone in the call.
  /// This method requires current user to have the `pin-for-everyone` capability.
  Future<Result<None>> setParticipantPinnedForEveryone({
    required String sessionId,
    required String userId,
    required bool pinned,
  }) async {
    return pinned
        ? _permissionsManager.pinForEveryone(
            userId: userId,
            sessionId: sessionId,
          )
        : _permissionsManager.unpinForEveryone(
            userId: userId,
            sessionId: sessionId,
          );
  }

  /// Starts the livestreaming of the call.
  Future<Result<CallMetadata>> goLive({
    bool? startHls,
    bool? startRecording,
    bool? startCompositeRecording,
    bool? startIndividualRecording,
    bool? startRawRecording,
    bool? startTranscription,
    bool? startClosedCaption,
    String? recordingStorageName,
    String? transcriptionStorageName,
  }) async {
    final result = await _coordinatorClient.goLive(
      callCid: callCid,
      startHls: startHls,
      startRecording: startRecording,
      startCompositeRecording: startCompositeRecording,
      startIndividualRecording: startIndividualRecording,
      startRawRecording: startRawRecording,
      startTranscription: startTranscription,
      startClosedCaption: startClosedCaption,
      recordingStorageName: recordingStorageName,
      transcriptionStorageName: transcriptionStorageName,
    );

    if (result.isSuccess) {
      _stateManager.setCallLive(isLive: true);
    }

    return result;
  }

  /// Stops the livestreaming of the call.
  Future<Result<CallMetadata>> stopLive({
    bool? continueClosedCaption,
    bool? continueCompositeRecording,
    bool? continueHls,
    bool? continueIndividualRecording,
    bool? continueRawRecording,
    bool? continueRecording,
    bool? continueRtmpBroadcasts,
    bool? continueTranscription,
  }) async {
    final result = await _coordinatorClient.stopLive(
      callCid,
      continueClosedCaption: continueClosedCaption,
      continueCompositeRecording: continueCompositeRecording,
      continueHls: continueHls,
      continueIndividualRecording: continueIndividualRecording,
      continueRawRecording: continueRawRecording,
      continueRecording: continueRecording,
      continueRtmpBroadcasts: continueRtmpBroadcasts,
      continueTranscription: continueTranscription,
    );

    if (result.isSuccess) {
      _stateManager.setCallLive(isLive: false);
    }

    return result;
  }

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

    final change = VisibilityChange(
      sessionId: sessionId,
      userId: userId,
      visibility: visibility,
    );
    if (trackType.isScreenShare) {
      _stateManager.participantUpdateScreenShareViewportVisibility(
        sessionId: sessionId,
        userId: userId,
        visibility: visibility,
      );
      return const Result.success(none);
    }

    final result =
        await _session?.updateViewportVisibility(change) ??
        Result.error('Session is null');

    if (result.isSuccess) {
      _stateManager.participantUpdateViewportVisibility(
        sessionId: sessionId,
        userId: userId,
        visibility: visibility,
      );
    }

    return result;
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

  Future<Result<QueriedMembers>> queryMembers({
    Map<String, Object> filterConditions = const {},
    String? next,
    String? prev,
    List<SortParamRequest> sorts = const [],
    int? limit,
  }) {
    return _permissionsManager.queryMembers(
      filterConditions: filterConditions,
      next: next,
      prev: prev,
      sorts: sorts,
      limit: limit,
    );
  }

  Future<Result<CallReaction>> sendReaction({
    required String reactionType,
    String? emojiCode,
    Map<String, Object> custom = const {},
  }) {
    return _permissionsManager.sendReaction(
      reactionType: reactionType,
      emojiCode: emojiCode,
      custom: custom,
    );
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

  Future<Result<None>> sendCustomEvent({
    required String eventType,
    Map<String, Object> custom = const {},
  }) {
    return _coordinatorClient.sendCustomEvent(
      callCid: callCid,
      eventType: eventType,
      custom: custom,
    );
  }

  /// Collects user feedback asynchronously.
  ///
  /// Parameters:
  /// - `[rating]`: Rating between 1 and 5 denoting the experience of the user in the call
  /// - `[reason]`: The reason/description for the rating
  /// - `[custom]`: Custom data
  Future<Result<None>> collectUserFeedback({
    required int rating,
    String? reason,
    Map<String, Object>? custom,
  }) {
    if (rating < 1 || rating > 5) {
      throw ArgumentError('Rating must be between 1 and 5');
    }

    if (_session?.sessionId == null) {
      throw ArgumentError(
        'Feedback can be submitted only in the context of a call session',
      );
    }

    return _coordinatorClient.collectUserFeedback(
      callId: id,
      callType: type.value,
      sessionId: _session!.sessionId,
      rating: rating,
      reason: reason,
      custom: custom,
      sdk: streamSdkName,
      sdkVersion: streamVideoVersion,
      userSessionId: _session!.sessionId,
    );
  }
}

CallStateNotifier _makeStateManager(
  StreamCallCid callCid,
  CoordinatorClient coordinatorClient,
  StateEmitter<User?> currentUser,
  CallPreferences callPreferences,
) {
  final currentUserId = currentUser.valueOrNull?.id ?? '';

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
    required StreamVideo streamVideo,
    required CallStateNotifier stateManager,
    required PermissionsManager permissionManager,
    required InternetConnection networkMonitor,
    required RetryPolicy retryPolicy,
    required SdpPolicy sdpPolicy,
    required RtcMediaDeviceNotifier rtcMediaDeviceNotifier,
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

  final VideoError error;
}

/// One call cid's claim on an [EncryptionManager], held weakly.
///
/// Both sides weak, so a claim never keeps either alive. [call] going null is
/// what makes a claim stale.
class _E2eeClaim {
  _E2eeClaim(Call call, EncryptionManager manager)
    : call = WeakReference(call),
      manager = WeakReference(manager);

  final WeakReference<Call> call;
  final WeakReference<EncryptionManager> manager;
}

/// What a coordinator join gave: an SFU to connect to, or an HLS grant.
sealed class _CoordinatorJoinResult {
  const _CoordinatorJoinResult();
}

/// The credentials of the SFU to connect to.
final class _SfuJoin extends _CoordinatorJoinResult {
  const _SfuJoin(this.credentials);

  final CallCredentials credentials;
}

/// The HLS playback the coordinator granted at join, with the call session
/// it was granted in.
final class _HlsGrant extends _CoordinatorJoinResult {
  const _HlsGrant({required this.playback, required this.callSession});

  final PlaybackResponse playback;
  final CallSessionData callSession;
}
