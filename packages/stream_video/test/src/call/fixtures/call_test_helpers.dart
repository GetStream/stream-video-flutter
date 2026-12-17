import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/protobuf/video/sfu/event/events.pb.dart'
    as sfu_events;
import 'package:stream_video/protobuf/video/sfu/signal_rpc/signal.pb.dart'
    as sfu_models;
import 'package:stream_video/src/call/call.dart';
import 'package:stream_video/src/call/permissions/permissions_manager.dart';
import 'package:stream_video/src/call/session/call_session_config.dart';
import 'package:stream_video/src/call/session/call_session_factory.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/src/call/stats/tracer.dart';
import 'package:stream_video/src/core/client_state.dart';
import 'package:stream_video/src/sfu/data/events/sfu_events.dart';
import 'package:stream_video/src/sfu/data/models/sfu_call_state.dart';
import 'package:stream_video/src/sfu/data/models/sfu_participant.dart';
import 'package:stream_video/src/webrtc/peer_connection_factory.dart';
import 'package:stream_video/src/webrtc/rtc_media_device/device_enumeration_trigger.dart';
import 'package:stream_video/src/webrtc/sdp/policy/sdp_policy.dart';
import 'package:stream_video/src/ws/ws.dart';
import 'package:stream_video/stream_video.dart';

import '../../../test_helpers.dart';
import 'data.dart';

void registerMockFallbackValues() {
  registerFallbackValue(DeviceEnumerationTrigger.explicit);
  registerFallbackValue(SampleCallData.defaultCid);
  registerFallbackValue(createStubCall());
  registerFallbackValue(SampleCallData.defaultCredentials);
  registerFallbackValue(CallStateNotifier(createTestCallState()));
  registerFallbackValue(
    DynascaleManager(stateManager: CallStateNotifier(createTestCallState())),
  );
  registerFallbackValue(InternetConnection());
  registerFallbackValue(
    const StatsOptions(enableRtcStats: false, reportingIntervalMs: 500),
  );
  registerFallbackValue(SfuReconnectionStrategy.fast);
  registerFallbackValue(SampleCallData.defaultMediaDevice);
  registerFallbackValue(MockCallHost());
  registerFallbackValue(sfu_events.ReconnectDetails());
  registerFallbackValue(sfu_models.SendStatsRequest());
  registerFallbackValue(StreamVideoCloseCode.disposeOldSocket);
  registerFallbackValue(
    StreamPeerConnectionFactory(callCid: SampleCallData.defaultCid),
  );
}

Call createStubCall({
  CoordinatorClient? coordinatorClient,
  CallHost? streamVideo,
  CallStateNotifier? stateManager,
  PermissionsManager? permissionManager,
  InternetConnection? networkMonitor,
  RetryPolicy? retryPolicy,
  SdpPolicy? sdpPolicy,
  RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
  CallCredentials? credentials,
  CallSessionFactory? sessionFactory,
}) {
  return BaseCallFactory.makeCall(
    coordinatorClient: coordinatorClient ?? MockCoordinatorClient(),
    streamVideo: streamVideo ?? MockCallHost(),
    stateManager: stateManager ?? createTestCallStateManager(),
    permissionManager: permissionManager ?? MockPermissionsManager(),
    networkMonitor: networkMonitor ?? MockInternetConnection(),
    retryPolicy: retryPolicy ?? MockRetryPolicy(),
    sdpPolicy: sdpPolicy ?? const SdpPolicy(),
    rtcMediaDeviceNotifier:
        rtcMediaDeviceNotifier ?? MockRtcMediaDeviceNotifier(),
    credentials: credentials ?? SampleCallData.defaultCredentials,
    sessionFactory: sessionFactory ?? MockSessionFactory(),
  );
}

/// How long the reconnect loop pauses between attempts in a fixture-built
/// client.
///
/// Production paces this by the monitor's own check interval, which is
/// seconds; tests drive the status stream themselves and only need it long
/// enough to tell a paced loop from a spinning one.
const testReconnectSettleDelay = Duration(milliseconds: 20);

