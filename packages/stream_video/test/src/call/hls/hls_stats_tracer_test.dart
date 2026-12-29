import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/hls/hls_stats_tracer.dart';
import 'package:stream_video/stream_video.dart';

void main() {
  List<String> types(List<HLSPlayerEvent> events) =>
      events.map((e) => e.type).toList();

  test('counts watch time only while playing', () {
    fakeAsync((async) {
      final tracer = HlsStatsTracer();
      async.elapse(const Duration(seconds: 2)); // loading
      tracer.onState(HlsPlaybackState.playing);
      async.elapse(const Duration(seconds: 5));
      tracer.onState(HlsPlaybackState.paused);
      async.elapse(const Duration(seconds: 3));

      expect(tracer.sample().watchDurationMs, 5000);
    });
  });

  test('a stall is buffering after playing, not the initial load or a '
      'seek', () {
    fakeAsync((async) {
      final tracer = HlsStatsTracer()..onState(HlsPlaybackState.buffering);
      async.elapse(const Duration(seconds: 1));
      tracer.onState(HlsPlaybackState.playing);
      async.elapse(const Duration(seconds: 1));
      tracer.onState(HlsPlaybackState.seeking);
      async.elapse(const Duration(seconds: 1));
      tracer.onState(HlsPlaybackState.buffering);
      async.elapse(const Duration(seconds: 1));

      expect(tracer.sample().stallCount, 0);
      expect(types(tracer.take()), isEmpty);
    });
  });

  test('counts stalls, their duration and the longest one', () {
    fakeAsync((async) {
      final tracer = HlsStatsTracer()..onState(HlsPlaybackState.playing);
      tracer.onState(HlsPlaybackState.buffering);
      async.elapse(const Duration(milliseconds: 1500));
      tracer.onState(HlsPlaybackState.playing);
      tracer.onState(HlsPlaybackState.buffering);
      async.elapse(const Duration(milliseconds: 500));

      final open = tracer.sample();
      expect(open.stallCount, 2);
      expect(open.stallDurationMs, 2000);
      expect(open.maxStallDurationMs, 1500);

      tracer.onState(HlsPlaybackState.playing);
      final events = tracer.take();
      expect(types(events), [
        'stall_start',
        'stall_end',
        'stall_start',
        'stall_end',
      ]);
      expect(events[1].data, {'duration_ms': 1500});
    });
  });

  test('times spans with its stopwatch, not the wall clock', () {
    var elapsed = Duration.zero;
    var wallClock = DateTime(2026, 1, 1, 12);
    final stopwatch = Clock(() => DateTime(2026).add(elapsed)).stopwatch();

    withClock(Clock(() => wallClock), () {
      final tracer = HlsStatsTracer(stopwatch: stopwatch)
        ..onState(HlsPlaybackState.playing)
        ..onState(HlsPlaybackState.buffering);
      elapsed += const Duration(seconds: 2);
      // The device time is set back an hour during the stall.
      wallClock = wallClock.subtract(const Duration(hours: 1));
      tracer.onState(HlsPlaybackState.playing);
      elapsed += const Duration(seconds: 3);

      final sample = tracer.sample();
      expect(sample.stallDurationMs, 2000);
      expect(sample.watchDurationMs, 3000);
      final events = tracer.take();
      expect(events[1].data, {'duration_ms': 2000});
      expect(events[1].timestamp, wallClock.millisecondsSinceEpoch);
    });
  });

  test('traces the first frame once and the end of the stream', () {
    final tracer = HlsStatsTracer()
      ..onFirstFrame()
      ..onState(HlsPlaybackState.playing)
      ..onFirstFrame()
      ..onState(HlsPlaybackState.ended);

    expect(types(tracer.take()), ['first_frame', 'stream_ended']);
  });

  test('traces an error once per code and forgets it once playing', () {
    final tracer = HlsStatsTracer()
      ..onError('http_503')
      ..onError('http_503');
    expect(tracer.errorCode, 'http_503');

    tracer.onState(HlsPlaybackState.playing);
    expect(tracer.errorCode, isNull);
    expect(types(tracer.take()), ['error']);
  });

  test('forgets the error once the stream ends', () {
    final tracer = HlsStatsTracer()..onError('IO_BAD_HTTP_STATUS');

    tracer.onState(HlsPlaybackState.ended);

    expect(tracer.errorCode, isNull);
  });

  test('a failure sets the error code, also after stop', () {
    final tracer = HlsStatsTracer()
      ..stop()
      ..fail('load_timeout');

    expect(tracer.errorCode, 'load_timeout');
  });

  test('hands out at most 100 events per take, and keeps them on '
      'rollback', () {
    final tracer = HlsStatsTracer();
    for (var i = 0; i < 150; i++) {
      tracer.onError('code_$i');
    }

    final first = tracer.take();
    expect(first, hasLength(HlsStatsTracer.maxEventsPerReport));
    tracer.rollback(first);
    expect(tracer.take().first.data, {'code': 'code_0'});
    expect(tracer.take(), hasLength(50));
  });

  test('keeps at most 1000 events, dropping the oldest', () {
    final tracer = HlsStatsTracer();
    for (var i = 0; i < 1005; i++) {
      tracer.onError('code_$i');
    }

    expect(tracer.take().first.data, {'code': 'code_5'});
  });

  group('hlsPlaybackStats', () {
    const totals = (
      watchDurationMs: 1,
      stallCount: 2,
      stallDurationMs: 3,
      maxStallDurationMs: 4,
    );

    test('measures the bitrate from what was played', () {
      final stats = hlsPlaybackStats(
        metrics: const HlsPlayerMetrics(
          width: 1280,
          height: 720,
          playedBits: 24000000,
          playedDurationMs: 8000,
        ),
        totals: totals,
        now: DateTime(2026),
      );

      expect(stats.bitrateKbps, 3000);
      expect(stats.width, 1280);
      expect(stats.stallCount, 2);
    });

    test('takes the latency from the program date time when there is '
        'one', () {
      final now = DateTime(2026, 1, 1, 12);
      final stats = hlsPlaybackStats(
        metrics: HlsPlayerMetrics(
          liveEdgeOffsetMs: 3000,
          programDateTime: now.subtract(const Duration(seconds: 17)),
        ),
        totals: totals,
        now: now,
      );

      expect(stats.liveLatencyMs, 17000);
    });

    test('falls back to the distance to the live edge', () {
      final stats = hlsPlaybackStats(
        metrics: const HlsPlayerMetrics(liveEdgeOffsetMs: 3000),
        totals: totals,
        now: DateTime(2026),
      );

      expect(stats.liveLatencyMs, 3000);
      expect(stats.bitrateKbps, 0);
    });
  });
}
