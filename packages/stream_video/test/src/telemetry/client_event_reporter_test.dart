import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core/stream_core.dart';
import 'package:stream_video/src/models/call_cid.dart';
import 'package:stream_video/src/models/leave_initiator.dart';
import 'package:stream_video/src/telemetry/client_event.dart';
import 'package:stream_video/src/telemetry/client_event_reporter.dart';
import 'package:stream_video/src/telemetry/client_event_transport.dart';
import 'package:stream_video/src/telemetry/client_event_types.dart';

import '../logger/impl/test_logger.dart';

/// A `Dio` whose request interceptor captures the posted events and short-
/// circuits with a canned response — no real network.
Dio capturingDio(List<Map<String, dynamic>> captured, {int status = 201}) {
  return Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final data = options.data;
          if (data is Map && data['events'] is List) {
            for (final event in data['events'] as List) {
              captured.add((event as Map).cast<String, dynamic>());
            }
          }
          handler.resolve(
            Response(requestOptions: options, statusCode: status),
          );
        },
      ),
    );
}

ClientEventTransport testTransport(List<Map<String, dynamic>> captured) {
  return ClientEventTransport(
    baseUrl: 'https://example.com',
    apiKey: 'key',
    getToken: UserToken.anonymous,
    client: capturingDio(captured),
    retryConfig: const ClientEventRetryConfig(maxAttempts: 1),
  );
}

