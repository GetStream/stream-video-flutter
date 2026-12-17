import 'dart:async';

import 'package:meta/meta.dart';
import 'package:stream_core/stream_core.dart';

import '../../../open_api/video/coordinator/api.dart' as open;
import '../../call_state.dart';
import '../../coordinator/coordinator_client.dart';
import '../../core/client_state.dart';
import '../../errors/stream_video_exception_composer.dart';
import '../../logger/impl/tagged_logger.dart';
import '../../models/call_cid.dart';
import '../../models/call_metadata.dart';
import '../../models/call_status.dart';
import '../../models/disconnect_reason.dart';
import '../../models/leave_initiator.dart';
import '../../push_notification/push_notification_manager.dart';
import '../../ring_state_polling_settings.dart';
import '../../utils/none.dart';
import '../../utils/result.dart';
import '../call.dart';
import '../call_events.dart';
import '../call_reject_reason.dart';
import '../call_ringing_state.dart';
import '../connection/leave_attribution.dart';
import '../ring_state_poller.dart';
import '../state/call_state_notifier.dart';
import '../stats/trace_tag.dart';

/// Rings a [Call]: accepting and rejecting it, following the accept and
/// reject events from the coordinator, waiting for the ring to be answered,
/// and polling the ring state of an outgoing ring.
@internal
class CallRingingController {
  CallRingingController({
    required this._call,
    required this._stateManager,
    required this._coordinatorClient,
    required this._clientState,
    required this._pushNotificationManager,
    required this._prepareToAccept,
    required this._pollingSettings,
    required this._trace,
    required this._logger,
  });

  /// The call this rings, as the client state knows it.
  final Call _call;
  final CallStateNotifier _stateManager;
  final CoordinatorClient _coordinatorClient;
  final ClientState _clientState;
  final PushNotificationManager? Function() _pushNotificationManager;

  /// Clears the way for accepting: other calls this one replaces. `null`
  /// when there is nothing to clear.
  final Future<void>? Function() _prepareToAccept;
  final RingStatePollingSettings Function() _pollingSettings;
  final void Function(String tag, Object? data) _trace;
  final TaggedLogger _logger;

  /// Whether an accept from this instance is waiting for its response.
  bool _accepting = false;

  /// Whether the server's echo of the pending accept arrived, so the accept
  /// took effect whatever its response says.
  bool _acceptReachedServer = false;

  /// Whether this instance has sent a reject, so the server's echo of it is
  /// not taken for an answer from elsewhere.
  bool _rejecting = false;

  /// Completes once the accept in progress here has sent its request, or
  /// stopped without sending one. `null` when no accept is in progress.
  Completer<void>? _acceptSending;

  /// Completes with the result of the accept in progress here. `null` when
  /// no accept is in progress.
  Completer<Result<None>>? _acceptResult;

  /// The result of the accept in progress on this call, or `null` when none
  /// is.
  Future<Result<None>>? get acceptInProgress => _acceptResult?.future;

  RingStatePoller? _ringStatePoller;
  StreamSubscription<CallState>? _ringStatePollerStatusSubscription;

  StreamCallCid get _callCid => _call.callCid;

  /// Accepts the incoming call.
  Future<Result<None>> accept() async {
    final state = _stateManager.callState;
    _logger.i(() => '[accept] state: $state');

    final status = state.status;
    if (status is! CallStatusIncoming || status.acceptedByMe) {
      _logger.w(() => '[accept] rejected (invalid status): $status');
      return failureWithError('invalid status: $status');
    }

    final sending = _acceptSending = Completer<void>();
    final settled = _acceptResult = Completer<Result<None>>();
    var result = failureWithError<None>('accept did not finish');
    try {
      return result = await _accept(state, sending);
    } finally {
      if (!sending.isCompleted) sending.complete();
      settled.complete(result);
      if (identical(_acceptResult, settled)) {
        _acceptSending = null;
        _acceptResult = null;
      }
    }
  }

