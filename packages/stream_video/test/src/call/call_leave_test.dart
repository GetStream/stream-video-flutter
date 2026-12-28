import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/src/state_emitter.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  group('Call.leave()', () {
    late BehaviorSubject<InternetStatus> internetStatusController;
    late MockCoordinatorClient coordinatorClient;
    late MockCallSession callSession;
    late MockStreamVideo mockStreamVideo;

    setUp(() {
      internetStatusController = BehaviorSubject<InternetStatus>.seeded(
        InternetStatus.connected,
      );
      coordinatorClient = setupMockCoordinatorClient();
      callSession = setupMockCallSession();
      mockStreamVideo = setupMockStreamVideo();
    });

    tearDown(() async {
      await internetStatusController.close();
    });

    test(
      'should complete successfully and update state to disconnected',
      () async {
        // Arrange
        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(
            callSession: callSession,
          ),
          streamVideo: mockStreamVideo,
        );

        // Join the call first
        final joinResult = await call.join();
        expect(joinResult.isSuccess, isTrue);

        // Verify initial state
        expect(call.state.value.status, isA<CallStatusActive>());

        // Act
        final leaveResult = await call.leave();

        // Assert
        expect(leaveResult, isA<Result<None>>());
        expect(leaveResult.isSuccess, isTrue);
        expect(call.state.value.status.isDisconnected, isTrue);

        // Verify cleanup was called at least once
        verify(
          () => mockStreamVideo.state.removeActiveCall(call),
        ).called(greaterThan(0));
      },
    );

    test(
      'should be idempotent - calling leave multiple times succeeds',
      () async {
        // Arrange
        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(
            callSession: callSession,
          ),
          streamVideo: mockStreamVideo,
        );

        await call.join();

        // Act - call leave multiple times
        final result1 = await call.leave();
        final result2 = await call.leave();
        final result3 = await call.leave();

        // Assert - all should succeed
        expect(result1.isSuccess, isTrue);
        expect(result2.isSuccess, isTrue);
        expect(result3.isSuccess, isTrue);

        // Cleanup should be called (subsequent calls should be no-ops)
        verify(
          () => mockStreamVideo.state.removeActiveCall(call),
        ).called(greaterThan(0));
      },
    );

    test(
      'a concurrent leave waits for the in-flight cleanup to finish',
      () async {
        final disposeGate = Completer<void>();
        when(callSession.dispose).thenAnswer((_) => disposeGate.future);

        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(
            callSession: callSession,
          ),
          streamVideo: mockStreamVideo,
        );

        await call.join();

        var firstDone = false;
        var secondDone = false;
        var thirdDone = false;
        final first = call.leave().whenComplete(() => firstDone = true);
        await pumpEventQueue();
        final second = call.leave().whenComplete(() => secondDone = true);
        await pumpEventQueue();
        final third = call.leave().whenComplete(() => thirdDone = true);
        await pumpEventQueue();

        // The first leave is blocked in session dispose; nobody may return.
        expect(firstDone, isFalse);
        expect(secondDone, isFalse);
        expect(thirdDone, isFalse);
        expect(call.state.value.status.isDisconnected, isFalse);

        disposeGate.complete();
        final results = await Future.wait([first, second, third]);

        expect(results.every((r) => r.isSuccess), isTrue);
        expect(call.state.value.status.isDisconnected, isTrue);
        // Only the first leave ran the cleanup.
        verify(callSession.dispose).called(1);
      },
    );

    test('a leave during end waits for the end cleanup to finish', () async {
      final disposeGate = Completer<void>();
      when(callSession.dispose).thenAnswer((_) => disposeGate.future);
      final permissionsManager = MockPermissionsManager();
      when(
        permissionsManager.endCall,
      ).thenAnswer((_) async => const Result.success(none));

      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(
          callSession: callSession,
        ),
        streamVideo: mockStreamVideo,
        permissionManager: permissionsManager,
      );

      await call.join();

      final end = call.end();
      await pumpEventQueue();
      var leaveDone = false;
      final leave = call.leave().whenComplete(() => leaveDone = true);
      await pumpEventQueue();

      expect(leaveDone, isFalse);

      disposeGate.complete();
      await end;
      expect((await leave).isSuccess, isTrue);
      verify(callSession.dispose).called(1);
    });

    test('an end during leave waits and skips the server request', () async {
      final disposeGate = Completer<void>();
      when(callSession.dispose).thenAnswer((_) => disposeGate.future);
      final permissionsManager = MockPermissionsManager();
      when(
        permissionsManager.endCall,
      ).thenAnswer((_) async => const Result.success(none));

      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(
          callSession: callSession,
        ),
        streamVideo: mockStreamVideo,
        permissionManager: permissionsManager,
      );

      await call.join();

      final leave = call.leave();
      await pumpEventQueue();
      var endDone = false;
      final end = call.end().whenComplete(() => endDone = true);
      await pumpEventQueue();

      expect(endDone, isFalse);

      disposeGate.complete();
      await leave;
      expect((await end).isSuccess, isTrue);
      verifyNever(permissionsManager.endCall);
      verify(callSession.dispose).called(1);
    });

    test('a join whose session starts after the leave stays disconnected and '
        'closes the session', () async {
      final startGate = Completer<void>();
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
      ).thenAnswer((_) async {
        await startGate.future;
        return Result.success((
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ));
      });
      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(callSession: callSession),
        streamVideo: mockStreamVideo,
      );
      final statuses = <CallStatus>[];
      final subscription = call.state.listen((s) => statuses.add(s.status));
      addTearDown(subscription.cancel);

      final join = call.join();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await call.leave();
      clearInteractions(callSession);
      startGate.complete();

      expect((await join).isFailure, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(statuses.whereType<CallStatusConnected>(), isEmpty);
      verify(() => callSession.dispose()).called(1);
    });

    test(
      'a session created after the leave is closed and never started',
      () async {
        final createGate = Completer<void>();
        final sessionFactory = setupMockSessionFactory(
          callSession: callSession,
        );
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
            clientPublishOptions: any(named: 'clientPublishOptions'),
            streamVideo: any(named: 'streamVideo'),
            leftoverTraceRecords: any(named: 'leftoverTraceRecords'),
            pcFactory: any(named: 'pcFactory'),
            e2eeManager: any(named: 'e2eeManager'),
          ),
        ).thenAnswer((_) async {
          await createGate.future;
          return callSession;
        });
        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: sessionFactory,
          streamVideo: mockStreamVideo,
        );

        final join = call.join();
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await call.leave();
        createGate.complete();
        await join;
        await Future<void>.delayed(const Duration(milliseconds: 50));

        verify(() => callSession.dispose()).called(1);
        verifyNever(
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
        );
        expect(call.state.value.status, isA<CallStatusDisconnected>());
      },
    );

    test('a fast reconnect that succeeds after the leave stays disconnected '
        'and closes the session', () async {
      final reconnectGate = Completer<void>();
      when(
        () => callSession.fastReconnect(
          reconnectDetails: any(named: 'reconnectDetails'),
          capabilities: any(named: 'capabilities'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
        ),
      ).thenAnswer((_) async {
        await reconnectGate.future;
        return Result.success((
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ));
      });
      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(callSession: callSession),
        streamVideo: mockStreamVideo,
      );
      await call.join();
      internetStatusController
        ..add(InternetStatus.disconnected)
        ..add(InternetStatus.connected);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(call.state.value.status, isA<CallStatusReconnecting>());

      await call.leave();
      clearInteractions(callSession);
      reconnectGate.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(call.state.value.status, isA<CallStatusDisconnected>());
      verify(() => callSession.dispose()).called(1);
    });

    test('should return success when already disconnected', () async {
      // Arrange - join and then leave to get into disconnected state
      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(
          callSession: callSession,
        ),
        streamVideo: mockStreamVideo,
      );

      await call.join();
      await call.leave();

      // Verify call is disconnected
      expect(call.state.value.status.isDisconnected, isTrue);

      // Act - call leave again on disconnected call
      final result = await call.leave();

      // Assert - should succeed without doing anything
      expect(result.isSuccess, isTrue);

      // State should remain disconnected
      expect(call.state.value.status.isDisconnected, isTrue);
    });

    test('should handle session disposal errors gracefully', () async {
      // Arrange - mock session.dispose() to return a failing future
      final failingCallSession = setupMockCallSession();
      when(failingCallSession.dispose).thenAnswer(
        (_) => Future.error(Exception('Session disposal failed')),
      );

      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(
          callSession: failingCallSession,
        ),
        streamVideo: mockStreamVideo,
      );

      await call.join();

      // Act - leave should not throw even if disposal fails
      final result = await call.leave();

      // Assert - should still succeed (fire-and-forget disposal)
      expect(result.isSuccess, isTrue);
      expect(call.state.value.status.isDisconnected, isTrue);
    });

    test('should clean up outgoing call if it matches', () async {
      // Arrange - create custom client state with exposed emitters
      final outgoingCallEmitter = MutableStateEmitterImpl<Call?>(null);
      final mockClientState = setupMockClientState();
      when(() => mockClientState.outgoingCall).thenReturn(outgoingCallEmitter);
      when(
        () => mockClientState.setOutgoingCall(any()),
      ).thenAnswer((_) async {});

      final customStreamVideo = setupMockStreamVideo(
        clientState: mockClientState,
      );

      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(
          callSession: callSession,
        ),
        streamVideo: customStreamVideo,
      );

      await call.join();

      // Set as outgoing call directly on the emitter
      outgoingCallEmitter.value = call;

      // Act
      await call.leave();

      // Assert - setOutgoingCall(null) should be called
      verify(() => mockClientState.setOutgoingCall(null)).called(1);
    });

    test('should accept disconnect reason parameter', () async {
      // Arrange
      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(
          callSession: callSession,
        ),
        streamVideo: mockStreamVideo,
      );

      await call.join();

      // Act
      final customReason = DisconnectReasonReplaced();
      final result = await call.leave(reason: customReason);

      // Assert
      expect(result.isSuccess, isTrue);
      expect(call.state.value.status.isDisconnected, isTrue);
    });

    test('should handle leave during reconnection', () async {
      // Arrange
      final call = createTestCall(
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatusController,
        ),
        coordinatorClient: coordinatorClient,
        sessionFactory: setupMockSessionFactory(
          callSession: callSession,
        ),
        streamVideo: mockStreamVideo,
      );

      await call.join();

      // Simulate network disconnection
      internetStatusController.add(InternetStatus.disconnected);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Act - leave during reconnection
      final result = await call.leave();

      // Assert
      expect(result.isSuccess, isTrue);
      expect(call.state.value.status.isDisconnected, isTrue);
    });
  });
}
