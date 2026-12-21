import 'dart:async';

import 'package:clock/clock.dart';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_core/stream_core.dart';
import 'package:uuid/uuid.dart';

import '../call/call.dart';
import '../call/call_events.dart';
import '../call/call_reject_reason.dart';
import '../call/call_ringing_state.dart';
import '../call/call_type.dart';
import '../coordinator/coordinator_client.dart';
import '../core/client_state.dart';
import '../errors/stream_video_exception.dart';
import '../lifecycle/video_lifecycle_state.dart';
import '../logger/impl/tagged_logger.dart';
import '../models/call_cid.dart';
import '../models/call_metadata.dart';
import '../models/call_preferences.dart';
import '../models/call_received_data.dart';
import '../models/call_ringing_data.dart';
import '../models/call_status.dart';
import '../models/disconnect_reason.dart';
import '../models/leave_initiator.dart';
import '../models/stream_video_event.dart';
import '../push_notification/push_notification_manager.dart';
import '../stream_video.dart' show StreamVideoOptions;
import '../utils/result.dart';
import 'ringing_flow_coordinator.dart';

/// Builds the [Call] for a ringing flow.
@internal
typedef RingingCallFactory =
    Call Function(CallRingingData data, {CallPreferences? preferences});

/// Connects the user to the coordinator, as `StreamVideo.connect` does.
@internal
typedef EnsureConnected =
    Future<Result<UserToken>> Function({
      required bool includeUserDetails,
      required bool registerPushDevice,
    });

/// The [RingingFlowCoordinator] behind `StreamVideo.ringing`, with the hooks
/// the client drives it through.
@internal
class RingingFlowCoordinatorImpl implements RingingFlowCoordinator {
  RingingFlowCoordinatorImpl({
    required this._state,
    required this._client,
    required this._pushNotificationManager,
    required this._options,
    required this._makeRingingCall,
    required this._ensureConnected,
  });

  final MutableClientState _state;
  final CoordinatorClient _client;
  final PushNotificationManager? Function() _pushNotificationManager;
  final StreamVideoOptions _options;
  final RingingCallFactory _makeRingingCall;
  final EnsureConnected _ensureConnected;

  final _logger = taggedLogger(tag: 'SV:Ringing');

  final Map<String, Timer> _incomingAutoRejectTimers = {};

  /// The pushes being handled, and the missed calls handled in the last
  /// [_duplicateMissedCallWindow], by type and call cid.
  final Map<String, _RecentPush> _recentPushes = {};

  /// How long after handling it a missed-call push counts as the same push
  /// delivered again. The same push can arrive twice, through the app's own
  /// Firebase handler and the push plugin's, or when Firebase delivers it
  /// again. A ring counts only while it is being handled: the caller can ring
  /// the same call again, and a ring still showing is not shown twice.
  static const _duplicateMissedCallWindow = Duration(seconds: 5);

  /// How long a handling that never finishes keeps a push from being handled
  /// again.
  static const _duplicatePushLimit = Duration(seconds: 60);
  final Set<String> _handledIncomingCallCids = {};

  /// The accepts of calls answered on the native call screen in flight, by
  /// call cid. Each accept removes its own entry once it settles.
  final Map<String, _NativeAccept> _nativeAccepts = {};

  List<Call> get _activeCalls => _state.activeCalls.value;

  /// Drops the per-connection ringing bookkeeping. The auto-reject timers
  /// keep running; [dispose] cancels them. An accept in flight keeps its
  /// entry until it settles.
  void clear() {
    _state.ringingCalls.clear();
    _state.locallyAcceptedCalls.clear();
    _handledIncomingCallCids.clear();
  }

  /// Cancels the auto-reject timers and drops the ringing bookkeeping.
  void dispose() {
    for (final timer in _incomingAutoRejectTimers.values) {
      timer.cancel();
    }
    _incomingAutoRejectTimers.clear();
    clear();
  }

  /// The calls built for a ringing flow, for the client to dispose.
  Iterable<Call> get ringingCalls => _state.ringingCalls.values;

  /// Handles a ring and a reject from the coordinator. Answers whether
  /// [event] was one of them.
  bool handleCoordinatorEvent(StreamVideoEvent event) {
    if (event is StreamCallRingingEvent) {
      _onCallRinging(event);
      return true;
    }
    if (event is StreamCallRejectedEvent) {
      unawaited(_onRingingCancelled(event));
      return true;
    }
    return false;
  }

  void _onCallRinging(StreamCallRingingEvent event) {
    if (event.metadata.details.createdBy.id == _state.currentUser.id ||
        !event.ringing) {
      return;
    }

    _logger.v(() => '[onCoordinatorEvent] onCallRinging: $event');
    final cid = event.callCid.value;

    // In a edge case where call with the same CID as the incoming call is also an outgoing call
    // we want to use the same Call instance.
    if (_state.outgoingCall.value?.callCid.value == cid) {
      _state.incomingCall.value = _state.outgoingCall.value;
      return;
    }

    if (isCallAcceptedOnThisDevice(cid)) {
      _logger.v(
        () => '[onCoordinatorEvent] already accepted here: $event',
      );
      return;
    }

    final consumedCall = _state.ringingCalls[cid];
    if (consumedCall != null) {
      _logger.v(
        () => '[onCoordinatorEvent] reusing consumed call: $event',
      );
      _state.incomingCall.value = consumedCall;
      return;
    }

    final call = _makeRingingCall(
      CallRingingData(
        callCid: event.callCid,
        ringing: event.ringing,
        metadata: event.metadata,
      ),
    );
    _state.ringingCalls[cid] = call;
    _state.incomingCall.value = call;
  }

