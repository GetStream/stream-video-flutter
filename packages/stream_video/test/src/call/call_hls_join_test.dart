import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/core/client_state.dart';
import 'package:stream_video/src/shared_emitter.dart';
import 'package:stream_video/src/webrtc/peer_connection.dart';
import 'package:stream_video/src/webrtc/rtc_media_device/device_enumeration_trigger.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import '../logger/impl/test_logger.dart';
import 'fixtures/call_test_helpers.dart';
import 'fixtures/data.dart';
import 'fixtures/fake_hls_player.dart';

const _playlistUrl = 'https://hls.example.com/live/playlist.m3u8';

final _hlsGrant = PlaybackResponse(
  playlistUrl: _playlistUrl,
  reason: PlaybackResponseReasonEnum.percentage,
  statsToken: 'stats-token',
  type: PlaybackResponseTypeEnum.hls,
);

class _MockPeerConnection extends Mock implements StreamPeerConnection {}

/// The call as the coordinator reports it, with [egress].
CallMetadata _metadataWithEgress(
  CallEgress egress, {
  bool backstage = false,
  DateTime? endedAt,
  String sessionId = 'call-session',
  DateTime? sessionEndedAt,
}) {
  final metadata = SampleCallData.defaultCallMetadata;
  final details = metadata.details;
  return CallMetadata(
    cid: metadata.cid,
    details: CallDetails(
      createdAt: details.createdAt,
      updatedAt: details.updatedAt,
      createdBy: details.createdBy,
      team: details.team,
      ownCapabilities: details.ownCapabilities,
      blockedUserIds: details.blockedUserIds,
      broadcasting: true,
      recording: false,
      backstage: backstage,
      transcribing: false,
      captioning: false,
      custom: const {},
      egress: egress,
      rtmpIngress: '',
      endedAt: endedAt,
    ),
    settings: metadata.settings,
    session: CallSessionData(id: sessionId, endedAt: sessionEndedAt),
    users: metadata.users,
    members: metadata.members,
  );
}

CoordinatorJoined _joined({
  PlaybackResponse? playback,
  CallMetadata? metadata,
  StatsOptions? statsOptions,
}) {
  final joined = SampleCallData.coordinatorJoinedSuccess;
  return CoordinatorJoined(
    wasCreated: joined.wasCreated,
    metadata: metadata ?? joined.metadata,
    credentials: joined.credentials,
    members: joined.members,
    users: joined.users,
    duration: joined.duration,
    statsOptions: statsOptions ?? joined.statsOptions,
    ownCapabilities: joined.ownCapabilities,
    playback: playback,
  );
}