  Future<Result<None>> _accept(CallState state, Completer<void> sending) async {
    // Awaited only when there is work, so the call is marked accepted in the
    // same turn as the accept when nothing is replaced.
    final preparing = _prepareToAccept();
    if (preparing != null) await preparing;

    _trace(TraceTag.callAccept, null);

    // Optimistically mark the call as accepted
    _stateManager.lifecycleCallAccepted();

    // Before the accept goes out. Another client in this process, such as one
    // the push plugin's background engine built for an earlier push, follows
    // the same ring and takes the server's echo of this accept for an answer
    // from another device. The native side is all the clients share: once it
    // holds the ring as accepted, the ring end that client asks for leaves it
    // alone, instead of declining it under the call being joined here.
    await _dismissNativeRing();

    // Only once the native side holds the ring as accepted: a decline the
    // user taps on the native ring until then still rejects the call.
    _clientState.markCallAcceptedOnThisDevice(_callCid, _call);

    // The call can be rejected or left while the native side answers, as by
    // a decline tapped on the native ring. Sending the accept then would
    // record it after the reject.
    final current = _stateManager.callState.status;
    if (current.isDisconnected || _rejecting) {
      _logger.w(() => '[accept] rejected (call was left): $current');
      _clientState.clearCallAcceptedOnThisDevice(_callCid, _call);
      await _undoNativeAccept();
      return failureWithError('call was left while accepting: $current');
    }

    _accepting = true;
    _acceptReachedServer = false;
    final Result<None> result;
    try {
      final accepting = _coordinatorClient.acceptCall(
        cid: state.callCid,
        ringId: state.ringId,
      );
      // A join that waited for the answer goes on from here, so the server
      // gets the accept before the join.
      sending.complete();
      result = await accepting;
    } finally {
      _accepting = false;
    }

    if (result is Failure && !_acceptReachedServer) {
      // Revert the optimistic acceptance so the user can retry or reject.
      _stateManager.lifecycleCallAccepted(accepted: false);
      _clientState.clearCallAcceptedOnThisDevice(_callCid, _call);
      // The native side holds the ring as accepted now, which a later ring
      // end leaves alone.
      await _undoNativeAccept();
      return result;
    }

    if (result is Failure) {
      // The response failed, a timeout say, but the server's echo of the
      // accept arrived first, so it took effect. Reverting would take that
      // echo for an accept from elsewhere and end the call here. An echo
      // that arrives only after the failure still does.
      _logger.w(() => '[accept] response failed, but accepted: $result');
    }

    return const Result.success(none);
  }

  // Tells the native call UI that the user accepted this call, so its ring
  // goes away while the call goes on.
  Future<void> _dismissNativeRing() async {
    try {
      await _pushNotificationManager()?.onCallAccepted(_callCid.value);
    } catch (e, stk) {
      _logger.e(() => '[accept] dismissing the native ring failed: $e\n$stk');
    }
  }

  // Tells the native call UI that the accept it was told about failed.
  Future<void> _undoNativeAccept() async {
    try {
      await _pushNotificationManager()?.onCallAcceptFailed(_callCid.value);
    } catch (e, stk) {
      _logger.e(() => '[accept] ending the native call failed: $e\n$stk');
    }
  }

  /// Rejects the incoming call, then leaves it.
  Future<Result<None>> reject({
    CallRejectReason? reason,
    LeaveInitiator? initiator,
  }) async {
    final state = _stateManager.callState;
    _logger.i(() => '[reject] reason: $reason');

    _trace(TraceTag.callReject, reason?.value);
    _rejecting = true;
    final result = await _coordinatorClient.rejectCall(
      cid: state.callCid,
      reason: reason?.value,
      ringId: state.ringId,
    );

    // Always leave the call after rejecting it.
    await _call.leave(
      reason: result is Success<None>
          ? DisconnectReason.rejected(
              byUserId: state.currentUserId,
              reason: reason,
              initiator: initiator,
            )
          : DisconnectReason.left(
              initiator: initiator ?? LeaveAttribution.rejectInitiator(reason),
              message: 'reject failed: ${reason?.value ?? 'unspecified'}',
            ),
    );

    return result;
  }

  /// Follows a `call.accepted` event. An accept by the current user
  /// somewhere else ends the ring here.
  Future<void> onCallAccepted(StreamCallAcceptedEvent event) async {
    final currentUserId = _stateManager.callState.currentUserId;
    if (_accepting && event.acceptedByUserId == currentUserId) {
      _acceptReachedServer = true;
    }

    if (_isOwnPendingAnswer(event.acceptedByUserId)) {
      _logger.i(() => '[onCallAccepted] accepted elsewhere');
      await _leaveAnsweredElsewhere();
      return;
    }

    _stateManager.coordinatorCallAccepted(event);
  }