  /// Ends a ringing call cancelled by the caller.
  ///
  /// Applies only when the caller rejects; other rejections are handled elsewhere.
  Future<void> _onRingingCancelled(StreamCallRejectedEvent event) async {
    final cid = event.callCid.value;
    if (event.rejectedBy.id != event.metadata.details.createdBy.id) return;

    final call = _state.ringingCalls[cid] ?? _state.incomingCall.value;
    if (call == null || call.callCid.value != cid) return;

    final status = call.state.value.status;
    if (status is! CallStatusIncoming || status.acceptedByMe) return;

    _logger.i(
      () => '[onCoordinatorEvent] ringing cancelled by the caller, cid: $cid',
    );

    _cancelIncomingAutoRejectTimerByCid(cid);

    // Leaving, not rejecting: the caller has already withdrawn the call, so
    // there is nothing to tell the coordinator. `leave` clears the ringing
    // cache and `incomingCall` on its way out.
    await call.leave(
      reason: DisconnectReason.cancelled(byUserId: event.rejectedBy.id),
    );
  }

  /// Clears the way for [call] to be accepted: cancels the current user's
  /// outgoing ring of another call and, unless several calls may be active,
  /// leaves the active call. Returns `null` when there is nothing to clear,
  /// so the accept goes on without waiting.
  Future<void>? prepareToAccept(Call call) {
    final outgoingCall = _state.outgoingCall.value;
    final outgoingToCancel =
        outgoingCall != null && outgoingCall.callCid != call.callCid
        ? outgoingCall
        : null;

    Call? activeToLeave() {
      if (_options.allowMultipleActiveCalls) return null;
      final activeCall = _activeCalls.singleOrNull;
      return activeCall != null && activeCall.callCid != call.callCid
          ? activeCall
          : null;
    }

    if (outgoingToCancel == null && activeToLeave() == null) return null;
    return _replaceCalls(outgoingToCancel, activeToLeave);
  }

  /// Cancels [outgoingCall], then leaves the call [activeToLeave] returns.
  /// That is read after the cancel, which leaves an outgoing call that was
  /// active already.
  Future<void> _replaceCalls(
    Call? outgoingCall,
    Call? Function() activeToLeave,
  ) async {
    if (outgoingCall != null) {
      _logger.i(() => '[accept] canceling outgoing call: $outgoingCall');
      await outgoingCall.reject(
        reason: CallRejectReason.cancel(),
        initiator: LeaveInitiator.app,
      );
      await _state.setOutgoingCall(null);
    }

    final activeCall = activeToLeave();
    if (activeCall != null) {
      _logger.i(() => '[accept] canceling another active call: $activeCall');
      await activeCall.leave(reason: DisconnectReason.replaced());
      await _state.removeActiveCall(activeCall);
    }
  }

  @override
  StreamSubscription<T>? onRingingEvent<T extends RingingEvent>(
    void Function(T event)? onEvent,
  ) {
    final manager = _pushNotificationManager();
    if (manager == null) {
      _logger.e(() => '[onRingingEvent] rejected (no manager)');
      return null;
    }

    return manager.on<T>(onEvent);
  }

  @override
  Future<bool> consumeAndAcceptActiveCall({
    void Function(Call)? onCallAccepted,
    CallPreferences? callPreferences,
  }) async {
    final allCalls = await _pushNotificationManager()?.activeCalls();

    // Only consume calls that the user explicitly accepted via the native notification UI.
    final calls = allCalls?.where((c) => c.isAccepted).toList();
    if (calls == null || calls.isEmpty) return false;

    final uuid = calls.first.uuid;
    final cid = calls.first.callCid;
    if (uuid == null || cid == null) return false;

    return _acceptRingingCall(
      'consumeAndAcceptActiveCall',
      uuid: uuid,
      cid: cid,
      onCallAccepted: onCallAccepted,
      callPreferences: callPreferences,
      // During cold start, autoConnect may still be in progress so we need to
      // wait for it to complete.
      connectFirst: true,
      joinAfter: false,
    );
  }

  @override
  CompositeSubscription observeCoreRingingEvents({
    void Function(Call)? onCallAccepted,
    CallPreferences? acceptCallPreferences,
  }) {
    final ringingEventSubscriptions = CompositeSubscription();

    observeCallIncomingRingingEvent()?.addTo(ringingEventSubscriptions);

    observeCallAcceptRingingEvent(
      onCallAccepted: onCallAccepted,
      acceptCallPreferences: acceptCallPreferences,
    )?.addTo(ringingEventSubscriptions);

    observeCallDeclinedRingingEvent()?.addTo(ringingEventSubscriptions);
    observeCallEndedRingingEvent()?.addTo(ringingEventSubscriptions);

    // The incoming and accept events can be emitted before this call (terminated
    // state), in which case they aren't delivered to the subscriptions above at
    // all, so calls that are already displayed - ringing or answered - are
    // picked up here.
    unawaited(
      verifyDisplayedIncomingCalls(
        onCallAccepted: onCallAccepted,
        acceptCallPreferences: acceptCallPreferences,
      ),
    );

    return ringingEventSubscriptions;
  }

  @override
  CompositeSubscription observeCoreRingingEventsForBackground() {
    final ringingEventSubscriptions = CompositeSubscription();

    observeCallIncomingRingingEvent()?.addTo(ringingEventSubscriptions);
    observeCallDeclinedRingingEvent()?.addTo(ringingEventSubscriptions);

    return ringingEventSubscriptions;
  }

