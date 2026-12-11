// ignore_for_file: avoid_redundant_argument_values

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/src/call/session/call_session.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/src/telemetry/client_event.dart';
import 'package:stream_video/src/telemetry/client_event_reporter.dart';
import 'package:stream_video/src/telemetry/client_event_types.dart';
import 'package:stream_video/src/webrtc/peer_connection.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';
import 'fixtures/data.dart';

class _MockPeerConnection extends Mock implements StreamPeerConnection {
  @override
  Future<void> dispose() {
    return Future.value();
  }
}

/// Reporter that throws from [reportJoinAttempt], simulating an unexpected
/// error raised inside the reconnect loop *before* the strategy is dispatched.
/// Every other member delegates to the no-op reporter.
class _ThrowingJoinAttemptReporter implements ClientEventReporter {
  static const _delegate = ClientEventReporter.noOp();

  int joinAttempts = 0;

  @override
  void reportJoinAttempt(StreamCallCid cid, {required JoinReason reason}) {
    joinAttempts++;
    throw Exception('simulated unexpected telemetry failure');
  }

  @override
  void registerCall(StreamCallCid cid) => _delegate.registerCall(cid);

  @override
  void unregisterCall(StreamCallCid cid) => _delegate.unregisterCall(cid);

  @override
  void newJoinAttempt(StreamCallCid cid, {required JoinReason reason}) =>
      _delegate.newJoinAttempt(cid, reason: reason);

  @override
  void setCallSessionId(StreamCallCid cid, String callSessionId) =>
      _delegate.setCallSessionId(cid, callSessionId);

  @override
  void setCoordinatorConnectId(String? connectId) =>
      _delegate.setCoordinatorConnectId(connectId);

