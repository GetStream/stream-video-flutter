import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/open_api/video/coordinator/api.dart';
import 'package:stream_video/src/call/hls/hls_stats_reporter.dart';
import 'package:stream_video/src/call/hls/hls_stats_tracer.dart';
import 'package:stream_video/stream_video.dart';

import '../fixtures/fake_hls_player.dart';

final _options = StatsOptions(
  enableRtcStats: false,
  reportingIntervalMs: 5000,
  enableHlsStats: true,
  reportingHlsIntervalMs: 2000,
);

const HlsStatsClient _client = (
  sdk: 'stream-video-flutter',
  sdkVersion: '2.0.0',
  os: 'android',
  osVersion: '16',
  browser: null,
  browserVersion: null,
);

/// A stopwatch on the clock of the zone it is read in, such as the one of
/// `fakeAsync`.
Stopwatch _zoneStopwatch() => Clock(() => clock.now()).stopwatch();

/// A failed report: the backend answered [status], or with a null status
/// the request did not reach it, which the generated client reports as a
/// 400 with the cause as its inner exception.
Result<None> _failure(int? status) => Result.failure(
  VideoErrorWithCause(
    message: 'failed',
    cause: status == null
        ? ApiException.withInner(
            400,
            'Socket operation failed',
            Exception('offline'),
            null,
          )
        : ApiException(status, 'HTTP $status'),
  ),
);