  @override
  StreamSubscription<ActionCallAccept>? observeCallAcceptRingingEvent({
    void Function(Call)? onCallAccepted,
    CallPreferences? acceptCallPreferences,
  }) {
    return onRingingEvent<ActionCallAccept>((event) {
      // Ignore call accept event when app is in detached state on Android.
      // The call flow should be handled by consuming the call like in the terminated state.
      if (!CurrentPlatform.isAndroid ||
          _state.appLifecycleState.value != VideoLifecycleState.detached) {
        _onCallAccept(
          event,
          onCallAccepted: onCallAccepted,
          callPreferences: acceptCallPreferences,
        );
      }
    });
  }

  @override
  StreamSubscription<ActionCallIncoming>? observeCallIncomingRingingEvent() {
    return onRingingEvent<ActionCallIncoming>(_onCallIncoming);
  }

  @override
  StreamSubscription<ActionCallDecline>? observeCallDeclinedRingingEvent() {
    return onRingingEvent<ActionCallDecline>(_onCallDecline);
  }

  @override
  StreamSubscription<ActionCallEnded>? observeCallEndedRingingEvent() {
    return onRingingEvent<ActionCallEnded>(_onCallEnded);
  }

  Future<void> _onCallAccept(
    ActionCallAccept event, {
    void Function(Call)? onCallAccepted,
    CallPreferences? callPreferences,
  }) async {
    _logger.d(() => '[onCallAccept] event: $event');

    final uuid = event.data.uuid;
    final cid = event.data.callCid;
    if (uuid == null || cid == null) return;

    await _acceptRingingCall(
      'acceptIncomingCall',
      uuid: uuid,
      cid: cid,
      onCallAccepted: onCallAccepted,
      callPreferences: callPreferences,
      connectFirst: false,
      joinAfter: true,
    );
  }

  /// Leaves the native call for [cid] after the user answered it but the call
  /// could not be set up, so they are not left on an answered call screen with
  /// nothing behind it.
  Future<void> _endUnjoinableNativeCall(String cid) async {
    await _pushNotificationManager()?.onCallLeft(cid);
  }

  /// Whether a ring in [state] can no longer be accepted: the call ended, or
  /// its ring was rejected, missed or cancelled. A call this user already
  /// accepted can still be.
  static bool _isOverBeforeAccept(CallRingingState state) => switch (state) {
    CallRingingState.ended || CallRingingState.rejected => true,
    CallRingingState.ringing || CallRingingState.accepted => false,
  };

  /// Consumes and accepts the call the user answered on the native call
  /// screen, and answers whether it did. [connectFirst] connects the user
  /// before consuming the call, and [joinAfter] joins it once accepted.
  ///
  /// A call that cannot be set up has its native call ended, without sending
  /// the accept when the call is no longer ringing. A call the user ends on
  /// the native call screen before the accept settles is rejected instead of
  /// joined. A call another path on this client already accepted is handed to
  /// [onCallAccepted] as is.
  ///
  /// The auto-reject timer keeps running: once it fires, it waits for the
  /// accept, and rejects only a ring the accept left unanswered.
  Future<bool> _acceptRingingCall(
    String tag, {
    required String uuid,
    required String cid,
    required bool connectFirst,
    required bool joinAfter,
    void Function(Call)? onCallAccepted,
    CallPreferences? callPreferences,
  }) async {
    if (_nativeAccepts.containsKey(cid)) {
      _logger.v(() => '[$tag] already accepting: $cid');
      return false;
    }
    final accept = _nativeAccepts[cid] = _NativeAccept();

    try {
      final accepted = await _consumeAndAccept(
        tag,
        uuid: uuid,
        cid: cid,
        connectFirst: connectFirst,
        callPreferences: callPreferences,
        accept: accept,
      );

      // Whether or not the accept went through, and also for the end the
      // native side reports for the native call a failed accept ends.
      if (accept.ended) {
        await _rejectEndedWhileAccepting(tag, cid, accepted?.call);
        return false;
      }
      if (accepted == null) return false;

      _cancelIncomingAutoRejectTimerByCid(cid);
      if (joinAfter && accepted.joinNeeded) unawaited(accepted.call.join());
      onCallAccepted?.call(accepted.call);
      return true;
    } finally {
      if (identical(_nativeAccepts[cid], accept)) _nativeAccepts.remove(cid);
      accept.settled.complete();
    }
  }

  /// The steps of [_acceptRingingCall]. Returns `null` when the call is not
  /// accepted.
  Future<_AcceptedCall?> _consumeAndAccept(
    String tag, {
    required String uuid,
    required String cid,
    required bool connectFirst,
    required _NativeAccept accept,
    CallPreferences? callPreferences,
  }) async {
    final accepted = _state.locallyAcceptedCalls[cid];
    if (accepted != null) {
      _logger.v(() => '[$tag] already accepted: $cid');
      return _AcceptedCall(accepted, joinNeeded: false);
    }

    final call = await _consumeAnsweredCall(
      tag,
      uuid: uuid,
      cid: cid,
      connectFirst: connectFirst,
      callPreferences: callPreferences,
    );
    if (call == null) {
      await _endUnjoinableNativeCall(cid);
      return null;
    }

    // Ended while connecting or consuming: not accepted, so the caller does
    // not see an answer before the reject.
    if (accept.ended) return null;

    // Accepted in the app while the native side is told of it: that accept
    // goes on, and the native call stays once it succeeds.
    final status = call.state.value.status;
    if (status is CallStatusIncoming && status.acceptedByMe) {
      _logger.v(() => '[$tag] being accepted in the app: $cid');
      final inAppResult = await call.acceptInProgress;
      if (inAppResult != null && inAppResult.isFailure) {
        _logger.w(
          () =>
              '[$tag] the accept in the app failed ($call): '
              '${inAppResult.getErrorOrNull()}',
        );
        await _endUnjoinableNativeCall(cid);
        return null;
      }
      return _AcceptedCall(call, joinNeeded: false);
    }

    final acceptResult = await call.accept();
    if (acceptResult.isFailure) {
      _logger.w(
        () =>
            '[$tag] error accepting call ($call): '
            '${acceptResult.getErrorOrNull()}',
      );
      await _endUnjoinableNativeCall(cid);
      return null;
    }

    return _AcceptedCall(call, joinNeeded: true);
  }

