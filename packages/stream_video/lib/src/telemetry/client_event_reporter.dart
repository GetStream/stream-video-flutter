import 'package:stream_core/stream_core.dart' show UserToken;
import 'package:uuid/uuid.dart';

import '../../globals.dart';
import '../logger/impl/tagged_logger.dart';
import '../models/call_cid.dart';
import '../models/leave_initiator.dart';
import 'client_event.dart';
import 'client_event_error_mapper.dart';
import 'client_event_transport.dart';
import 'client_event_types.dart';

const _tag = 'SV:ClientEventReporter';

/// Resolves the current user id at send time (the user can change, e.g. guest
/// login resolves the real id after connecting).
typedef UserIdResolver = String Function();

/// Returns the current time. Injectable so tests can be deterministic.
typedef Clock = DateTime Function();

/// Generates a fresh unique id (`join_attempt_id` / `stage_id`). Injectable so
/// tests can be deterministic.
typedef IdGenerator = String Function();

String _defaultId() => const Uuid().v4();

/// Client-level state shared across all calls
class ClientEventContext {
  ClientEventContext({
    required this.resolveUserId,
    Clock now = DateTime.now,
  }) : _now = now;

  final UserIdResolver resolveUserId;
  final Clock _now;

  /// Set by the coordinator socket
  String? coordinatorConnectId;

  ClientEvent build(
    ClientEventStage stage,
    ClientEventType type, {
    ClientEventIdentity callIdentity = const ClientEventIdentity(),
    String? stageId,
    ClientEventOutcome? outcome,
    int? retryCount,
    int? elapsedTime,
    ClientEventFailure? failure,
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    return ClientEvent(
      stage: stage,
      type: type,
      userId: resolveUserId(),
      userAgent: xStreamClientHeader,
      sdkVersion: streamVideoVersion,
      timestamp: _now(),
      identity: callIdentity.copyWith(
        coordinatorConnectId: coordinatorConnectId,
      ),
      stageId: stageId,
      outcome: outcome,
      retryCount: retryCount,
      elapsedTime: elapsedTime,
      failure: failure,
      details: details,
    );
  }
}

/// Reports join-lifecycle telemetry to the backend, stage by stage.
abstract interface class ClientEventReporter {
  factory ClientEventReporter({
    required ClientEventTransport transport,
    required UserIdResolver resolveUserId,
    ClientEventErrorMapper errorMapper,
    Clock now,
    IdGenerator generateId,
  }) = _ClientEventReporterImpl;

  /// A reporter that does nothing — used when reporting is disabled.
  const factory ClientEventReporter.noOp() = _NoOpClientEventReporter;

  /// A reporter sending to [baseUrl], or [ClientEventReporter.noOp] when
  /// reporting is not [enabled].
  factory ClientEventReporter.create({
    required bool enabled,
    required String baseUrl,
    required String apiKey,
    required Future<UserToken> Function() getToken,
    required UserIdResolver resolveUserId,
  }) {
    if (!enabled) return const ClientEventReporter.noOp();
    return ClientEventReporter(
      transport: ClientEventTransport(
        baseUrl: baseUrl,
        apiKey: apiKey,
        getToken: getToken,
      ),
      resolveUserId: resolveUserId,
    );
  }

  /// Starts tracking [cid] and generates its initial `join_attempt_id`.
  void registerCall(StreamCallCid cid);

  /// Stops tracking [cid], aborting any still-in-flight stages as failures.
  void unregisterCall(StreamCallCid cid);

  /// Generates a fresh `join_attempt_id` for [cid] (full rejoin / migration)
  void newJoinAttempt(StreamCallCid cid, {required JoinReason reason});

  /// Starts (or continues) a join attempt and emits `JoinInitiated`.
  ///
  /// Mints a new `join_attempt_id` when [reason] requires it, otherwise only
  /// updates `join_reason` (e.g. `network-available`).
  void reportJoinAttempt(StreamCallCid cid, {required JoinReason reason});

  /// Records the server-side `call_session_id` for [cid], known after the
  /// coordinator join.
  void setCallSessionId(StreamCallCid cid, String callSessionId);

