import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/stream_video.dart';

import 'fixtures/call_test_helpers.dart';
import 'fixtures/connection_harness.dart';
import 'fixtures/data.dart';

class _MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

final _caller = SampleCallData.testCallUser1;
final _me = SampleCallData.defaultCallUser;

/// Pins that a call built from a ring follows its own coordinator events
/// without anything watching or joining it first, as for a ring a background
/// isolate handles: an answer the current user gives on another device ends
/// the ring here, and so does the call ending.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  final cid = SampleCallData.defaultCid;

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

  /// A group ring: the caller, the current user and one more member.
  final members = {
    for (final user in [_caller, _me, SampleCallData.testCallUser2])
      user.id: SampleCallData.createCallMember(userId: user.id),
  };

  Call ring() => Call.fromRinging(
    data: CallRingingData(
      callCid: cid,
      ringing: true,
      metadata: SampleCallData.createCallMetadata(
        createdByUser: _caller,
        members: members,
      ),
    ),
    coordinatorClient: harness.coordinatorClient,
    streamVideo: harness.streamVideo,
    networkMonitor: setupMockInternetConnection(
      statusStream: harness.internetStatus,
    ),
  );

  StreamCallRejectedEvent rejectedBy(CallUser user) => StreamCallRejectedEvent(
    cid,
    rejectedBy: user,
    createdAt: DateTime.now(),
    metadata: SampleCallData.createCallMetadata(
      createdByUser: _caller,
      members: members,
      rejectedBy: {user.id: DateTime.now()},
    ),
  );

  StreamCallAcceptedEvent acceptedBy(CallUser user) => StreamCallAcceptedEvent(
    cid,
    acceptedBy: user,
    createdAt: DateTime.now(),
    metadata: SampleCallData.createCallMetadata(
      createdByUser: _caller,
      members: members,
    ),
  );

  /// The native call heard the ring end, once, and nothing else.
  void verifyRingEndedNatively() {
    verify(() => manager.onRingEnded(cid.value)).called(1);
    verifyNever(() => manager.onCallLeft(any()));
  }

  test('a ring the user declined on another device ends here', () async {
    final call = ring();

    harness.coordinatorEvents.emit(rejectedBy(_me));
    await pumpEventQueue();

    expect(call.state.value.status, isA<CallStatusDisconnected>());
    verifyRingEndedNatively();
    // The answer is already on the server: nothing is rejected again.
    verifyNever(
      () => harness.coordinatorClient.rejectCall(
        cid: any(named: 'cid'),
        reason: any(named: 'reason'),
      ),
    );
  });

  test('a ring the user accepted on another device ends here', () async {
    final call = ring();

    harness.coordinatorEvents.emit(acceptedBy(_me));
    await pumpEventQueue();

    expect(call.state.value.status, isA<CallStatusDisconnected>());
    verifyRingEndedNatively();
  });

  test('a ring the caller cancels ends here', () async {
    final call = ring();

    harness.coordinatorEvents.emit(rejectedBy(_caller));
    await pumpEventQueue();

    expect(call.state.value.status, isA<CallStatusDisconnected>());
    verifyRingEndedNatively();
  });

  test('a ring whose call ends ends here', () async {
    final call = ring();

    harness.coordinatorEvents.emit(
      StreamCallEndedEvent(
        cid,
        endedBy: _caller,
        createdAt: DateTime.now(),
        metadata: SampleCallData.createCallMetadata(createdByUser: _caller),
        type: 'call.ended',
      ),
    );
    await pumpEventQueue();

    expect(call.state.value.status, isA<CallStatusDisconnected>());
    verifyRingEndedNatively();
  });

  test('another member of a group ring declining leaves it up', () async {
    final call = ring();

    harness.coordinatorEvents.emit(
      rejectedBy(SampleCallData.testCallUser2),
    );
    await pumpEventQueue();

    expect(call.state.value.status, isA<CallStatusIncoming>());
    verifyNever(() => manager.onRingEnded(any()));
  });

  test('a disposed ring follows no more events', () async {
    final call = ring();
    await call.dispose();
    clearInteractions(manager);

    harness.coordinatorEvents.emit(rejectedBy(_me));
    await pumpEventQueue();

    verifyNever(() => manager.onRingEnded(any()));
    verifyNever(() => manager.onCallLeft(any()));
  });
}
