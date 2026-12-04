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
  HlsStatsTracer() {
    _stateSince = _now;
  }

  /// The events one report carries at most.
  static const maxEventsPerReport = 100;

  /// The events kept for later reports at most; the oldest are dropped.
  static const maxBufferedEvents = 1000;

  final _events = <HLSPlayerEvent>[];

  HlsPlaybackState _state = HlsPlaybackState.loading;
  late int _stateSince;

  int _watchMs = 0;
  int _stallCount = 0;
  int _stallMs = 0;
  int _maxStallMs = 0;
  bool _isStalled = false;
  bool _isStopped = false;
  bool _sawFirstFrame = false;
  String? _errorCode;

  int get _now => clock.now().millisecondsSinceEpoch;

  /// The code the session ends with: the failure, or the error playback has
  /// not recovered from, if any.
  String? get errorCode => _errorCode;

  /// The events waiting for a report.
  int get pendingEvents => _events.length;

  /// The player moved to [next].
  void onState(HlsPlaybackState next) {
    if (_isStopped || next == _state) return;

    _closeSpan();
    if (next == HlsPlaybackState.playing) _errorCode = null;
    if (next == HlsPlaybackState.buffering &&
        _state == HlsPlaybackState.playing) {
      _isStalled = true;
      _stallCount++;
      _trace('stall_start');
    }
    if (next == HlsPlaybackState.ended) _trace('stream_ended');
    _state = next;
  }

  /// The player rendered its first frame.
  void onFirstFrame() {
    if (_isStopped || _sawFirstFrame) return;
    _sawFirstFrame = true;
    _trace('first_frame');
  }

  /// An error the player still retries. The session ends with it unless
  /// playback recovers; a repeat of the current code is not traced again.
  void onError(String code) {
    if (_isStopped) return;
    if (code != _errorCode) _trace('error', {'code': code});
    _errorCode = code;
  }

  /// The failure playback stopped with. The `ended` report carries it.
  // ignore: use_setters_to_change_properties, an event, not a property
  void fail(String code) => _errorCode = code;

  /// Stops counting. The totals stay as they are.
  void stop() {
    if (_isStopped) return;
    _closeSpan();
    _isStopped = true;
  }

  /// The totals so far, the span in progress included.
  ({
    int watchDurationMs,
    int stallCount,
    int stallDurationMs,
    int maxStallDurationMs,
  })
  sample() {
    final open = _isStopped ? 0 : _now - _stateSince;
    final watching = _state == HlsPlaybackState.playing ? open : 0;
    final stalled = _isStalled ? open : 0;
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

  void _trace(String type, [Map<String, Object?>? data]) {
    _events.add(HLSPlayerEvent(type: type, timestamp: _now, data: data));
    _trim();
  }

  void _trim() {
    final excess = _events.length - maxBufferedEvents;
    if (excess > 0) _events.removeRange(0, excess);
  }

  void _closeSpan() {
    final now = _now;
    final elapsed = now - _stateSince;
    _stateSince = now;
    if (_state == HlsPlaybackState.playing) _watchMs += elapsed;
    if (_isStalled) {
      _isStalled = false;
      _stallMs += elapsed;
      if (elapsed > _maxStallMs) _maxStallMs = elapsed;
      _trace('stall_end', {'duration_ms': elapsed});
    }
  }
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