  /// Follows a `call.rejected` event. A reject by the current user
  /// somewhere else ends the ring here.
  Future<void> onCallRejected(StreamCallRejectedEvent event) async {
    if (_isOwnPendingAnswer(event.rejectedByUserId)) {
      _logger.i(() => '[onCallRejected] rejected elsewhere');
      await _leaveAnsweredElsewhere();
      return;
    }

    _stateManager.coordinatorCallRejected(event);
  }

  /// Follows a participant count of zero for a call not joined yet. A ring
  /// the current user has not answered ends once nobody is left in the call,
  /// such as when a caller who had joined hangs up. Leaving ends its native
  /// call.
  Future<void> onNoParticipantsLeft() async {
    final status = _stateManager.callState.status;
    if (_rejecting || status is! CallStatusIncoming || status.acceptedByMe) {
      return;
    }

    _logger.i(() => '[onNoParticipantsLeft] leaving the unanswered ring');
    await _call.leave(reason: DisconnectReason.lastParticipantLeft());
  }

  /// Whether [userId] answering is the current user answering this ring
  /// while it still rings here.
  bool _isOwnPendingAnswer(String userId) {
    final state = _stateManager.callState;
    final status = state.status;
    return userId == state.currentUserId &&
        status is CallStatusIncoming &&
        !status.acceptedByMe;
  }

  /// Ends the ring here, for an answer given on another device or through
  /// another [Call] for the same cid. It sends no reject: the answer is
  /// already on the server, and the other SDKs also just leave
  /// (`answeredElsewhere` / `declinedElsewhere`).
  ///
  /// The echo of a reject this instance sent is left to [reject], which
  /// leaves with the reason it was given.
  Future<void> _leaveAnsweredElsewhere() async {
    if (_rejecting) {
      _logger.v(() => '[leaveAnsweredElsewhere] echo of own reject, ignoring');
      return;
    }

    await _call.leave(
      reason: DisconnectReason.rejected(
        byUserId: _stateManager.callState.currentUserId,
        reason: CallRejectReason.userRespondedElsewhere(),
      ),
    );
  }

  /// Waits until a ringing call is answered: an outgoing ring by a callee, an
  /// incoming one by the current user. Succeeds at once when the call does
  /// not ring, and fails when nobody answers in time. An incoming ring
  /// accepted here is answered once its accept has gone out to the server.
  ///
  /// Once [left] completes the wait ends with `null`, and its timer stops.
  Future<Result<None>?> awaitAnswer({required Future<void> left}) {
    final state = _stateManager.callState;
    final status = state.status;
    final settings = state.settings;

    if (status is CallStatusOutgoing && !status.acceptedByCallee) {
      final timeout = settings.ring.autoCancelTimeout;
      _logger.d(() => '[awaitIfNeeded] outgoing timeout: $timeout');
      return _awaitStatus(
        'awaitOutgoingToBeAccepted',
        (status) => status is CallStatusOutgoing && status.acceptedByCallee,
        timeout,
        left,
      );
    }
    if (status is CallStatusIncoming && !status.acceptedByMe) {
      final timeout = settings.ring.autoRejectTimeout;
      _logger.d(() => '[awaitIfNeeded] incoming timeout: $timeout');
      return _awaitStatus(
        'awaitIncomingToBeAccepted',
        (status) => status is CallStatusIncoming && status.acceptedByMe,
        timeout,
        left,
      ).then((result) => _afterAcceptSent(result, left));
    }

    return _afterAcceptSent(const Result.success(none), left);
  }

  // Holds an answered wait until the accept in progress here has gone out,
  // so the join that waited does not reach the server before the accept.
  Future<Result<None>?> _afterAcceptSent(
    Result<None>? result,
    Future<void> left,
  ) async {
    final sending = _acceptSending;
    if (result is! Success || sending == null) return result;

    var wasLeft = false;
    await Future.any([sending.future, left.then((_) => wasLeft = true)]);
    return wasLeft && !sending.isCompleted ? null : result;
  }

