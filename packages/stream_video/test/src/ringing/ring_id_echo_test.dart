import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/core/client_state.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import '../fixtures/stream_video_fixture.dart';

class _MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

/// Pins the ring id an incoming call keeps and sends back: taken from the
/// ring event and from the ring push, sent on the accept, reject and join of
/// the call, replaced by a newer ring and forgotten once the call is left.
/// A call that knows of no ring sends none.
void main() {
  const cid = 'default:ringing-call';
  const uuid = 'DF7082E5-D3F5-4244-B96B-F10DF50E8CF6';
  const caller = 'caller-user';
  final callCid = StreamCallCid(cid: cid);

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(const UserInfo(id: 'fallback'));
    registerFallbackValue(callCid);
  });

  late _MockPushNotificationManager push;
  late StreamController<RingingEvent> nativeEvents;
  late StreamVideoFixture fixture;

  RingingFlowCoordinator ringing() => fixture.streamVideo.ringing;

  CallMetadata metadata() => CallMetadata(
    cid: callCid,
    details: createTestCallDetails(createdByUserId: caller),
    settings: const CallSettings(),
    session: const CallSessionData(),
    users: const {},
    members: const {},
  );

  /// The ring the coordinator sends, which leaves an incoming call behind.
  Call ring({String? ringId}) {
    fixture.streamVideo.debugHandleCoordinatorEvent(
      StreamCallRingingEvent(
        callCid,
        video: false,
        sessionId: 'session-id',
        createdAt: DateTime.now(),
        ringing: true,
        metadata: metadata(),
        ringId: ringId,
      ),
    );
    return fixture.streamVideo.state.incomingCall.value!;
  }

  /// The call the native ringing UI reports, as the push left it there.
  CallData nativeCall({String? ringId, bool isAccepted = false}) => CallData(
    uuid: uuid,
    callCid: cid,
    isAccepted: isAccepted,
    extraData: {
      'callCid': cid,
      if (ringId != null) CallData.ringIdExtraKey: ringId,
    },
  );

  VerificationResult verifyJoined({String? ringId}) => verify(
    () => fixture.client.joinCall(
      callCid: any(named: 'callCid'),
      ringing: any(named: 'ringing'),
      create: any(named: 'create'),
      migratingFrom: any(named: 'migratingFrom'),
      migratingFromList: any(named: 'migratingFromList'),
      video: any(named: 'video'),
      membersLimit: any(named: 'membersLimit'),
      hintHighScaleLivestreamPublisher: any(
        named: 'hintHighScaleLivestreamPublisher',
      ),
      e2ee: any(named: 'e2ee'),
      enableHlsPlayback: any(named: 'enableHlsPlayback'),
      unifiedSessionId: any(named: 'unifiedSessionId'),
      ringId: ringId,
    ),
  );

  setUp(() {
    push = _MockPushNotificationManager();
    nativeEvents = StreamController<RingingEvent>.broadcast();
    when(() => push.onCallEvent).thenAnswer((_) => nativeEvents.stream);
    when(push.dispose).thenAnswer((_) async {});
    when(push.unregisterDevice).thenAnswer((_) async {});
    when(push.activeCalls).thenAnswer((_) async => []);
    when(() => push.onRingEnded(any())).thenAnswer((_) async {});
    when(() => push.onCallLeft(any())).thenAnswer((_) async {});
    when(() => push.onCallAccepted(any())).thenAnswer((_) async {});
    when(() => push.onCallAcceptFailed(any())).thenAnswer((_) async {});
    when(
      () => push.showIncomingCall(
        uuid: any(named: 'uuid'),
        callCid: any(named: 'callCid'),
        handle: any(named: 'handle'),
        callerName: any(named: 'callerName'),
        hasVideo: any(named: 'hasVideo'),
        ringTimeout: any(named: 'ringTimeout'),
        ringId: any(named: 'ringId'),
      ),
    ).thenAnswer((_) async {});

    fixture = StreamVideoFixture(
      options: StreamVideoOptions(
        autoConnect: false,
        allowMultipleActiveCalls: true,
      ),
      pushNotificationManagerProvider: (_, _) => push,
    );
    when(
      () => fixture.client.getCall(
        callCid: any(named: 'callCid'),
        membersLimit: any(named: 'membersLimit'),
        ringing: any(named: 'ringing'),
        notify: any(named: 'notify'),
        video: any(named: 'video'),
      ),
    ).thenAnswer(
      (_) async => Result.success(
        CallReceivedData(callCid: callCid, metadata: metadata()),
      ),
    );
    when(
      () => fixture.client.acceptCall(
        cid: any(named: 'cid'),
        ringId: any(named: 'ringId'),
      ),
    ).thenAnswer((_) async => const Result.success(none));
    when(
      () => fixture.client.rejectCall(
        cid: any(named: 'cid'),
        reason: any(named: 'reason'),
        ringId: any(named: 'ringId'),
      ),
    ).thenAnswer((_) async => const Result.success(none));
    when(
      () => fixture.client.joinCall(
        callCid: any(named: 'callCid'),
        ringing: any(named: 'ringing'),
        create: any(named: 'create'),
        migratingFrom: any(named: 'migratingFrom'),
        migratingFromList: any(named: 'migratingFromList'),
        video: any(named: 'video'),
        membersLimit: any(named: 'membersLimit'),
        hintHighScaleLivestreamPublisher: any(
          named: 'hintHighScaleLivestreamPublisher',
        ),
        e2ee: any(named: 'e2ee'),
        enableHlsPlayback: any(named: 'enableHlsPlayback'),
        unifiedSessionId: any(named: 'unifiedSessionId'),
        ringId: any(named: 'ringId'),
      ),
    ).thenAnswer((_) async => failureWithError('join refused'));
  });

  tearDown(() async {
    await fixture.dispose();
    await nativeEvents.close();
  });

  group('a ring event', () {
    test('leaves its ring id on the incoming call', () {
      final call = ring(ringId: 'ring-1');

      expect(call.state.value.ringId, 'ring-1');
    });

    test('the accept sends the ring id', () async {
      final call = ring(ringId: 'ring-1');

      await call.accept();

      verify(
        () => fixture.client.acceptCall(cid: callCid, ringId: 'ring-1'),
      ).called(1);
    });

    test('the reject sends the ring id', () async {
      final call = ring(ringId: 'ring-1');

      await call.reject(reason: CallRejectReason.decline());

      verify(
        () => fixture.client.rejectCall(
          cid: callCid,
          reason: 'decline',
          ringId: 'ring-1',
        ),
      ).called(1);
    });

    test('the join after the accept sends the ring id', () async {
      final call = ring(ringId: 'ring-1');
      await call.accept();

      unawaited(call.join());
      await pumpEventQueue();

      // A refused join is retried, so it is reached at least once.
      verifyJoined(ringId: 'ring-1').called(greaterThanOrEqualTo(1));
    });

    test('a newer ring of the call replaces the ring id', () async {
      ring(ringId: 'ring-1');
      final call = ring(ringId: 'ring-2');

      expect(call.state.value.ringId, 'ring-2');
      await call.accept();

      verify(
        () => fixture.client.acceptCall(cid: callCid, ringId: 'ring-2'),
      ).called(1);
    });

    test('a newer ring without a ring id clears it', () async {
      ring(ringId: 'ring-1');
      final call = ring();

      expect(call.state.value.ringId, isNull);
      await call.accept();

      verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
    });

    test('leaving the call forgets the ring id', () async {
      final call = ring(ringId: 'ring-1');

      await call.reject(reason: CallRejectReason.decline());

      expect(call.state.value.ringId, isNull);
    });

    test('without a ring id, nothing is sent for it', () async {
      final call = ring();

      expect(call.state.value.ringId, isNull);
      await call.accept();
      unawaited(call.join());
      await pumpEventQueue();

      verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
      verifyJoined().called(greaterThanOrEqualTo(1));
      verifyNever(
        () => fixture.client.acceptCall(
          cid: any(named: 'cid'),
          ringId: any(named: 'ringId', that: isNotNull),
        ),
      );
    });
  });

  group('the ring push', () {
    Map<String, dynamic> ringPush({String? ringId}) => {
      'sender': 'stream.video',
      'type': 'call.ring',
      'call_cid': cid,
      'created_by_id': caller,
      'created_by_display_name': 'Caller',
      'ring_id': ?ringId,
    };

    test('hands its ring id to the native call screen', () async {
      await ringing().handleRingingFlowNotifications(
        ringPush(ringId: 'ring-1'),
      );

      verify(
        () => push.showIncomingCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: caller,
          callerName: 'Caller',
          ringTimeout: any(named: 'ringTimeout'),
          ringId: 'ring-1',
        ),
      ).called(1);
    });

    test('without a ring id hands none on', () async {
      await ringing().handleRingingFlowNotifications(ringPush());

      verify(
        () => push.showIncomingCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: caller,
          callerName: 'Caller',
          ringTimeout: any(named: 'ringTimeout'),
        ),
      ).called(1);
    });

    test('an accept on the native call screen sends its ring id', () async {
      ringing().observeCallAcceptRingingEvent();

      nativeEvents.add(ActionCallAccept(data: nativeCall(ringId: 'ring-1')));
      await pumpEventQueue();

      verify(
        () => fixture.client.acceptCall(cid: callCid, ringId: 'ring-1'),
      ).called(1);
    });

    test('a decline on the native call screen sends its ring id', () async {
      ringing().observeCallDeclinedRingingEvent();

      nativeEvents.add(ActionCallDecline(data: nativeCall(ringId: 'ring-1')));
      await pumpEventQueue();

      verify(
        () => fixture.client.rejectCall(
          cid: callCid,
          reason: 'decline',
          ringId: 'ring-1',
        ),
      ).called(1);
    });

    test('a call accepted before the app ran sends its ring id', () async {
      when(push.activeCalls).thenAnswer(
        (_) async => [nativeCall(ringId: 'ring-1', isAccepted: true)],
      );

      await ringing().consumeAndAcceptActiveCall();

      verify(
        () => fixture.client.acceptCall(cid: callCid, ringId: 'ring-1'),
      ).called(1);
    });

    test('the push names the ring of a call only the push built', () async {
      when(push.activeCalls).thenAnswer(
        (_) async => [nativeCall(ringId: 'ring-1')],
      );
      final call = (await ringing().consumeIncomingCall(
        uuid: uuid,
        cid: cid,
        ringId: 'ring-1',
      )).getDataOrNull()!;

      expect(call.state.value.ringId, 'ring-1');
    });

    test(
      'an id-less ring event is not refilled from the native screen',
      () async {
        // A newer ring without an id cleared it; the native call still holds
        // the older ring's id, which must not be sent.
        ring(ringId: 'ring-1');
        final call = ring();
        ringing().observeCallAcceptRingingEvent();

        nativeEvents.add(ActionCallAccept(data: nativeCall(ringId: 'ring-1')));
        await pumpEventQueue();

        expect(call.state.value.ringId, isNull);
        verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
      },
    );

    test(
      'a newer ring event wins over the push id the native screen keeps',
      () async {
        // Android shows a cid once, so its call keeps the first ring's id.
        ring(ringId: 'ring-1');
        final call = ring(ringId: 'ring-2');
        ringing().observeCallAcceptRingingEvent();

        nativeEvents.add(ActionCallAccept(data: nativeCall(ringId: 'ring-1')));
        await pumpEventQueue();

        expect(call.state.value.ringId, 'ring-2');
        verify(
          () => fixture.client.acceptCall(cid: callCid, ringId: 'ring-2'),
        ).called(1);
      },
    );

    test(
      'a decline on the native call screen sends the newer ring id',
      () async {
        ring(ringId: 'ring-1');
        ring(ringId: 'ring-2');
        ringing().observeCallDeclinedRingingEvent();

        nativeEvents.add(ActionCallDecline(data: nativeCall(ringId: 'ring-1')));
        await pumpEventQueue();

        verify(
          () => fixture.client.rejectCall(
            cid: callCid,
            reason: 'decline',
            ringId: 'ring-2',
          ),
        ).called(1);
      },
    );

    test('an end on the native call screen sends its ring id', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
      addTearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);
      // A call the push built, before any ring event names its ring.
      final call = (await ringing().consumeIncomingCall(
        uuid: uuid,
        cid: cid,
      )).getDataOrNull()!;
      (fixture.streamVideo.state as MutableClientState).incomingCall.value =
          call;
      ringing().observeCallEndedRingingEvent();

      nativeEvents.add(ActionCallEnded(data: nativeCall(ringId: 'ring-1')));
      await pumpEventQueue();

      verify(
        () => fixture.client.rejectCall(
          cid: callCid,
          reason: CallRejectReason.callEnded().value,
          ringId: 'ring-1',
        ),
      ).called(1);
    });
  });
}