  /// Rejects the call of [cid], which the user ended on the native call
  /// screen while it was being accepted: [call] when the accept got that far,
  /// otherwise the ring this client holds, or the cid alone.
  Future<void> _rejectEndedWhileAccepting(
    String tag,
    String cid,
    Call? call,
  ) async {
    _logger.i(() => '[$tag] ended while accepting, rejecting: $cid');
    final toReject =
        call ?? _cachedRingingCall(cid) ?? _state.locallyAcceptedCalls[cid];
    if (toReject != null && toReject.state.value.status.isDisconnected) return;

    final result = toReject != null
        ? await toReject.reject(
            reason: CallRejectReason.callEnded(),
            initiator: LeaveInitiator.callkit,
          )
        : await _client.rejectCall(
            cid: StreamCallCid(cid: cid),
            reason: CallRejectReason.callEnded().value,
          );
    if (result is Failure) {
      _logger.w(() => '[$tag] error rejecting the ended call: $result');
    }
  }

  /// The call the user answered on the native call screen, ready to accept,
  /// or `null` when it cannot be: connecting or reading it failed, or it is
  /// no longer ringing. [connectFirst] connects the user first.
  ///
  /// A call no ringing [Call] is cached for is read first, and its metadata
  /// is reused to consume it.
  Future<Call?> _consumeAnsweredCall(
    String tag, {
    required String uuid,
    required String cid,
    required bool connectFirst,
    CallPreferences? callPreferences,
  }) async {
    if (connectFirst) {
      final connectResult = await _ensureConnected(
        includeUserDetails: true,
        registerPushDevice: true,
      );
      if (connectResult.isFailure) {
        _logger.e(
          () => '[$tag] failed to connect: ${connectResult.getErrorOrNull()}',
        );
        return null;
      }
    }

    CallMetadata? metadata;
    if (_cachedRingingCall(cid) == null) {
      final read = await _readRingingCall(
        tag,
        cid,
        isOver: _isOverBeforeAccept,
      );
      metadata = read.getDataOrNull();
      if (metadata == null) return null;
    }

    final consumeResult = await consumeIncomingCall(
      uuid: uuid,
      cid: cid,
      preferences: callPreferences,
      metadata: metadata,
    );

    final call = consumeResult.getDataOrNull();
    if (call == null) {
      _logger.w(
        () =>
            '[$tag] error consuming incoming call: '
            '${consumeResult.getErrorOrNull() ?? 'no call consumed'}',
      );
    }
    return call;
  }

  /// The metadata of the call with [cid]: a [Failure] when it cannot be
  /// read, and `null` when its ringing state for the current user [isOver].
  Future<Result<CallMetadata?>> _readRingingCall(
    String tag,
    String cid, {
    required bool Function(CallRingingState) isOver,
  }) async {
    final callResult = await _client.getCall(callCid: StreamCallCid(cid: cid));
    if (callResult is! Success<CallReceivedData>) {
      _logger.w(() => '[$tag] error getting call: $callResult');
      return callResult as Failure;
    }

    final metadata = callResult.data.metadata;
    final ringingState = metadata.ringingStateFor(_state.currentUser.id);
    if (isOver(ringingState)) {
      _logger.d(() => '[$tag] call is no longer ringing ($ringingState): $cid');
      return const Result.success(null);
    }
    return Result.success(metadata);
  }

  Future<void> _onCallIncoming(ActionCallIncoming event) async {
    _logger.d(() => '[onCallIncoming] event: $event');

    final uuid = event.data.uuid;
    final cid = event.data.callCid;
    if (uuid == null || cid == null) return;

    return _handleIncomingCall(uuid: uuid, cid: cid);
  }

  @override
  Future<void> verifyDisplayedIncomingCalls({
    void Function(Call)? onCallAccepted,
    CallPreferences? acceptCallPreferences,
  }) async {
    final manager = _pushNotificationManager();
    if (manager == null) return;

    final displayedCalls = await manager.activeCalls();
    _logger.d(
      () => '[verifyDisplayedIncomingCalls] calls: $displayedCalls',
    );

    for (final displayedCall in displayedCalls) {
      final uuid = displayedCall.uuid;
      final cid = displayedCall.callCid;
      if (uuid == null || cid == null) continue;

      if (displayedCall.isAccepted) {
        await _acceptDisplayedIncomingCall(
          uuid: uuid,
          cid: cid,
          onCallAccepted: onCallAccepted,
          callPreferences: acceptCallPreferences,
        );
        continue;
      }

      await _handleIncomingCall(uuid: uuid, cid: cid);
    }
  }