Call createTestCall({
  CoordinatorClient? coordinatorClient,
  CallHost? streamVideo,
  CallStateNotifier? stateManager,
  PermissionsManager? permissionManager,
  InternetConnection? networkMonitor,
  RetryPolicy? retryPolicy,
  SdpPolicy? sdpPolicy,
  RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
  CallCredentials? credentials,
  CallSessionFactory? sessionFactory,
}) {
  return BaseCallFactory.makeCall(
    coordinatorClient: coordinatorClient ?? setupMockCoordinatorClient(),
    streamVideo: streamVideo ?? setupMockCallHost(),
    stateManager:
        stateManager ??
        CallStateNotifier(
          CallState(
            preferences: DefaultCallPreferences(),
            currentUserId: SampleCallData.defaultUserInfo.id,
            callCid: SampleCallData.defaultCid,
          ),
        ),
    permissionManager: permissionManager ?? MockPermissionsManager(),
    networkMonitor: networkMonitor ?? setupMockInternetConnection(),
    retryPolicy: retryPolicy ?? setupMockRetryPolicy(),
    sdpPolicy: sdpPolicy ?? const SdpPolicy(),
    rtcMediaDeviceNotifier:
        rtcMediaDeviceNotifier ?? setupMockRtcMediaDeviceNotifier(),
    credentials: credentials ?? SampleCallData.defaultCredentials,
    sessionFactory: sessionFactory ?? setupMockSessionFactory(),
  );
}

CallState createTestCallState({
  CallPreferences? preferences,
  StreamCallCid? callCid,
  String? currentUserId,
}) {
  return CallState(
    preferences: preferences ?? DefaultCallPreferences(),
    currentUserId: currentUserId ?? 'test',
    callCid: callCid ?? SampleCallData.defaultCid,
  );
}

MockCallStateNotifier createTestCallStateManager({
  MutableStateEmitter<CallState>? callState,
}) {
  final callStateStream =
      callState ??
      MutableStateEmitter<CallState>(createTestCallState(), sync: true);

  final stateManager = MockCallStateNotifier();

  // Setup CallStateNotifier
  when(() => stateManager.callState).thenReturn(callStateStream.value);
  when(() => stateManager.callStateStream).thenAnswer(
    (_) => callStateStream,
  );
  when(() => stateManager.audioOutputSelectedByUser).thenReturn(false);
  when(
    () => stateManager.validateUserId(any()),
  ).thenAnswer((_) => Future.value(const Result.success(none)));
  return stateManager;
}

MockClientState setupMockClientState() {
  final userStateEmitter = MutableStateEmitter<User>(
    User(id: SampleCallData.defaultUserInfo.id),
    sync: true,
  );
  final activeCallsEmitter = MutableStateEmitter<List<Call>>(
    [],
    sync: true,
  );
  final outgoingCallEmitter = MutableStateEmitter<Call?>(null, sync: true);
  final incomingCallEmitter = MutableStateEmitter<Call?>(null, sync: true);

  final clientState = MockClientState();
  when(() => clientState.user).thenAnswer((_) => userStateEmitter);
  when(() => clientState.currentUser).thenReturn(userStateEmitter.value);
  when(() => clientState.activeCalls).thenAnswer((_) => activeCallsEmitter);
  when(
    () => clientState.setActiveCall(any()),
  ).thenAnswer((_) => Future.value());
  when(
    () => clientState.removeActiveCall(any()),
  ).thenAnswer((_) => Future.value());
  when(() => clientState.outgoingCall).thenAnswer((_) => outgoingCallEmitter);
  when(
    () => clientState.setOutgoingCall(any()),
  ).thenAnswer((_) => Future.value());
  when(() => clientState.incomingCall).thenAnswer((_) => incomingCallEmitter);
  when(
    () => clientState.setIncomingCall(any()),
  ).thenAnswer((_) => Future.value());
  final appLifecycleStateEmitter = MutableStateEmitter<VideoLifecycleState?>(
    null,
    sync: true,
  );
  when(
    () => clientState.appLifecycleState,
  ).thenAnswer((_) => appLifecycleStateEmitter);

  return clientState;
}

MockCallHost setupMockCallHost({ClientState? clientState}) {
  final streamVideo = MockCallHost();
  final effectiveClientState = clientState ?? setupMockClientState();

  when(() => streamVideo.state).thenReturn(effectiveClientState);
  when(() => streamVideo.options).thenReturn(
    StreamVideoOptions(
      networkMonitorSettings: const NetworkMonitorSettings(
        offlineCheckInterval: testReconnectSettleDelay,
      ),
    ),
  );
  when(
    () => streamVideo.currentUser,
  ).thenReturn(SampleCallData.defaultUserInfo);
  when(streamVideo.isAudioProcessorConfigured).thenReturn(false);

  return streamVideo;
}

