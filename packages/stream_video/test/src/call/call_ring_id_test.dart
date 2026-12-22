import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/sfu/data/events/sfu_events.dart';
import 'package:stream_video/src/sfu/data/models/sfu_call_ended_reason.dart';
import 'package:stream_video/stream_video.dart';

import 'fixtures/call_test_helpers.dart';
import 'fixtures/connection_harness.dart';
import 'fixtures/data.dart';

class _MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

/// Pins the ring id a call takes from the responses to the requests that
/// ring, sends on its join and on the cancel of its own unanswered ring, and
/// forgets once it is left.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  late ConnectionHarness harness;

  setUp(() {
    harness = ConnectionHarness();
    final manager = _MockPushNotificationManager();
    when(
      () => harness.streamVideo.pushNotificationManager,
    ).thenReturn(manager);
    when(() => manager.onRingEnded(any())).thenAnswer((_) async {});
    when(() => manager.onCallLeft(any())).thenAnswer((_) async {});
    when(
      () => harness.coordinatorClient.rejectCall(
        cid: any(named: 'cid'),
        reason: any(named: 'reason'),
        ringId: any(named: 'ringId'),
      ),
    ).thenAnswer((_) async => const Result.success(none));
  });
  tearDown(() => harness.dispose());

  CoordinatorJoined joined({String? ringId}) {
    final joined = SampleCallData.coordinatorJoinedSuccess;
    return CoordinatorJoined(
      wasCreated: joined.wasCreated,
      metadata: joined.metadata,
      transport: joined.transport,
      members: joined.members,
      users: joined.users,
      duration: joined.duration,
      statsOptions: joined.statsOptions,
      ownCapabilities: joined.ownCapabilities,
      ringId: ringId,
    );
  }

  VerificationResult verifyJoinedWith(String? ringId) => verify(
    () => harness.coordinatorClient.joinCall(
      callCid: any(named: 'callCid'),
      create: any(named: 'create'),
      migratingFrom: any(named: 'migratingFrom'),
      migratingFromList: any(named: 'migratingFromList'),
      video: any(named: 'video'),
      membersLimit: any(named: 'membersLimit'),
      e2ee: any(named: 'e2ee'),
      enableHlsPlayback: any(named: 'enableHlsPlayback'),
      unifiedSessionId: any(named: 'unifiedSessionId'),
      ringId: ringId,
    ),
  );

  group('a join', () {
    test('sends the ring id of the call', () async {
      final call = harness.buildCall();
      harness.stateManager.updateRingId('ring-1');

      await call.join();

      verifyJoinedWith('ring-1').called(1);
    });

    test('sends no ring id for a call that knows of no ring', () async {
      final call = harness.buildCall();

      await call.join();

      verifyJoinedWith(null).called(1);
    });

    test('keeps the ring id its response carries', () async {
      harness.stubJoinCall(
        () async => Result.success(joined(ringId: 'ring-2')),
      );
      final call = harness.buildCall();
      harness.stateManager.updateRingId('ring-1');

      await call.join();

      expect(call.state.value.ringId, 'ring-2');
    });

    test('a response without a ring id keeps the one held', () async {
      final call = harness.buildCall();
      harness.stateManager.updateRingId('ring-1');

      await call.join();

      expect(call.state.value.ringId, 'ring-1');
    });

    test('leaving the joined call forgets the ring id', () async {
      final call = harness.buildCall();
      harness.stateManager.updateRingId('ring-1');
      await call.join();

      await call.leave();

      expect(call.state.value.ringId, isNull);
    });
  });

  group('a get-or-create that rings', () {
    setUp(() {
      final created = SampleCallData.createCallReceivedOrCreatedData(
        createdByUser: SampleCallData.defaultCallUser,
      );
      when(
        () => harness.coordinatorClient.getOrCreateCall(
          callCid: any(named: 'callCid'),
          ringing: any(named: 'ringing'),
          members: any(named: 'members'),
          team: any(named: 'team'),
          notify: any(named: 'notify'),
          video: any(named: 'video'),
          startsAt: any(named: 'startsAt'),
          membersLimit: any(named: 'membersLimit'),
          settingsOverride: any(named: 'settingsOverride'),
          custom: any(named: 'custom'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          CallReceivedOrCreatedData(
            wasCreated: created.wasCreated,
            data: created.data,
            ringId: 'ring-1',
          ),
        ),
      );
    });

    test('keeps the ring id of its response', () async {
      final call = harness.buildCall();

      await call.getOrCreate(memberIds: ['callee'], ringing: true);

      expect(call.state.value.ringId, 'ring-1');
    });

    test(
      'a leave cancels the unanswered ring naming it, then forgets it',
      () async {
        final call = harness.buildCall();
        await call.getOrCreate(memberIds: ['callee'], ringing: true);
        expect(call.state.value.status, isA<CallStatusOutgoing>());

        await call.leave();

        verify(
          () => harness.coordinatorClient.rejectCall(
            cid: call.callCid,
            reason: CallRejectReason.cancel().value,
            ringId: 'ring-1',
          ),
        ).called(1);
        expect(call.state.value.ringId, isNull);
      },
    );
  });

  // Forgetting the ring id emits a state. A remote end leaves from a listener
  // of that same state, which must not be emitted to again while it runs.
  group('a rung call is torn down', () {
    Future<Call> joinRung() async {
      final call = harness.buildCall();
      harness.stateManager.updateRingId('ring-1');
      await call.join();
      return call;
    }

    void verifyTornDown(Call call) {
      expect(call.state.value.status, isA<CallStatusDisconnected>());
      expect(call.state.value.ringId, isNull);
      verify(() => harness.session.dispose()).called(1);
    }

    test('when the SFU ends it', () async {
      final call = await joinRung();

      harness.stateManager.sfuCallEnded(
        const SfuCallEndedEvent(callEndedReason: SfuCallEndedReason.ended),
      );
      await pumpEventQueue();

      verifyTornDown(call);
    });

    test('when the coordinator ends it', () async {
      final call = await joinRung();

      harness.stateManager.coordinatorCallEnded(
        StreamCallEndedEvent(
          call.callCid,
          createdAt: DateTime.now(),
          endedBy: null,
          type: 'call.ended',
          metadata: SampleCallData.defaultCallMetadata,
        ),
      );
      await pumpEventQueue();

      verifyTornDown(call);
    });
  });
}