void main() {
  final cid = StreamCallCid(cid: 'default:call123');

  late List<Map<String, dynamic>> captured;
  late ClientEventReporter reporter;

  setUp(() {
    captured = [];
    reporter = ClientEventReporter(
      transport: testTransport(captured),
      resolveUserId: () => 'user-1',
    );
  });

  // Sends are fire-and-forget; let the microtask/event queue drain.
  Future<void> flush() => pumpEventQueue();

  test('JoinInitiated is a single unpaired event with common fields', () async {
    reporter
      ..registerCall(cid)
      ..reportEvent(cid, ClientEventStage.joinInitiated);
    await flush();

    expect(captured, hasLength(1));
    final event = captured.single;
    expect(event['stage'], 'JoinInitiated');
    expect(event['event_type'], 'initiated');
    expect(event['user_id'], 'user-1');
    expect(event['type'], 'default');
    expect(event['id'], 'call123');
    expect(event['join_attempt_id'], isNotEmpty);
    expect(event['join_reason'], 'first-attempt');
    expect(event['sdk_version'], isNotEmpty);
    expect(event.containsKey('stage_id'), isFalse);
    // call_cid is not sent — the backend derives it from type + id, matching
    // Swift/Android.
    expect(event.containsKey('call_cid'), isFalse);
  });

  test('begin/complete share a stage_id and record the outcome', () async {
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(cid, ClientEventStage.coordinatorJoin);
    reporter.completeStage(
      stageId,
      outcome: ClientEventOutcome.success,
      retryCount: 2,
    );
    await flush();

    expect(captured, hasLength(2));
    expect(captured[0]['event_type'], 'initiated');
    expect(captured[0]['stage_id'], stageId);
    expect(captured[1]['event_type'], 'completed');
    expect(captured[1]['stage_id'], stageId);
    expect(captured[1]['outcome'], 'success');
    expect(captured[1]['retry_count_attempt'], 2);
    expect(captured[1].containsKey('elapsed_time'), isTrue);
  });

  test('failStage emits a failure completion with code + reason', () async {
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(cid, ClientEventStage.wsJoin);
    reporter.failStage(
      stageId,
      failure: const ClientEventFailure.requestTimeout('Timed out'),
    );
    await flush();

    final completed = captured.firstWhere(
      (e) => e['event_type'] == 'completed',
    );
    expect(completed['outcome'], 'failure');
    expect(completed['retry_failure_code'], 'REQUEST_TIMEOUT');
    expect(completed['retry_failure_reason'], 'Timed out');
  });

  test('abort fails every in-flight stage with the given failure', () async {
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(cid, ClientEventStage.wsJoin);
    reporter.abort(
      cid,
      const ClientEventFailure(
        ClientEventStandardCode.backendLeave,
        'call ended',
        leaveInitiator: LeaveInitiator.remoteEvent,
        leaveReason: 'call.ended',
      ),
    );
    await flush();

    final completed = captured.firstWhere(
      (e) => e['event_type'] == 'completed',
    );
    expect(completed['stage_id'], stageId);
    expect(completed['outcome'], 'failure');
    expect(completed['retry_failure_code'], 'BACKEND_LEAVE');
    expect(completed['retry_failure_reason'], 'call ended');
    expect(completed['leave_initiator'], 'remote_event');
    expect(completed['leave_reason'], 'call.ended');
  });

  test(
    'abort completes a stage with the details it began with',
    () async {
      reporter.registerCall(cid);
      final stageId = reporter.beginStage(
        cid,
        ClientEventStage.peerConnectionConnect,
        details: const ClientEventDetails(
          peerConnectionRole: ClientEventPeerConnectionRole.subscribe,
          sfuId: 'sfu-1',
        ),
      );
      reporter.abort(
        cid,
        const ClientEventFailure(
          ClientEventStandardCode.clientAborted,
          'left',
          leaveInitiator: LeaveInitiator.app,
          leaveReason: 'left',
        ),
      );
      await flush();

      final completed = captured.firstWhere(
        (e) => e['event_type'] == 'completed',
      );
      expect(completed['stage_id'], stageId);
      // The backend rejects a PeerConnectionConnect without it.
      expect(completed['peer_connection'], 'subscribe');
      expect(completed['sfu_id'], 'sfu-1');
    },
  );

  test('a late completion of an aborted stage sends nothing quietly', () async {
    final logger = installRecordingLogger();
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(
      cid,
      ClientEventStage.peerConnectionConnect,
      details: const ClientEventDetails(
        peerConnectionRole: ClientEventPeerConnectionRole.publish,
      ),
    );
    reporter
      ..unregisterCall(cid)
      ..completeStage(stageId, outcome: ClientEventOutcome.success);
    await flush();

    expect(
      captured.where((e) => e['event_type'] == 'completed'),
      hasLength(1),
    );
    expect(logger.warnings, isEmpty);
  });

  test(
    'a stage begun after its call unregistered is dropped quietly',
    () async {
      final logger = installRecordingLogger();
      reporter
        ..registerCall(cid)
        ..unregisterCall(cid);

      final stageId = reporter.beginStage(
        cid,
        ClientEventStage.peerConnectionConnect,
      );
      reporter.reportEvent(cid, ClientEventStage.joinInitiated);
      await flush();

      expect(stageId, isEmpty);
      expect(captured, isEmpty);
      expect(logger.warnings, isEmpty);
    },
  );

  test('a stage begun for a call never registered is warned about', () async {
    final logger = installRecordingLogger();

    reporter.beginStage(cid, ClientEventStage.peerConnectionConnect);

    expect(logger.warnings.single, contains('cid not registered'));
  });

  test('a failure without a leave sends no leave fields', () async {
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(cid, ClientEventStage.wsJoin);
    reporter.failStage(
      stageId,
      failure: const ClientEventFailure.requestTimeout(),
    );
    await flush();

    final completed = captured.firstWhere(
      (e) => e['event_type'] == 'completed',
    );
    expect(completed.containsKey('leave_initiator'), isFalse);
    expect(completed.containsKey('leave_reason'), isFalse);
  });

  test('the leave reason is cut to 200 characters', () async {
    reporter.registerCall(cid);
    reporter.beginStage(cid, ClientEventStage.wsJoin);
    // An emoji is two UTF-16 code units, so a cut by code unit would differ.
    reporter.abort(
      cid,
      ClientEventFailure(
        ClientEventStandardCode.clientAborted,
        'left',
        leaveInitiator: LeaveInitiator.user,
        leaveReason: '😀' * 250,
      ),
    );
    await flush();

    final completed = captured.firstWhere(
      (e) => e['event_type'] == 'completed',
    );
    expect(completed['leave_reason'], '😀' * 200);
  });

  test('unregistering a call aborts what is in flight as unknown', () async {
    reporter.registerCall(cid);
    reporter.beginStage(cid, ClientEventStage.wsJoin);
    reporter.unregisterCall(cid);
    await flush();

    final completed = captured.firstWhere(
      (e) => e['event_type'] == 'completed',
    );
    expect(completed['retry_failure_code'], 'CLIENT_ABORTED');
    expect(completed['retry_failure_reason'], 'Aborted: call unregistered');
    expect(completed['leave_initiator'], 'unknown');
    expect(completed['leave_reason'], 'call.unregistered');
  });

  test('the retry failure reason is cut to 2000 characters', () async {
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(cid, ClientEventStage.wsJoin);
    reporter.failStage(
      stageId,
      failure: ClientEventFailure(
        ClientEventStandardCode.clientAborted,
        'x' * 2500,
      ),
    );
    await flush();

    final completed = captured.firstWhere(
      (e) => e['event_type'] == 'completed',
    );
    expect(completed['retry_failure_reason'], 'x' * 2000);
  });

  test('newJoinAttempt mints a fresh id and updates join_reason', () async {
    reporter
      ..registerCall(cid)
      ..reportEvent(cid, ClientEventStage.joinInitiated);
    await flush();
    final firstId = captured.last['join_attempt_id'];
    expect(captured.last['join_reason'], 'first-attempt');

    reporter.reportJoinAttempt(cid, reason: JoinReason.migration);
    await flush();
    final secondId = captured.last['join_attempt_id'];

    expect(secondId, isNot(firstId));
    expect(captured.last['join_reason'], 'migration');
    expect(captured.last['stage'], 'JoinInitiated');
  });

  test(
    'reportJoinAttempt with networkAvailable reuses join_attempt_id',
    () async {
      reporter
        ..registerCall(cid)
        ..reportEvent(cid, ClientEventStage.joinInitiated);
      await flush();
      final firstId = captured.last['join_attempt_id'];

      reporter.reportJoinAttempt(cid, reason: JoinReason.networkAvailable);
      await flush();

      expect(captured.last['join_attempt_id'], firstId);
      expect(captured.last['join_reason'], 'network-available');
      expect(captured.last['stage'], 'JoinInitiated');
    },
  );

  test(
    'setCallSessionId + setCoordinatorConnectId stamp later events',
    () async {
      reporter
        ..setCoordinatorConnectId('coord-1')
        ..registerCall(cid)
        ..setCallSessionId(cid, 'session-xyz')
        ..reportEvent(cid, ClientEventStage.joinInitiated);
      await flush();

      final event = captured.single;
      expect(event['coordinator_connect_id'], 'coord-1');
      expect(event['call_session_id'], 'session-xyz');
    },
  );

  test(
    'connection-scoped stage carries coordinator_connect_id, no join id',
    () async {
      // No registerCall — CoordinatorWS is connection-scoped, not call-scoped.
      final stageId = reporter.beginConnectionStage(
        ClientEventStage.coordinatorWs,
        connectId: 'connect-abc',
      );
      reporter.completeStage(stageId, outcome: ClientEventOutcome.success);
      await flush();

      expect(captured, hasLength(2));
      final initiated = captured[0];
      expect(initiated['stage'], 'CoordinatorWS');
      expect(initiated['coordinator_connect_id'], 'connect-abc');
      expect(initiated['stage_id'], stageId);
      expect(initiated.containsKey('join_attempt_id'), isFalse);
      expect(initiated.containsKey('call_cid'), isFalse);

      expect(captured[1]['event_type'], 'completed');
      expect(captured[1]['outcome'], 'success');
      expect(captured[1]['coordinator_connect_id'], 'connect-abc');
    },
  );

  test('completion re-sends the join_attempt_id captured at begin', () async {
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(cid, ClientEventStage.coordinatorJoin);
    // A rejoin mints a new attempt id AFTER this stage began.
    reporter.newJoinAttempt(cid, reason: JoinReason.fullRejoin);
    reporter.completeStage(stageId, outcome: ClientEventOutcome.success);
    await flush();

    expect(captured, hasLength(2));
    expect(
      captured[1]['join_attempt_id'],
      captured[0]['join_attempt_id'],
      reason: 'completion must reuse the begin-time attempt id',
    );
  });

  test('completion picks up call_session_id set after begin', () async {
    // Reproduces the CoordinatorJoin case: session id is only known after the
    // stage's initiated event, but the backend requires it on the success.
    reporter.registerCall(cid);
    final stageId = reporter.beginStage(cid, ClientEventStage.coordinatorJoin);
    reporter.setCallSessionId(cid, 'session-late');
    reporter.completeStage(stageId, outcome: ClientEventOutcome.success);
    await flush();

    expect(captured, hasLength(2));
    // initiated fired before the session id was known.
    expect(captured[0].containsKey('call_session_id'), isFalse);
    // completion must carry it.
    expect(captured[1]['call_session_id'], 'session-late');
  });

  test('stages before registerCall are ignored', () async {
    final stageId = reporter.beginStage(cid, ClientEventStage.coordinatorWs);
    await flush();

    expect(stageId, isEmpty);
    expect(captured, isEmpty);
  });

  test(
    'failStageWithError classifies offline vs server errors',
    () async {
      reporter.registerCall(cid);

      String failWith(ClientEventStage stage, Object error) {
        final id = reporter.beginStage(cid, stage);
        reporter.failStageWithError(id, error);
        return id;
      }

      // A Dio connection error (no response) → offline.
      final offlineStage = failWith(
        ClientEventStage.coordinatorJoin,
        DioException(
          requestOptions: RequestOptions(path: '/'),
          type: DioExceptionType.connectionError,
        ),
      );
      // A Dio error carrying a response (server answered) → server error.
      final serverStage = failWith(
        ClientEventStage.wsJoin,
        DioException(
          requestOptions: RequestOptions(path: '/'),
          response: Response(
            requestOptions: RequestOptions(path: '/'),
            statusCode: 500,
          ),
        ),
      );
      // Message-based offline detection for non-Dio errors.
      final lookupStage = failWith(
        ClientEventStage.peerConnectionConnect,
        Exception('Failed host lookup: video.stream-io-api.com'),
      );
      await flush();

      String codeFor(String stageId) =>
          captured.firstWhere(
                (e) =>
                    e['stage_id'] == stageId && e['event_type'] == 'completed',
              )['retry_failure_code']
              as String;

      expect(codeFor(offlineStage), 'NETWORK_OFFLINE');
      expect(codeFor(serverStage), 'SERVER_ERROR');
      expect(codeFor(lookupStage), 'NETWORK_OFFLINE');
    },
  );

  test('injected clock + id generator make output deterministic', () async {
    final ids = <String>['id-1', 'id-2', 'id-3'];
    var clockMs = 1000;
    final reporter = ClientEventReporter(
      transport: testTransport(captured),
      resolveUserId: () => 'user-1',
      generateId: () => ids.removeAt(0),
      now: () => DateTime.fromMillisecondsSinceEpoch(clockMs, isUtc: true),
    );

    reporter.registerCall(cid); // consumes id-1 for join_attempt_id
    final stageId = reporter.beginStage(cid, ClientEventStage.coordinatorJoin);
    clockMs = 1500; // 500ms elapsed
    reporter.completeStage(stageId, outcome: ClientEventOutcome.success);
    await flush();

    expect(stageId, 'id-2');
    expect(captured[0]['join_attempt_id'], 'id-1');
    expect(captured[1]['elapsed_time'], 500);
  });

  test('no-op reporter emits nothing', () async {
    const noop = ClientEventReporter.noOp();
    expect(noop.beginStage(cid, ClientEventStage.wsJoin), isEmpty);
    noop
      ..registerCall(cid)
      ..reportEvent(cid, ClientEventStage.joinInitiated)
      ..abort(
        cid,
        const ClientEventFailure(
          ClientEventStandardCode.clientAborted,
          'Aborted',
        ),
      );
    await flush();

    expect(captured, isEmpty);
  });
}
