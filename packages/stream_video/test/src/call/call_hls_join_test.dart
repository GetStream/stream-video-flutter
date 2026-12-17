import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/shared_emitter.dart';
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

  Call buildCall() {
    final notifier = setupMockRtcMediaDeviceNotifier();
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

    test('that the join did not ask for fails it without retries', () async {
      final call = buildCall();

      final result = await call.join();

      expect(result.isFailure, isTrue);
      expect(disconnectError(call), isA<UnsupportedPlaybackError>());
      expect(joinRequests, hasLength(1));
      expect(call.state.value.status, isA<CallStatusDisconnected>());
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
      expect(error, isA<UnsupportedPlaybackError>());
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
}
