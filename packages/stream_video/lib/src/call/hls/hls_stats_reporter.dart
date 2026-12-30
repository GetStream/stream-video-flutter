import 'dart:async';

import 'package:clock/clock.dart';
import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';

import '../../../open_api/video/coordinator/api.dart';
import '../../errors/video_error.dart';
import '../../logger/impl/tagged_logger.dart';
import '../../utils/none.dart';
import '../../utils/result.dart';
import 'hls_player.dart';
import 'hls_stats_tracer.dart';

/// Sends one `hls_stats` report.
@internal
typedef HlsStatsSender =
    Future<Result<None>> Function(ReportHLSStatsRequest request);

/// What a stats reporter reads: the player and the tracer of its events.
@internal
class HlsStatsSource {
  const HlsStatsSource({required this.player, required this.tracer});

  final HlsPlayer player;
  final HlsStatsTracer tracer;
}

/// Creates the stats reporter of a player.
@internal
typedef HlsStatsReporterFactory =
    HlsStatsReporter Function(HlsStatsSource source);

/// Who sends the HLS stats: the SDK, the OS and the browser.
@internal
typedef HlsStatsClient = ({
  String sdk,
  String sdkVersion,
  String? os,
  String? osVersion,
  String? browser,
  String? browserVersion,
});

/// Reports one HLS playback session to `hls_stats`: `started` when the
/// player starts loading, `stats` every interval, and `ended`.
///
/// `started` and `ended` are retried after 1, 2 and 4 s on a network error,
/// a timeout, 408, 429 or 5xx. A 400, 403 or 404 stops the reports. Events a
/// report fails to deliver go back in the buffer when the failure is
/// retryable.
@internal
class HlsStatsReporter {
  HlsStatsReporter({
    required HlsStatsSender send,
    required this._player,
    required this._tracer,
    required String statsToken,
    required String callSessionId,
    required String unifiedSessionId,
    required HlsStatsClient client,
    required this.interval,
  }) : _sendRequest = send,
       _request = ReportHLSStatsRequest(
         statsToken: statsToken,
         callSessionId: callSessionId,
         unifiedSessionId: unifiedSessionId,
         userSessionId: const Uuid().v4(),
         sdk: client.sdk,
         sdkVersion: client.sdkVersion,
         os: client.os,
         osVersion: client.osVersion,
         browser: client.browser,
         browserVersion: client.browserVersion,
         // ignore: deprecated_member_use_from_same_package, required field
         timestamp: 0,
         type: ReportHLSStatsRequestTypeEnum.started,
       );

  /// Creates the reporter factory of a call, or returns null when the call
  /// has the HLS stats turned off, the server sent no stats token, or there
  /// is no call session id.
  static HlsStatsReporterFactory? factoryFor({
    required HlsStatsSender send,
    required StatsOptions statsOptions,
    required String? statsToken,
    required String callSessionId,
    required String unifiedSessionId,
    required HlsStatsClient client,
  }) {
    if (statsOptions.enableHlsStats == false) return null;
    if (statsToken == null || statsToken.isEmpty || callSessionId.isEmpty) {
      _createLogger.w(
        () =>
            '[factoryFor] no stats token or call session id, '
            'not reporting HLS stats',
      );
      return null;
    }

    final interval = intervalOf(statsOptions);
    return (source) => HlsStatsReporter(
      send: send,
      player: source.player,
      tracer: source.tracer,
      statsToken: statsToken,
      callSessionId: callSessionId,
      unifiedSessionId: unifiedSessionId,
      client: client,
      interval: interval,
    );
  }

  /// The interval of the `stats` reports: `reporting_hls_interval_ms`, else
  /// `reporting_interval_ms`, else 10 s, kept between 1 and 60 s. The server
  /// ends a session that sends nothing for twice the interval plus 30 s.
  static Duration intervalOf(StatsOptions options) {
    final hlsMs = options.reportingHlsIntervalMs ?? 0;
    final ms = hlsMs > 0
        ? hlsMs
        : options.reportingIntervalMs > 0
        ? options.reportingIntervalMs
        : 10000;
    return Duration(milliseconds: ms.clamp(1000, 60000));
  }

  static final _createLogger = taggedLogger(tag: 'SV:HlsStatsReporter');

  /// How long a read of the player's metrics may take.
  static const metricsTimeout = Duration(seconds: 2);

  /// How long the final read may take before `ended` uses the last metrics
  /// read instead, so a stuck player holds up its release only briefly.
  static const finalMetricsTimeout = Duration(milliseconds: 500);

