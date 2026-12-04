import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/hls/hls_stats_reporter.dart';
import 'package:stream_video/src/call/hls/hls_stats_tracer.dart';
import 'package:stream_video/stream_video.dart';

import '../fixtures/fake_hls_player.dart';

const _options = StatsOptions(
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

Result<None> _failure(int? status) => Result.failure(
  StreamVideoExceptionWithCause(
    message: 'failed',
    cause: status == null
        ? Exception('offline')
        : StreamApiException(message: 'HTTP $status', statusCode: status),
  ),
);

void main() {
  late List<ReportHLSStatsRequest> sent;
  late List<Result<None>> answers;
  late HlsStatsTracer tracer;
  late FakeHlsPlayer player;

  Future<Result<None>> send(ReportHLSStatsRequest request) async {
    sent.add(request);
    return answers.isEmpty ? const Result.success(none) : answers.removeAt(0);
  }

  HlsStatsReporter create({StatsOptions options = _options}) =>
      HlsStatsReporter.create(
        send: send,
        player: player,
        tracer: tracer,
        statsOptions: options,
        statsToken: 'token',
        callSessionId: 'call-session',
        unifiedSessionId: 'unified',
        client: _client,
      )!;

  setUp(() {
    sent = [];
    answers = [];
    tracer = HlsStatsTracer();
    player = FakeHlsPlayer('https://hls.example.com/a.m3u8');
  });

  group('create', () {
    HlsStatsReporter? createWith({
      bool? enableHlsStats = true,
      String? statsToken = 'token',
      String callSessionId = 'call-session',
    }) => HlsStatsReporter.create(
      send: send,
      player: player,
      tracer: tracer,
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
      expect(sent.single.type, ReportHLSStatsRequestType.started);
      expect(sent.single.stats, isNull);
      expect(sent.single.statsToken, 'token');
      expect(sent.single.unifiedSessionId, 'unified');
      expect(sent.single.callSessionId, 'call-session');
      expect(sent.single.sdk, 'stream-video-flutter');

      tracer.onState(HlsPlaybackState.playing);
      player.nextMetrics = const HlsPlayerMetrics(width: 640, height: 360);
      async.elapse(const Duration(seconds: 4));
      expect(sent.map((r) => r.type), [
        ReportHLSStatsRequestType.started,
        ReportHLSStatsRequestType.stats,
        ReportHLSStatsRequestType.stats,
      ]);
      expect(sent.last.stats?.width, 640);
      expect(sent.last.stats?.watchDurationMs, 4000);

      reporter.stop();
      async.flushMicrotasks();
      expect(sent.last.type, ReportHLSStatsRequestType.ended);
      expect(sent.last.endReason, ReportHLSStatsRequestEndReason.left);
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

      expect(sent.last.endReason, ReportHLSStatsRequestEndReason.error);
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

      // The stats reports queue behind the retries.
      expect(
        sent.take(4).every((r) => r.type == ReportHLSStatsRequestType.started),
        isTrue,
      );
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

  test('stops reporting once the token is refused', () {
    fakeAsync((async) {
      answers = [_failure(403)];
      final reporter = create()..start();
      async.elapse(const Duration(seconds: 10));
      reporter.stop();
      async.flushMicrotasks();

      expect(sent, hasLength(1));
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
      expect(sent.last.events?.map((e) => e.type), ['first_frame']);

      async.elapse(const Duration(seconds: 2));
      expect(sent.last.events?.map((e) => e.type), ['first_frame']);

      async.elapse(const Duration(seconds: 2));
      expect(sent.last.events, isEmpty);
      reporter.stop();
      async.flushMicrotasks();
    });
  });
}