  /// Picks up a call the user answered on the native call screen before the app
  /// was able to observe the [ActionCallAccept] for it.
  Future<void> _acceptDisplayedIncomingCall({
    required String uuid,
    required String cid,
    void Function(Call)? onCallAccepted,
    CallPreferences? callPreferences,
  }) async {
    // iOS only: handles accepting calls answered via CallKit before Dart runs.
    if (!CurrentPlatform.isIos) {
      _logger.v(() => '[acceptDisplayedCall] skipped (not iOS): $cid');
      return;
    }

    if (_activeCalls.any((call) => call.callCid.value == cid)) {
      _logger.v(() => '[acceptDisplayedCall] already joined: $cid');
      return;
    }

    if (isCallAcceptedOnThisDevice(cid)) {
      _logger.v(() => '[acceptDisplayedCall] already accepted: $cid');
      return;
    }

    _logger.d(() => '[acceptDisplayedCall] answered before subscribing: $cid');

    await _acceptRingingCall(
      'acceptIncomingCall',
      uuid: uuid,
      cid: cid,
      onCallAccepted: onCallAccepted,
      callPreferences: callPreferences,
      connectFirst: false,
      joinAfter: true,
    );
  }

  Future<void> _handleIncomingCall({
    required String uuid,
    required String cid,
  }) async {
    // The same call can be reported by the incoming call event and by the
    // displayed calls verification at the same time.
    if (!_handledIncomingCallCids.add(cid)) {
      _logger.v(() => '[handleIncomingCall] already handling: $cid');
      return;
    }

    try {
      await _verifyAndConsumeIncomingCall(uuid: uuid, cid: cid);
    } finally {
      _handledIncomingCallCids.remove(cid);
    }
  }

  Future<void> _verifyAndConsumeIncomingCall({
    required String uuid,
    required String cid,
  }) async {
    // The incoming call UI is already on screen at this point on iOS where the OS
    // requires the CallKit call to be reported as soon as the VoIP push is
    // received. Verify the call is still ringing and dismiss it if it isn't.
    final callCid = StreamCallCid(cid: cid);
    final metadata = await _getCallForRingingEvent(callCid);

    if (metadata == null) {
      // The state couldn't be verified. Keep ringing instead of dismissing a
      // call that might still be valid, consumeIncomingCall retries the fetch.
      _logger.w(
        () => '[verifyIncomingCall] could not verify ringing state: $cid',
      );
    } else {
      final ringingState = metadata.ringingStateFor(_state.currentUser.id);

      if (!ringingState.isRinging) {
        // Never end the native call when it's already being answered on this
        // device (in the app or on the native call screen while the state was
        // still being verified), as that would tear down the ongoing call.
        if (await _isAnsweredOnThisDevice(cid)) {
          _logger.d(
            () =>
                '[verifyIncomingCall] call is no longer ringing ($ringingState) '
                'but is answered on this device, keeping it: $cid',
          );
          return;
        }

        _logger.d(
          () =>
              '[verifyIncomingCall] call is no longer ringing ($ringingState), '
              'dismissing incoming call UI: $cid',
        );

        // The ringing flow is already resolved, so the native end must not be
        // reported back as a decline/ended action.
        await _pushNotificationManager()?.onRingEnded(cid);

        _cancelIncomingAutoRejectTimerByCid(cid);
        await _resolveStaleIncomingCall(cid, ringingState);
        return;
      }
    }

    final consumeResult = await consumeIncomingCall(
      uuid: uuid,
      cid: cid,
      metadata: metadata,
    );

    final incomingCall = consumeResult.getDataOrNull();
    if (incomingCall == null) return;

    final timeout = incomingCall.state.value.settings.ring.autoRejectTimeout;
    _startIncomingAutoRejectTimer(incomingCall, timeout);
  }

  /// Fetches the call state used to decide whether the incoming call UI should
  /// stay on screen. Returns `null` when the state can't be established.
  ///
  /// The push is often delivered while the client is still starting up (cold
  /// start after the app was terminated), and `getCall` only waits for the
  /// coordinator connection, it doesn't establish it. Connecting first is what
  /// makes the check work in that case instead of timing out and leaving a
  /// resolved call ringing.
  Future<CallMetadata?> _getCallForRingingEvent(StreamCallCid callCid) async {
    final connectResult = await _ensureConnected(
      includeUserDetails: _options.includeUserDetailsForAutoConnect,
      // The device is registered already, otherwise the push wouldn't have been
      // delivered. Registering it is not this flow's concern.
      registerPushDevice: false,
    );

    if (connectResult.isFailure) {
      _logger.e(
        () =>
            '[getCallForRingingEvent] failed to connect: '
            '${connectResult.getErrorOrNull()}',
      );
      return null;
    }

    final callResult = await _client.getCall(callCid: callCid);
    if (callResult is! Success<CallReceivedData>) {
      _logger.e(
        () =>
            '[getCallForRingingEvent] failed to get call: '
            '${callResult.getErrorOrNull()}',
      );
      return null;
    }

    return callResult.data.metadata;
  }

  @override
  bool isCallAcceptedOnThisDevice(String cid) =>
      _state.locallyAcceptedCalls.containsKey(cid);

  /// Whether the call is already being answered on this device, either in the
  /// app or on the native call screen.
  Future<bool> _isAnsweredOnThisDevice(String cid) async {
    // Covers the window between accepting and [Call.join] marking the call
    // active, which is where the integrator's own navigation happens when the
    // call is answered from a terminated state.
    if (isCallAcceptedOnThisDevice(cid)) return true;

    if (_activeCalls.any((call) => call.callCid.value == cid)) return true;

    // The native call is marked as accepted from the moment it's answered on the
    // native call screen, before the call is joined in the app.
    final nativeCalls = await _pushNotificationManager()?.activeCalls();
    return nativeCalls?.any(
          (call) => call.callCid == cid && call.isAccepted,
        ) ??
        false;
  }

