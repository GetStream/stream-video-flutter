import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/hls/call_hls_playback.dart';
import 'package:stream_video/src/call/hls/hls_stats_reporter.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../../logger/impl/test_logger.dart';
import '../fixtures/call_test_helpers.dart';
import '../fixtures/fake_hls_player.dart';

const _url = 'https://hls.example.com/live/playlist.m3u8';

void main() {
  late CallStateNotifier stateManager;
  late FakeHlsPlayerFactory playerFactory;
  late StreamController<StreamCallEvent> callEvents;
  late StreamController<bool> playoutPaused;

  late List<ReportHLSStatsRequest> reports;

  CallHlsPlayback createPlayback({
    bool withStats = false,
    Duration loadTimeout = CallHlsPlayback.defaultLoadTimeout,
    Duration stallTimeout = CallHlsPlayback.defaultStallTimeout,
  }) => CallHlsPlayback(
    stateManager: stateManager,
    playerFactory: playerFactory,
    playlistUrl: _url,
    callEvents: callEvents.stream,
    audioPlayoutPaused: playoutPaused.stream,
    loadTimeout: loadTimeout,
    stallTimeout: stallTimeout,
    createStatsReporter: withStats
        ? (source) => HlsStatsReporter(
            send: (request) async {
              reports.add(request);
              return const Result.success(none);
            },
            player: source.player,
            tracer: source.tracer,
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

    test('stops when the player plays', () {
      fakeAsync((async) {
        createPlayback().start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();

        player.emitState(HlsPlaybackState.playing);
        async.elapse(const Duration(seconds: 61));

        expect(stateManager.callState.hlsPlaybackError, isNull);
        expect(player.disposed, isFalse);
      });
    });

    test('does not run while paused before the first frame', () {
      fakeAsync((async) {
        final playback = createPlayback()..start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();

        unawaited(playback.setPaused(true));
        async.elapse(const Duration(minutes: 5));
        expect(stateManager.callState.hlsPlaybackError, isNull);

        // Resuming gives the player the whole timeout again.
        unawaited(playback.setPaused(false));
        async.elapse(const Duration(seconds: 59));
        expect(stateManager.callState.hlsPlaybackError, isNull);

        async
          ..elapse(const Duration(seconds: 2))
          ..flushMicrotasks();
        expect(stateManager.callState.hlsPlaybackError?.code, 'load_timeout');
        expect(player.disposed, isTrue);
      });
    });

    test('does not run while the player is paused before the first frame', () {
      fakeAsync((async) {
        createPlayback().start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();

        player.emitState(HlsPlaybackState.paused);
        async.elapse(const Duration(minutes: 5));
        expect(stateManager.callState.hlsPlaybackError, isNull);
        expect(player.disposed, isFalse);

        // Loading again gives the player the whole timeout again.
        player.emitState(HlsPlaybackState.loading);
        async.elapse(const Duration(seconds: 59));
        expect(stateManager.callState.hlsPlaybackError, isNull);

        async
          ..elapse(const Duration(seconds: 2))
          ..flushMicrotasks();
        expect(stateManager.callState.hlsPlaybackError?.code, 'load_timeout');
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

  test('the load timeout names the last error the player retried', () {
    fakeAsync((async) {
      createPlayback().start();
      playerFactory.last
        ..start()
        ..emit(const HlsPlayerRecoverableError('IO_BAD_HTTP_STATUS'));
      async
        ..elapse(CallHlsPlayback.defaultLoadTimeout)
        ..flushMicrotasks();

      final error = stateManager.callState.hlsPlaybackError;
      expect(error?.code, 'load_timeout');
      expect(error?.message, contains('IO_BAD_HTTP_STATUS'));
    });
  });

  group('the stall timeout', () {
    const stallTimeout = CallHlsPlayback.defaultStallTimeout;

    FakeHlsPlayer startPlaying(FakeAsync async, {CallHlsPlayback? playback}) {
      (playback ?? createPlayback()).start();
      final player = playerFactory.last..start();
      player
        ..emit(const HlsPlayerFirstFrame())
        ..emitState(HlsPlaybackState.playing);
      async.flushMicrotasks();
      return player;
    }

    test('fails playback that buffers too long after the first frame', () {
      fakeAsync((async) {
        final player = startPlaying(async)
          ..emitState(HlsPlaybackState.buffering)
          ..emit(
            const HlsPlayerRecoverableError('IO_NETWORK_CONNECTION_FAILED'),
          );

        async.elapse(stallTimeout - const Duration(seconds: 1));
        expect(stateManager.callState.hlsPlaybackError, isNull);

        async
          ..elapse(const Duration(seconds: 2))
          ..flushMicrotasks();
        final error = stateManager.callState.hlsPlaybackError;
        expect(error?.code, 'stall_timeout');
        expect(error?.reason, HlsPlaybackErrorReason.network);
        expect(error?.message, contains('IO_NETWORK_CONNECTION_FAILED'));
        expect(player.disposed, isTrue);
        expect(stateManager.callState.status, isA<CallStatusConnected>());
      });
    });

    test('keeps running while the player only moves between waiting '
        'states', () {
      fakeAsync((async) {
        final player = startPlaying(async)
          ..emitState(HlsPlaybackState.buffering);
        async.elapse(stallTimeout ~/ 2);
        player.emitState(HlsPlaybackState.loading);
        async.elapse(stallTimeout ~/ 2);
        player.emitState(HlsPlaybackState.seeking);
        async
          ..elapse(const Duration(seconds: 1))
          ..flushMicrotasks();

        expect(stateManager.callState.hlsPlaybackError?.code, 'stall_timeout');
      });
    });

    test('stops when the player plays again, and forgets its '
        'errors', () {
      fakeAsync((async) {
        final player = startPlaying(async)
          ..emitState(HlsPlaybackState.buffering)
          ..emit(const HlsPlayerRecoverableError('IO_BAD_HTTP_STATUS'));
        async.elapse(stallTimeout ~/ 2);
        player.emitState(HlsPlaybackState.playing);
        async.elapse(stallTimeout);
        expect(stateManager.callState.hlsPlaybackError, isNull);

        // A new stall gets the whole timeout, without the old error.
        player.emitState(HlsPlaybackState.buffering);
        async
          ..elapse(stallTimeout)
          ..flushMicrotasks();
        final error = stateManager.callState.hlsPlaybackError;
        expect(error?.code, 'stall_timeout');
        expect(error?.message, isNot(contains('IO_BAD_HTTP_STATUS')));
      });
    });

    test('does not run while paused', () {
      fakeAsync((async) {
        final playback = createPlayback();
        final player = startPlaying(async, playback: playback);
        unawaited(playback.setPaused(true));
        player.emitState(HlsPlaybackState.buffering);
        async.elapse(stallTimeout * 3);
        expect(stateManager.callState.hlsPlaybackError, isNull);

        unawaited(playback.setPaused(false));
        async
          ..elapse(stallTimeout)
          ..flushMicrotasks();
        expect(stateManager.callState.hlsPlaybackError?.code, 'stall_timeout');
      });
    });

    test('takes over from the load timeout at the first frame', () {
      fakeAsync((async) {
        createPlayback().start();
        final player = playerFactory.last..start();
        async.elapse(const Duration(seconds: 45));

        // Still loading after the first frame: a stall from now on, while
        // the load timeout no longer runs.
        player.emit(const HlsPlayerFirstFrame());
        async.elapse(stallTimeout - const Duration(seconds: 1));
        expect(stateManager.callState.hlsPlaybackError, isNull);

        async
          ..elapse(const Duration(seconds: 2))
          ..flushMicrotasks();
        expect(stateManager.callState.hlsPlaybackError?.code, 'stall_timeout');
      });
    });

    test('does not run while the player is paused or ended', () {
      fakeAsync((async) {
        final player = startPlaying(async)..emitState(HlsPlaybackState.paused);
        async.elapse(stallTimeout * 2);
        player.emitState(HlsPlaybackState.ended);
        async.elapse(stallTimeout * 2);

        expect(stateManager.callState.hlsPlaybackError, isNull);
      });
    });
  });

  group('the live edge', () {
    test('jumps back when playback falls behind after a stall', () async {
      createPlayback().start();
      final player = playerFactory.last;
      await player.start();
      player
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 18000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();
      expect(player.resumed, 0);

      player
        ..emitState(HlsPlaybackState.buffering)
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 30000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();

      expect(player.resumed, 1);
    });

    test('measures from where it lands after jumping back', () async {
      createPlayback().start();
      final player = playerFactory.last;
      await player.start();
      player
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 18000)
        ..emitState(HlsPlaybackState.playing)
        ..emitState(HlsPlaybackState.buffering)
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 30000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();
      expect(player.resumed, 1);

      player
        ..emitState(HlsPlaybackState.buffering)
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 26000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();
      player
        ..emitState(HlsPlaybackState.buffering)
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 31000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();

      expect(player.resumed, 1);
    });

    test('stays when playback is within the tolerance', () async {
      createPlayback().start();
      final player = playerFactory.last;
      await player.start();
      player
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 18000)
        ..emitState(HlsPlaybackState.playing)
        ..emitState(HlsPlaybackState.buffering)
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 24000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();

      expect(player.resumed, 0);
    });

    test('measures from the closest playback got to the live '
        'edge', () async {
      createPlayback().start();
      final player = playerFactory.last;
      await player.start();
      // Starts far behind, then plays close to the live edge.
      for (final offsetMs in [60000, 18000, 30000]) {
        player
          ..nextMetrics = HlsPlayerMetrics(liveEdgeOffsetMs: offsetMs)
          ..emitState(HlsPlaybackState.playing);
        await pumpEventQueue();
        player.emitState(HlsPlaybackState.buffering);
      }

      expect(player.resumed, 1);
    });

    test('does not jump while the app paused playback', () async {
      final playback = createPlayback()..start();
      final player = playerFactory.last;
      await player.start();
      player
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 18000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();
      await playback.setPaused(true);

      player
        ..nextMetrics = const HlsPlayerMetrics(liveEdgeOffsetMs: 60000)
        ..emitState(HlsPlaybackState.playing);
      await pumpEventQueue();

      expect(player.resumed, 0);
    });
  });

  group('retry', () {
    test('plays again with a new player after a failure', () async {
      final playback = createPlayback()..start();
      final failed = playerFactory.last;
      await failed.start();
      failed.emit(
        const HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.network,
            code: 'IO_BAD_HTTP_STATUS',
          ),
        ),
      );
      await pumpEventQueue();
      expect(playback.player, isNull);

      await playback.retry();

      expect(failed.disposed, isTrue);
      expect(playerFactory.players, hasLength(2));
      final player = playerFactory.last;
      expect(playback.player, same(player));
      expect(player.playlistUrl, _url);
      // The failed player had started, so the new one starts at once.
      expect(player.started, isTrue);
      expect(stateManager.callState.hlsPlaybackError, isNull);
      expect(stateManager.callState.hlsPlaybackState, HlsPlaybackState.loading);
    });

    test('does nothing while a player plays', () async {
      final playback = createPlayback()..start();
      final player = playerFactory.last;
      await player.start();

      await playback.retry();

      expect(playerFactory.players, hasLength(1));
      expect(player.disposed, isFalse);
    });

    test('does nothing once disposed', () async {
      final playback = createPlayback()..start();
      await playback.dispose();

      await playback.retry();

      expect(playerFactory.players, hasLength(1));
      expect(stateManager.callState.playbackType, const PlaybackType.webRtc());
    });

    test('reports a player that cannot be created', () async {
      final playback = createPlayback()..start();
      playerFactory.last.emitError(StateError('channel closed'));
      await pumpEventQueue();
      playerFactory.createError = StateError('no player');

      await playback.retry();

      expect(stateManager.callState.hlsPlaybackError?.code, 'player_error');
      expect(playback.player, isNull);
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

  test('suspending the call audio mutes the player until it '
      'resumes', () async {
    final playback = createPlayback()..start();
    final player = playerFactory.last;

    playback.setAudioSuspended(true);
    await pumpEventQueue();
    expect(player.muted, isTrue);

    // A playout resume does not unmute a suspended call.
    playoutPaused
      ..add(true)
      ..add(false);
    await pumpEventQueue();
    expect(player.muted, isTrue);

    playback.setAudioSuspended(false);
    await pumpEventQueue();
    expect(player.muted, isFalse);
  });

  test('a new player starts muted while the call audio is '
      'suspended', () async {
    createPlayback()
      ..start()
      ..setAudioSuspended(true);

    setRunningEgress(stateManager, 'https://hls.example.com/restarted.m3u8');
    await pumpEventQueue();

    expect(playerFactory.last.muted, isTrue);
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
      setRunningEgress(stateManager, 'https://hls.example.com/unsigned.m3u8');
      createPlayback().start();
      stateManager.state = stateManager.callState.copyWith(isRecording: true);
      await pumpEventQueue();

      expect(playerFactory.players, hasLength(1));
      expect(
        stateManager.callState.playbackType,
        const PlaybackType.hls(playlistUrl: _url),
      );
    });

    test('ignores and logs an egress URL that is not https', () async {
      final logger = installRecordingLogger();
      createPlayback().start();
      setRunningEgress(stateManager, 'http://hls.example.com/restarted.m3u8');
      await pumpEventQueue();

      expect(playerFactory.players, hasLength(1));
      expect(logger.warnings, [contains('without an https URL')]);
      // The URL may carry a signature.
      expect(logger.warnings.single, isNot(contains('hls.example.com')));
    });

    test('keeps the new player muted and not started without a '
        'renderer', () async {
      createPlayback().start();
      playoutPaused.add(true);
      setRunningEgress(stateManager, 'https://hls.example.com/restarted.m3u8');
      await pumpEventQueue();

      expect(playerFactory.players, hasLength(2));
      expect(playerFactory.last.muted, isTrue);
      expect(playerFactory.last.started, isFalse);
    });

    test('two quick restarts leave one live player', () async {
      createPlayback().start();
      await playerFactory.last.start();
      for (final name in ['a', 'b']) {
        setRunningEgress(stateManager, 'https://hls.example.com/$name.m3u8');
      }
      await pumpEventQueue();

      final live = playerFactory.players.where((p) => !p.disposed).toList();
      expect(live, hasLength(1));
      expect(live.single.playlistUrl, 'https://hls.example.com/b.m3u8');
    });

    test('reports a player that cannot be created', () async {
      createPlayback().start();
      playerFactory.createError = StateError('no player');
      setRunningEgress(stateManager, 'https://hls.example.com/restarted.m3u8');
      await pumpEventQueue();

      expect(stateManager.callState.hlsPlaybackError?.code, 'player_error');
    });

    test('fails playback when the new player cannot start', () async {
      createPlayback().start();
      await playerFactory.last.start();
      playerFactory.startError = StateError('no start');
      setRunningEgress(stateManager, 'https://hls.example.com/restarted.m3u8');
      await pumpEventQueue();

      expect(playerFactory.players, hasLength(2));
      expect(stateManager.callState.hlsPlaybackError?.code, 'player_error');
      expect(playerFactory.last.disposed, isTrue);
    });

    test('gives the new player its own load timeout', () async {
      const loadTimeout = Duration(milliseconds: 100);
      createPlayback(loadTimeout: loadTimeout).start();
      final first = playerFactory.last;
      await first.start();
      first.emit(const HlsPlayerFirstFrame());

      setRunningEgress(stateManager, 'https://hls.example.com/restarted.m3u8');
      await pumpEventQueue();
      final restarted = playerFactory.last;
      expect(restarted, isNot(same(first)));
      expect(restarted.started, isTrue);
      expect(stateManager.callState.hlsPlaybackError, isNull);

      await Future<void>.delayed(loadTimeout * 2);
      expect(stateManager.callState.hlsPlaybackError?.code, 'load_timeout');
      expect(restarted.disposed, isTrue);
    });
  });

  test('a failure releases the player and later events are '
      'ignored', () async {
    createPlayback().start();
    final player = playerFactory.last;
    await player.start();
    const error = HlsPlaybackError(
      reason: HlsPlaybackErrorReason.network,
      code: 'IO_BAD_HTTP_STATUS',
    );

    // The events stay open while the player is disposed.
    player
      ..disposeGate = Completer<void>()
      ..emit(const HlsPlayerFailed(error))
      ..emitState(HlsPlaybackState.playing);
    await pumpEventQueue();

    expect(stateManager.callState.hlsPlaybackError, error);
    expect(stateManager.callState.hlsPlaybackState, isNull);
    expect(player.disposed, isTrue);
    player.disposeGate!.complete();
  });

  test('a pause or resume the player fails keeps the previous '
      'intent', () async {
    final playback = createPlayback()..start();
    final player = playerFactory.last;
    await player.start();
    player.controlError = StateError('no pause');

    await expectLater(playback.setPaused(true), throwsStateError);

    // A new player after a restart is not paused.
    player.controlError = null;
    setRunningEgress(stateManager, 'https://hls.example.com/restarted.m3u8');
    await pumpEventQueue();
    await playerFactory.last.start();
    await pumpEventQueue();
    expect(playerFactory.last.paused, isFalse);
  });

  test('a listener of the failed status no longer finds the '
      'player', () async {
    final playback = createPlayback()..start();
    final player = playerFactory.last;
    await player.start();
    HlsPlayer? seen = player;
    final sub = stateManager.callStateStream.listen((state) {
      if (state.hlsPlaybackError != null) seen = playback.player;
    });

    player.emit(
      const HlsPlayerFailed(
        HlsPlaybackError(reason: HlsPlaybackErrorReason.network, code: 'x'),
      ),
    );
    await pumpEventQueue();

    expect(seen, isNull);
    await sub.cancel();
  });

  test('a retry from a listener of the failed status waits for the old '
      'player to be disposed', () async {
    final playback = createPlayback()..start();
    final player = playerFactory.last;
    await player.start();
    player.disposeGate = Completer<void>();
    final sub = stateManager.callStateStream.listen((state) {
      if (state.hlsPlaybackError != null) unawaited(playback.retry());
    });

    player.emit(
      const HlsPlayerFailed(
        HlsPlaybackError(reason: HlsPlaybackErrorReason.network, code: 'x'),
      ),
    );
    await pumpEventQueue();
    expect(playerFactory.players, hasLength(1));

    player.disposeGate!.complete();
    await pumpEventQueue();
    expect(playerFactory.players, hasLength(2));
    await sub.cancel();
  });

  test('a thrown player error leaves URLs out of the message', () async {
    createPlayback().start();
    final player = playerFactory.last;
    await player.start();

    player.emitError(StateError('could not load $_url?sig=secret'));
    await pumpEventQueue();

    final message = stateManager.callState.hlsPlaybackError?.message;
    expect(message, contains('could not load <url>'));
    expect(message, isNot(contains('secret')));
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
      expect(reports.last.endReason, ReportHLSStatsRequestEndReasonEnum.left);
      expect(reports.last.events.map((e) => e.type), ['first_frame']);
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
      expect(reports.last.endReason, ReportHLSStatsRequestEndReasonEnum.error);
      expect(reports.last.errorCode, 'http_404');
      expect(reports.last.events.single.data, {'code': 'http_503'});
    });

    test('end when the stream ends', () async {
      createPlayback(withStats: true).start();
      final player = playerFactory.last;
      await player.start();
      player.emitState(HlsPlaybackState.ended);
      await pumpEventQueue();

      expect(typesOf(reports), ['started', 'ended']);
      expect(reports.last.events.map((e) => e.type), ['stream_ended']);
    });

    test('read the final metrics before the player goes', () async {
      final playback = createPlayback(withStats: true)..start();
      final player = playerFactory.last
        ..nextMetrics = const HlsPlayerMetrics(width: 640, height: 360);
      await player.start();
      await playback.dispose();
      await pumpEventQueue();

      expect(reports.last.type, ReportHLSStatsRequestTypeEnum.ended);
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
      expect(blocked, hasLength(2));
      expect(blocked.last, isNull);

      player.emitState(HlsPlaybackState.playing);
      expect(blocked, hasLength(2));
    });

    test('a resume that throws stays blocked and does not throw', () async {
      createWithBlocked().start();
      final player = playerFactory.last;
      await player.start();
      player.emit(const HlsPlayerAutoplayBlocked());

      player.controlError = StateError('no resume');
      await blocked.single!();

      expect(blocked, hasLength(1));
    });

    test('a resume that outlives the call leaves the state alone', () async {
      final playback = createWithBlocked()..start();
      final player = playerFactory.last;
      await player.start();
      player
        ..emit(const HlsPlayerAutoplayBlocked())
        ..resumeGate = Completer<void>();

      final resuming = blocked.single!();
      await playback.dispose();
      expect(blocked, [isNotNull, isNull]);

      player.resumeGate!.complete();
      await resuming;
      expect(blocked, hasLength(2));
    });

    test('a block that stays times out again once resumed', () {
      fakeAsync((async) {
        createWithBlocked().start();
        final player = playerFactory.last..start();
        async.flushMicrotasks();
        player.emit(const HlsPlayerAutoplayBlocked());
        async.elapse(const Duration(minutes: 2));

        blocked.single!();
        async.elapse(CallHlsPlayback.defaultLoadTimeout);

        expect(
          stateManager.callState.hlsPlaybackError?.code,
          'load_timeout',
        );
      });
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

  group('setAudioOutput', () {
    test('switches the player', () async {
      final playback = createPlayback()..start();

      await playback.setAudioOutput('speaker-2');

      expect(playerFactory.last.audioOutput, 'speaker-2');
    });

    test('throws when the player cannot switch', () async {
      final playback = createPlayback()..start();
      await playback.setAudioOutput('speaker-1');
      playerFactory.last.audioOutputError = UnsupportedError('no sink');

      await expectLater(
        playback.setAudioOutput('speaker-2'),
        throwsUnsupportedError,
      );
      expect(playerFactory.last.audioOutput, 'speaker-1');
    });

    test('throws when the players follow the system route', () async {
      playerFactory = FakeHlsPlayerFactory(choosesAudioOutput: false);
      final playback = createPlayback()..start();

      await expectLater(
        playback.setAudioOutput('speaker-2'),
        throwsUnsupportedError,
      );
      expect(playerFactory.last.audioOutput, isNull);
    });
  });

  test('isHttpsUrl accepts only absolute https URLs', () {
    expect(isHttpsUrl(_url), isTrue);
    expect(isHttpsUrl('http://hls.example.com/a.m3u8'), isFalse);
    expect(isHttpsUrl('/relative.m3u8'), isFalse);
    expect(isHttpsUrl('https://'), isFalse);
  });
}