MockCoordinatorClient setupMockCoordinatorClient({
  SharedEmitter<StreamVideoEvent>? events,
  CallReceivedOrCreatedData? getOrCreateCallResult,
}) {
  final coordinatorClient = MockCoordinatorClient();
  final coordinatorEventStream =
      events ?? MutableSharedEmitter<StreamVideoEvent>();
  when(() => coordinatorClient.events).thenAnswer(
    (_) => coordinatorEventStream,
  );

  when(
    () => coordinatorClient.getOrCreateCall(
      callCid: any(named: 'callCid'),
      ringing: any(named: 'ringing'),
      members: any(named: 'members'),
      team: any(named: 'team'),
      notify: any(named: 'notify'),
      video: any(named: 'video'),
      startsAt: any(named: 'startsAt'),
      membersLimit: any(named: 'membersLimit'),
      settingsOverride: any(named: 'settingsOverride'),
      custom: any(named: 'custom'),
    ),
  ).thenAnswer(
    (_) => Future.value(
      Result.success(
        getOrCreateCallResult ??
            SampleCallData.createCallReceivedOrCreatedData(),
      ),
    ),
  );

  when(
    () => coordinatorClient.joinCall(
      callCid: any(named: 'callCid'),
      create: any(named: 'create'),
      migratingFrom: any(named: 'migratingFrom'),
      migratingFromList: any(named: 'migratingFromList'),
      video: any(named: 'video'),
      membersLimit: any(named: 'membersLimit'),
      e2ee: any(named: 'e2ee'),
      enableHlsPlayback: any(named: 'enableHlsPlayback'),
      unifiedSessionId: any(named: 'unifiedSessionId'),
      ringId: any(named: 'ringId'),
    ),
  ).thenAnswer(
    (_) => Future.value(
      Result.success(
        SampleCallData.coordinatorJoinedSuccess,
      ),
    ),
  );

  return coordinatorClient;
}

MockInternetConnection setupMockInternetConnection({
  BehaviorSubject<InternetStatus>? statusStream,
}) {
  final internetConnection = MockInternetConnection();
  when(() => internetConnection.onStatusChange).thenAnswer(
    (_) => statusStream?.stream ?? Stream.value(InternetStatus.connected),
  );
  when(() => internetConnection.checkInterval).thenReturn(Duration.zero);
  when(() => internetConnection.internetStatus).thenAnswer(
    (_) async => statusStream?.value ?? InternetStatus.connected,
  );
  return internetConnection;
}

MockRtcMediaDeviceNotifier setupMockRtcMediaDeviceNotifier() {
  final rtcMediaDeviceNotifier = MockRtcMediaDeviceNotifier();
  when(
    () => rtcMediaDeviceNotifier.enumerateDevicesFor(any()),
  ).thenAnswer((_) => Future.value(const Result.success([])));
  when(
    () => rtcMediaDeviceNotifier.onDeviceChange,
  ).thenAnswer((_) => const Stream.empty());
  return rtcMediaDeviceNotifier;
}

MockRetryPolicy setupMockRetryPolicy() {
  final retryPolicy = MockRetryPolicy();
  when(() => retryPolicy.backoff(any())).thenReturn(Duration.zero);
  when(() => retryPolicy.config).thenReturn(const RetryConfig());
  return retryPolicy;
}

SfuCallState createTestSfuCallState({bool e2eeEnabled = false}) {
  return SfuCallState(
    participants: const [],
    participantCount: const SfuParticipantCount(total: 0, anonymous: 0),
    startedAt: DateTime.now(),
    pins: const [],
    e2eeEnabled: e2eeEnabled,
  );
}

