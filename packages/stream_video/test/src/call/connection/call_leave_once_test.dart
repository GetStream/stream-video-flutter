import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/stream_video.dart';

import '../../logger/impl/test_logger.dart';
import '../fixtures/call_test_helpers.dart';
import '../fixtures/connection_harness.dart';
import '../fixtures/data.dart';

class _MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

/// Pins that a call is left once: a remote end, a reject or a cancelled ring
/// followed by the app's own leave, as when its call screen closes, runs the
/// leave flow and the telemetry unregister only for the first of them.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  final cid = SampleCallData.defaultCid;
  const appLeave = DisconnectReason.left(initiator: LeaveInitiator.app);

  late ConnectionHarness harness;
  late _MockPushNotificationManager manager;

  setUp(() {
    harness = ConnectionHarness();
    manager = _MockPushNotificationManager();
    when(
      () => harness.streamVideo.pushNotificationManager,
    ).thenReturn(manager);
    when(() => manager.onRingEnded(any())).thenAnswer((_) async {});
    when(() => manager.onCallLeft(any())).thenAnswer((_) async {});
  });
  tearDown(() => harness.dispose());

  test('a leave after a remote end runs nothing again', () async {
    final call = harness.buildCall();
    await call.join();

    harness.stateManager.lifecycleCallDisconnected(
      reason: const DisconnectReason.ended(),
    );
    await pumpEventQueue();
    final result = await call.leave(reason: appLeave);

    expect(result.isSuccess, isTrue);
    expect(harness.reporter.aborts, hasLength(1));
    verify(harness.session.dispose).called(1);
    verify(() => manager.onCallLeft(cid.value)).called(1);
    expect(
      call.state.value.status,
      const CallStatusDisconnected(reason: DisconnectReason.ended()),
    );
  });

  test('an end that leaves after its own call.ended leaves once', () async {
    when(
      harness.permissionsManager.endCall,
    ).thenAnswer((_) async {
      // The SFU's call ended arrives before the end response.
      harness.stateManager.lifecycleCallDisconnected(
        reason: const DisconnectReason.ended(),
      );
      return const Result.success(none);
    });
    final call = harness.buildCall();
    await call.join();

    await call.end();
    // The end returns only once its leave has torn the call down.
    verify(harness.session.dispose).called(1);
    await call.leave(reason: appLeave);

    expect(harness.reporter.aborts, hasLength(1));
    verifyNever(harness.session.dispose);
    verify(() => manager.onCallLeft(cid.value)).called(1);
  });

  test('a leave while a leave runs waits for it and leaves once', () async {
    final call = harness.buildCall();
    await call.join();

    final first = call.leave(reason: appLeave);
    final second = call.leave(reason: const DisconnectReason.ended());

    expect((await second).isSuccess, isTrue);
    // The first leave's reason stands.
    expect(
      call.state.value.status,
      const CallStatusDisconnected(reason: appLeave),
    );
    expect((await first).isSuccess, isTrue);
    expect(harness.reporter.aborts, hasLength(1));
    verify(harness.session.dispose).called(1);
  });

  test(
    'a cancelled ring whose rejection lands mid-leave is torn down once',
    () async {
      final call = harness.buildCall(
        status: const CallStatusIncoming(acceptedByMe: false),
        isRingingFlow: true,
      );

      // The caller's cancel leaves first; the rejection the same event
      // writes into the state lands while that leave still runs.
      final cancel = call.leave(
        reason: const DisconnectReason.cancelled(byUserId: 'caller'),
      );
      harness.stateManager.lifecycleCallDisconnected(
        reason: const DisconnectReason.rejected(byUserId: 'caller'),
      );
      await cancel;
      await call.leave(reason: appLeave);

      expect(harness.reporter.aborts, hasLength(1));
      expect(call.state.value.status, isA<CallStatusDisconnected>());
      // The first leave still tore the call down, which ends the ring.
      verify(() => manager.onRingEnded(cid.value)).called(1);
      verifyNever(() => manager.onCallLeft(any()));
    },
  );

  test(
    'a leave whose teardown throws is logged, and one waiting on it settles',
    () async {
      final call = harness.buildCall();
      await call.join();
      // Stubbed on the state itself: a stub through the host's getter would
      // make the getter throw instead.
      final hostState = harness.streamVideo.state;
      when(
        () => hostState.removeActiveCall(any()),
      ).thenThrow(StateError('teardown failed'));
      final logger = installRecordingLogger();

      final first = call.leave(reason: appLeave);
      final second = call.leave(reason: const DisconnectReason.ended());

      await expectLater(first, throwsStateError);
      final result = await second.timeout(const Duration(seconds: 5));
      expect(result.isSuccess, isTrue);
      expect(
        call.state.value.status,
        const CallStatusDisconnected(reason: appLeave),
      );
      expect(logger.errors, contains(contains('teardown failed')));
      expect(harness.reporter.aborts, hasLength(1));
    },
  );

  test('a leave after an unjoined dispose touches no telemetry', () async {
    final call = harness.buildCall();

    await call.dispose();
    final result = await call.leave(reason: appLeave);
    await call.dispose();

    expect(result.isSuccess, isTrue);
    expect(harness.reporter.aborts, isEmpty);
    verifyNever(() => manager.onCallLeft(any()));
  });

  group('while a leave cancels an unanswered ring', () {
    late Completer<Result<None>> cancelAnswer;

    // An outgoing ring this user created, whose cancel waits for the test.
    Call buildRingingCall() {
      cancelAnswer = Completer();
      when(
        () => harness.coordinatorClient.rejectCall(
          cid: any(named: 'cid'),
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) => cancelAnswer.future);
      final call = harness.buildCall();
      final state = harness.stateManager.callState;
      harness.stateManager.state = state.copyWith(
        status: CallStatus.outgoing(),
        createdByUser: CallUser(
          id: state.currentUserId,
          name: '',
          roles: const [],
          image: '',
        ),
      );
      return call;
    }

    test('a join is rejected and registers no telemetry', () async {
      final call = buildRingingCall();

      final leave = call.leave(reason: appLeave);
      final join = await call.join();
      cancelAnswer.complete(const Result.success(none));
      await leave;

      expect(join.isFailure, isTrue);
      expect(harness.reporter.registered, isEmpty);
    });

    test('an end waits for it and does not end the call', () async {
      final call = buildRingingCall();

      final leave = call.leave(reason: appLeave);
      final end = call.end();
      cancelAnswer.complete(const Result.success(none));

      expect((await end.timeout(const Duration(seconds: 5))).isSuccess, isTrue);
      await leave;
      verifyNever(harness.permissionsManager.endCall);
      expect(
        call.state.value.status,
        const CallStatusDisconnected(reason: appLeave),
      );
    });

    test('a dispose waits for it and cancels the ring once', () async {
      final call = buildRingingCall();

      final leave = call.leave(reason: appLeave);
      final dispose = call.dispose();
      cancelAnswer.complete(const Result.success(none));
      // The dispose alone finishing shows that it waits for the leave.
      await dispose.timeout(const Duration(seconds: 5));
      await leave;

      verify(
        () => harness.coordinatorClient.rejectCall(
          cid: any(named: 'cid'),
          reason: 'cancel',
        ),
      ).called(1);
      expect(call.state.value.status, isA<CallStatusDisconnected>());
    });
  });
}
