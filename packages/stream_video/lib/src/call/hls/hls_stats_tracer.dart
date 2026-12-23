import 'package:clock/clock.dart';
import 'package:meta/meta.dart';

import '../../../open_api/video/coordinator/api.dart';
import '../../models/playback_type.dart';
import 'hls_player.dart';

/// Counts one HLS playback session's watch time and stalls, and buffers its
/// events until a report takes them.
///
/// A stall is [HlsPlaybackState.playing] followed by
/// [HlsPlaybackState.buffering], and ends on the next state; buffering after
/// loading, seeking or pausing is not a stall.
@internal
class HlsStatsTracer {
  /// Times the spans with [stopwatch], else a monotonic stopwatch; the
  /// events carry the wall-clock time of [clock].
  HlsStatsTracer({Stopwatch? stopwatch})
    : _stopwatch = (stopwatch ?? _monotonicStopwatch())..start() {
    _span = _StateSpan(HlsPlaybackState.loading, _elapsedMs);
  }

  /// A [Stopwatch] that a change of the device time does not move, or the
  /// stopwatch of a [clock] a test has replaced.
  static Stopwatch _monotonicStopwatch() =>
      identical(clock, const Clock()) ? Stopwatch() : clock.stopwatch();

  /// The events one report carries at most.
  static const maxEventsPerReport = 100;

  /// The events kept for later reports at most; the oldest are dropped.
  static const maxBufferedEvents = 1000;

  final _events = <HLSPlayerEvent>[];
  final Stopwatch _stopwatch;

  /// What the player has been doing since when; null once stopped.
  _Span? _span;

  int _watchMs = 0;
  int _stallCount = 0;
  int _stallMs = 0;
  int _maxStallMs = 0;
  bool _sawFirstFrame = false;
  String? _errorCode;

  int get _elapsedMs => _stopwatch.elapsedMilliseconds;

  /// The code the session ends with: the failure, or the error playback has
  /// not recovered from, if any.
  String? get errorCode => _errorCode;

  /// The events waiting for a report.
  int get pendingEvents => _events.length;

  /// The player moved to [next].
  void onState(HlsPlaybackState next) {
    final span = _span;
    if (span == null || next == span.state) return;

    final now = _closeSpan(span);
    // Playing again or reaching the end means playback recovered.
    if (next == HlsPlaybackState.playing || next == HlsPlaybackState.ended) {
      _errorCode = null;
    }
    if (next == HlsPlaybackState.buffering &&
        span.state == HlsPlaybackState.playing) {
      _stallCount++;
      _trace('stall_start');
      _span = _StallSpan(now);
    } else {
      _span = _StateSpan(next, now);
    }
    if (next == HlsPlaybackState.ended) _trace('stream_ended');
  }

  /// The player rendered its first frame.
  void onFirstFrame() {
    if (_span == null || _sawFirstFrame) return;
    _sawFirstFrame = true;
    _trace('first_frame');
  }

  /// An error the player still retries. The session ends with it unless
  /// playback recovers; a repeat of the current code is not traced again.
  void onError(String code) {
    if (_span == null) return;
    if (code != _errorCode) _trace('error', {'code': code});
    _errorCode = code;
  }

  /// The failure playback stopped with. The `ended` report carries it.
  // ignore: use_setters_to_change_properties, an event, not a property
  void fail(String code) => _errorCode = code;

  /// Stops counting. The totals stay as they are.
  void stop() {
    final span = _span;
    if (span == null) return;
    _closeSpan(span);
    _span = null;
  }

  /// The totals so far, the span in progress included.
  ({
    int watchDurationMs,
    int stallCount,
    int stallDurationMs,
    int maxStallDurationMs,
  })
  sample() {
    final span = _span;
    final open = span == null ? 0 : _elapsedMs - span.since;
    final watching = span?.state == HlsPlaybackState.playing ? open : 0;
    final stalled = span is _StallSpan ? open : 0;
    return (
      watchDurationMs: _watchMs + watching,
      stallCount: _stallCount,
      stallDurationMs: _stallMs + stalled,
      maxStallDurationMs: _maxStallMs > stalled ? _maxStallMs : stalled,
    );
  }

  /// Takes the oldest buffered events, at most [maxEventsPerReport]. Put them
  /// back with [rollback] when the report does not reach the server.
  List<HLSPlayerEvent> take() {
    final count = _events.length < maxEventsPerReport
        ? _events.length
        : maxEventsPerReport;
    final taken = _events.sublist(0, count);
    _events.removeRange(0, count);
    return taken;
  }

  /// Puts [events] taken by [take] back in front of the buffer.
  void rollback(List<HLSPlayerEvent> events) {
    _events.insertAll(0, events);
    _trim();
  }

  void _trace(String type, [Map<String, Object> data = const {}]) {
    _events.add(
      HLSPlayerEvent(
        type: type,
        timestamp: clock.now().millisecondsSinceEpoch,
        data: data,
      ),
    );
    _trim();
  }

  void _trim() {
    final excess = _events.length - maxBufferedEvents;
    if (excess > 0) _events.removeRange(0, excess);
  }

  /// Adds [span] to the totals and returns when it closed.
  int _closeSpan(_Span span) {
    final now = _elapsedMs;
    final elapsed = now - span.since;
    switch (span) {
      case _StateSpan(state: HlsPlaybackState.playing):
        _watchMs += elapsed;
      case _StateSpan():
        break;
      case _StallSpan():
        _stallMs += elapsed;
        if (elapsed > _maxStallMs) _maxStallMs = elapsed;
        _trace('stall_end', {'duration_ms': elapsed});
    }
    return now;
  }
}

/// A stretch of time the player spent in one state.
sealed class _Span {
  const _Span(this.since);

  /// When the span started, in milliseconds on the tracer's stopwatch.
  final int since;

  HlsPlaybackState get state;
}

/// The player in [state], which is not a stall.
final class _StateSpan extends _Span {
  const _StateSpan(this.state, super.since);

  @override
  final HlsPlaybackState state;
}

/// The player buffering after it played.
final class _StallSpan extends _Span {
  const _StallSpan(super.since);

  @override
  HlsPlaybackState get state => HlsPlaybackState.buffering;
}

/// The playback stats of [metrics] and the totals of a tracer's sample.
@internal
HLSPlaybackStats hlsPlaybackStats({
  required HlsPlayerMetrics metrics,
  required ({
    int watchDurationMs,
    int stallCount,
    int stallDurationMs,
    int maxStallDurationMs,
  })
  totals,
  required DateTime now,
}) {
  final programDateTime = metrics.programDateTime;
  final liveLatencyMs = programDateTime != null
      ? now.difference(programDateTime).inMilliseconds
      : metrics.liveEdgeOffsetMs ?? 0;

  return HLSPlaybackStats(
    bitrateKbps: metrics.playedDurationMs > 0
        ? (metrics.playedBits / metrics.playedDurationMs).round()
        : 0,
    bufferLengthMs: metrics.bufferLengthMs,
    droppedFrames: metrics.droppedFrames,
    height: metrics.height,
    width: metrics.width,
    liveLatencyMs: liveLatencyMs < 0 ? 0 : liveLatencyMs,
    watchDurationMs: totals.watchDurationMs,
    stallCount: totals.stallCount,
    stallDurationMs: totals.stallDurationMs,
    maxStallDurationMs: totals.maxStallDurationMs,
  );
}