  /// How long a report may take before it counts as failed. Reports go out one
  /// at a time, so one stuck on a bad connection would hold up all later ones,
  /// `ended` included.
  static const sendTimeout = Duration(seconds: 5);

  static const retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  final HlsStatsSender _sendRequest;
  final HlsPlayer _player;
  final HlsStatsTracer _tracer;
  final ReportHLSStatsRequest _request;
  final _logger = taggedLogger(tag: 'SV:HlsStatsReporter');

  /// How often a `stats` report goes out.
  final Duration interval;

  Future<void> _sending = Future.value();

  /// How many queued steps have not finished yet.
  int _queued = 0;

  /// Whether a `stats` tick is reading the player's metrics.
  bool _sampling = false;

  /// The metrics the player last returned.
  HlsPlayerMetrics? _lastMetrics;
  _ReporterPhase _phase = const _Idle();

  /// Whether the server refused the reports for good: nothing more is sent.
  bool _isRefused = false;

  /// The statuses after which no report can succeed.
  static const _permanentStatuses = {400, 403, 404};

  /// Sends `started` and starts the `stats` reports.
  void start() {
    if (_phase is! _Idle) return;
    _phase = _Started(
      Timer.periodic(interval, (_) => unawaited(_sendStats())),
    );
    unawaited(_enqueue(ReportHLSStatsRequestTypeEnum.started, retry: true));
  }

  /// Sends `ended` if the session started, with `end_reason` `error` when
  /// the tracer holds an error code, else `left`. Events that do not fit in
  /// it go out in `stats` reports before it.
  ///
  /// Returns once the final stats are read from the player, so the player
  /// can be released then; the report itself goes out after that. A second
  /// call returns the same future.
  Future<void> stop() {
    switch (_phase) {
      case _Stopped(:final stopping):
        return stopping;
      case final phase:
        final stopping = _stop(phase);
        _phase = _Stopped(stopping);
        return stopping;
    }
  }

  Future<void> _stop(_ReporterPhase phase) async {
    if (phase case _Started(:final timer)) timer.cancel();
    if (phase is! _Started) {
      _tracer.stop();
      return;
    }

    final stats = await _sample(
      timeout: finalMetricsTimeout,
      fallback: _lastMetrics,
    );
    _tracer.stop();
    final errorCode = _tracer.errorCode;
    unawaited(
      _runInQueue(() async {
        // Counted once the reports before are done, so it includes the
        // events a failed report put back.
        final extraReports =
            (_tracer.pendingEvents - 1) ~/ HlsStatsTracer.maxEventsPerReport;
        for (var i = 0; i < extraReports; i++) {
          await _sendLogged(ReportHLSStatsRequestTypeEnum.stats, stats: stats);
        }
        await _sendLogged(
          ReportHLSStatsRequestTypeEnum.ended,
          stats: stats,
          endReason: errorCode == null
              ? ReportHLSStatsRequestEndReasonEnum.left
              : ReportHLSStatsRequestEndReasonEnum.error,
          errorCode: errorCode,
          retry: true,
        );
      }),
    );
  }

  /// The reports still going out, for tests.
  @visibleForTesting
  Future<void> get idle => _sending;

  Future<void> _sendStats() async {
    // A report still going out, such as a retrying `started`, takes the
    // events of this tick too.
    // A slow read of the metrics skips the ticks that come meanwhile.
    if (_queued > 0 || _sampling) return;
    _sampling = true;
    final HLSPlaybackStats stats;
    try {
      // A failed read repeats the last metrics rather than reporting zeros.
      stats = await _sample(fallback: _lastMetrics);
    } finally {
      _sampling = false;
    }
    if (_phase is _Stopped) return;
    await _enqueue(ReportHLSStatsRequestTypeEnum.stats, stats: stats);
  }

  /// Sends a report after the ones before it, so their events stay in
  /// order.
  Future<void> _enqueue(
    ReportHLSStatsRequestTypeEnum type, {
    HLSPlaybackStats? stats,
    bool retry = false,
  }) => _runInQueue(() => _sendLogged(type, stats: stats, retry: retry));

  /// Runs [step] after the steps queued before it.
  Future<void> _runInQueue(Future<void> Function() step) {
    _queued++;
    return _sending = _sending
        .then((_) => step())
        .whenComplete(
          () => _queued--,
        );
  }

