import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/src/webrtc/peer_connection.dart';
import 'package:stream_video/src/ws/ws.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';

class _MockPeerConnection extends Mock implements StreamPeerConnection {}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  group('while a new session replaces the first', () {
    late MockCallSession first;
    late MockCallSession second;
    late MockCallSession third;
    late CallStateNotifier stateManager;
    late Call call;
    late OnReconnectionNeeded requestReconnect;
    late int sessionsMade;
    late Completer<void> secondMade;
    late Completer<void> secondStarted;
    late bool secondFailsToStart;
    late BehaviorSubject<InternetStatus> internetStatus;
    late Duration backoff;

    final peerConnection = _MockPeerConnection();
    when(() => peerConnection.type).thenReturn(StreamPeerType.publisher);

    setUp(() async {
      backoff = Duration.zero;
      internetStatus = BehaviorSubject<InternetStatus>.seeded(
        InternetStatus.connected,
      );
      addTearDown(internetStatus.close);

      first = setupMockCallSession();
      second = setupMockCallSession();
      third = setupMockCallSession();
      sessionsMade = 0;
      secondMade = Completer<void>();
      secondStarted = Completer<void>();
      secondFailsToStart = false;
      for (final session in [first, second, third]) {
        when(session.waitForMigrationComplete).thenAnswer(
          (_) async => const Result.success(none),
        );
        when(
          () => session.close(StreamWebSocketCloseCode.disposeOldSocket),
        ).thenAnswer((_) async {});
      }
      when(
        () => second.start(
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
        await secondStarted.future;
        if (secondFailsToStart) return Result.error('failed to start');
        return Result.success((
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ));
      });

      final sessionFactory = MockSessionFactory();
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
          clientPublishOptions: any(named: 'clientPublishOptions'),
          streamVideo: any(named: 'streamVideo'),
          leftoverTraceRecords: any(named: 'leftoverTraceRecords'),
          pcFactory: any(named: 'pcFactory'),
          e2eeManager: any(named: 'e2eeManager'),
        ),
      ).thenAnswer((invocation) async {
        requestReconnect =
            invocation.namedArguments[#onReconnectionNeeded]
                as OnReconnectionNeeded;
        final session = [first, second, third][sessionsMade++];
        if (identical(session, second)) await secondMade.future;
        return session;
      });

      stateManager = CallStateNotifier(createTestCallState());
      call = createTestCall(
        stateManager: stateManager,
        retryPolicy: RetryPolicy(backoff: (_, _) => backoff),
        networkMonitor: setupMockInternetConnection(
          statusStream: internetStatus,
        ),
        coordinatorClient: setupMockCoordinatorClient(),
        sessionFactory: sessionFactory,
      );
      expect((await call.join()).isSuccess, isTrue);
    });

    // Reconnects with [strategy] up to the point where the second session is
    // being made, past the 3 s wait for a stable network.
    Future<void> startReplacing(SfuReconnectionStrategy strategy) async {
      requestReconnect(peerConnection, strategy);
      await Future<void>.delayed(const Duration(milliseconds: 3300));
      expect(sessionsMade, 2);
    }

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 50));

    for (final strategy in [
      SfuReconnectionStrategy.rejoin,
      SfuReconnectionStrategy.migrate,
    ]) {
      test('a leave during a ${strategy.name} disposes both before it '
          'returns', () async {
        await startReplacing(strategy);
        secondMade.complete();
        await settle();

        await call.leave();

        verify(first.dispose).called(1);
        verify(second.dispose).called(1);

        secondStarted.complete();
        await settle();
        expect(call.state.value.status, isA<CallStatusDisconnected>());
      });
    }

    for (final strategy in [
      SfuReconnectionStrategy.rejoin,
      SfuReconnectionStrategy.migrate,
    ]) {
      test('a ${strategy.name} that connects on its second attempt disposes '
          'the sessions before it', () async {
        await startReplacing(strategy);
        secondFailsToStart = true;
        secondStarted.complete();
        secondMade.complete();
        await settle();

        expect(sessionsMade, 3);
        expect(call.state.value.status, isA<CallStatusConnected>());
        verify(first.dispose).called(1);
        verify(second.dispose).called(1);
        verifyNever(third.dispose);
      });
    }

    test('a leave during the second attempt disposes every session before it '
        'returns', () async {
      final thirdStarted = Completer<void>();
      when(
        () => third.start(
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
        await thirdStarted.future;
        return Result.error('failed to start');
      });
      await startReplacing(SfuReconnectionStrategy.rejoin);
      secondFailsToStart = true;
      secondStarted.complete();
      secondMade.complete();
      await settle();
      expect(sessionsMade, 3);

      await call.leave();

      verify(first.dispose).called(1);
      verify(second.dispose).called(1);
      verify(third.dispose).called(1);
      thirdStarted.complete();
      await settle();
    });

    test('a call the server ends disposes the new session and stays '
        'disconnected', () async {
      await startReplacing(SfuReconnectionStrategy.rejoin);

      stateManager.lifecycleCallDisconnected(reason: DisconnectReason.ended());
      await settle();
      secondStarted.complete();
      secondMade.complete();
      await settle();

      verify(second.dispose).called(greaterThan(0));
      expect(sessionsMade, 2);
      expect(call.state.value.status, isA<CallStatusDisconnected>());
    });

    test(
      'a leave while the first is disposed never reports connected',
      () async {
        final firstDisposed = Completer<void>();
        when(first.dispose).thenAnswer((_) => firstDisposed.future);
        await startReplacing(SfuReconnectionStrategy.rejoin);
        final statuses = <CallStatus>[];
        final subscription = call.state.listen((s) => statuses.add(s.status));
        addTearDown(subscription.cancel);
        secondStarted.complete();
        secondMade.complete();
        await settle();

        final leave = call.leave();
        await settle();
        firstDisposed.complete();
        await leave;
        await settle();

        expect(statuses.whereType<CallStatusConnected>(), isEmpty);
        expect(call.state.value.status, isA<CallStatusDisconnected>());
      },
    );

    test('a rejoin asked for during the rejoin does not run another', () async {
      await startReplacing(SfuReconnectionStrategy.rejoin);
      requestReconnect(peerConnection, SfuReconnectionStrategy.rejoin);
      secondStarted.complete();
      secondMade.complete();
      await settle();

      // Another rejoin would report reconnecting right away.
      expect(call.state.value.status, isA<CallStatusConnected>());
      expect(sessionsMade, 2);
    });

    test('a failed attempt is disposed once the next one is made, and the '
        'original session only when the call connects', () async {
      final thirdStarted = Completer<void>();
      when(
        () => third.start(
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
        await thirdStarted.future;
        return Result.success((
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ));
      });
      await startReplacing(SfuReconnectionStrategy.migrate);
      secondFailsToStart = true;
      secondStarted.complete();
      secondMade.complete();
      await settle();

      expect(sessionsMade, 3);
      verify(second.dispose).called(1);
      verifyNever(first.dispose);

      thirdStarted.complete();
      await settle();
      expect(call.state.value.status, isA<CallStatusConnected>());
      verify(first.dispose).called(1);
    });

    test('a call the server ends before a retry is not joined again', () async {
      backoff = const Duration(milliseconds: 200);
      await startReplacing(SfuReconnectionStrategy.rejoin);
      secondFailsToStart = true;
      secondStarted.complete();
      secondMade.complete();
      await settle();

      stateManager.lifecycleCallDisconnected(reason: DisconnectReason.ended());
      await Future<void>.delayed(backoff * 2);

      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(sessionsMade, 2);
      verify(first.dispose).called(1);
      verify(second.dispose).called(1);
    });

    test('a call the server ends during the network wait stays disconnected '
        'and can be joined again', () async {
      secondStarted.complete();
      secondMade.complete();
      internetStatus.add(InternetStatus.disconnected);
      requestReconnect(peerConnection, SfuReconnectionStrategy.fast);
      await settle();

      stateManager.lifecycleCallDisconnected(reason: DisconnectReason.ended());
      await settle();
      expect(call.state.value.status, isA<CallStatusDisconnected>());

      // On a new session: a fast reconnect would reuse the disposed one.
      internetStatus.add(InternetStatus.connected);
      expect((await call.join()).isSuccess, isTrue);
      expect(sessionsMade, 2);
    });
  });
}
