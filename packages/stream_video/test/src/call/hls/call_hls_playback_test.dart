import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/hls/call_hls_playback.dart';
import 'package:stream_video/src/call/hls/hls_stats_reporter.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../fixtures/call_test_helpers.dart';
import '../fixtures/fake_hls_player.dart';

const _url = 'https://hls.example.com/live/playlist.m3u8';

void main() {
  late CallStateNotifier stateManager;
  late FakeHlsPlayerFactory playerFactory;
  late StreamController<StreamCallEvent> callEvents;
  late StreamController<bool> playoutPaused;

  late List<ReportHLSStatsRequest> reports;

  CallHlsPlayback createPlayback({bool withStats = false}) => CallHlsPlayback(
    stateManager: stateManager,
    playerFactory: playerFactory,
    playlistUrl: _url,
    callEvents: callEvents.stream,
    audioPlayoutPaused: playoutPaused.stream,
    createStatsReporter: withStats
        ? (player, tracer) => HlsStatsReporter(
            send: (request) async {
              reports.add(request);
              return const Result.success(none);
            },
            player: player,
            tracer: tracer,
            statsToken: 'token',
            callSessionId: 'call-session',
            unifiedSessionId: 'unified',
            client: (
              sdk: 'stream-video-flutter',
              sdkVersion: '2.0.0',
              os: null,
              osVersion: null,
              browser: null,
              browserVersion: null,
            ),
            interval: const Duration(seconds: 10),
          )
        : null,
  );

  setUp(() {
    stateManager = CallStateNotifier(
      createTestCallState().copyWith(status: CallStatus.connected()),
    );
    playerFactory = FakeHlsPlayerFactory();
    callEvents = StreamController.broadcast(sync: true);
    playoutPaused = StreamController.broadcast(sync: true);
    reports = [];
  });

  tearDown(() async {
    await callEvents.close();
    await playoutPaused.close();
  });

  group('the load timeout', () {
    test('fails playback when no frame shows in time', () {
      fakeAsync((async) {
        createPlayback().start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 59));
        expect(stateManager.callState.hlsPlaybackError, isNull);

        async
          ..elapse(const Duration(seconds: 2))
          ..flushMicrotasks();
        expect(stateManager.callState.hlsPlaybackError?.code, 'load_timeout');
        expect(player.disposed, isTrue);
        expect(stateManager.callState.status, isA<CallStatusConnected>());
      });
    });

    test('stops at the first frame', () {
      fakeAsync((async) {
        createPlayback().start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();

        player.emit(const HlsPlayerFirstFrame());
        async.elapse(const Duration(seconds: 61));

        expect(stateManager.callState.hlsPlaybackError, isNull);
        expect(player.disposed, isFalse);
      });
    });

    test('does not start before the player does', () {
      fakeAsync((async) {
        createPlayback().start();
        async.elapse(const Duration(minutes: 2));

        expect(stateManager.callState.hlsPlaybackError, isNull);
        expect(stateManager.callState.hlsPlaybackState, isNull);
      });
    });
  });

  test('pausing the audio playout mutes the player', () async {
    createPlayback().start();
    final player = playerFactory.last;

    playoutPaused.add(true);
    await pumpEventQueue();
    expect(player.muted, isTrue);

    playoutPaused.add(false);
    await pumpEventQueue();
    expect(player.muted, isFalse);
  });

  test('a pause asked for before the player starts holds once it '
      'loads', () async {
    final playback = createPlayback()..start();
    await playback.setPaused(true);
    final player = playerFactory.last..paused = false;

    await player.start();
    await pumpEventQueue();

    expect(player.paused, isTrue);
  });

  test('dispose releases the player and goes back to WebRTC', () async {
    final playback = createPlayback()..start();
    final player = playerFactory.last;
    await player.start();
    expect(stateManager.callState.playbackType.isHls, isTrue);

    await playback.dispose();

    expect(player.disposed, isTrue);
    expect(stateManager.callState.playbackType, const PlaybackType.webRtc());
    expect(stateManager.callState.hlsPlaybackState, isNull);
    expect(playback.player, isNull);
  });

  group('the broadcast restart', () {
    test('ignores an egress URL the call already had at the grant', () async {
      stateManager.state = stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'https://hls.example.com/unsigned.m3u8',
          hlsStatus: 'running',
        ),
      );
      createPlayback().start();
      stateManager.state = stateManager.callState.copyWith(isRecording: true);
      await pumpEventQueue();

      expect(playerFactory.players, hasLength(1));
      expect(
        stateManager.callState.playbackType,
        const PlaybackType.hls(playlistUrl: _url),
      );
    });

    test('ignores an egress URL that is not https', () async {
      createPlayback().start();
      stateManager.state = stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'http://hls.example.com/restarted.m3u8',
          hlsStatus: 'running',
        ),
      );
      await pumpEventQueue();

      expect(playerFactory.players, hasLength(1));
    });

    test('keeps the new player muted and not started without a '
        'renderer', () async {
      createPlayback().start();
      playoutPaused.add(true);
      stateManager.state = stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'https://hls.example.com/restarted.m3u8',
          hlsStatus: 'running',
        ),
      );
      await pumpEventQueue();

      expect(playerFactory.players, hasLength(2));
      expect(playerFactory.last.muted, isTrue);
      expect(playerFactory.last.started, isFalse);
    });

    test('two quick restarts leave one live player', () async {
      createPlayback().start();
      await playerFactory.last.start();
      for (final name in ['a', 'b']) {
        stateManager.state = stateManager.callState.copyWith(
          egress: CallEgress(
            hlsPlaylistUrl: 'https://hls.example.com/$name.m3u8',
            hlsStatus: 'running',
          ),
        );
      }
      await pumpEventQueue();

      final live = playerFactory.players.where((p) => !p.disposed).toList();
      expect(live, hasLength(1));
      expect(live.single.playlistUrl, 'https://hls.example.com/b.m3u8');
    });

    test('reports a player that cannot be created', () async {
      createPlayback().start();
      playerFactory.createError = StateError('no player');
      stateManager.state = stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'https://hls.example.com/restarted.m3u8',
          hlsStatus: 'running',
        ),
      );
      await pumpEventQueue();

      expect(stateManager.callState.hlsPlaybackError?.code, 'player_error');
    });
  });

  test('a failure releases the player and later events are '
      'ignored', () async {
    createPlayback().start();
    final player = playerFactory.last;
    await player.start();
    const error = HlsPlaybackError(
      reason: HlsPlaybackErrorReason.network,
      code: 'http_404',
    );

    player.emit(const HlsPlayerFailed(error));
    await pumpEventQueue();

    expect(stateManager.callState.hlsPlaybackError, error);
    expect(player.disposed, isTrue);
  });

  test('an error on the player events fails playback', () async {
    createPlayback().start();
    final player = playerFactory.last;
    await player.start();

    player.emitError(StateError('channel closed'));
    await pumpEventQueue();

    expect(stateManager.callState.hlsPlaybackError?.code, 'player_error');
    expect(player.disposed, isTrue);
  });

  group('the playback stats', () {
    List<String> typesOf(List<ReportHLSStatsRequest> reports) =>
        reports.map((r) => r.type.toString()).toList();

    test('start when the player starts loading and end when it is '
        'released', () async {
      final playback = createPlayback(withStats: true)..start();
      await pumpEventQueue();
      expect(reports, isEmpty);

      final player = playerFactory.last;
      await player.start();
      player
        ..emit(const HlsPlayerFirstFrame())
        ..emitState(HlsPlaybackState.playing);
      await playback.dispose();
      await pumpEventQueue();

      expect(typesOf(reports), ['started', 'ended']);
      expect(reports.last.endReason, ReportHLSStatsRequestEndReason.left);
      expect(reports.last.events?.map((e) => e.type), ['first_frame']);
    });

    test('end with the error playback failed with', () async {
      createPlayback(withStats: true).start();
      final player = playerFactory.last;
      await player.start();
      player
        ..emit(const HlsPlayerRecoverableError('http_503'))
        ..emit(
          const HlsPlayerFailed(
            HlsPlaybackError(
              reason: HlsPlaybackErrorReason.network,
              code: 'http_404',
            ),
          ),
        );
      await pumpEventQueue();

      expect(typesOf(reports), ['started', 'ended']);
      expect(reports.last.endReason, ReportHLSStatsRequestEndReason.error);
      expect(reports.last.errorCode, 'http_404');
      expect(reports.last.events?.single.data, {'code': 'http_503'});
    });

    test('end when the stream ends', () async {
      createPlayback(withStats: true).start();
      final player = playerFactory.last;
      await player.start();
      player.emitState(HlsPlaybackState.ended);
      await pumpEventQueue();

      expect(typesOf(reports), ['started', 'ended']);
      expect(reports.last.events?.map((e) => e.type), ['stream_ended']);
    });

    test('read the final metrics before the player goes', () async {
      final playback = createPlayback(withStats: true)..start();
      final player = playerFactory.last
        ..nextMetrics = const HlsPlayerMetrics(width: 640, height: 360);
      await player.start();
      await playback.dispose();
      await pumpEventQueue();

      expect(reports.last.type, ReportHLSStatsRequestType.ended);
      expect(reports.last.stats?.width, 640);
    });

    test('end once when the stream ended before the release', () async {
      final playback = createPlayback(withStats: true)..start();
      final player = playerFactory.last;
      await player.start();
      player.emitState(HlsPlaybackState.ended);
      await playback.dispose();
      await pumpEventQueue();

      expect(typesOf(reports), ['started', 'ended']);
    });

    test('play on without stats when the reporter cannot be '
        'built', () async {
      final playback = CallHlsPlayback(
        stateManager: stateManager,
        playerFactory: playerFactory,
        playlistUrl: _url,
        callEvents: callEvents.stream,
        audioPlayoutPaused: playoutPaused.stream,
        createStatsReporter: (_, _) => throw StateError('no reporter'),
      )..start();
      await playerFactory.last.start();
      playerFactory.last.emitState(HlsPlaybackState.playing);

      expect(playback.player, isNotNull);
      expect(stateManager.callState.hlsPlaybackState, HlsPlaybackState.playing);
      expect(stateManager.callState.hlsPlaybackError, isNull);
    });

    test('start a new session for a restarted broadcast', () async {
      createPlayback(withStats: true).start();
      await playerFactory.last.start();
      stateManager.state = stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'https://hls.example.com/restarted.m3u8',
          hlsStatus: 'running',
        ),
      );
      await pumpEventQueue();

      expect(typesOf(reports), ['started', 'ended', 'started']);
      expect(reports[0].userSessionId, reports[1].userSessionId);
      expect(reports[2].userSessionId, isNot(reports[0].userSessionId));
    });
  });

  group('autoplay', () {
    late List<Future<void> Function()?> blocked;

    CallHlsPlayback createWithBlocked() => CallHlsPlayback(
      stateManager: stateManager,
      playerFactory: playerFactory,
      playlistUrl: _url,
      callEvents: callEvents.stream,
      audioPlayoutPaused: playoutPaused.stream,
      setPlaybackBlocked: blocked.add,
    );

    setUp(() => blocked = []);

    test('a blocked player is reported, and its resume plays it', () async {
      createWithBlocked().start();
      final player = playerFactory.last;
      await player.start();

      player.emit(const HlsPlayerAutoplayBlocked());
      expect(blocked.single, isNotNull);

      await blocked.single!();
      expect(player.resumed, 1);

      player.emitState(HlsPlaybackState.playing);
      expect(blocked, hasLength(2));
      expect(blocked.last, isNull);
    });

    test('a blocked player does not time out', () {
      fakeAsync((async) {
        createWithBlocked().start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();

        player.emit(const HlsPlayerAutoplayBlocked());
        async.elapse(const Duration(minutes: 2));

        expect(stateManager.callState.hlsPlaybackError, isNull);
      });
    });

    test('the load timer runs again once a gesture resumes the '
        'player', () {
      fakeAsync((async) {
        createWithBlocked().start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();
        player.emit(const HlsPlayerAutoplayBlocked());

        blocked.single!();
        async
          ..elapse(const Duration(seconds: 61))
          ..flushMicrotasks();

        expect(stateManager.callState.hlsPlaybackError?.code, 'load_timeout');
      });
    });

    test('a broadcast restart clears the blocked report', () async {
      createWithBlocked().start();
      await playerFactory.last.start();
      playerFactory.last.emit(const HlsPlayerAutoplayBlocked());

      stateManager.state = stateManager.callState.copyWith(
        egress: const CallEgress(
          hlsPlaylistUrl: 'https://hls.example.com/restarted.m3u8',
          hlsStatus: 'running',
        ),
      );
      await pumpEventQueue();

      expect(blocked.last, isNull);
    });

    test('dispose clears the blocked report', () async {
      final playback = createWithBlocked()..start();
      await playerFactory.last.start();
      playerFactory.last.emit(const HlsPlayerAutoplayBlocked());

      await playback.dispose();

      expect(blocked.last, isNull);
    });
  });

  test('the player follows the audio output device', () async {
    createPlayback().start();
    final player = playerFactory.last;

    stateManager.state = stateManager.callState.copyWith(
      audioOutputDevice: const RtcMediaDevice(
        id: 'speaker-2',
        label: 'Speaker 2',
        kind: RtcMediaDeviceKind.audioOutput,
      ),
    );
    await pumpEventQueue();

    expect(player.audioOutput, 'speaker-2');
  });

  test('isHttpsUrl accepts only absolute https URLs', () {
    expect(isHttpsUrl(_url), isTrue);
    expect(isHttpsUrl('http://hls.example.com/a.m3u8'), isFalse);
    expect(isHttpsUrl('/relative.m3u8'), isFalse);
    expect(isHttpsUrl('https://'), isFalse);
  });
}