  /// Sends a report, logging instead of throwing when it fails.
  Future<void> _sendLogged(
    ReportHLSStatsRequestTypeEnum type, {
    HLSPlaybackStats? stats,
    ReportHLSStatsRequestEndReasonEnum? endReason,
    String? errorCode,
    bool retry = false,
  }) =>
      _send(
        type,
        stats: stats,
        endReason: endReason,
        errorCode: errorCode,
        retry: retry,
      ).catchError(
        (Object e, StackTrace stk) =>
            _logger.w(() => '[send] $type failed: $e\n$stk'),
      );

  Future<void> _send(
    ReportHLSStatsRequestTypeEnum type, {
    required HLSPlaybackStats? stats,
    required ReportHLSStatsRequestEndReasonEnum? endReason,
    required String? errorCode,
    required bool retry,
  }) async {
    for (var attempt = 0; ; attempt++) {
      if (_isRefused) return;

      final events = _tracer.take();
      final result = await _sendWithTimeout(
        ReportHLSStatsRequest(
          statsToken: _request.statsToken,
          callSessionId: _request.callSessionId,
          unifiedSessionId: _request.unifiedSessionId,
          userSessionId: _request.userSessionId,
          sdk: _request.sdk,
          sdkVersion: _request.sdkVersion,
          os: _request.os,
          osVersion: _request.osVersion,
          browser: _request.browser,
          browserVersion: _request.browserVersion,
          type: type,
          stats: stats,
          events: events,
          endReason: endReason,
          errorCode: errorCode,
          // ignore: deprecated_member_use_from_same_package, required field
          timestamp: clock.now().millisecondsSinceEpoch,
        ),
      );
      if (result is! Failure) return;

      final retryable = _onSendFailed(result, events);
      if (!retry || !retryable || attempt >= retryDelays.length) {
        _logger.w(() => '[send] $type failed: ${result.error}');
        return;
      }
      await Future<void>.delayed(retryDelays[attempt]);
    }
  }

  /// Sends [request], as a failure when no answer comes within [sendTimeout].
  Future<Result<None>> _sendWithTimeout(ReportHLSStatsRequest request) =>
      _sendRequest(request).timeout(
        sendTimeout,
        onTimeout: () => Result.failure(
          VideoError(message: 'no answer within ${sendTimeout.inSeconds} s'),
        ),
      );

  /// Handles a report the backend refused: a permanent refusal stops the
  /// reports, and a failure worth retrying puts [events] back for the next
  /// report. Returns whether the report may be retried.
  bool _onSendFailed(Failure failure, List<HLSPlayerEvent> events) {
    final status = _apiStatusCode(failure.error);
    if (_permanentStatuses.contains(status)) {
      _logger.w(() => '[send] refused with $status, stopping the reports');
      _isRefused = true;
      if (_phase case _Started(:final timer)) timer.cancel();
    }
    final retryable =
        status == null || status == 408 || status == 429 || status >= 500;
    if (retryable) _tracer.rollback(events);
    return retryable;
  }

  /// Reads the stats, with [fallback] as the metrics when the player does
  /// not answer within [timeout].
  Future<HLSPlaybackStats> _sample({
    Duration timeout = metricsTimeout,
    HlsPlayerMetrics? fallback,
  }) async {
    var metrics = fallback ?? const HlsPlayerMetrics();
    try {
      metrics = _lastMetrics = await _player.metrics().timeout(timeout);
    } catch (e, stk) {
      _logger.w(() => '[sample] reading the player metrics failed: $e\n$stk');
    }
    return hlsPlaybackStats(
      metrics: metrics,
      totals: _tracer.sample(),
      now: clock.now(),
    );
  }
}

/// The HTTP status the backend answered with, or null when the request did
/// not reach it: the generated client reports a network failure as a 400
/// with the cause as its inner exception.
int? _apiStatusCode(VideoError error) {
  if (error case VideoErrorWithCause(
    cause: final ApiException cause,
  ) when cause.innerException == null) {
    return cause.code;
  }
  return null;
}

/// Where a reporter is: not started, sending reports, or stopped.
sealed class _ReporterPhase {
  const _ReporterPhase();
}

final class _Idle extends _ReporterPhase {
  const _Idle();
}

/// Sends a `stats` report on every tick of [timer].
final class _Started extends _ReporterPhase {
  const _Started(this.timer);

  final Timer timer;
}

/// Stopped; [stopping] completes once the final stats are read.
final class _Stopped extends _ReporterPhase {
  const _Stopped(this.stopping);

  final Future<void> stopping;
}
