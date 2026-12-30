import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/call.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/core/client_state.dart';
import 'package:stream_video/src/models/call_joined_data.dart';
import 'package:stream_video/stream_video.dart';

import '../../logger/impl/test_logger.dart';
import '../fixtures/call_test_helpers.dart';
import '../fixtures/connection_harness.dart';
import '../fixtures/data.dart';
import '../fixtures/fake_hls_player.dart';

const _playlistUrl = 'https://hls.example.com/live/playlist.m3u8';

CoordinatorJoined _joined({
  PlaybackResponse? playback,
  List<CallPermission> ownCapabilities = const [],
  CallMetadata? metadata,
}) {
  final joined = SampleCallData.coordinatorJoinedSuccess;
  return CoordinatorJoined(
    wasCreated: joined.wasCreated,
    metadata: metadata ?? joined.metadata,
    transport: playback == null
        ? joined.transport
        : CallJoinTransportHls(playback),
    members: joined.members,
    users: joined.users,
    duration: joined.duration,
    statsOptions: joined.statsOptions,
    ownCapabilities: ownCapabilities,
  );
}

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

const _hlsGrant = PlaybackResponse(
  playlistUrl: _playlistUrl,
  reason: PlaybackResponseReason.percentage,
  statsToken: 'stats-token',
  type: PlaybackResponseType.hls,
);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
    registerFallbackValue(
      const ReportHLSStatsRequest(
        callSessionId: '',
        statsToken: '',
        // ignore: deprecated_member_use, required field
        timestamp: 0,
        type: ReportHLSStatsRequestType.started,
        unifiedSessionId: '',
        userSessionId: '',
      ),
    );
  });

  late ConnectionHarness harness;
  late FakeHlsPlayerFactory playerFactory;
  late List<({bool enableHlsPlayback, String? unifiedSessionId})> joinRequests;
  late CoordinatorJoined Function() answer;

  /// Holds the coordinator's answers until it completes, when set.
  Completer<void>? answerGate;

  void stubJoinCall() {
    when(
      () => harness.coordinatorClient.joinCall(
        callCid: any(named: 'callCid'),
        create: any(named: 'create'),
        migratingFrom: any(named: 'migratingFrom'),
        migratingFromList: any(named: 'migratingFromList'),
        video: any(named: 'video'),
        membersLimit: any(named: 'membersLimit'),
        e2ee: any(named: 'e2ee'),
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
  }

  void useFactory(HlsPlayerFactory? factory) {
    when(() => harness.streamVideo.options).thenReturn(
      StreamVideoOptions(
        networkMonitorSettings: const NetworkMonitorSettings(
          offlineCheckInterval: testReconnectSettleDelay,
        ),
        hlsPlayerFactory: factory,
      ),
    );
  }

  setUp(() {
    harness = ConnectionHarness(sessionCount: 2);
    playerFactory = FakeHlsPlayerFactory();
    joinRequests = [];
    answerGate = null;
    answer = () => _joined(playback: _hlsGrant);
    stubJoinCall();
    useFactory(playerFactory);
  });

  tearDown(() => harness.dispose());

  group('the HLS capability', () {
    test('is declared with a factory and enableHlsPlayback', () async {
      answer = _joined;
      final call = harness.buildCall();

      await call.join(enableHlsPlayback: true);

      expect(joinRequests.single.enableHlsPlayback, isTrue);
    });

    test('is not declared without enableHlsPlayback', () async {
      answer = _joined;
      final call = harness.buildCall();

      await call.join();

      expect(joinRequests.single.enableHlsPlayback, isFalse);
    });

    test('is not declared without a factory, which is logged', () async {
      answer = _joined;
      useFactory(null);
      final logger = installRecordingLogger();
      final call = harness.buildCall();

      await call.join(enableHlsPlayback: true);

      expect(joinRequests.single.enableHlsPlayback, isFalse);
      expect(logger.warnings, contains(contains('no hlsPlayerFactory')));
    });

    test('is not declared when the factory does not support the '
        'platform, which is logged', () async {
      answer = _joined;
      useFactory(FakeHlsPlayerFactory(isSupported: false));
      final logger = installRecordingLogger();
      final call = harness.buildCall();

      await call.join(enableHlsPlayback: true);

      expect(joinRequests.single.enableHlsPlayback, isFalse);
      expect(logger.warnings, contains(contains('does not support')));
    });

    test('is not logged as ignored when the join does not ask for '
        'it', () async {
      answer = _joined;
      useFactory(null);
      final logger = installRecordingLogger();
      final call = harness.buildCall();

      await call.join();

      expect(logger.warnings, isNot(contains(contains('hlsPlayerFactory'))));
    });

    test('is not declared on a rejoin, which keeps the unified session '
        'id', () async {
      final stabilityWindow = CallConnectionCoordinator.rejoinStabilityWindow;
      CallConnectionCoordinator.rejoinStabilityWindow = Duration.zero;
      addTearDown(
        () => CallConnectionCoordinator.rejoinStabilityWindow = stabilityWindow,
      );
      answer = _joined;
      final call = harness.buildCall();
      await call.join(enableHlsPlayback: true);

      harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
      await waitUntil(
        () =>
            joinRequests.length == 2 &&
            call.state.value.status is CallStatusConnected,
      );

      expect(joinRequests.last.enableHlsPlayback, isFalse);
      expect(
        joinRequests.last.unifiedSessionId,
        joinRequests.first.unifiedSessionId,
      );
    });

    test('is not declared on the retry after the SFU refused the first '
        'join', () async {
      answer = _joined;
      harness
        ..stubSessionStart(
          harness.sessions[0],
          () async => const Result.failure(
            StreamVideoExceptionWithCause(
              message: 'SFU full',
              cause: SfuError(
                message: 'SFU full',
                code: SfuErrorCode.sfuFull,
                shouldRetry: true,
                reconnectStrategy: SfuReconnectionStrategy.migrate,
              ),
            ),
          ),
        )
        ..stubSessionStart(harness.sessions[1], () async {
          return sessionStartSuccess();
        });
      final call = harness.buildCall(retryPolicy: _noBackoff);

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isSuccess, isTrue);
      expect(joinRequests.map((r) => r.enableHlsPlayback), [true, false]);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
    });

    test('sends the unified session id, which the first session '
        'takes', () async {
      answer = _joined;
      final call = harness.buildCall();

      await call.join();

      final unifiedSessionId = joinRequests.single.unifiedSessionId;
      expect(unifiedSessionId, isNotNull);
      final sessionIds = harness.captureMakeCallSessionIds();
      expect(sessionIds.single.sessionId, unifiedSessionId);
    });
  });

  group('an HLS grant', () {
    test('joins without an SFU session and reports the playback '
        'type', () async {
      final call = harness.buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isSuccess, isTrue);
      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(
        call.state.value.playbackType,
        const PlaybackType.hls(playlistUrl: _playlistUrl),
      );
      harness.verifyMakeCallSessionCount(0);
      expect(playerFactory.last.playlistUrl, _playlistUrl);
      expect(hlsPlayerOf(call), same(playerFactory.last));
      // The player loads once a renderer starts it.
      expect(playerFactory.last.started, isFalse);
    });

    test('a listener of the HLS playback type finds the player', () async {
      final call = harness.buildCall();
      // Only the first HLS-typed emission counts, even when it finds none.
      (HlsPlayer?,)? seen;
      final sub = harness.stateManager.callStateStream.listen((state) {
        if (state.playbackType is PlaybackTypeHls) {
          seen ??= (hlsPlayerOf(call),);
        }
      });

      await call.join(enableHlsPlayback: true);

      expect(seen?.$1, same(playerFactory.last));
      await sub.cancel();
    });

    test('a call suspended before the join starts its player muted', () async {
      final call = harness.buildCall();
      await call.suspendAudio();

      await call.join(enableHlsPlayback: true);

      expect(playerFactory.last.muted, isTrue);
    });

    test('does not apply the call settings to the local media', () async {
      final notifier = setupMockRtcMediaDeviceNotifier();
      final call = harness.buildCall(rtcMediaDeviceNotifier: notifier);

      await call.join(enableHlsPlayback: true);

      verifyNever(() => notifier.enumerateDevicesFor(any()));
    });

    test('keeps the playlist URL out of toString', () {
      expect(
        const PlaybackType.hls(playlistUrl: _playlistUrl).toString(),
        isNot(contains(_playlistUrl)),
      );
    });

    test('that the join did not ask for fails it without retries', () async {
      final call = harness.buildCall();

      final result = await call.join();

      expect(result.getErrorOrNull(), isA<UnsupportedPlaybackException>());
      expect(joinRequests, hasLength(1));
      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(playerFactory.players, isEmpty);
    });

    test('of an unknown type fails the join without retries', () async {
      answer = () => _joined(
        playback: const PlaybackResponse(
          playlistUrl: _playlistUrl,
          reason: PlaybackResponseReason.percentage,
          type: PlaybackResponseType('dash'),
        ),
      );
      final call = harness.buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.getErrorOrNull(), isA<UnsupportedPlaybackException>());
      expect(joinRequests, hasLength(1));
    });

    test('without an https URL fails the join without retries', () async {
      answer = () => _joined(
        playback: const PlaybackResponse(
          playlistUrl: 'http://hls.example.com/playlist.m3u8',
          reason: PlaybackResponseReason.percentage,
          type: PlaybackResponseType.hls,
        ),
      );
      final call = harness.buildCall();

      final result = await call.join(enableHlsPlayback: true);

      final error = result.getErrorOrNull();
      expect(error, isA<UnsupportedPlaybackException>());
      expect(error.toString(), isNot(contains('hls.example.com')));
      expect(joinRequests, hasLength(1));
    });

    test('does not reconnect when the network drops', () async {
      final logger = installRecordingLogger();
      final call = harness.buildCall();
      await call.join(enableHlsPlayback: true);

      harness.internetStatus.add(InternetStatus.disconnected);
      await pumpEventQueue();

      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(joinRequests, hasLength(1));
      // The reconnect is turned down as an HLS call, not as a call that was
      // never joined.
      expect(logger.warnings, isNot(contains(contains('[reconnect]'))));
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
      final call = harness.buildCall();

      await call.join(enableHlsPlayback: true);

      expect(call.state.value.callParticipants, isEmpty);
      // The count still comes from the coordinator.
      expect(call.state.value.participantCount, 1);
    });

    test('fails the join without retries when the player cannot be '
        'created', () async {
      playerFactory.createError = StateError('no player');
      final call = harness.buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect(result.isFailure, isTrue);
      expect(joinRequests, hasLength(1));
      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
    });

    test('a player that cannot be created leaves the playlist URL out of '
        'the join failure', () async {
      playerFactory.createError = StateError('no player for $_playlistUrl');
      final call = harness.buildCall();

      final result = await call.join(enableHlsPlayback: true);

      expect('$result', contains('no player for <url>'));
      expect('$result', isNot(contains(_playlistUrl)));
    });

    test('answering a join that a leave overtook plays nothing', () async {
      answerGate = Completer<void>();
      final call = harness.buildCall();

      final join = call.join(enableHlsPlayback: true);
      await pumpEventQueue();
      expect(joinRequests, hasLength(1));
      final leave = call.leave();
      answerGate!.complete();
      final result = await join;
      await leave;

      expect(result.isSuccess, isFalse);
      expect(playerFactory.players, isEmpty);
      expect(hlsPlayerOf(call), isNull);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
      expect(call.state.value.status, isA<CallStatusDisconnected>());
    });

    test('is released on leave, back to WebRTC', () async {
      final call = harness.buildCall();
      await call.join(enableHlsPlayback: true);
      final player = playerFactory.last;

      await call.leave();

      expect(player.disposed, isTrue);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
      expect(hlsPlayerOf(call), isNull);
    });

    test('a leave goes back to WebRTC only once disconnected', () async {
      final call = harness.buildCall();
      await call.join(enableHlsPlayback: true);
      final states = <CallState>[];
      final sub = harness.stateManager.callStateStream.listen(states.add);

      await call.leave();
      await sub.cancel();

      final webRtc = states.where((s) => !s.playbackType.isHls);
      expect(webRtc, isNotEmpty);
      expect(webRtc.every((s) => s.status.isDisconnected), isTrue);
    });

    test('a call that ends remotely goes back to WebRTC and keeps its '
        'reason', () async {
      final call = harness.buildCall();
      await call.join(enableHlsPlayback: true);
      final player = playerFactory.last;

      harness.stateManager.state = harness.stateManager.callState.copyWith(
        status: CallStatus.disconnected(const DisconnectReasonEnded()),
      );
      await pumpEventQueue();

      expect(player.disposed, isTrue);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
      expect(
        call.state.value.status,
        CallStatus.disconnected(const DisconnectReasonEnded()),
      );
    });
  });

  group('joining again while the player is slow to release', () {
    late MutableClientState clientState;

    setUp(() {
      clientState = MutableClientState(
        User(id: SampleCallData.defaultUserInfo.id),
        allowMultipleActiveCalls: false,
        multiCallAudioPolicy: MultiCallAudioPolicy.manual,
      );
      when(() => harness.streamVideo.state).thenReturn(clientState);
    });

    test('after a leave keeps the new call active', () async {
      final first = harness.buildCall();
      await first.join(enableHlsPlayback: true);
      final gate = playerFactory.last.disposeGate = Completer<void>();
      final leave = first.leave();
      await pumpEventQueue();

      final second = harness.buildCall();
      final result = await second.join(enableHlsPlayback: true);
      gate.complete();
      await leave;

      expect(result.isSuccess, isTrue);
      expect(clientState.activeCalls.value, [same(second)]);
      expect(clientState.watchedCalls.value, [same(second)]);
    });

    test('after a remote end keeps the new call active', () async {
      final first = harness.buildCall();
      await first.join(enableHlsPlayback: true);
      final gate = playerFactory.last.disposeGate = Completer<void>();
      harness.stateManager.state = harness.stateManager.callState.copyWith(
        status: CallStatus.disconnected(const DisconnectReason.ended()),
      );
      await pumpEventQueue();

      final second = harness.buildCall();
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
        () => harness.coordinatorClient.reportHlsStats(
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
      final joined = _joined(playback: _hlsGrant);
      return CoordinatorJoined(
        wasCreated: joined.wasCreated,
        metadata: SampleCallData.createCallMetadata(sessionId: 'call-session'),
        transport: joined.transport,
        members: joined.members,
        users: joined.users,
        duration: joined.duration,
        statsOptions: StatsOptions(
          enableRtcStats: false,
          reportingIntervalMs: 5000,
          enableHlsStats: enabled,
        ),
        ownCapabilities: const [],
      );
    }

    test('go to hls_stats with the grant token and the call '
        'session', () async {
      answer = () => joinedWithStats(enabled: true);
      final call = harness.buildCall();
      await call.join(enableHlsPlayback: true);

      await playerFactory.last.start();
      await call.leave();
      await pumpEventQueue();

      expect(sent.map((r) => r.request.type), [
        ReportHLSStatsRequestType.started,
        ReportHLSStatsRequestType.ended,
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
      final call = harness.buildCall();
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
      call = harness.buildCall();
      await call.join(enableHlsPlayback: true);
      player = playerFactory.last;
    });

    test('the player state reaches the call state', () async {
      await player.start();
      expect(call.state.value.hlsPlaybackState, HlsPlaybackState.loading);

      player.emitState(HlsPlaybackState.playing);
      expect(call.state.value.hlsPlaybackState, HlsPlaybackState.playing);

      player.emitState(HlsPlaybackState.buffering);
      expect(call.state.value.hlsPlaybackState, HlsPlaybackState.buffering);
    });

    test('a failure is kept through other state updates', () async {
      await player.start();
      player.emitState(HlsPlaybackState.playing);
      const error = HlsPlaybackError(
        reason: HlsPlaybackErrorReason.network,
        code: 'IO_BAD_HTTP_STATUS',
      );
      player.emit(const HlsPlayerFailed(error));

      harness.stateManager.state = harness.stateManager.callState.copyWith(
        isRecording: true,
      );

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
      harness.coordinatorEvents.emit(
        StreamCallSessionEndedEvent(
          SampleCallData.defaultCid,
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
      harness.stateManager.state = harness.stateManager.callState.copyWith(
        isBackstage: true,
      );
      await pumpEventQueue();

      expect(call.state.value.status, isA<CallStatusDisconnected>());
    });

    test('going back to backstage keeps a viewer who may join '
        'backstage', () async {
      final state = harness.stateManager.callState;
      harness.stateManager.state = state.copyWith(
        settings: state.settings.copyWith(
          backstage: const StreamBackstageSettings(enabled: true),
        ),
        ownCapabilities: [CallPermission.joinBackstage],
      );
      harness.stateManager.state = harness.stateManager.callState.copyWith(
        isBackstage: true,
      );
      await pumpEventQueue();

      expect(call.state.value.status, isA<CallStatusConnected>());
    });

    test('a running broadcast with a new URL restarts the player', () async {
      await player.start();
      player.emitState(HlsPlaybackState.playing);
      const newUrl = 'https://hls.example.com/live/restarted.m3u8';

      setRunningEgress(harness.stateManager, newUrl);
      await pumpEventQueue();

      expect(player.disposed, isTrue);
      expect(playerFactory.players, hasLength(2));
      expect(playerFactory.last.playlistUrl, newUrl);
      expect(playerFactory.last.started, isTrue);
      // The new player started at once, as the old one had.
      expect(
        call.state.value.playbackType,
        const PlaybackType.hls(
          playlistUrl: newUrl,
          status: HlsPlaybackActive(HlsPlaybackState.loading),
        ),
      );
    });

    test('the broadcasting-started event restarts the player on its '
        'URL once the egress runs', () async {
      await player.start();
      const newUrl = 'https://hls.example.com/live/restarted.m3u8';
      harness.coordinatorEvents.emit(
        StreamCallBroadcastingStartedEvent(
          SampleCallData.defaultCid,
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
        harness.stateManager,
        'https://hls.example.com/live/restarted.m3u8',
      );

      await call.leave();
      await pumpEventQueue();

      expect(playerFactory.players.every((p) => p.disposed), isTrue);
      expect(call.state.value.playbackType, const PlaybackType.webRtc());
    });

    test('a broadcast that has not started running does not restart the '
        'player', () async {
      harness.stateManager.state = harness.stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'https://hls.example.com/live/restarted.m3u8',
          hlsStatus: 'starting',
        ),
      );
      await pumpEventQueue();

      expect(player.disposed, isFalse);
      expect(playerFactory.players, hasLength(1));
    });

    test('choosing an audio output records it for the player', () async {
      const speaker = RtcMediaDevice(
        id: 'speaker-2',
        label: 'Speaker 2',
        kind: RtcMediaDeviceKind.audioOutput,
      );

      final result = await call.setAudioOutputDevice(speaker);
      await pumpEventQueue();

      expect(result.isSuccess, isTrue);
      expect(call.state.value.audioOutputDevice, speaker);
      expect(player.audioOutput, 'speaker-2');
    });

    test(
      'an audio output from the connect options reaches the player',
      () async {
        const speaker = RtcMediaDevice(
          id: 'speaker-3',
          label: 'Speaker 3',
          kind: RtcMediaDeviceKind.audioOutput,
        );
        final call = harness.buildCall();

        await call.join(
          enableHlsPlayback: true,
          connectOptions: const CallConnectOptions(audioOutputDevice: speaker),
        );
        await pumpEventQueue();

        expect(call.state.value.audioOutputDevice, speaker);
        expect(playerFactory.last.audioOutput, 'speaker-3');
      },
    );

    test('choosing an audio output fails where the player follows the '
        'system route', () async {
      useFactory(
        playerFactory = FakeHlsPlayerFactory(choosesAudioOutput: false),
      );
      final call = harness.buildCall();
      await call.join(enableHlsPlayback: true);
      const speaker = RtcMediaDevice(
        id: 'speaker-2',
        label: 'Speaker 2',
        kind: RtcMediaDeviceKind.audioOutput,
      );

      final result = await call.setAudioOutputDevice(speaker);

      expect(result.isFailure, isTrue);
      expect(call.state.value.audioOutputDevice, isNot(speaker));
      expect(playerFactory.last.audioOutput, isNull);
    });

    test('the coordinator participant count is applied', () async {
      harness.coordinatorEvents.emit(
        StreamCallSessionParticipantCountUpdatedEvent(
          SampleCallData.defaultCid,
          createdAt: DateTime.now(),
          sessionId: 'session',
          participantsCountByRole: const {'viewer': 41, 'host': 1},
          anonymousParticipantCount: 8,
        ),
      );
      await pumpEventQueue();

      expect(call.state.value.participantCount, 50);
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
      final call = harness.buildCall();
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
      final call = harness.buildCall();
      final before = call.state.value;

      await rewatch(
        call,
        _metadataWithEgress(egress, backstage: true, endedAt: later),
      );

      expect(call.state.value, same(before));
    });
  });
}

/// Retries a join at once.
final _noBackoff = RetryPolicy(backoff: (_, _) => Duration.zero);