/// How a call joins over HLS when the coordinator sends the viewer there.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
    registerFallbackValue(
      ReportHLSStatsRequest(
        callSessionId: '',
        statsToken: '',
        timestamp: 0,
        type: ReportHLSStatsRequestTypeEnum.started,
        unifiedSessionId: '',
        userSessionId: '',
      ),
    );
  });

  late MockCoordinatorClient coordinatorClient;
  late MutableSharedEmitterImpl<CoordinatorEvent> coordinatorEvents;
  late MockStreamVideo streamVideo;
  late MockSessionFactory sessionFactory;
  late CallStateNotifier stateManager;
  late BehaviorSubject<InternetStatus> internetStatus;
  late FakeHlsPlayerFactory playerFactory;
  late List<({bool enableHlsPlayback, String? unifiedSessionId})> joinRequests;
  late CoordinatorJoined Function() answer;

  /// Holds the coordinator's answers until it completes, when set.
  Completer<void>? answerGate;

  /// The error a failed join ended the call with.
  VideoError? disconnectError(Call call) => switch (call.state.value.status) {
    CallStatusDisconnected(reason: DisconnectReasonFailure(:final error)) =>
      error,
    _ => null,
  };

  void useFactory(HlsPlayerFactory? factory) {
    when(
      () => streamVideo.options,
    ).thenReturn(StreamVideoOptions(hlsPlayerFactory: factory));
  }

  Call buildCall({MockRtcMediaDeviceNotifier? rtcMediaDeviceNotifier}) {
    final notifier =
        rtcMediaDeviceNotifier ?? setupMockRtcMediaDeviceNotifier();
    when(
      () => notifier.audioPlayoutPausedChanges,
    ).thenAnswer((_) => const Stream.empty());
    return createTestCall(
      coordinatorClient: coordinatorClient,
      streamVideo: streamVideo,
      stateManager: stateManager,
      networkMonitor: setupMockInternetConnection(statusStream: internetStatus),
      sessionFactory: sessionFactory,
      rtcMediaDeviceNotifier: notifier,
    );
  }

  void verifyNoSession() => verifyNever(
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
      clientPublishOptions: any(named: 'clientPublishOptions'),
      streamVideo: any(named: 'streamVideo'),
      leftoverTraceRecords: any(named: 'leftoverTraceRecords'),
      pcFactory: any(named: 'pcFactory'),
      e2eeManager: any(named: 'e2eeManager'),
    ),
  );

  List<String?> sessionIds() => verify(
    () => sessionFactory.makeCallSession(
      onSuspendedAudioTrackRecorded: any(
        named: 'onSuspendedAudioTrackRecorded',
      ),
      sessionId: captureAny(named: 'sessionId'),
      sessionSeq: any(named: 'sessionSeq'),
      credentials: any(named: 'credentials'),
      stateManager: any(named: 'stateManager'),
      dynascaleManager: any(named: 'dynascaleManager'),
      networkMonitor: any(named: 'networkMonitor'),
      statsOptions: any(named: 'statsOptions'),
      onReconnectionNeeded: any(named: 'onReconnectionNeeded'),
      clientPublishOptions: any(named: 'clientPublishOptions'),
      streamVideo: any(named: 'streamVideo'),
      leftoverTraceRecords: any(named: 'leftoverTraceRecords'),
      pcFactory: any(named: 'pcFactory'),
      e2eeManager: any(named: 'e2eeManager'),
    ),
  ).captured.cast<String?>();

  setUp(() {
    coordinatorEvents = MutableSharedEmitterImpl<CoordinatorEvent>();
    coordinatorClient = setupMockCoordinatorClient(events: coordinatorEvents);
    streamVideo = setupMockStreamVideo();
    sessionFactory = setupMockSessionFactory();
    stateManager = CallStateNotifier(
      CallState(
        preferences: DefaultCallPreferences(),
        currentUserId: SampleCallData.defaultUserInfo.id,
        callCid: SampleCallData.defaultCid,
      ),
    );
    internetStatus = BehaviorSubject.seeded(InternetStatus.connected);
    playerFactory = FakeHlsPlayerFactory();
    joinRequests = [];
    answerGate = null;
    answer = () => _joined(playback: _hlsGrant);

    when(
      () => coordinatorClient.joinCall(
        callCid: any(named: 'callCid'),
        create: any(named: 'create'),
        migratingFrom: any(named: 'migratingFrom'),
        migratingFromList: any(named: 'migratingFromList'),
        video: any(named: 'video'),
        membersLimit: any(named: 'membersLimit'),
        e2ee: any(named: 'e2ee'),
        ringId: any(named: 'ringId'),
        enableHlsPlayback: any(named: 'enableHlsPlayback'),
        unifiedSessionId: any(named: 'unifiedSessionId'),
      ),
    ).thenAnswer((invocation) async {
      joinRequests.add((
        enableHlsPlayback:
            invocation.namedArguments[#enableHlsPlayback] as bool? ?? false,
        unifiedSessionId:
            invocation.namedArguments[#unifiedSessionId] as String?,
      ));
      await answerGate?.future;
      return Result.success(answer());
    });
    useFactory(playerFactory);
  });

  tearDown(() async {
    await internetStatus.close();
    await coordinatorEvents.close();
  });

  group('the HLS capability', () {
    test('is declared with a factory and enableHlsPlayback', () async {
      answer = _joined;
      final call = buildCall();

      await call.join(enableHlsPlayback: true);

      expect(joinRequests.single.enableHlsPlayback, isTrue);
    });

    test('is not declared without enableHlsPlayback', () async {
      answer = _joined;
      final call = buildCall();

      await call.join();

      expect(joinRequests.single.enableHlsPlayback, isFalse);
    });

    test('is not declared without a factory, which is logged', () async {
      answer = _joined;
      useFactory(null);
      final logger = installRecordingLogger();
      final call = buildCall();

      await call.join(enableHlsPlayback: true);

      expect(joinRequests.single.enableHlsPlayback, isFalse);
      expect(logger.warnings, contains(contains('no hlsPlayerFactory')));
    });

    test('is not declared when the factory does not support the '
        'platform, which is logged', () async {
      answer = _joined;
      useFactory(FakeHlsPlayerFactory(isSupported: false));
      final logger = installRecordingLogger();
      final call = buildCall();

      await call.join(enableHlsPlayback: true);

      expect(joinRequests.single.enableHlsPlayback, isFalse);
      expect(logger.warnings, contains(contains('does not support')));
    });

    test('is not logged as ignored when the join does not ask for '
        'it', () async {
      answer = _joined;
      useFactory(null);
      final logger = installRecordingLogger();
      final call = buildCall();

      await call.join();

      expect(logger.warnings, isNot(contains(contains('hlsPlayerFactory'))));
    });

    test('is not declared on a rejoin, which keeps the unified session '
        'id', () async {
      answer = _joined;
      late OnReconnectionNeeded requestReconnect;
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
          clientPublishOptions: any(named: 'clientPublishOptions'),
          streamVideo: any(named: 'streamVideo'),
          leftoverTraceRecords: any(named: 'leftoverTraceRecords'),
          pcFactory: any(named: 'pcFactory'),
          e2eeManager: any(named: 'e2eeManager'),
        ),
      ).thenAnswer((invocation) async {
        requestReconnect =
            invocation.namedArguments[#onReconnectionNeeded]
                as OnReconnectionNeeded;
        return setupMockCallSession();
      });
      final peerConnection = _MockPeerConnection();
      when(() => peerConnection.type).thenReturn(StreamPeerType.publisher);
      final call = buildCall();
      await call.join(enableHlsPlayback: true);
      expect(joinRequests.single.enableHlsPlayback, isTrue);

      requestReconnect(peerConnection, SfuReconnectionStrategy.rejoin);
      // A rejoin first waits for the network to be stable for 3 seconds.
      await Future<void>.delayed(const Duration(milliseconds: 3500));

      expect(joinRequests, hasLength(2));
      expect(joinRequests.last.enableHlsPlayback, isFalse);
      expect(
        joinRequests.last.unifiedSessionId,
        joinRequests.first.unifiedSessionId,
      );
      expect(call.state.value.status, isA<CallStatusConnected>());
    });

    test('is not declared on the retry after the SFU refused the first '
        'join', () async {
      answer = _joined;
      final session = setupMockCallSession();
      sessionFactory = setupMockSessionFactory(callSession: session);
      var starts = 0;
      when(
        () => session.start(
          reconnectDetails: any(named: 'reconnectDetails'),
          onRtcManagerCreatedCallback: any(
            named: 'onRtcManagerCreatedCallback',
          ),
          isAnonymousUser: any(named: 'isAnonymousUser'),
          capabilities: any(named: 'capabilities'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
          clientEventRetryCount: any(named: 'clientEventRetryCount'),
        ),
      ).thenAnswer((_) async {
        if (starts++ == 0) {
          return const Result.failure(
            VideoErrorWithCause(
              message: 'SFU full',
              cause: SfuError(
                message: 'SFU full',
                code: SfuErrorCode.sfuFull,
                shouldRetry: true,
                reconnectStrategy: SfuReconnectionStrategy.migrate,
              ),
            ),
          );
        }
        return Result.success((
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ));
      });
      final call = buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isSuccess, isTrue);
      expect(joinRequests.map((r) => r.enableHlsPlayback), [true, false]);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
    });

    test('sends the unified session id, which the first session '
        'takes', () async {
      answer = _joined;
      final call = buildCall();

      await call.join();

      final unifiedSessionId = joinRequests.single.unifiedSessionId;
      expect(unifiedSessionId, isNotNull);
      expect(sessionIds().single, unifiedSessionId);
    });
  });

  group('an HLS grant', () {
    test('joins without an SFU session and reports the playback '
        'type', () async {
      final call = buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isSuccess, isTrue);
      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(
        call.state.value.playbackType,
        const PlaybackType.hls(playlistUrl: _playlistUrl),
      );
      verifyNoSession();
      expect(playerFactory.last.playlistUrl, _playlistUrl);
      expect(hlsPlayerOf(call), same(playerFactory.last));
      // The player loads once a renderer starts it.
      expect(playerFactory.last.started, isFalse);
    });

    test('a listener of the HLS playback type finds the player', () async {
      final call = buildCall();
      (HlsPlayer?,)? seen;
      final sub = stateManager.callStateStream.listen((state) {
        if (state.playbackType is PlaybackTypeHls) {
          seen ??= (hlsPlayerOf(call),);
        }
      });

      await call.join(enableHlsPlayback: true);

      expect(seen?.$1, same(playerFactory.last));
      await sub.cancel();
    });

    test('a call suspended before the join starts its player muted', () async {
      final call = buildCall();
      await call.suspendAudio();

      await call.join(enableHlsPlayback: true);

      expect(playerFactory.last.muted, isTrue);
    });

    test('does not apply the call settings to the local media', () async {
      final notifier = setupMockRtcMediaDeviceNotifier();
      final call = buildCall(rtcMediaDeviceNotifier: notifier);

      await call.join(enableHlsPlayback: true);

      verifyNever(
        () => notifier.enumerateDevicesFor(
          DeviceEnumerationTrigger.callSettings,
        ),
      );
    });

    test('keeps the playlist URL out of toString', () {
      expect(
        const PlaybackType.hls(playlistUrl: _playlistUrl).toString(),
        isNot(contains(_playlistUrl)),
      );
    });

    test('that the join did not ask for fails it without retries', () async {
      final call = buildCall();

      final result = await call.join();

      expect(result.isFailure, isTrue);
      expect(disconnectError(call), isA<UnsupportedPlaybackException>());
      expect(joinRequests, hasLength(1));
      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(playerFactory.players, isEmpty);
    });

    test('of an unknown type fails the join without retries', () async {
      answer = () => _joined(
        playback: PlaybackResponse.fromJson({
          'playlist_url': _playlistUrl,
          'reason': 'percentage',
          'type': 'dash',
        }),
      );
      final call = buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isFailure, isTrue);
      expect(disconnectError(call), isA<UnsupportedPlaybackException>());
      expect(joinRequests, hasLength(1));
      expect(playerFactory.players, isEmpty);
    });

    test('without an https URL fails the join without retries', () async {
      answer = () => _joined(
        playback: PlaybackResponse(
          playlistUrl: 'http://hls.example.com/playlist.m3u8',
          reason: PlaybackResponseReasonEnum.percentage,
          type: PlaybackResponseTypeEnum.hls,
        ),
      );
      final call = buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isFailure, isTrue);
      final error = disconnectError(call);
      expect(error, isA<UnsupportedPlaybackException>());
      expect(error.toString(), isNot(contains('hls.example.com')));
      expect(joinRequests, hasLength(1));
    });

    test('does not reconnect when the network drops', () async {
      final call = buildCall();
      await call.join(enableHlsPlayback: true);

      internetStatus.add(InternetStatus.disconnected);
      await pumpEventQueue();
      internetStatus.add(InternetStatus.connected);
      await pumpEventQueue();

      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(joinRequests, hasLength(1));
    });

    test('clears the participants the coordinator listed', () async {
      answer = () => _joined(
        playback: _hlsGrant,
        metadata: SampleCallData.createCallMetadata(
          participants: const {
            'host-session': CallParticipant(
              userSessionId: 'host-session',
              userId: 'host',
              role: 'host',
            ),
          },
          participantsCountByRole: const {'host': 1},
        ),
      );
      final call = buildCall();

      await call.join(enableHlsPlayback: true);

      expect(call.state.value.callParticipants, isEmpty);
      // The count still comes from the coordinator.
      expect(call.state.value.participantCount, 1);
    });

    test('fails the join without retries when the player cannot be '
        'created', () async {
      playerFactory.createError = StateError('no player');
      final call = buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isFailure, isTrue);
      expect(joinRequests, hasLength(1));
      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
    });

    test('a player that cannot be created leaves the playlist URL out of '
        'the join failure', () async {
      playerFactory.createError = StateError('no player for $_playlistUrl');
      final call = buildCall();

      await call.join(enableHlsPlayback: true);

      final error = disconnectError(call);
      expect('$error', contains('no player for <url>'));
      expect('$error', isNot(contains(_playlistUrl)));
    });

    test('answering a join that a leave overtook plays nothing', () async {
      answerGate = Completer<void>();
      final call = buildCall();

      final join = call.join(enableHlsPlayback: true);
      await pumpEventQueue();
      expect(joinRequests, hasLength(1));
      final leave = call.leave();
      answerGate!.complete();
      final result = await join;
      await leave;

      expect(result.isSuccess, isFalse);
      expect(playerFactory.players.every((p) => p.disposed), isTrue);
      expect(hlsPlayerOf(call), isNull);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
      expect(call.state.value.status, isA<CallStatusDisconnected>());
    });

    test('is released on leave, back to WebRTC', () async {
      final call = buildCall();
      await call.join(enableHlsPlayback: true);
      final player = playerFactory.last;

      await call.leave();

      expect(player.disposed, isTrue);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
      expect(hlsPlayerOf(call), isNull);
    });

    test('a leave goes back to WebRTC only once disconnected', () async {
      final call = buildCall();
      await call.join(enableHlsPlayback: true);
      final states = <CallState>[];
      final sub = stateManager.callStateStream.listen(states.add);

      await call.leave();
      await sub.cancel();

      final webRtc = states.where((s) => !s.playbackType.isHls);
      expect(webRtc, isNotEmpty);
      expect(webRtc.every((s) => s.status.isDisconnected), isTrue);
    });

    test('a call that ends remotely is torn down once, back to '
        'WebRTC', () async {
      final call = buildCall();
      await call.join(enableHlsPlayback: true);
      final player = playerFactory.last;
      final logger = installRecordingLogger(priority: Priority.debug);

      stateManager.state = stateManager.callState.copyWith(
        status: CallStatus.disconnected(DisconnectReason.ended()),
      );
      await pumpEventQueue();

      expect(player.disposed, isTrue);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
      expect(
        logger.messages.where((m) => m.startsWith('[clear] src:')),
        hasLength(1),
      );
    });
  });

  group('joining again while the player is slow to release', () {
    late MutableClientState clientState;

    setUp(() {
      clientState = MutableClientState(
        User(info: SampleCallData.defaultUserInfo),
        StreamVideoOptions(hlsPlayerFactory: playerFactory),
      );
      when(() => streamVideo.state).thenReturn(clientState);
    });

    /// Another instance of the same call, with its own state.
    Call buildSecondCall() {
      stateManager = CallStateNotifier(
        CallState(
          preferences: DefaultCallPreferences(),
          currentUserId: SampleCallData.defaultUserInfo.id,
          callCid: SampleCallData.defaultCid,
        ),
      );
      return buildCall();
    }

    void endRemotely(CallStateNotifier manager) {
      manager.state = manager.callState.copyWith(
        status: CallStatus.disconnected(DisconnectReason.ended()),
      );
    }

    test('after a leave the call ended during keeps the new call '
        'active', () async {
      final firstState = stateManager;
      final first = buildCall();
      await first.join(enableHlsPlayback: true);
      final gate = playerFactory.last.disposeGate = Completer<void>();
      final leave = first.leave();
      await pumpEventQueue();
      endRemotely(firstState);
      await pumpEventQueue();

      final second = buildSecondCall();
      final join = second.join(enableHlsPlayback: true);
      await pumpEventQueue();
      gate.complete();
      final result = await join;
      await leave;

      expect(result.isSuccess, isTrue);
      expect(clientState.activeCalls.value, [same(second)]);
      expect(clientState.watchedCalls.value, [same(second)]);
    });

    test('after a remote end keeps the new call active', () async {
      final firstState = stateManager;
      final first = buildCall();
      await first.join(enableHlsPlayback: true);
      final gate = playerFactory.last.disposeGate = Completer<void>();
      endRemotely(firstState);
      await pumpEventQueue();

      final second = buildSecondCall();
      final result = await second.join(enableHlsPlayback: true);
      gate.complete();
      await pumpEventQueue();

      expect(result.isSuccess, isTrue);
      expect(clientState.activeCalls.value, [same(second)]);
      expect(clientState.watchedCalls.value, [same(second)]);
    });
  });

  group('the playback stats', () {
    late List<({StreamCallCid callCid, ReportHLSStatsRequest request})> sent;

    setUp(() {
      sent = [];
      when(
        () => coordinatorClient.reportHlsStats(
          callCid: any(named: 'callCid'),
          request: any(named: 'request'),
        ),
      ).thenAnswer((invocation) async {
        sent.add((
          callCid: invocation.namedArguments[#callCid] as StreamCallCid,
          request: invocation.namedArguments[#request] as ReportHLSStatsRequest,
        ));
        return const Result.success(none);
      });
    });

    CoordinatorJoined joinedWithStats({required bool enabled}) {
      final metadata = SampleCallData.createCallMetadata();
      return _joined(
        playback: _hlsGrant,
        metadata: CallMetadata(
          cid: metadata.cid,
          details: metadata.details,
          settings: metadata.settings,
          session: const CallSessionData(id: 'call-session'),
          users: metadata.users,
          members: metadata.members,
        ),
        statsOptions: StatsOptions(
          enableRtcStats: false,
          reportingIntervalMs: 5000,
          enableHlsStats: enabled,
        ),
      );
    }

    test('go to hls_stats with the grant token and the call '
        'session', () async {
      answer = () => joinedWithStats(enabled: true);
      final call = buildCall();
      await call.join(enableHlsPlayback: true);

      await playerFactory.last.start();
      await call.leave();
      await pumpEventQueue();

      expect(sent.map((r) => r.request.type), [
        ReportHLSStatsRequestTypeEnum.started,
        ReportHLSStatsRequestTypeEnum.ended,
      ]);
      final started = sent.first;
      expect(started.callCid, SampleCallData.defaultCid);
      expect(started.request.statsToken, 'stats-token');
      expect(started.request.callSessionId, 'call-session');
      expect(
        started.request.unifiedSessionId,
        joinRequests.single.unifiedSessionId,
      );
    });

    test('are not sent when the call turns them off', () async {
      answer = () => joinedWithStats(enabled: false);
      final call = buildCall();
      await call.join(enableHlsPlayback: true);

      await playerFactory.last.start();
      await call.leave();
      await pumpEventQueue();

      expect(sent, isEmpty);
    });
  });

  group('while joined over HLS', () {
    late Call call;
    late FakeHlsPlayer player;

    setUp(() async {
      call = buildCall();
      await call.join(enableHlsPlayback: true);
      player = playerFactory.last;
    });

    test('the player state reaches the call state', () async {
      await player.start();
      expect(call.state.value.hlsPlaybackState, HlsPlaybackState.loading);

      player.emitState(HlsPlaybackState.playing);
      expect(call.state.value.hlsPlaybackState, HlsPlaybackState.playing);
    });

    test('a failure is kept through other state updates', () async {
      await player.start();
      player.emitState(HlsPlaybackState.playing);
      const error = HlsPlaybackError(
        reason: HlsPlaybackErrorReason.network,
        code: 'IO_BAD_HTTP_STATUS',
      );
      player.emit(const HlsPlayerFailed(error));

      stateManager.state = stateManager.callState.copyWith(isRecording: true);

      expect(call.state.value.hlsPlaybackError, error);
      expect(call.state.value.hlsPlaybackState, isNull);
      expect(call.state.value.status, isA<CallStatusConnected>());
    });

    test('suspending the call audio mutes the player', () async {
      await call.suspendAudio();
      await pumpEventQueue();
      expect(player.muted, isTrue);

      await call.resumeAudio();
      await pumpEventQueue();
      expect(player.muted, isFalse);
    });

    test('setHlsPlaybackPaused pauses and resumes the player', () async {
      await call.setHlsPlaybackPaused(true);
      expect(player.paused, isTrue);

      await call.setHlsPlaybackPaused(false);
      expect(player.paused, isFalse);
      expect(player.resumed, 1);
    });

    test('setHlsPlaybackPaused reports a player that fails to pause', () async {
      player.controlError = StateError('no pause');

      final result = await call.setHlsPlaybackPaused(true);

      expect(result.isFailure, isTrue);
    });

    test('the end of the session leaves the call', () async {
      coordinatorEvents.emit(
        CoordinatorCallSessionEndedEvent(
          callCid: SampleCallData.defaultCid,
          createdAt: DateTime.now(),
          sessionId: 'session',
          metadata: SampleCallData.defaultCallMetadata,
        ),
      );
      await pumpEventQueue();

      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(player.disposed, isTrue);
    });

    test('going back to backstage leaves a viewer who may not join '
        'backstage', () async {
      stateManager.state = stateManager.callState.copyWith(isBackstage: true);
      await pumpEventQueue();

      expect(call.state.value.status, isA<CallStatusDisconnected>());
    });

    test('going back to backstage keeps a viewer who may join '
        'backstage', () async {
      final state = stateManager.callState;
      stateManager.state = state.copyWith(
        settings: state.settings.copyWith(
          backstage: const StreamBackstageSettings(enabled: true),
        ),
        ownCapabilities: [CallPermission.joinBackstage],
      );
      stateManager.state = stateManager.callState.copyWith(isBackstage: true);
      await pumpEventQueue();

      expect(call.state.value.status, isA<CallStatusConnected>());
    });

    test('a running broadcast with a new URL restarts the player', () async {
      await player.start();
      player.emitState(HlsPlaybackState.playing);
      const newUrl = 'https://hls.example.com/live/restarted.m3u8';

      setRunningEgress(stateManager, newUrl);
      await pumpEventQueue();

      expect(player.disposed, isTrue);
      expect(playerFactory.players, hasLength(2));
      expect(playerFactory.last.playlistUrl, newUrl);
      expect(playerFactory.last.started, isTrue);
    });

    test('the broadcasting-started event restarts the player on its '
        'URL once the egress runs', () async {
      await player.start();
      const newUrl = 'https://hls.example.com/live/restarted.m3u8';

      coordinatorEvents.emit(
        CoordinatorCallBroadcastingStartedEvent(
          callCid: SampleCallData.defaultCid,
          hlsPlaylistUrl: newUrl,
          createdAt: DateTime.now(),
          metadata: _metadataWithEgress(
            const CallEgress(broadcasting: true, hlsStatus: 'running'),
          ),
        ),
      );
      await pumpEventQueue();

      expect(call.state.value.egress.hlsPlaylistUrl, newUrl);
      expect(playerFactory.last.playlistUrl, newUrl);
      expect(player.disposed, isTrue);
    });

    test('a leave while the player restarts releases every player', () async {
      await player.start();
      setRunningEgress(
        stateManager,
        'https://hls.example.com/live/restarted.m3u8',
      );

      await call.leave();
      await pumpEventQueue();

      expect(playerFactory.players.every((p) => p.disposed), isTrue);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
    });

    test('a broadcast that has not started running does not restart the '
        'player', () async {
      stateManager.state = stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'https://hls.example.com/live/restarted.m3u8',
          hlsStatus: 'starting',
        ),
      );
      await pumpEventQueue();

      expect(player.disposed, isFalse);
      expect(playerFactory.players, hasLength(1));
    });

    test('the coordinator participant count is applied', () async {
      coordinatorEvents.emit(
        CoordinatorCallSessionParticipantCountUpdatedEvent(
          callCid: SampleCallData.defaultCid,
          createdAt: DateTime.now(),
          sessionId: 'session',
          participantsCountByRole: const {'viewer': 41, 'host': 1},
          anonymousParticipantCount: 8,
        ),
      );
      await pumpEventQueue();

      expect(call.state.value.participantCount, 42);
      expect(call.state.value.anonymousParticipantCount, 8);
    });
  });

  group('the state from a re-watch after the socket reconnected', () {
    const egress = CallEgress(
      broadcasting: true,
      hlsPlaylistUrl: _playlistUrl,
      hlsStatus: 'running',
    );
    final joinedAt = DateTime.utc(2026);
    final later = joinedAt.add(const Duration(minutes: 5));

    Future<Call> joinWith(CallMetadata metadata) async {
      answer = () => _joined(playback: _hlsGrant, metadata: metadata);
      final call = buildCall();
      await call.join(enableHlsPlayback: true);
      return call;
    }

    Future<void> rewatch(Call call, CallMetadata metadata) async {
      call.onRewatched(metadata);
      await pumpEventQueue();
    }

    test('leaves a call that ended', () async {
      final call = await joinWith(_metadataWithEgress(egress));

      await rewatch(call, _metadataWithEgress(egress, endedAt: later));

      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(playerFactory.last.disposed, isTrue);
    });

    test('leaves a call whose session ended', () async {
      final call = await joinWith(_metadataWithEgress(egress));

      await rewatch(call, _metadataWithEgress(egress, sessionEndedAt: later));

      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(playerFactory.last.disposed, isTrue);
    });

    test('leaves a call whose session is gone', () async {
      final call = await joinWith(_metadataWithEgress(egress));

      await rewatch(call, _metadataWithEgress(egress, sessionId: ''));

      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(playerFactory.last.disposed, isTrue);
    });

    test('keeps a call whose session a new one replaced', () async {
      final call = await joinWith(_metadataWithEgress(egress));

      await rewatch(
        call,
        _metadataWithEgress(egress, sessionId: 'next-session'),
      );

      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(playerFactory.last.disposed, isFalse);
    });

    test('keeps a call that had no session at the join', () async {
      final metadata = _metadataWithEgress(egress, sessionId: '');
      final call = await joinWith(metadata);

      await rewatch(call, metadata);

      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(playerFactory.last.disposed, isFalse);
    });

    test('keeps a call that had already ended at the join', () async {
      final metadata = _metadataWithEgress(
        egress,
        endedAt: joinedAt,
        sessionEndedAt: joinedAt,
      );
      final call = await joinWith(metadata);

      await rewatch(call, metadata);

      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(playerFactory.players.single.disposed, isFalse);
    });

    test('leaves a call that went back to backstage', () async {
      final call = await joinWith(_metadataWithEgress(egress));

      await rewatch(call, _metadataWithEgress(egress, backstage: true));

      expect(call.state.value.status, isA<CallStatusDisconnected>());
    });

    test('plays the playlist of a restarted broadcast', () async {
      final call = await joinWith(_metadataWithEgress(egress));
      const newUrl = 'https://hls.example.com/live/restarted.m3u8';

      await rewatch(
        call,
        _metadataWithEgress(
          const CallEgress(
            broadcasting: true,
            hlsPlaylistUrl: newUrl,
            hlsStatus: 'running',
          ),
        ),
      );

      expect(playerFactory.players.first.disposed, isTrue);
      expect(playerFactory.last.playlistUrl, newUrl);
      expect(call.state.value.status, isA<CallStatusConnected>());
    });

    test('is not applied to a call that is not on HLS', () async {
      final call = buildCall();
      final before = call.state.value;

      await rewatch(
        call,
        _metadataWithEgress(egress, backstage: true, endedAt: later),
      );

      expect(call.state.value, same(before));
    });
  });
}