  Future<Result<None>?> _awaitStatus(
    String tag,
    bool Function(CallStatus status) answered,
    Duration timeLimit,
    Future<void> left,
  ) {
    final completer = Completer<Result<None>?>();
    StreamSubscription<CallState>? subscription;
    Timer? timer;

    void settle(Result<None>? result) {
      if (completer.isCompleted) return;
      timer?.cancel();
      unawaited(subscription?.cancel());
      completer.complete(result);
    }

    timer = Timer(timeLimit, () {
      final error = TimeoutException('No answer within $timeLimit', timeLimit);
      final stackTrace = StackTrace.current;
      _logger.e(() => '[$tag] failed: $error');
      settle(
        Result.failure(
          StreamVideoExceptions.compose(error, stackTrace),
          stackTrace,
        ),
      );
    });
    subscription = _stateManager.callStateStream.listen((state) {
      if (answered(state.status)) {
        _logger.i(() => '[$tag] completed');
        settle(const Result.success(none));
      }
    });
    unawaited(
      left.then((_) {
        if (completer.isCompleted) return;
        _logger.d(() => '[$tag] stopped (call was left)');
        settle(null);
      }),
    );

    return completer.future;
  }

  /// Drops this call from the client's ringing bookkeeping.
  void release() {
    _clientState
      ..clearCallAcceptedOnThisDevice(_callCid, _call)
      ..releaseRingingCall(_callCid, _call);
  }

  /// Restarts the poller's quiet period, after a ring event arrived.
  void onRingActivity() => _ringStatePoller?.restartQuietPeriod();

  /// Starts polling for the outcome of a ring the current user just started,
  /// in case the `call.accepted` or `call.rejected` event never arrives.
  void startRingStatePollingIfNeeded(CallMetadata metadata) {
    final settings = _pollingSettings();
    if (!settings.enabled) return;
    if (_ringStatePoller?.isStopped == false) return;

    // A zero interval would fire the poll timer on every event-loop turn.
    if (settings.interval <= Duration.zero) {
      _logger.w(
        () =>
            '[startRingStatePolling] rejected (interval is not positive): '
            '${settings.interval}',
      );
      return;
    }

    final status = _stateManager.callState.status;
    if (status is! CallStatusOutgoing || status.acceptedByCallee) return;

    // Captured once: the ring state is read for the session that rang.
    final sessionId = metadata.session.id;
    if (sessionId.isEmpty) {
      _logger.w(() => '[startRingStatePolling] rejected (no session)');
      return;
    }

    final ringTimeout = metadata.settings.ring.autoCancelTimeout;
    if (ringTimeout <= Duration.zero) return;

    final poller = RingStatePoller(
      settings: settings,
      ringTimeout: ringTimeout,
      fetchRingState: () => _coordinatorClient.getCallRingState(
        callCid: _callCid,
        sessionId: sessionId,
      ),
      onRingState: _onPolledRingState,
    );
    _ringStatePoller = poller;

    unawaited(_ringStatePollerStatusSubscription?.cancel());
    _ringStatePollerStatusSubscription = _stateManager.callStateStream.listen((
      state,
    ) {
      final status = state.status;
      if (status is! CallStatusOutgoing || status.acceptedByCallee) {
        stopRingStatePolling();
      }
    });

    poller.start();
  }

  /// Applies a polled ring state, returning whether the ring is settled.
  bool _onPolledRingState(open.GetCallRingStateResponse ringState) {
    final callState = _stateManager.callState;
    final status = callState.status;
    if (status is! CallStatusOutgoing || status.acceptedByCallee) return true;

    final snapshot = ringState.toRingingSnapshot(
      memberIds: callState.callMembers.map((member) => member.userId),
    );

    final ringingState = snapshot.resolveFor(callState.currentUserId);
    if (!ringingState.isRinging) {
      // A settled ring here means the event that carried it was dropped.
      _logger.i(
        () => '[onPolledRingState] resolved by polling: $ringingState',
      );
    }

    _stateManager.coordinatorOutgoingRingResolved(ringingState, snapshot);
    return !ringingState.isRinging;
  }

  void stopRingStatePolling() {
    _ringStatePoller?.stop();
    _ringStatePoller = null;
    unawaited(_ringStatePollerStatusSubscription?.cancel());
    _ringStatePollerStatusSubscription = null;
  }
}