MockCallSession setupMockCallSession() {
  final sfuClient = MockSfuClient();
  when(() => sfuClient.sendStats(any())).thenAnswer(
    (_) => Future.value(Result.success(sfu_models.SendStatsResponse())),
  );

  final callSession = MockCallSession();

  // Live by default. `Call.clearE2EEManager` reads this to tell a release from
  // a live call apart from one on the way out of leave().
  when(() => callSession.isDisposed).thenReturn(false);

  when(
    () => callSession.start(
      reconnectDetails: any(named: 'reconnectDetails'),
      onRtcManagerCreatedCallback: any(named: 'onRtcManagerCreatedCallback'),
      isAnonymousUser: any(named: 'isAnonymousUser'),
      capabilities: any(named: 'capabilities'),
      unifiedSessionId: any(named: 'unifiedSessionId'),
      clientEventRetryCount: any(named: 'clientEventRetryCount'),
    ),
  ).thenAnswer(
    (_) => Future.value(
      Result.success(
        (
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ),
      ),
    ),
  );

  when(() => callSession.sfuClient).thenReturn(sfuClient);
  when(() => callSession.sessionId).thenReturn('test-session-id');
  final callSessionEvents = MutableSharedEmitter<SfuEvent>();
  when(() => callSession.events).thenAnswer((_) => callSessionEvents);
  when(() => callSession.isSfuConnected).thenReturn(false);
  when(() => callSession.config).thenReturn(
    CallSessionConfig(
      sfuName: SampleCallData.defaultCredentials.sfuServer.name,
      sfuUrl: SampleCallData.defaultCredentials.sfuServer.url,
      sfuWsEndpoint: SampleCallData.defaultCredentials.sfuServer.wsEndpoint,
      sfuToken: SampleCallData.defaultCredentials.sfuToken,
      rtcConfig: const RTCConfiguration(),
    ),
  );
  when(callSession.getTrace).thenReturn(
    [
      TraceSlice(
        snapshot: [],
        rollback: () {},
      ),
    ],
  );

  when(
    () => callSession.getReconnectDetails(
      any(),
      migratingFromSfuId: any(named: 'migratingFromSfuId'),
      reconnectAttempts: any(named: 'reconnectAttempts'),
      reason: any(named: 'reason'),
    ),
  ).thenAnswer((_) => Future.value(sfu_events.ReconnectDetails()));

  when(
    () => callSession.fastReconnect(
      reconnectDetails: any(named: 'reconnectDetails'),
      capabilities: any(named: 'capabilities'),
      unifiedSessionId: any(named: 'unifiedSessionId'),
    ),
  ).thenAnswer(
    (_) => Future.value(
      Result.success(
        (
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ),
      ),
    ),
  );

  when(callSession.dispose).thenAnswer((_) => Future.value());
  when(
    () => callSession.close(any(), closeReason: any(named: 'closeReason')),
  ).thenAnswer((_) => Future.value());
  when(
    callSession.waitForMigrationComplete,
  ).thenAnswer((_) => Future.value(const Result.success(none)));
  when(callSession.handOverLocalTracks).thenReturn(const []);

  return callSession;
}

/// A session factory handing out each of [callSessions] in turn and then the
/// last one again. Without [callSessions] it hands out [callSession], or a
/// fresh mock on every call when that is null too.
MockSessionFactory setupMockSessionFactory({
  MockCallSession? callSession,
  List<MockCallSession>? callSessions,
}) {
  final sessionFactory = MockSessionFactory();
  final sessions = [...?callSessions];

  when(() => sessionFactory.sdpEditor).thenReturn(MockSdpEditor());
  when(
    () => sessionFactory.makeCallSession(
      onSuspendedAudioTrackRecorded: any(
        named: 'onSuspendedAudioTrackRecorded',
      ),
      sessionId: any(named: 'sessionId'),
      sessionSeq: any(named: 'sessionSeq'),
      credentials: any(named: 'credentials'),
      stateManager: any(named: 'stateManager'),
      dynascaleManager: any(named: 'dynascaleManager'),
      networkMonitor: any(named: 'networkMonitor'),
      statsOptions: any(named: 'statsOptions'),
      onReconnectionNeeded: any(named: 'onReconnectionNeeded'),
      onIceConnected: any(named: 'onIceConnected'),
      clientPublishOptions: any(named: 'clientPublishOptions'),
      host: any(named: 'host'),
      leftoverTraceRecords: any(named: 'leftoverTraceRecords'),
      pcFactory: any(named: 'pcFactory'),
      e2eeManager: any(named: 'e2eeManager'),
    ),
  ).thenAnswer(
    (_) => Future.value(
      switch (sessions) {
        [_, _, ...] => sessions.removeAt(0),
        [final last] => last,
        _ => callSession ?? setupMockCallSession(),
      },
    ),
  );

  return sessionFactory;
}

Call createTestCallWithState({
  required CallState initialState,
  CoordinatorClient? coordinatorClient,
  CallHost? streamVideo,
}) {
  final stateManager = CallStateNotifier(initialState);

  final call = createTestCall(
    coordinatorClient: coordinatorClient,
    streamVideo: streamVideo,
    stateManager: stateManager,
  );

  return call;
}

CallState createActiveCallState({
  CallUser? currentByUser,
  List<CallMemberState>? members,
  CallStatus? status,
}) {
  final createdBy = currentByUser ?? SampleCallData.defaultCallUser;
  final baseState = CallState(
    preferences: DefaultCallPreferences(),
    currentUserId: createdBy.id,
    callCid: SampleCallData.defaultCid,
  );

  return baseState.copyWith(
    callMembers: members,
    status: status ?? CallStatus.connected(),
    createdByUser: createdBy,
    sessionId: 'test-session-id',
  );
}