  /// Brings the in-app incoming call in sync with a ringing flow that turned
  /// out to be already resolved.
  Future<void> _resolveStaleIncomingCall(
    String cid,
    CallRingingState ringingState,
  ) async {
    final incomingCall = _state.incomingCall.value;
    if (incomingCall == null || incomingCall.callCid.value != cid) return;

    _logger.d(
      () => '[resolveStaleIncomingCall] cid: $cid, state: $ringingState',
    );

    await incomingCall.leave(
      reason: DisconnectReason.rejected(
        byUserId: _state.currentUser.id,
        reason: ringingState.toReason(),
      ),
    );

    if (identical(_state.incomingCall.value, incomingCall)) {
      await _state.setIncomingCall(null);
    }
  }

  Future<void> _onCallDecline(ActionCallDecline event) async {
    _logger.d(() => '[onCallDecline] event: $event');

    final uuid = event.data.uuid;
    final cid = event.data.callCid;
    if (uuid == null || cid == null) return;

    // A call accepted on this device has no ring left for the user to
    // decline. The decline comes from a ring end another client in this
    // process asked for, such as one the push plugin's background engine
    // built, which takes this device's accept for an answer from elsewhere.
    // Rejecting would end the call being joined here. The auto-reject timer
    // is kept, for an accept that then fails.
    if (isCallAcceptedOnThisDevice(cid)) {
      _logger.d(() => '[onCallDecline] skipped, accepted on this device');
      return;
    }

    _cancelIncomingAutoRejectTimerByCid(cid);

    // With no call for the cid here any more, the decline can be the native
    // echo of a ring this device already answered: rejecting in the app
    // leaves the call, which ends its native call. Reject only a ring that is
    // still open, so that echo does not reject it again through a new call.
    CallMetadata? metadata;
    if (_cachedRingingCall(cid) == null) {
      final read = await _readRingingCall(
        'onCallDecline',
        cid,
        isOver: (state) => !state.isRinging,
      );
      if (read is Failure) {
        // The ring cannot be checked, but the user declined it: reject by
        // cid, so the caller does not ring on with no timer here to end it.
        _logger.w(() => '[onCallDecline] rejecting by cid: $cid');
        final result = await _client.rejectCall(
          cid: StreamCallCid(cid: cid),
          reason: CallRejectReason.decline().value,
        );
        if (result is Failure) {
          _logger.w(() => '[onCallDecline] error rejecting call: $result');
        }
        return;
      }

      metadata = read.getDataOrNull();
      if (metadata == null) return;
    }

    final call = await consumeIncomingCall(
      uuid: uuid,
      cid: cid,
      metadata: metadata,
    );
    final callToReject = call.getDataOrNull();
    if (callToReject == null) return;

    final result = await callToReject.reject(
      reason: CallRejectReason.decline(),
      initiator: LeaveInitiator.callkit,
    );

    if (result is Failure) {
      _logger.d(() => '[onCallDecline] error rejecting call: ${result.error}');
    }
  }

  /// Handles the [ActionCallEnded] the native side sends when a call ends.
  ///
  /// On iOS it ends the active call or rejects the incoming one. On Android it
  /// is handled only with [CallData.endedBySystem], a hang-up the Telecom stack
  /// reported from a paired watch, headset or car head unit; the other Android
  /// ends follow a step the SDK itself asked for.
  Future<void> _onCallEnded(ActionCallEnded event) async {
    if (CurrentPlatform.isAndroid && !event.data.endedBySystem) return;

    _logger.d(() => '[onCallEnded] event: $event');

    final uuid = event.data.uuid;
    final cid = event.data.callCid;
    if (uuid == null || cid == null) return;

    _cancelIncomingAutoRejectTimerByCid(cid);

    final activeCall = _activeCalls.firstWhereOrNull(
      (call) => call.callCid.value == cid,
    );
    if (activeCall != null) {
      final result = await activeCall.leave(
        reason: DisconnectReason.nativeCallEnded(),
      );

      if (result is Failure) {
        _logger.d(() => '[onCallEnded] error leaving call: ${result.error}');
      }
      return;
    }

    // Answered on the native call screen and still being accepted: the call
    // may not exist here yet, so the accept rejects it once it settles.
    final accept = _nativeAccepts[cid];
    if (accept != null) {
      _logger.d(() => '[onCallEnded] ended while accepting: $cid');
      accept.ended = true;
      return;
    }

    // A ring, or a call accepted but not joined yet, as after
    // consumeAndAcceptActiveCall: the user hung up before the join.
    final call = _cachedRingingCall(cid) ?? _state.locallyAcceptedCalls[cid];
    final status = call?.state.value.status;
    if (call == null || status == null || status.isDisconnected) {
      _logger.v(() => '[onCallEnded] skip reject (status: $status)');
      return;
    }

    // On iOS, the SDK ends the CallKit ring of a call accepted in the app,
    // which comes back as an end while another call is active. The user
    // cannot hang up a native call they never answered there.
    if (CurrentPlatform.isIos &&
        !event.data.isAccepted &&
        status is CallStatusIncoming &&
        status.acceptedByMe) {
      _logger.v(() => '[onCallEnded] skip reject: accepted in the app');
      return;
    }

    final result = await call.reject(
      reason: CallRejectReason.callEnded(),
      initiator: LeaveInitiator.callkit,
    );
    if (result is Failure) {
      _logger.d(
        () => '[onCallEnded] error rejecting incoming call: ${result.error}',
      );
    }
  }