  @override
  String beginStage(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventDetails details = const ClientEventDetails(),
  }) => _delegate.beginStage(cid, stage, details: details);

  @override
  String beginConnectionStage(
    ClientEventStage stage, {
    required String connectId,
    ClientEventDetails details = const ClientEventDetails(),
  }) => _delegate.beginConnectionStage(
    stage,
    connectId: connectId,
    details: details,
  );

  @override
  void completeStage(
    String stageId, {
    required ClientEventOutcome outcome,
    int retryCount = 0,
    ClientEventFailure? failure,
    ClientEventDetails details = const ClientEventDetails(),
  }) => _delegate.completeStage(
    stageId,
    outcome: outcome,
    retryCount: retryCount,
    failure: failure,
    details: details,
  );

  @override
  void failStage(
    String stageId, {
    required ClientEventFailure failure,
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  }) => _delegate.failStage(
    stageId,
    failure: failure,
    retryCount: retryCount,
    details: details,
  );

  @override
  void failStageWithError(
    String stageId,
    Object? error, {
    int retryCount = 0,
    ClientEventDetails details = const ClientEventDetails(),
  }) => _delegate.failStageWithError(
    stageId,
    error,
    retryCount: retryCount,
    details: details,
  );

  @override
  void reportEvent(
    StreamCallCid cid,
    ClientEventStage stage, {
    ClientEventType type = ClientEventType.initiated,
    ClientEventDetails details = const ClientEventDetails(),
  }) => _delegate.reportEvent(cid, stage, type: type, details: details);

  @override
  void abort(StreamCallCid cid, ClientEventFailure failure) =>
      _delegate.abort(cid, failure);

  @override
  void dispose() => _delegate.dispose();
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  group('Call reconnect network stability window', () {
    late BehaviorSubject<InternetStatus> internetStatusController;
    late MockCoordinatorClient coordinatorClient;
    late MockCallSession callSession;
    late MockSessionFactory sessionFactory;
    late _MockPeerConnection mockPc;
    OnReconnectionNeeded? capturedCallback;

    setUp(() {
      internetStatusController = BehaviorSubject<InternetStatus>.seeded(
        InternetStatus.connected,
      );
      coordinatorClient = setupMockCoordinatorClient();
      callSession = setupMockCallSession();
      capturedCallback = null;

      // Build a session factory mock that captures the
      // [onReconnectionNeeded] callback supplied by Call so tests can
      // trigger reconnect with any strategy directly.
      sessionFactory = MockSessionFactory();
      when(() => sessionFactory.sdpEditor).thenReturn(MockSdpEditor());
      when(
        () => sessionFactory.makeCallSession(
          onSuspendedAudioTrackRecorded: any(
            named: 'onSuspendedAudioTrackRecorded',
          ),
          sessionId: any(named: 'sessionId'),
          sessionSeq: any(named: 'sessionSeq'),
          credentials: any(named: 'credentials'),
          stateManager: any(named: 'stateManager'),
          dynascaleManager: any(named: 'dynascaleManager'),
          networkMonitor: any(named: 'networkMonitor'),
          statsOptions: any(named: 'statsOptions'),
          onReconnectionNeeded: any(named: 'onReconnectionNeeded'),
          onIceConnected: any(named: 'onIceConnected'),
          clientPublishOptions: any(named: 'clientPublishOptions'),
          host: any(named: 'host'),
          leftoverTraceRecords: any(named: 'leftoverTraceRecords'),
          pcFactory: any(named: 'pcFactory'),
        ),
      ).thenAnswer((invocation) {
        capturedCallback =
            invocation.namedArguments[const Symbol('onReconnectionNeeded')]
                as OnReconnectionNeeded;
        return Future.value(callSession);
      });

      mockPc = _MockPeerConnection();
      when(() => mockPc.type).thenReturn(StreamPeerType.publisher);
      when(() => mockPc.isConnected()).thenReturn(false);
    });

    tearDown(() async {
      await internetStatusController.close();
    });

    Call buildCall({
      CallStateNotifier? stateManager,
      CallHost? streamVideo,
      RetryPolicy? retryPolicy,
    }) {
      return createTestCall(
        stateManager: stateManager,
        streamVideo: streamVideo,
        retryPolicy: retryPolicy,
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: sessionFactory,
      );
    }

    test(
      'fast reconnect proceeds without waiting the 3s stability window',
      () async {
        final call = buildCall();

        final joinResult = await call.join();
        expect(joinResult.isSuccess, isTrue);

        // Toggle network to trigger fast reconnect via _observeReconnectEvents.
        final stopwatch = Stopwatch()..start();
        internetStatusController.add(InternetStatus.disconnected);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        internetStatusController.add(InternetStatus.connected);

        // fastReconnect must be invoked well before the 3s stability window
        // that the rejoin/migrate path applies. Allow generous slack for
        // scheduler jitter in CI but stay safely under 3s.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        stopwatch.stop();

        verify(
          () => callSession.fastReconnect(
            reconnectDetails: any(named: 'reconnectDetails'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        expect(
          stopwatch.elapsed,
          lessThan(const Duration(seconds: 3)),
          reason: 'fast strategy must not apply the 3s stability window',
        );
      },
    );

    test(
      'rejoin reconnect does not proceed before the stability window elapses',
      () async {
        final call = buildCall();

        await call.join();
        expect(capturedCallback, isNotNull);

        // Initial join issues exactly one joinCall; the rejoin path will
        // issue a second one — but only after the stability window expires.
        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        // Trigger a rejoin while the network is still reported as
        // connected. The reconnect path must wait the stability window
        // before re-issuing joinCall.
        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.connectionFailed,
        );

        await Future<void>.delayed(const Duration(milliseconds: 500));

        verifyNever(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        );
      },
    );

    test(
      'rejoin reconnect proceeds once the network stays connected for the '
      'stability window',
      () async {
        final call = buildCall();

        await call.join();
        expect(capturedCallback, isNotNull);

        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.connectionFailed,
        );

        // Wait past the 3s stability window with the network steady.
        await Future<void>.delayed(const Duration(milliseconds: 3500));

        // Initial join + rejoin = 2 joinCall invocations.
        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: null,
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(2);
      },
      timeout: const Timeout(Duration(seconds: 10)),
    );

    test(
      'rejoin reconnect restarts the wait when network drops inside the '
      'stability window',
      () async {
        final call = buildCall();

        await call.join();
        expect(capturedCallback, isNotNull);

        // Consume the initial joinCall so subsequent verifications only
        // observe rejoin-driven calls.
        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.connectionFailed,
        );

        // Halfway through the first stability window, drop the network so
        // the wait must restart from scratch.
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        internetStatusController.add(InternetStatus.disconnected);

        // The rejoin must not have proceeded yet — the first window was
        // interrupted by the drop above.
        verifyNever(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        );

        // Restore connectivity and give the wait a full clean window.
        await Future<void>.delayed(const Duration(milliseconds: 100));
        internetStatusController.add(InternetStatus.connected);
        await Future<void>.delayed(const Duration(milliseconds: 3500));

        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: null,
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);
      },
      timeout: const Timeout(Duration(seconds: 15)),
    );

    test(
      'rejoin reconnect gives up when network flicker exhausts the total '
      'availability budget',
      () async {
        final customStateManager = CallStateNotifier(
          CallState(
            preferences: DefaultCallPreferences(
              networkAvailabilityTimeout: const Duration(milliseconds: 1500),
            ),
            currentUserId: SampleCallData.defaultUserInfo.id,
            callCid: SampleCallData.defaultCid,
          ),
        );

        final call = buildCall(stateManager: customStateManager);

        await call.join();
        expect(capturedCallback, isNotNull);

        // Consume the initial joinCall before triggering rejoin so we can
        // assert that no further joinCall is issued.
        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.connectionFailed,
        );

        // Let the initial connectivity check pass, then drop the network
        // inside the stability window so the wait loop iterates with a
        // shrunken remaining budget. Because the network never returns,
        // the bounded networkFuture times out and the reconnect fails.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        internetStatusController.add(InternetStatus.disconnected);

        // 1500ms budget total → ~1000ms remaining after the drop above.
        // Wait long enough for the bounded wait to time out and the
        // reconnect-failed state to be published.
        await Future<void>.delayed(const Duration(milliseconds: 1500));

        verifyNever(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        );

        // Once budget is exhausted the reconnect path publishes
        // [CallStatusReconnectionFailed], which the Call observer then
        // converts into a disconnected status with the matching reason.
        final status = call.state.value.status;
        expect(
          status is CallStatusReconnectionFailed ||
              (status is CallStatusDisconnected &&
                  status.reason is DisconnectReasonReconnectionFailed),
          isTrue,
          reason: 'expected reconnect to give up, got status: $status',
        );

        customStateManager.dispose();
      },
      timeout: const Timeout(Duration(seconds: 10)),
    );

    test(
      'migrate reconnect also waits for the stability window',
      () async {
        final call = buildCall();

        await call.join();
        expect(capturedCallback, isNotNull);

        // Consume the initial joinCall before triggering migrate.
        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.migrate,
          ReconnectionNeededReason.connectionFailed,
        );

        // Within the stability window, no extra joinCall should be issued.
        await Future<void>.delayed(const Duration(milliseconds: 500));

        verifyNever(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        );
      },
    );

    test(
      'rejoin hint received while a reconnect attempt runs is not dropped',
      () async {
        // Override start() to return a long fastReconnectDeadline so
        // mustPerformRejoin stays false — this isolates the held rejoin
        // request as the sole driver of escalation.
        when(
          () => callSession.start(
            reconnectDetails: any(named: 'reconnectDetails'),
            onRtcManagerCreatedCallback: any(
              named: 'onRtcManagerCreatedCallback',
            ),
            isAnonymousUser: any(named: 'isAnonymousUser'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
            clientEventRetryCount: any(named: 'clientEventRetryCount'),
          ),
        ).thenAnswer(
          (_) => Future.value(
            Result.success((
              callState: createTestSfuCallState(),
              fastReconnectDeadline: const Duration(minutes: 5),
            )),
          ),
        );

        // fastReconnect hangs until we release the gate.
        final fastReconnectGate = Completer<void>();
        when(
          () => callSession.fastReconnect(
            reconnectDetails: any(named: 'reconnectDetails'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).thenAnswer((_) async {
          await fastReconnectGate.future;
          return failureWithError('simulated fast reconnect failure');
        });

        final call = buildCall();
        await call.join();

        // Consume the initial joinCall.
        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        // Start a fast reconnect — the attempt hangs waiting for
        // fastReconnectGate.
        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.fast,
          ReconnectionNeededReason.connectionFailed,
        );
        // Wait long enough for the attempt to start.
        await Future<void>.delayed(const Duration(milliseconds: 50));

        // Signal a rejoin hint while the attempt runs. The call must hold it
        // for the reconnect rather than discard it.
        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.connectionFailed,
        );

        // Release the gate: fast reconnect fails. The loop takes the held
        // rejoin → shouldRejoin=true → strategy switches to rejoin → awaits
        // 3s stability window → issues a second joinCall.
        fastReconnectGate.complete();

        // 3 s stability window + margin.
        await Future<void>.delayed(const Duration(milliseconds: 3500));

        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);
      },
      timeout: const Timeout(Duration(seconds: 10)),
    );

    test(
      'fast reconnect escalates to rejoin after three consecutive failures',
      () async {
        // A long fastReconnectDeadline keeps mustPerformRejoin false so only
        // fastReconnectAttemptsCount >= 2 drives the escalation to rejoin.
        when(
          () => callSession.start(
            reconnectDetails: any(named: 'reconnectDetails'),
            onRtcManagerCreatedCallback: any(
              named: 'onRtcManagerCreatedCallback',
            ),
            isAnonymousUser: any(named: 'isAnonymousUser'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
            clientEventRetryCount: any(named: 'clientEventRetryCount'),
          ),
        ).thenAnswer(
          (_) => Future.value(
            Result.success((
              callState: createTestSfuCallState(),
              fastReconnectDeadline: const Duration(minutes: 5),
            )),
          ),
        );

        var fastReconnectCallCount = 0;
        when(
          () => callSession.fastReconnect(
            reconnectDetails: any(named: 'reconnectDetails'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).thenAnswer((_) async {
          fastReconnectCallCount++;
          return failureWithError('simulated fast reconnect failure');
        });

        final call = buildCall();
        await call.join();

        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        // Trigger the reconnect loop. Fast reconnect fails 3 times before
        // fastReconnectAttemptsCount >= 2 causes escalation to rejoin.
        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.fast,
          ReconnectionNeededReason.connectionFailed,
        );

        // 3 fast-reconnect failures (near-instant with zero backoff) +
        // 3 s stability window for the subsequent rejoin + margin.
        await Future<void>.delayed(const Duration(milliseconds: 3500));

        expect(
          fastReconnectCallCount,
          3,
          reason:
              'should attempt fast reconnect exactly 3 times before escalating',
        );

        // After escalation the rejoin path issues a second joinCall.
        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);
      },
      timeout: const Timeout(Duration(seconds: 10)),
    );

    test(
      'a fast reconnect the SFU answers with reconnected: false escalates '
      'straight to rejoin',
      () async {
        // A long deadline and a single failure keep the deadline and the
        // attempt cap out of it: only the answer itself can drive the rejoin.
        when(
          () => callSession.start(
            reconnectDetails: any(named: 'reconnectDetails'),
            onRtcManagerCreatedCallback: any(
              named: 'onRtcManagerCreatedCallback',
            ),
            isAnonymousUser: any(named: 'isAnonymousUser'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
            clientEventRetryCount: any(named: 'clientEventRetryCount'),
          ),
        ).thenAnswer(
          (_) => Future.value(
            Result.success((
              callState: createTestSfuCallState(),
              fastReconnectDeadline: const Duration(minutes: 5),
            )),
          ),
        );

        var fastReconnectCallCount = 0;
        when(
          () => callSession.fastReconnect(
            reconnectDetails: any(named: 'reconnectDetails'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).thenAnswer((_) async {
          fastReconnectCallCount++;
          return const Result.failure(SfuSessionNotResumedException());
        });

        final call = buildCall();
        await call.join();

        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);

        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.fast,
          ReconnectionNeededReason.connectionFailed,
        );

        // One fast attempt + the 3 s stability window of the rejoin + margin.
        await Future<void>.delayed(const Duration(milliseconds: 3500));

        expect(
          fastReconnectCallCount,
          1,
          reason:
              'a second fast attempt would resume the empty participant the '
              'SFU seated in place of the lost session',
        );

        verify(
          () => coordinatorClient.joinCall(
            callCid: any(named: 'callCid'),
            ringing: any(named: 'ringing'),
            create: any(named: 'create'),
            migratingFrom: any(named: 'migratingFrom'),
            migratingFromList: any(named: 'migratingFromList'),
            video: any(named: 'video'),
            membersLimit: any(named: 'membersLimit'),
            e2ee: any(named: 'e2ee'),
            enableHlsPlayback: any(named: 'enableHlsPlayback'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).called(1);
      },
      timeout: const Timeout(Duration(seconds: 10)),
    );

    group('reconnect status', () {
      List<CallStatus> recordStatuses(Call call) {
        final statuses = <CallStatus>[];
        final subscription = call.state
            .map((state) => state.status)
            .distinct()
            .listen(statuses.add);
        addTearDown(subscription.cancel);
        return statuses;
      }

      test('a fast reconnect waits, then joins, then connects', () async {
        final call = buildCall();
        await call.join();
        final statuses = recordStatuses(call);

        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.fast,
          ReconnectionNeededReason.connectionFailed,
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));

        expect(
          statuses,
          containsAllInOrder(<CallStatus>[
            const CallStatusReconnecting(
              attempt: 1,
              isFastReconnectAttempt: true,
              phase: CallReconnectPhase.waiting,
            ),
            const CallStatusReconnecting(
              attempt: 1,
              isFastReconnectAttempt: true,
              phase: CallReconnectPhase.joining,
            ),
            CallStatus.connected(),
          ]),
        );
      });

      test(
        'a reconnect reports offline until the network comes back',
        () async {
          final call = buildCall();
          await call.join();
          final statuses = recordStatuses(call);

          internetStatusController.add(InternetStatus.disconnected);
          await Future<void>.delayed(const Duration(milliseconds: 200));

          expect(call.state.value.status.isOffline, isTrue);
          verifyNever(
            () => callSession.fastReconnect(
              reconnectDetails: any(named: 'reconnectDetails'),
              capabilities: any(named: 'capabilities'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          );

          internetStatusController.add(InternetStatus.connected);
          await Future<void>.delayed(const Duration(milliseconds: 300));

          expect(
            statuses,
            containsAllInOrder(<CallStatus>[
              const CallStatusReconnecting(
                attempt: 1,
                isFastReconnectAttempt: true,
                phase: CallReconnectPhase.offline,
              ),
              const CallStatusReconnecting(
                attempt: 1,
                isFastReconnectAttempt: true,
                phase: CallReconnectPhase.waiting,
              ),
              const CallStatusReconnecting(
                attempt: 1,
                isFastReconnectAttempt: true,
                phase: CallReconnectPhase.joining,
              ),
              CallStatus.connected(),
            ]),
          );
        },
      );

      test(
        'attempts are numbered across an escalation to rejoin',
        () async {
          // A single fast failure the SFU answers with reconnected: false
          // escalates at once, so attempt 2 is the rejoin.
          when(
            () => callSession.fastReconnect(
              reconnectDetails: any(named: 'reconnectDetails'),
              capabilities: any(named: 'capabilities'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => const Result.failure(SfuSessionNotResumedException()),
          );

          final call = buildCall();
          await call.join();
          final statuses = recordStatuses(call);

          capturedCallback!(
            mockPc,
            SfuReconnectionStrategy.fast,
            ReconnectionNeededReason.connectionFailed,
          );

          // One fast attempt + the 3 s stability window of the rejoin + margin.
          await Future<void>.delayed(const Duration(milliseconds: 3500));

          expect(
            statuses,
            containsAllInOrder(<CallStatus>[
              const CallStatusReconnecting(
                attempt: 1,
                isFastReconnectAttempt: true,
                phase: CallReconnectPhase.joining,
              ),
              const CallStatusReconnecting(
                attempt: 2,
                phase: CallReconnectPhase.waiting,
              ),
              const CallStatusReconnecting(
                attempt: 2,
                phase: CallReconnectPhase.joining,
              ),
              CallStatus.connected(),
            ]),
          );
        },
        timeout: const Timeout(Duration(seconds: 10)),
      );
    });

    test(
      'a flapping monitor does not spin the stability window',
      () async {
        final networkMonitor = setupMockInternetConnection(
          statusStream: internetStatusController,
        );

        final call = createTestCall(
          networkMonitor: networkMonitor,
          coordinatorClient: coordinatorClient,
          sessionFactory: sessionFactory,
        );

        await call.join();
        expect(capturedCallback, isNotNull);

        // A rejoin waits for the network to hold steady before it proceeds,
        // and starts that wait over on every drop.
        capturedCallback!(
          mockPc,
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.connectionFailed,
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));

        // A monitor flapping is what an app resume looks like: it decides
        // connectivity by probing, and probes that cannot run read as drops.
        // Each flap fails the window, and without a pause between attempts the
        // loop runs once per emission for as long as the budget lasts.
        final flapping = Timer.periodic(const Duration(milliseconds: 1), (_) {
          internetStatusController
            ..add(InternetStatus.disconnected)
            ..add(InternetStatus.connected);
        });

        await Future<void>.delayed(const Duration(milliseconds: 300));
        flapping.cancel();

        // Two reads of the status stream per attempt. Paced by the check
        // interval, 300ms of flapping allows a couple of dozen attempts;
        // unpaced it is one per emission — hundreds.
        verify(() => networkMonitor.onStatusChange).called(lessThan(100));

        await call.leave();
      },
      timeout: const Timeout(Duration(seconds: 10)),
    );

    test(
      'unexpected error inside the reconnect loop backs off instead of spinning',
      () async {
        // A long fastReconnectDeadline keeps mustPerformRejoin false so the
        // escalation to rejoin is driven purely by the attempt counters.
        when(
          () => callSession.start(
            reconnectDetails: any(named: 'reconnectDetails'),
            onRtcManagerCreatedCallback: any(
              named: 'onRtcManagerCreatedCallback',
            ),
            isAnonymousUser: any(named: 'isAnonymousUser'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
            clientEventRetryCount: any(named: 'clientEventRetryCount'),
          ),
        ).thenAnswer(
          (_) => Future.value(
            Result.success((
              callState: createTestSfuCallState(),
              fastReconnectDeadline: const Duration(minutes: 5),
            )),
          ),
        );

        when(
          () => callSession.fastReconnect(
            reconnectDetails: any(named: 'reconnectDetails'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        ).thenAnswer(
          (_) async => const Result.failure('simulated fast reconnect failure'),
        );

        // `reportJoinAttempt` runs before the strategy is dispatched, so every
        // iteration throws before any per-strategy counter can advance. The
        // `fast` strategy applies no stability window either, so nothing else
        // throttles the loop: without a throw counter feeding the backoff and
        // the escalation it retries `fast` with zero delay forever.
        final reporter = _ThrowingJoinAttemptReporter();
        final streamVideo = setupMockCallHost()
          ..clientEventReporterOverride = reporter;

        final call = buildCall(
          streamVideo: streamVideo,
          // The default mock policy returns Duration.zero for every attempt,
          // which would hide the backoff under test.
          retryPolicy: const RetryPolicy(),
        );
        await call.join();

        // A network-triggered reconnect reports `networkAvailable`, so the
        // throwing telemetry call is reached on the `fast` strategy too.
        internetStatusController.add(InternetStatus.disconnected);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        internetStatusController.add(InternetStatus.connected);

        // Three throws back off by ~200ms, ~400ms and ~600ms and then escalate
        // to rejoin, whose 3s stability window throttles everything after
        // that. Unthrottled, the loop would run thousands of iterations here.
        await Future<void>.delayed(const Duration(seconds: 2));

        expect(
          reporter.joinAttempts,
          greaterThan(0),
          reason: 'the reconnect loop should have reached the throwing call',
        );
        expect(
          reporter.joinAttempts,
          lessThan(10),
          reason: 'repeated unexpected errors must back off, not spin the loop',
        );

        await call.leave();
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );
  });
}