  /// Records the current coordinator connection id.
  void setCoordinatorConnectId(String? connectId);

  /// Emits a call-scoped `initiated` event and returns a `stage_id` to pair with
  /// [completeStage] / [failStage].
  String beginStage(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventDetails details = const ClientEventDetails(),
  });

  /// Emits a connection-scoped `initiated` event (not tied to a call).
  String beginConnectionStage(
    ClientEventStage stage, {
    required String connectId,
    ClientEventDetails details = const ClientEventDetails(),
  });

  /// Emits the `completed` event for the pair opened by [beginStage] /
  /// [beginConnectionStage].
  void completeStage(
    String stageId, {
    required ClientEventOutcome outcome,
    int retryCount = 0,
    ClientEventFailure? failure,
    ClientEventDetails details = const ClientEventDetails(),
  });

  /// Convenience for a `completed` + `failure` event.
  void failStage(
    String stageId, {
    required ClientEventFailure failure,
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  });

  /// Fails [stageId], mapping [error] through the error mapper.
  void failStageWithError(
    String stageId,
    Object? error, {
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  });

  /// Emits a single, unpaired event (e.g. `JoinInitiated`, `FirstVideoFrame`).
  void reportEvent(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventType type = ClientEventType.initiated,
    ClientEventDetails details = const ClientEventDetails(),
  });

  /// Fails every in-flight stage of [cid] with [failure].
  void abort(StreamCallCid cid, ClientEventFailure failure);

  void dispose();
}

/// Per-call attempt state.
class _CallState {
  _CallState(this.cid, this.joinAttemptId);

  final StreamCallCid cid;
  String joinAttemptId;
  JoinReason joinReason = JoinReason.firstAttempt;
  String? callSessionId;

  ClientEventIdentity get identity => ClientEventIdentity(
    callType: cid.type.toString(),
    callId: cid.id,
    joinAttemptId: joinAttemptId,
    joinReason: joinReason,
    callSessionId: callSessionId,
  );
}

/// A stage pair awaiting its `completed` event.
class _PendingStage {
  _PendingStage({
    required this.stage,
    required this.startedAt,
    required this.identity,
    required this.details,
    this.cidValue,
  });

  final ClientEventStage stage;
  final DateTime startedAt;
  final ClientEventIdentity identity;

  /// The details the stage began with. An abort completes the stage with
  /// them, since the backend requires some of them on the completion too,
  /// such as `peer_connection` on `PeerConnectionConnect`.
  final ClientEventDetails details;
  final String? cidValue;
}

class _ClientEventReporterImpl implements ClientEventReporter {
  _ClientEventReporterImpl({
    required this.transport,
    required UserIdResolver resolveUserId,
    this.errorMapper = const ClientEventErrorMapper(),
    Clock now = DateTime.now,
    IdGenerator generateId = _defaultId,
  }) : _context = ClientEventContext(resolveUserId: resolveUserId, now: now),
       _now = now,
       _generateId = generateId;

  final ClientEventTransport transport;
  final ClientEventErrorMapper errorMapper;
  final ClientEventContext _context;
  final Clock _now;
  final IdGenerator _generateId;

  final _logger = taggedLogger(tag: _tag);

  /// cid value -> call state.
  final Map<String, _CallState> _calls = {};

  /// stage_id -> pending pair (both call- and connection-scoped).
  final Map<String, _PendingStage> _pending = {};

  /// Calls unregistered since they last registered, so a stage something
  /// still begins for one as it tears down is dropped quietly. Only the
  /// latest [_maxUnregisteredCalls] are kept.
  final _unregistered = <String>{};
  static const _maxUnregisteredCalls = 16;

  /// Stages [abort] completed, whose owner may still complete them later.
  /// Only the latest [_maxAbortedStages] are kept.
  final _aborted = <String>{};
  static const _maxAbortedStages = 64;

  @override
  void registerCall(StreamCallCid cid) {
    _calls[cid.value] = _CallState(cid, _generateId());
    _unregistered.remove(cid.value);
    _logger.d(() => '[registerCall] cid: ${cid.value}');
  }

