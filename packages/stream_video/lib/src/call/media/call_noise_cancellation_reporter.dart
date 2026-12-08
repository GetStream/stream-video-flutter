import 'dart:async';

import 'package:meta/meta.dart';

import '../../logger/impl/tagged_logger.dart';
import '../../utils/none.dart';
import '../../utils/result.dart';
import '../session/call_session.dart';

/// Tells the SFU whether noise cancellation is running for the call, which is
/// how the SFU meters its use.
///
/// The SFU knows a participant only once its join has been answered, so
/// nothing is sent before [onSessionJoined]. Each SFU session that joins is a
/// participant of its own: a rejoin or a migration starts one that was never
/// told, and is told as it joins. A fast reconnect resumes the session it had,
/// which keeps what it was told.
///
/// Reports run one at a time, and each sends what [_isActive] says as it runs
/// rather than what it said when the report was asked for, so quick toggles
/// end on the latest state.
@internal
class CallNoiseCancellationReporter {
  CallNoiseCancellationReporter({
    required this._isActive,
    required this._logger,
  });

  /// How long a leave waits for the SFU to take the stop.
  @visibleForTesting
  static const stopBeforeLeaveTimeout = Duration(seconds: 1);

  /// How long one report waits for the SFU before it is taken as sent, so a
  /// session that stopped answering does not hold up the reports after it.
  @visibleForTesting
  static const reportTimeout = Duration(seconds: 5);

  /// Whether noise cancellation is running for the call.
  final bool Function() _isActive;
  final TaggedLogger _logger;

  /// The session whose SFU join was answered last; nothing is reported to any
  /// other.
  CallSession? _joined;

  /// The session [stopBeforeLeave] is telling noise cancellation stopped,
  /// until it is done or gives up.
  CallSession? _leaving;

  /// The session told that noise cancellation started, until it is told it
  /// stopped.
  CallSession? _reportedTo;

  /// The reports asked for, run one after the other.
  Future<void> _reports = Future.value();

  /// Reports noise cancellation started or stopped. Call it after the state
  /// [_isActive] reads has changed.
  void sync() => unawaited(_enqueue(_report));

  /// [session]'s SFU join was answered: it becomes the session reported to,
  /// and is told noise cancellation started if it is running.
  void onSessionJoined(CallSession session) {
    _joined = session;
    sync();
  }

  /// Tells the joined session noise cancellation stopped, ahead of its leave,
  /// and reports nothing more until another session joins.
  ///
  /// Waits at most [stopBeforeLeaveTimeout], so a slow SFU does not hold the
  /// leave up. The SFU also stops metering a participant that leaves, so a
  /// stop that misses only costs the time until the SFU sees the leave.
  Future<void> stopBeforeLeave() async {
    final leaving = _joined;
    if (leaving == null) return;
    _joined = null;
    _leaving = leaving;
    try {
      await _enqueue(
        () => _reportStopped(leaving),
      ).timeout(stopBeforeLeaveTimeout);
    } on TimeoutException {
      _logger.w(() => '[stopNoiseCancellation] SFU slow, leaving without it');
    }
    // A start still running can no longer record itself, so the stop queued
    // behind it finds nothing to undo and is not sent after the leave.
    _leaving = null;
    _reportedTo = null;
  }

  Future<void> _enqueue(Future<void> Function() report) {
    return _reports = _reports.then((_) async {
      try {
        await report();
      } catch (e, stk) {
        _logger.e(() => '[noiseCancellation] SFU not notified: $e\n$stk');
      }
    });
  }

  /// Whether reports to [session] still count: it is joined, or being left.
  bool _isCurrent(CallSession session) =>
      identical(session, _joined) || identical(session, _leaving);

  Future<void> _report() async {
    final joined = _joined;
    if (joined == null) return;

    if (!_isActive()) return _reportStopped(joined);
    if (identical(_reportedTo, joined)) return;

    final result = await _send(
      joined.notifyNoiseCancellationStarted,
      label: 'startNoiseCancellation',
    );
    // Sent again as the next session joins or the state changes.
    if (result.isFailure) return;
    if (_isCurrent(joined)) _reportedTo = joined;
  }

  /// Tells [session] noise cancellation stopped, if it was told it started.
  Future<void> _reportStopped(CallSession session) async {
    final reportedTo = _reportedTo;
    if (reportedTo == null) return;
    if (!identical(reportedTo, session)) {
      // That session was replaced: it left, or the SFU it was on moved the
      // call away, and the SFU stops metering it as it goes.
      _reportedTo = null;
      return;
    }

    final result = await _send(
      session.notifyNoiseCancellationStopped,
      label: 'stopNoiseCancellation',
    );
    // Still told it started, so the next report tries the stop again.
    if (result.isFailure) return;
    if (identical(_reportedTo, session)) _reportedTo = null;
  }

  /// Sends [notify], taking it as sent once [reportTimeout] has passed.
  Future<Result<None>> _send(
    Future<Result<None>> Function() notify, {
    required String label,
  }) async {
    try {
      final result = await notify().timeout(reportTimeout);
      if (result case Failure(:final error)) {
        _logger.w(() => '[$label] SFU not notified: $error');
      }
      return result;
    } on TimeoutException {
      _logger.w(() => '[$label] SFU slow, taken as sent');
      return const Result.success(none);
    }
  }
}
