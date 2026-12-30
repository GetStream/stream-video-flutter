import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  group('Call reconnect after an outage longer than the fast deadline', () {
    const fastReconnectDeadline = Duration(milliseconds: 500);

    late BehaviorSubject<InternetStatus> internetStatus;
    late MockCoordinatorClient coordinatorClient;
    late MockCallSession callSession;

    setUp(() {
      internetStatus = BehaviorSubject<InternetStatus>.seeded(
        InternetStatus.connected,
      );
      coordinatorClient = setupMockCoordinatorClient();
      callSession = setupMockCallSession();

      // The SFU sends a non-zero deadline in its join response.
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
          Result.success(
            (
              callState: createTestSfuCallState(),
              fastReconnectDeadline: fastReconnectDeadline,
            ),
          ),
        ),
      );
    });

    tearDown(() async {
      await internetStatus.close();
    });

    Call buildCall() {
      return createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatus,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(callSession: callSession),
      );
    }

    Future<Result<CoordinatorJoined>> joinCall() => coordinatorClient.joinCall(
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
    );

    /// Drops the network for [outage], then waits [after] for the reconnect.
    Future<void> dropNetworkFor(
      Duration outage, {
      Duration after = const Duration(milliseconds: 300),
    }) async {
      internetStatus.add(InternetStatus.disconnected);
      await Future<void>.delayed(outage);
      internetStatus.add(InternetStatus.connected);
      await Future<void>.delayed(after);
    }

    test(
      'rejoins without trying a fast reconnect',
      timeout: const Timeout(Duration(seconds: 10)),
      () async {
        final call = buildCall();
        expect((await call.join()).isSuccess, isTrue);
        verify(joinCall).called(1);

        await dropNetworkFor(fastReconnectDeadline * 2);

        // The rejoin first waits 3 s for the network to stay up.
        verifyNever(joinCall);
        await Future<void>.delayed(const Duration(milliseconds: 3200));

        verifyNever(
          () => callSession.fastReconnect(
            reconnectDetails: any(named: 'reconnectDetails'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
          ),
        );
        verify(joinCall).called(1);
        expect(call.state.value.status, isA<CallStatusConnected>());
      },
    );

    test('still tries a fast reconnect within the deadline', () async {
      final call = buildCall();
      expect((await call.join()).isSuccess, isTrue);
      verify(joinCall).called(1);

      await dropNetworkFor(const Duration(milliseconds: 10));

      verify(
        () => callSession.fastReconnect(
          reconnectDetails: any(named: 'reconnectDetails'),
          capabilities: any(named: 'capabilities'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
        ),
      ).called(1);
      verifyNever(joinCall);
      expect(call.state.value.status, isA<CallStatusConnected>());
    });
  });
}