  @override
  void unregisterCall(StreamCallCid cid) {
    abort(
      cid,
      const ClientEventFailure(
        ClientEventStandardCode.clientAborted,
        'Aborted: call unregistered',
        leaveInitiator: LeaveInitiator.unknown,
        leaveReason: 'call.unregistered',
      ),
    );
    _calls.remove(cid.value);
    _unregistered.add(cid.value);
    while (_unregistered.length > _maxUnregisteredCalls) {
      _unregistered.remove(_unregistered.first);
    }
    _logger.d(() => '[unregisterCall] cid: ${cid.value}');
  }

  @override
  void newJoinAttempt(
    StreamCallCid cid, {
    required JoinReason reason,
  }) {
    final call = _calls[cid.value];
    if (call == null) return;

    call
      ..joinAttemptId = _generateId()
      ..joinReason = reason;
    _logger.d(
      () =>
          '[newJoinAttempt] cid: ${cid.value}, '
          'id: ${call.joinAttemptId}, reason: ${reason.wireValue}',
    );
  }

  @override
  void reportJoinAttempt(StreamCallCid cid, {required JoinReason reason}) {
    if (reason.mintsNewAttempt) {
      newJoinAttempt(cid, reason: reason);
    } else {
      final call = _calls[cid.value];
      if (call == null) return;
      call.joinReason = reason;
      _logger.d(
        () =>
            '[reportJoinAttempt] cid: ${cid.value}, '
            'reason: ${reason.wireValue} (reused join_attempt_id)',
      );
    }
    reportEvent(cid, ClientEventStage.joinInitiated);
  }

  @override
  void setCallSessionId(StreamCallCid cid, String callSessionId) {
    _calls[cid.value]?.callSessionId = callSessionId;
  }

  @override
  void setCoordinatorConnectId(String? connectId) {
    _context.coordinatorConnectId = connectId;
  }

  @override
  String beginStage(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    final call = _calls[cid.value];
    if (call == null) {
      _logNotRegistered('beginStage', cid);
      return '';
    }

    return _begin(
      stage,
      identity: call.identity,
      cidValue: cid.value,
      details: details,
    );
  }