void main() {
  late List<ReportHLSStatsRequest> sent;
  late List<Result<None>> answers;
  Completer<void>? gate;
  late HlsStatsTracer tracer;
  late FakeHlsPlayer player;

  Future<Result<None>> send(ReportHLSStatsRequest request) async {
    sent.add(request);
    await gate?.future;
    return answers.isEmpty ? const Result.success(none) : answers.removeAt(0);
  }

  HlsStatsReporter create({StatsOptions? options}) =>
      HlsStatsReporter.factoryFor(
        send: send,
        statsOptions: options ?? _options,
        statsToken: 'token',
        callSessionId: 'call-session',
        unifiedSessionId: 'unified',
        client: _client,
      )!(HlsStatsSource(player: player, tracer: tracer));

  setUp(() {
    sent = [];
    answers = [];
    gate = null;
    tracer = HlsStatsTracer(stopwatch: _zoneStopwatch());
    player = FakeHlsPlayer('https://hls.example.com/a.m3u8');
  });

  group('factoryFor', () {
    HlsStatsReporterFactory? createWith({
      bool? enableHlsStats = true,
      String? statsToken = 'token',
      String callSessionId = 'call-session',
    }) => HlsStatsReporter.factoryFor(
      send: send,
      statsOptions: StatsOptions(
        enableRtcStats: false,
        reportingIntervalMs: 5000,
        enableHlsStats: enableHlsStats,
      ),
      statsToken: statsToken,
      callSessionId: callSessionId,
      unifiedSessionId: 'unified',
      client: _client,
    );

    test('needs the stats turned on, a token and a call session', () {
      expect(createWith(), isNotNull);
      expect(createWith(enableHlsStats: null), isNotNull);
      expect(createWith(enableHlsStats: false), isNull);
      expect(createWith(statsToken: null), isNull);
      expect(createWith(statsToken: ''), isNull);
      expect(createWith(callSessionId: ''), isNull);
    });
  });

  test('the interval prefers the HLS one and stays between 1 and 60 s', () {
    Duration of({int? hls, int rtc = 0}) => HlsStatsReporter.intervalOf(
      StatsOptions(
        enableRtcStats: false,
        reportingIntervalMs: rtc,
        reportingHlsIntervalMs: hls,
      ),
    );

    expect(of(hls: 2000, rtc: 5000), const Duration(seconds: 2));
    expect(of(rtc: 5000), const Duration(seconds: 5));
    expect(of(), const Duration(seconds: 10));
    expect(of(hls: 10), const Duration(seconds: 1));
    expect(of(hls: 600000), const Duration(seconds: 60));
  });

  test('sends started, stats every interval and ended', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();
      expect(sent.single.type, ReportHLSStatsRequestTypeEnum.started);
      expect(sent.single.stats, isNull);
      expect(sent.single.statsToken, 'token');
      expect(sent.single.unifiedSessionId, 'unified');
      expect(sent.single.callSessionId, 'call-session');
      expect(sent.single.sdk, 'stream-video-flutter');

      tracer.onState(HlsPlaybackState.playing);
      player.nextMetrics = const HlsPlayerMetrics(width: 640, height: 360);
      async.elapse(const Duration(seconds: 4));
      expect(sent.map((r) => r.type), [
        ReportHLSStatsRequestTypeEnum.started,
        ReportHLSStatsRequestTypeEnum.stats,
        ReportHLSStatsRequestTypeEnum.stats,
      ]);
      expect(sent.last.stats?.width, 640);
      expect(sent.last.stats?.watchDurationMs, 4000);

      reporter.stop();
      async.flushMicrotasks();
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
      expect(sent.last.endReason, ReportHLSStatsRequestEndReasonEnum.left);
      expect(
        sent.map((r) => r.userSessionId).toSet(),
        hasLength(1),
      );

      async.elapse(const Duration(seconds: 10));
      expect(sent, hasLength(4));
    });
  });

  test('ended carries the error playback stopped with', () {
    fakeAsync((async) {
      final reporter = create()..start();
      tracer.fail('load_timeout');
      reporter.stop();
      async.flushMicrotasks();

      expect(sent.last.endReason, ReportHLSStatsRequestEndReasonEnum.error);
      expect(sent.last.errorCode, 'load_timeout');
    });
  });

  test('sends nothing on stop when it never started', () {
    fakeAsync((async) {
      create().stop();
      async.flushMicrotasks();

      expect(sent, isEmpty);
    });
  });

  test('retries started after 1, 2 and 4 s on a retryable failure', () {
    fakeAsync((async) {
      answers = [_failure(503), _failure(null), _failure(429), _failure(500)];
      create().start();
      async.flushMicrotasks();
      expect(sent, hasLength(1));

      async.elapse(const Duration(seconds: 1));
      expect(sent, hasLength(2));
      async.elapse(const Duration(seconds: 2));
      expect(sent, hasLength(3));
      async.elapse(const Duration(milliseconds: 3999));
      expect(sent, hasLength(3));
      async.elapse(const Duration(milliseconds: 1));
      expect(sent, hasLength(greaterThanOrEqualTo(4)));

      // Three retries, then it gives up; the ticks meanwhile send nothing.
      expect(
        sent.map((r) => r.type),
        everyElement(ReportHLSStatsRequestTypeEnum.started),
      );
      async.elapse(const Duration(seconds: 30));
      expect(
        sent.where((r) => r.type == ReportHLSStatsRequestTypeEnum.started),
        hasLength(4),
      );
    });
  });

  test('retries ended, keeping its reason and events', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();
      tracer
        ..onFirstFrame()
        ..fail('http_404');
      answers = [_failure(503), _failure(503)];
      reporter.stop();
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 3));

      final ended = sent.where(
        (r) => r.type == ReportHLSStatsRequestTypeEnum.ended,
      );
      expect(ended, hasLength(3));
      expect(ended.map((r) => r.errorCode).toSet(), {'http_404'});
      expect(ended.last.events.map((e) => e.type), ['first_frame']);
    });
  });

  test('ends with the tracer totals when the metrics fail', () {
    fakeAsync((async) {
      player.onMetrics = () => throw StateError('gone');
      final reporter = create()..start();
      tracer.onState(HlsPlaybackState.playing);
      async.elapse(const Duration(seconds: 1));
      reporter.stop();
      async.flushMicrotasks();

      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
      expect(sent.last.stats?.watchDurationMs, 1000);
      expect(sent.last.stats?.width, 0);
    });
  });

  test('ends without waiting for metrics that never come', () {
    fakeAsync((async) {
      player.onMetrics = () => Completer<HlsPlayerMetrics>().future;
      final reporter = create()..start();
      var stopped = false;
      reporter.stop().then((_) => stopped = true);
      async.elapse(HlsStatsReporter.metricsTimeout);

      expect(stopped, isTrue);
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
    });
  });

  test('ends with the last metrics read when the final read hangs', () {
    fakeAsync((async) {
      player.nextMetrics = const HlsPlayerMetrics(width: 640, height: 360);
      final reporter = create()..start();
      async.elapse(const Duration(seconds: 2));
      expect(sent.last.stats?.width, 640);

      player.onMetrics = () => Completer<HlsPlayerMetrics>().future;
      var stopped = false;
      reporter.stop().then((_) => stopped = true);
      async.elapse(HlsStatsReporter.finalMetricsTimeout);

      expect(stopped, isTrue);
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
      expect(sent.last.stats?.width, 640);
    });
  });

  test('a stats report repeats the last metrics when a read fails', () {
    fakeAsync((async) {
      player.nextMetrics = const HlsPlayerMetrics(width: 640, height: 360);
      create(
        options: StatsOptions(
          enableRtcStats: false,
          reportingIntervalMs: 5000,
          enableHlsStats: true,
          reportingHlsIntervalMs: 1000,
        ),
      ).start();
      async.elapse(const Duration(seconds: 1));
      expect(sent.last.stats?.width, 640);

      player.onMetrics = () => throw StateError('gone');
      async.elapse(const Duration(seconds: 1));

      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.stats);
      expect(sent.last.stats?.width, 640);
    });
  });

  test('the live latency does not grow while reads fail', () {
    fakeAsync((async) {
      player.onMetrics = () async => HlsPlayerMetrics(
        programDateTime: clock.now().subtract(const Duration(seconds: 17)),
      );
      final reporter = create()..start();
      async.elapse(const Duration(seconds: 2));
      expect(sent.last.stats?.liveLatencyMs, 17000);

      player.onMetrics = () => throw StateError('gone');
      async.elapse(const Duration(seconds: 4));
      expect(sent, hasLength(4));
      expect(sent.last.stats?.liveLatencyMs, 17000);

      reporter.stop();
      async.flushMicrotasks();
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
      expect(sent.last.stats?.liveLatencyMs, 17000);
    });
  });

  test('a slow metrics read skips the ticks that come meanwhile', () {
    fakeAsync((async) {
      var reads = 0;
      player.onMetrics = () {
        reads++;
        return Completer<HlsPlayerMetrics>().future;
      };
      create(
        options: StatsOptions(
          enableRtcStats: false,
          reportingIntervalMs: 5000,
          enableHlsStats: true,
          reportingHlsIntervalMs: 1000,
        ),
      ).start();
      async.elapse(const Duration(milliseconds: 2500));

      expect(reads, 1);
      async.elapse(const Duration(seconds: 1));
      expect(
        sent.where((r) => r.type == ReportHLSStatsRequestTypeEnum.stats),
        hasLength(1),
      );
    });
  });

  test('a second stop waits for the final stats of the first', () {
    fakeAsync((async) {
      final metrics = Completer<HlsPlayerMetrics>();
      player.onMetrics = () => metrics.future;
      final reporter = create()..start();
      async.flushMicrotasks();

      var stopped = 0;
      reporter.stop().then((_) => stopped++);
      reporter.stop().then((_) => stopped++);
      async.flushMicrotasks();
      expect(stopped, 0);

      metrics.complete(const HlsPlayerMetrics());
      async.flushMicrotasks();
      expect(stopped, 2);
      expect(
        sent.where((r) => r.type == ReportHLSStatsRequestTypeEnum.ended),
        hasLength(1),
      );
    });
  });

  test('a stats report sampled while it stops is dropped', () {
    fakeAsync((async) {
      final metrics = Completer<HlsPlayerMetrics>();
      final reporter = create()..start();
      async.flushMicrotasks();
      player.onMetrics = () => metrics.future;
      async.elapse(const Duration(seconds: 2)); // a stats tick waits
      player.onMetrics = null;
      reporter.stop();
      async.flushMicrotasks();
      metrics.complete(const HlsPlayerMetrics());
      async.flushMicrotasks();

      expect(sent.map((r) => r.type).last, ReportHLSStatsRequestTypeEnum.ended);
      expect(
        sent.where((r) => r.type == ReportHLSStatsRequestTypeEnum.stats),
        isEmpty,
      );
    });
  });

  test('ended counts a stall still open', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();
      tracer
        ..onState(HlsPlaybackState.playing)
        ..onState(HlsPlaybackState.buffering);
      async.elapse(const Duration(milliseconds: 1500));
      reporter.stop();
      async.flushMicrotasks();

      final ended = sent.last;
      expect(ended.stats?.stallDurationMs, 1500);
      expect(ended.stats?.maxStallDurationMs, 1500);
      expect(ended.events.map((e) => e.type), ['stall_start', 'stall_end']);
    });
  });

  test('a token refused mid-session stops the reports, ended '
      'included', () {
    fakeAsync((async) {
      answers = [const Result.success(none), _failure(403)];
      final reporter = create()..start();
      async.elapse(const Duration(seconds: 6));
      reporter.stop();
      async.flushMicrotasks();

      expect(sent.map((r) => r.type), [
        ReportHLSStatsRequestTypeEnum.started,
        ReportHLSStatsRequestTypeEnum.stats,
      ]);
    });
  });

  test('ends a recovered session as left', () {
    fakeAsync((async) {
      final reporter = create()..start();
      tracer
        ..onError('http_503')
        ..onState(HlsPlaybackState.playing);
      reporter.stop();
      async.flushMicrotasks();

      expect(sent.last.endReason, ReportHLSStatsRequestEndReasonEnum.left);
      expect(sent.last.errorCode, isNull);
    });
  });

  test('ends a stream that finished after a recoverable error as '
      'left', () {
    fakeAsync((async) {
      final reporter = create()..start();
      tracer
        ..onState(HlsPlaybackState.playing)
        ..onError('IO_BAD_HTTP_STATUS')
        ..onState(HlsPlaybackState.ended);
      reporter.stop();
      async.flushMicrotasks();

      expect(sent.last.endReason, ReportHLSStatsRequestEndReasonEnum.left);
      expect(sent.last.errorCode, isNull);
    });
  });

  test('sends the events that do not fit in ended before it', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();
      for (var i = 0; i < 250; i++) {
        tracer.onError('code_$i');
      }
      reporter.stop();
      async.flushMicrotasks();

      final last = sent.sublist(sent.length - 3);
      expect(last.map((r) => r.type), [
        ReportHLSStatsRequestTypeEnum.stats,
        ReportHLSStatsRequestTypeEnum.stats,
        ReportHLSStatsRequestTypeEnum.ended,
      ]);
      expect(last.map((r) => r.events.length), [100, 100, 50]);
    });
  });

  test('counts the events for ended once the reports before are done', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();
      for (var i = 0; i < 250; i++) {
        tracer.onError('code_$i');
      }
      // A stats report takes 100 events and waits for its answer.
      gate = Completer<void>();
      answers = [_failure(503)];
      async.elapse(const Duration(seconds: 2));
      expect(sent.last.events, hasLength(100));

      reporter.stop();
      async.flushMicrotasks();
      // It fails and puts its 100 events back.
      gate!.complete();
      gate = null;
      async.flushMicrotasks();

      final last = sent.sublist(sent.length - 3);
      expect(last.map((r) => r.type), [
        ReportHLSStatsRequestTypeEnum.stats,
        ReportHLSStatsRequestTypeEnum.stats,
        ReportHLSStatsRequestTypeEnum.ended,
      ]);
      expect(last.map((r) => r.events.length), [100, 100, 50]);
    });
  });

  test('does not retry a refused report', () {
    fakeAsync((async) {
      answers = [_failure(400)];
      create().start();
      async.elapse(const Duration(milliseconds: 1500));

      expect(sent, hasLength(1));
    });
  });

  test('stops reporting once the stats token is refused', () {
    fakeAsync((async) {
      answers = [_failure(403)];
      final reporter = create()..start();
      async.elapse(const Duration(seconds: 10));
      reporter.stop();
      async.flushMicrotasks();

      expect(sent, hasLength(1));
    });
  });

  for (final status in [400, 404]) {
    test('drops only the report refused with $status', () {
      fakeAsync((async) {
        answers = [const Result.success(none), _failure(status)];
        final reporter = create()..start();
        async.elapse(const Duration(seconds: 4));
        reporter.stop();
        async.flushMicrotasks();

        expect(sent.map((r) => r.type), [
          ReportHLSStatsRequestTypeEnum.started,
          ReportHLSStatsRequestTypeEnum.stats,
          ReportHLSStatsRequestTypeEnum.stats,
          ReportHLSStatsRequestTypeEnum.ended,
        ]);
      });
    });
  }

  test('keeps reporting after a refused report that may succeed later', () {
    fakeAsync((async) {
      answers = [_failure(409)];
      create().start();
      async.elapse(const Duration(seconds: 2));

      expect(sent, hasLength(2));
    });
  });

  test('a report without an answer times out, and the next one goes out '
      'with its events', () {
    fakeAsync((async) {
      create().start();
      async.flushMicrotasks();

      tracer.onState(HlsPlaybackState.playing);
      tracer.onState(HlsPlaybackState.buffering);
      gate = Completer();
      async.elapse(const Duration(seconds: 2));
      expect(sent, hasLength(2));
      expect(sent.last.events, isNotEmpty);
      final events = sent.last.events;

      gate = null;
      async.elapse(HlsStatsReporter.sendTimeout);
      expect(sent, hasLength(2));

      async.elapse(const Duration(seconds: 1));
      expect(sent, hasLength(3));
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.stats);
      expect(sent.last.events, containsAll(events));
    });
  });

  test('ended goes out after a report without an answer', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();

      gate = Completer();
      async.elapse(const Duration(seconds: 2));
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.stats);

      gate = null;
      reporter.stop();
      async.elapse(HlsStatsReporter.sendTimeout);
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
    });
  });

  test('retries ended when it gets no answer', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();

      gate = Completer();
      reporter.stop();
      async.flushMicrotasks();
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
      expect(sent, hasLength(2));

      gate = null;
      async.elapse(
        HlsStatsReporter.sendTimeout + HlsStatsReporter.retryDelays.first,
      );
      expect(sent, hasLength(3));
      expect(sent.last.type, ReportHLSStatsRequestTypeEnum.ended);
      expect(sent.last.endReason, ReportHLSStatsRequestEndReasonEnum.left);
    });
  });

  test('keeps events until a report delivers them', () {
    fakeAsync((async) {
      final reporter = create()..start();
      async.flushMicrotasks();
      tracer
        ..onFirstFrame()
        ..onState(HlsPlaybackState.playing);
      answers = [_failure(503)];
      async.elapse(const Duration(seconds: 2));
      expect(sent.last.events.map((e) => e.type), ['first_frame']);

      async.elapse(const Duration(seconds: 2));
      expect(sent.last.events.map((e) => e.type), ['first_frame']);

      async.elapse(const Duration(seconds: 2));
      expect(sent.last.events, isEmpty);
      reporter.stop();
      async.flushMicrotasks();
    });
  });
}