  void _startIncomingAutoRejectTimer(Call call, Duration timeout) {
    if (timeout <= Duration.zero) return;
    final cid = call.callCid.value;

    _incomingAutoRejectTimers[cid]?.cancel();
    late final Timer timer;
    timer = Timer(timeout, () async {
      try {
        // An accept in flight decides first: a successful one, or a hang-up,
        // cancels this timer meanwhile; a failed one leaves the ring
        // unanswered, which is rejected here. The accept can hold another
        // Call for the cid, so the cancel is what tells.
        final accept = _nativeAccepts[cid];
        if (accept != null) {
          await accept.settled.future;
          if (!identical(_incomingAutoRejectTimers[cid], timer)) return;
        }

        // Also guards against a stale timer: an accepted call is never
        // rejected here, whoever forgot to cancel.
        final status = call.state.value.status;
        if (status is CallStatusIncoming && !status.acceptedByMe) {
          await call.reject(reason: CallRejectReason.timeout());
        }
      } catch (e) {
        _logger.e(() => '[incomingTimeout] failed cid: $cid: $e');
      } finally {
        if (identical(_incomingAutoRejectTimers[cid], timer)) {
          _incomingAutoRejectTimers.remove(cid);
        }
      }
    });
    _incomingAutoRejectTimers[cid] = timer;
  }

  void _cancelIncomingAutoRejectTimerByCid(String cid) {
    final timer = _incomingAutoRejectTimers.remove(cid);
    timer?.cancel();
  }

  @override
  Future<bool> handleRingingFlowNotifications(
    Map<String, dynamic> payload, {
    bool handleMissedCall = true,
  }) {
    final callCid = StreamPushPayload.isStreamPush(payload)
        ? StreamPushPayload.callCidOf(payload)
        : null;
    if (callCid == null) {
      return _handleRingingFlowNotifications(
        payload,
        handleMissedCall: handleMissedCall,
      );
    }

    // A missed call handled without its notification is a different request
    // from one handled with it.
    final missedFlag = StreamPushPayload.isMissedCallPush(payload)
        ? '|$handleMissedCall'
        : '';
    final key = '${payload[StreamPushPayload.typeKey]}|$callCid$missedFlag';
    final now = clock.now();
    _recentPushes.removeWhere((_, push) => push.expired(now));

    final recent = _recentPushes[key];
    if (recent != null) {
      _logger.d(() => '[handleRingingFlowNotifications] already handled: $key');
      return recent.handled;
    }

    final push = _RecentPush(
      startedAt: now,
      window: StreamPushPayload.isMissedCallPush(payload)
          ? _duplicateMissedCallWindow
          : Duration.zero,
      handled: _handleRingingFlowNotifications(
        payload,
        handleMissedCall: handleMissedCall,
      ),
    );
    _recentPushes[key] = push;
    unawaited(
      push.handled.then<void>(
        (_) => push.finishedAt = clock.now(),
        onError: (Object _) => push.finishedAt = clock.now(),
      ),
    );
    return push.handled;
  }

  Future<bool> _handleRingingFlowNotifications(
    Map<String, dynamic> payload, {
    required bool handleMissedCall,
  }) async {
    _logger.d(() => '[handleRingingFlowNotifications] payload: $payload');
    final manager = _pushNotificationManager();
    if (manager == null) {
      _logger.e(() => '[handleRingingFlowNotifications] rejected (no manager)');
      return false;
    }

    // Only handle messages from stream.video
    if (!StreamPushPayload.isStreamPush(payload)) return false;

    final callCid = StreamPushPayload.callCidOf(payload);
    if (callCid == null) return false;

    final callUUID = const Uuid().v4();
    var callId = const Uuid().v4();
    var callType = StreamCallType.defaultType();

    final splitCid = callCid.split(':');
    if (splitCid.length == 2) {
      callType = StreamCallType.fromString(splitCid.first);
      callId = splitCid.last;
    }

    final createdById = payload[StreamPushPayload.createdByIdKey] as String?;
    final createdByName =
        payload[StreamPushPayload.createdByDisplayNameKey] as String?;
    final callDisplayName =
        payload[StreamPushPayload.callDisplayNameKey] as String?;

    final hasVideo = payload[StreamPushPayload.videoKey] as String?;

    if (handleMissedCall && StreamPushPayload.isMissedCallPush(payload)) {
      // Awaited, so the push is not reported handled before the notification
      // is asked for. It does not throw.
      await _showMissedCall(
        manager,
        callCid: callCid,
        handle: createdById,
        callerName: (callDisplayName?.isNotEmpty ?? false)
            ? callDisplayName
            : createdByName,
      );

      return true;
    } else if (!StreamPushPayload.isRingingPush(payload)) {
      return false;
    }

    final (:state, :ringTimeout) = await _fetchRinging(
      callType: callType,
      id: callId,
    );

    switch (state) {
      case CallRingingState.ringing:
        unawaited(
          manager.showIncomingCall(
            uuid: callUUID,
            handle: createdById,
            callerName: (callDisplayName?.isNotEmpty ?? false)
                ? callDisplayName
                : createdByName,
            callCid: callCid,
            hasVideo: hasVideo != 'false',
            ringTimeout: ringTimeout,
          ),
        );
        return true;
      case CallRingingState.accepted:
        return false;
      case CallRingingState.rejected:
        return false;
      case CallRingingState.ended:
        return false;
    }
  }