  @override
  String beginConnectionStage(
    ClientEventStage stage, {
    required String connectId,
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    // Records the connection id so it's also stamped on later call-scoped
    _context.coordinatorConnectId = connectId;
    return _begin(
      stage,
      identity: const ClientEventIdentity(),
      details: details,
    );
  }

  @override
  void completeStage(
    String stageId, {
    required ClientEventOutcome outcome,
    int retryCount = 0,
    ClientEventFailure? failure,
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    if (stageId.isEmpty) return;

    final pending = _pending.remove(stageId);
    if (pending == null) {
      if (_aborted.remove(stageId)) {
        _logger.v(() => '[completeStage] already aborted: $stageId');
      } else {
        _logger.w(() => '[completeStage] unknown stageId: $stageId');
      }
      return;
    }

    final elapsedMs = _now().difference(pending.startedAt).inMilliseconds;

    // Refresh the late-bound call_session_id (only known after CoordinatorJoin)
    // while keeping the begin-time attempt identity stable.
    final callSessionId = pending.cidValue == null
        ? null
        : _calls[pending.cidValue]?.callSessionId;

    _dispatch(
      _context.build(
        pending.stage,
        ClientEventType.completed,
        callIdentity: pending.identity.copyWith(callSessionId: callSessionId),
        stageId: stageId,
        outcome: outcome,
        retryCount: retryCount,
        elapsedTime: elapsedMs,
        failure: failure,
        details: details,
      ),
    );
  }

  @override
  void failStage(
    String stageId, {
    required ClientEventFailure failure,
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    completeStage(
      stageId,
      outcome: ClientEventOutcome.failure,
      retryCount: retryCount,
      failure: failure,
      details: details,
    );
  }

  @override
  void failStageWithError(
    String stageId,
    Object? error, {
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    failStage(
      stageId,
      failure: errorMapper.map(error),
      retryCount: retryCount,
      details: details,
    );
  }

  @override
  void reportEvent(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventType type = ClientEventType.initiated,
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    final call = _calls[cid.value];
    if (call == null) {
      _logNotRegistered('reportEvent', cid);
      return;
    }
    _dispatch(
      _context.build(
        stage,
        type,
        callIdentity: call.identity,
        stageId: stage.carriesStageId ? _generateId() : null,
        details: details,
      ),
    );
  }

  @override
  void abort(StreamCallCid cid, ClientEventFailure failure) {
    final stages = _pending.entries
        .where((entry) => entry.value.cidValue == cid.value)
        .toList(growable: false);

    if (stages.isEmpty) return;

    _logger.d(
      () =>
          '[abort] cid: ${cid.value}, code: ${failure.code.wireValue}, '
          'initiator: ${failure.leaveInitiator?.wireValue}, '
          'reason: ${failure.leaveReason}, inFlight: ${stages.length}',
    );

    for (final MapEntry(key: stageId, value: pending) in stages) {
      failStage(stageId, failure: failure, details: pending.details);
      _aborted.add(stageId);
    }
    while (_aborted.length > _maxAbortedStages) {
      _aborted.remove(_aborted.first);
    }
  }

  // A call that left is expected to have stragglers; a call never registered
  // is not.
  void _logNotRegistered(String method, StreamCallCid cid) {
    if (_unregistered.contains(cid.value)) {
      _logger.v(() => '[$method] dropped (call unregistered): ${cid.value}');
    } else {
      _logger.w(() => '[$method] cid not registered: ${cid.value}');
    }
  }

  @override
  void dispose() {
    _calls.clear();
    _pending.clear();
    _unregistered.clear();
    _aborted.clear();
    transport.close();
  }

  String _begin(
    ClientEventStage stage, {
    required ClientEventIdentity identity,
    String? cidValue,
    ClientEventDetails details = const ClientEventDetails(),
  }) {
    final stageId = _generateId();
    _pending[stageId] = _PendingStage(
      stage: stage,
      startedAt: _now(),
      identity: identity,
      details: details,
      cidValue: cidValue,
    );

    _dispatch(
      _context.build(
        stage,
        ClientEventType.initiated,
        callIdentity: identity,
        stageId: stageId,
        details: details,
      ),
    );

    return stageId;
  }

  void _dispatch(ClientEvent event) {
    _logger.v(
      () =>
          '[dispatch] ${event.stage.wireValue}/${event.type.wireValue}'
          "${event.outcome != null ? '/${event.outcome!.wireValue}' : ''} "
          '${event.toJson()}',
    );

    // Fire-and-forget: never let telemetry break the join.
    transport.send([event]);
  }
}

/// No-op reporter used when client event reporting is disabled.
class _NoOpClientEventReporter implements ClientEventReporter {
  const _NoOpClientEventReporter();

  @override
  void registerCall(StreamCallCid cid) {}

  @override
  void unregisterCall(StreamCallCid cid) {}

  @override
  void newJoinAttempt(StreamCallCid cid, {required JoinReason reason}) {}

  @override
  void reportJoinAttempt(StreamCallCid cid, {required JoinReason reason}) {}

  @override
  void setCallSessionId(StreamCallCid cid, String callSessionId) {}

  @override
  void setCoordinatorConnectId(String? connectId) {}

  @override
  String beginStage(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventDetails details = const ClientEventDetails(),
  }) => '';

  @override
  String beginConnectionStage(
    ClientEventStage stage, {
    required String connectId,
    ClientEventDetails details = const ClientEventDetails(),
  }) => '';

  @override
  void completeStage(
    String stageId, {
    required ClientEventOutcome outcome,
    int retryCount = 0,
    ClientEventFailure? failure,
    ClientEventDetails details = const ClientEventDetails(),
  }) {}

  @override
  void failStage(
    String stageId, {
    required ClientEventFailure failure,
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  }) {}

  @override
  void failStageWithError(
    String stageId,
    Object? error, {
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  }) {}

  @override
  void reportEvent(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventType type = ClientEventType.initiated,
    ClientEventDetails details = const ClientEventDetails(),
  }) {}

  @override
  void abort(StreamCallCid cid, ClientEventFailure failure) {}

  @override
  void dispose() {}
}