  /// Shows the missed-call notification of [callCid] under the id of the
  /// native call the device has for it, such as the ring it ends, so later
  /// pushes for a call keep its one id. A new id is made only for a call the
  /// device has no unaccepted native call for.
  ///
  /// The newest unaccepted one is taken: a ring a killed process never ended
  /// can still be listed before the one ringing now.
  Future<void> _showMissedCall(
    PushNotificationManager manager, {
    required String callCid,
    String? handle,
    String? callerName,
  }) async {
    String? nativeId;
    try {
      final calls = await manager.activeCalls();
      nativeId = calls
          .lastWhereOrNull(
            (call) => call.callCid == callCid && !call.isAccepted,
          )
          ?.uuid;
    } catch (e, stk) {
      _logger.w(() => '[showMissedCall] native calls not read: $e\n$stk');
    }

    try {
      await manager.showMissedCall(
        uuid: nativeId ?? const Uuid().v4(),
        handle: handle,
        callerName: callerName,
        callCid: callCid,
      );
    } catch (e, stk) {
      _logger.w(() => '[showMissedCall] failed: $e\n$stk');
    }
  }

  @override
  Future<CallRingingState> getCallRingingState({
    required StreamCallType callType,
    required String id,
  }) async => (await _fetchRinging(callType: callType, id: id)).state;

  /// The current user's ringing state for the call, with how long its ring
  /// lasts before the client rejects it, when positive;
  /// [CallRingingState.ended] and no timeout when the call cannot be fetched.
  Future<({CallRingingState state, Duration? ringTimeout})> _fetchRinging({
    required StreamCallType callType,
    required String id,
  }) async {
    final callResult = await _client.getCall(
      callCid: StreamCallCid.from(type: callType, id: id),
      ringing: false,
      notify: false,
      video: false,
    );

    return callResult.foldResult(
      failure: (failure) {
        _logger.e(() => '[getCallRingingState] failed: $failure');
        return (state: CallRingingState.ended, ringTimeout: null);
      },
      success: (success) {
        final metadata = success.data.metadata;
        final state = metadata.ringingStateFor(_state.currentUser.id);
        _logger.d(() => '[getCallRingingState] state: $state');
        final timeout = metadata.settings.ring.autoRejectTimeout;
        return (
          state: state,
          // A ring without a positive timeout keeps the platform's default.
          ringTimeout: timeout > Duration.zero ? timeout : null,
        );
      },
    );
  }

  // The call this client already holds for the ring of [cid], made by
  // consuming a ringing event; `null` when there is none.
  Call? _cachedRingingCall(String cid) {
    final call = _state.ringingCalls[cid] ?? _state.incomingCall.value;
    return call?.callCid.value == cid ? call : null;
  }

  @override
  Future<Result<Call>> consumeIncomingCall({
    required String uuid,
    required String cid,
    CallPreferences? preferences,
    CallMetadata? metadata,
  }) async {
    _logger.d(() => '[consumeIncomingCall] uuid: $uuid, cid: $cid');
    final manager = _pushNotificationManager();
    if (manager == null) {
      return const Result.failure(
        StreamVideoException(
          message: 'Push notification manager not initialized.',
        ),
      );
    }

    // If call was already created by consuming ringing event, use the same instance.
    final existingCall = _cachedRingingCall(cid);
    if (existingCall != null) {
      if (preferences != null) {
        existingCall.updateCallPreferences(preferences);
      }
      return Result.success(existingCall);
    }

    final callCid = StreamCallCid(cid: cid);

    var callMetadata = metadata;
    if (callMetadata == null) {
      final callResult = await _client.getCall(callCid: callCid);
      if (callResult is! Success<CallReceivedData>) {
        return callResult as Failure;
      }

      callMetadata = callResult.data.metadata;

      // Re-check: a concurrent consume for the same cid may have populated the
      // cache while the fetch above was in flight.
      final cached = _cachedRingingCall(cid);
      if (cached != null) {
        if (preferences != null) {
          cached.updateCallPreferences(preferences);
        }
        return Result.success(cached);
      }
    }

    final call = _makeRingingCall(
      CallRingingData(
        callCid: callCid,
        ringing: true,
        metadata: callMetadata,
      ),
      preferences: preferences ?? _options.defaultCallPreferences,
    );

    _state.ringingCalls[cid] = call;

    return Result.success(call);
  }
}

/// A push the coordinator is handling, or handled a moment ago.
class _RecentPush {
  _RecentPush({
    required this.startedAt,
    required this.window,
    required this.handled,
  });

  final DateTime startedAt;

  /// How long after it was handled the push still counts.
  final Duration window;
  final Future<bool> handled;
  DateTime? finishedAt;

  /// Whether it no longer counts as the push a later one repeats: handled
  /// longer than its window ago, or started longer than the limit ago.
  bool expired(DateTime now) {
    final finished = finishedAt;
    if (finished != null) return now.difference(finished) >= window;
    return now.difference(startedAt) >=
        RingingFlowCoordinatorImpl._duplicatePushLimit;
  }
}

/// An accept of a call answered on the native call screen, while it runs.
class _NativeAccept {
  /// Completes once the accept has settled.
  final settled = Completer<void>();

  /// Whether the user ended the call on the native call screen meanwhile.
  bool ended = false;
}

/// A call accepted after the user answered it on the native call screen.
/// [joinNeeded] is `false` for a call another path accepted, which joins it
/// itself.
class _AcceptedCall {
  const _AcceptedCall(this.call, {required this.joinNeeded});

  final Call call;
  final bool joinNeeded;
}
