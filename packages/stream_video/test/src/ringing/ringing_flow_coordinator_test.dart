import 'dart:async';

import 'package:clock/clock.dart';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/core/client_state.dart';
import 'package:stream_video/src/ringing/ringing_flow_coordinator_impl.dart';
import 'package:stream_video/stream_video.dart';
import 'package:uuid/uuid.dart';

import '../../test_helpers.dart';
import '../fixtures/stream_video_fixture.dart';

class _MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

/// Pins the native call screen's decline and end, the auto-reject of an
/// unanswered ring, the ringing pushes, and both ways of accepting a call
/// answered on the native call screen.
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

  CallMetadata metadata({
    CallSessionData session = const CallSessionData(),
    Duration autoRejectTimeout = const Duration(seconds: 30),
  }) => CallMetadata(
    cid: callCid,
    details: createTestCallDetails(createdByUserId: caller),
    settings: CallSettings(
      ring: StreamRingSettings(autoRejectTimeout: autoRejectTimeout),
    ),
    session: session,
    users: const {},
    members: const {},
  );

  void getCallReturns(CallMetadata metadata) {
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
        CallReceivedData(callCid: callCid, metadata: metadata),
      ),
    );
  }

  /// The ring the coordinator sends, which leaves an incoming call behind.
  Call ring() {
    fixture.streamVideo.debugHandleCoordinatorEvent(
      StreamCallRingingEvent(
        callCid,
        video: false,
        sessionId: 'session-id',
        createdAt: DateTime.now(),
        ringing: true,
        metadata: metadata(),
      ),
    );
    return fixture.streamVideo.state.incomingCall.value!;
  }

  VerificationResult verifyRejected(CallRejectReason reason) => verify(
    () => fixture.client.rejectCall(cid: callCid, reason: reason.value),
  );

  void verifyNeverRejected(CallRejectReason reason) => verifyNever(
    () => fixture.client.rejectCall(cid: callCid, reason: reason.value),
  );

  VerificationResult verifyJoined() => verify(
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
    ),
  );

  void acceptSucceeds() => when(
    () => fixture.client.acceptCall(cid: any(named: 'cid')),
  ).thenAnswer((_) async => const Result.success(none));

  void nativeCallAccepted() => when(push.activeCalls).thenAnswer(
    (_) async => [const CallData(uuid: uuid, callCid: cid, isAccepted: true)],
  );

  void incoming() => nativeEvents.add(
    const ActionCallIncoming(
      data: CallData(uuid: uuid, callCid: cid),
    ),
  );

  void accept() => nativeEvents.add(
    const ActionCallAccept(
      data: CallData(uuid: uuid, callCid: cid),
    ),
  );

  void end() => nativeEvents.add(
    const ActionCallEnded(
      data: CallData(uuid: uuid, callCid: cid),
    ),
  );

  /// Holds every `getCall` until the returned completer completes.
  Completer<void> getCallWaits() {
    final fetching = Completer<void>();
    when(
      () => fixture.client.getCall(
        callCid: any(named: 'callCid'),
        membersLimit: any(named: 'membersLimit'),
        ringing: any(named: 'ringing'),
        notify: any(named: 'notify'),
        video: any(named: 'video'),
      ),
    ).thenAnswer((_) async {
      await fetching.future;
      return Result.success(
        CallReceivedData(callCid: callCid, metadata: metadata()),
      );
    });
    return fetching;
  }

  /// Builds the client the tests ring, with the accept and the join
  /// refused unless a test stubs them otherwise.
  StreamVideoFixture buildFixture({bool allowMultipleActiveCalls = true}) {
    final fixture = StreamVideoFixture(
      options: StreamVideoOptions(
        autoConnect: false,
        allowMultipleActiveCalls: allowMultipleActiveCalls,
      ),
      pushNotificationManagerProvider: (_, _) => push,
    );
    when(
      () => fixture.client.rejectCall(
        cid: any(named: 'cid'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async => const Result.success(none));
    when(
      () => fixture.client.acceptCall(cid: any(named: 'cid')),
    ).thenAnswer((_) async => failureWithError('accept refused'));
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
      ),
    ).thenAnswer((_) async => failureWithError('join refused'));
    return fixture;
  }

  setUp(() {
    push = _MockPushNotificationManager();
    nativeEvents = StreamController<RingingEvent>.broadcast();
    when(() => push.onCallEvent).thenAnswer((_) => nativeEvents.stream);
    when(push.dispose).thenAnswer((_) async {});
    when(
      push.unregisterDevice,
    ).thenAnswer((_) async => const Result.success(none));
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
      ),
    ).thenAnswer((_) async {});
    when(
      () => push.showMissedCall(
        uuid: any(named: 'uuid'),
        callCid: any(named: 'callCid'),
        handle: any(named: 'handle'),
        callerName: any(named: 'callerName'),
      ),
    ).thenAnswer((_) async {});

    fixture = buildFixture();
    getCallReturns(metadata());
  });

  tearDown(() async {
    CurrentPlatform.debugCurrentPlatformOverride = null;
    await fixture.dispose();
    await nativeEvents.close();
  });

  group('the native call screen', () {
    test('a decline rejects the ringing call', () async {
      final call = ring();
      ringing().observeCallDeclinedRingingEvent();

      nativeEvents.add(
        const ActionCallDecline(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();

      verifyRejected(CallRejectReason.decline()).called(1);
      expect(call.state.value.status, _rejectedBy(LeaveInitiator.callkit));
    });

    test('a decline of a ring with no call here yet rejects it', () async {
      ringing().observeCallDeclinedRingingEvent();

      nativeEvents.add(
        const ActionCallDecline(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();

      verifyRejected(CallRejectReason.decline()).called(1);
    });

    test('a decline rejects by cid when the call cannot be read', () async {
      when(
        () => fixture.client.getCall(
          callCid: any(named: 'callCid'),
          membersLimit: any(named: 'membersLimit'),
          ringing: any(named: 'ringing'),
          notify: any(named: 'notify'),
          video: any(named: 'video'),
        ),
      ).thenAnswer((_) async => failureWithError('offline'));
      ringing().observeCallDeclinedRingingEvent();

      nativeEvents.add(
        const ActionCallDecline(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();

      verifyRejected(CallRejectReason.decline()).called(1);
    });

    test(
      'the decline the native side echoes after the app rejected the ring '
      'does not reject it again',
      () async {
        final call = ring();
        ringing().observeCallDeclinedRingingEvent();

        // Declined in the app: the reject leaves the call, and ending its
        // native call comes back as a decline.
        await call.reject(reason: CallRejectReason.decline());
        verifyRejected(CallRejectReason.decline()).called(1);
        getCallReturns(
          metadata(
            session: CallSessionData(
              rejectedBy: {fixture.streamVideo.currentUser.id: DateTime.now()},
            ),
          ),
        );

        nativeEvents.add(
          const ActionCallDecline(
            data: CallData(uuid: uuid, callCid: cid),
          ),
        );
        await pumpEventQueue();

        verifyNeverRejected(CallRejectReason.decline());
      },
    );

    // Another client in the process, such as one the push plugin's
    // background engine built, takes the server's echo of the accept for an
    // answer from another device and ends its ring, which the native side
    // reports as a decline.
    test('a decline of a ring accepted in the app leaves it alone', () async {
      acceptSucceeds();
      final call = ring();
      ringing().observeCallDeclinedRingingEvent();
      await call.accept();

      nativeEvents.add(
        const ActionCallDecline(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();

      verifyNeverRejected(CallRejectReason.decline());
      expect(
        call.state.value.status,
        isA<CallStatusIncoming>().having(
          (status) => status.acceptedByMe,
          'acceptedByMe',
          isTrue,
        ),
      );
    });

    test('an end on iOS rejects the incoming call', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
      final call = ring();
      ringing().observeCallEndedRingingEvent();

      nativeEvents.add(
        const ActionCallEnded(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();

      verifyRejected(CallRejectReason.callEnded()).called(1);
      expect(call.state.value.status, _rejectedBy(LeaveInitiator.callkit));
    });

    test('an end while the accept is sent rejects the call instead of '
        'joining it', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
      final accepting = Completer<Result<None>>();
      when(
        () => fixture.client.acceptCall(cid: any(named: 'cid')),
      ).thenAnswer((_) => accepting.future);
      final call = ring();
      Call? handed;
      ringing()
        ..observeCallAcceptRingingEvent(onCallAccepted: (call) => handed = call)
        ..observeCallEndedRingingEvent();

      accept();
      await pumpEventQueue();
      end();
      await pumpEventQueue();
      verifyNeverRejected(CallRejectReason.callEnded());

      accepting.complete(const Result.success(none));
      await pumpEventQueue();

      verifyRejected(CallRejectReason.callEnded()).called(1);
      verifyNever(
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
        ),
      );
      expect(handed, isNull);
      expect(call.state.value.status, _rejectedBy(LeaveInitiator.callkit));
    });

    test('an end while a pushed ring is consumed rejects it without '
        'accepting', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
      acceptSucceeds();
      final fetching = getCallWaits();
      ringing()
        ..observeCallAcceptRingingEvent()
        ..observeCallEndedRingingEvent();

      accept();
      await pumpEventQueue();
      end();
      await pumpEventQueue();
      fetching.complete();
      await pumpEventQueue();

      verifyNever(() => fixture.client.acceptCall(cid: any(named: 'cid')));
      verifyRejected(CallRejectReason.callEnded()).called(1);
    });

    // On iOS, ending the native call of a failed accept comes back as an
    // end, here while the accept is still settling.
    test('an end the failed accept caused rejects the ring', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
      when(() => push.onCallLeft(any())).thenAnswer((_) async {
        end();
        await pumpEventQueue();
      });
      final call = ring();
      ringing()
        ..observeCallAcceptRingingEvent()
        ..observeCallEndedRingingEvent();

      // The accept is refused. The end runs inside onCallLeft, which pumps
      // the queue itself, so it takes a second pump to settle.
      accept();
      await pumpEventQueue();
      await pumpEventQueue();

      verify(() => push.onCallLeft(cid)).called(1);
      verifyRejected(CallRejectReason.callEnded()).called(1);
      expect(call.state.value.status, _rejectedBy(LeaveInitiator.callkit));
    });

    test('an end after consumeAndAcceptActiveCall, before the app joins, '
        'rejects the call', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
      acceptSucceeds();
      nativeCallAccepted();
      ringing().observeCallEndedRingingEvent();

      expect(await ringing().consumeAndAcceptActiveCall(), isTrue);
      // CallKit answered it, so its end carries the accept.
      nativeEvents.add(
        const ActionCallEnded(
          data: CallData(uuid: uuid, callCid: cid, isAccepted: true),
        ),
      );
      await pumpEventQueue();

      verifyRejected(CallRejectReason.callEnded()).called(1);
      expect(ringing().isCallAcceptedOnThisDevice(cid), isFalse);
    });

    // With another call active, iOS reports the end of the CallKit ring the
    // app's accept dismissed as an end, not a decline.
    test(
      'an end on iOS of a ring accepted in the app leaves it alone',
      () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
        acceptSucceeds();
        final call = ring();
        ringing().observeCallEndedRingingEvent();
        await call.accept();

        end();
        await pumpEventQueue();

        verifyNeverRejected(CallRejectReason.callEnded());
        expect(
          call.state.value.status,
          isA<CallStatusIncoming>().having(
            (status) => status.acceptedByMe,
            'acceptedByMe',
            isTrue,
          ),
        );
      },
    );

    test('an end on Android is ignored unless the system ended it', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      ring();
      ringing().observeCallEndedRingingEvent();

      nativeEvents.add(
        const ActionCallEnded(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();
      verifyNever(
        () => fixture.client.rejectCall(
          cid: any(named: 'cid'),
          reason: any(named: 'reason'),
        ),
      );

      nativeEvents.add(
        const ActionCallEnded(
          data: CallData(uuid: uuid, callCid: cid, endedBySystem: true),
        ),
      );
      await pumpEventQueue();
      verifyRejected(CallRejectReason.callEnded()).called(1);
    });
  });

  group('the auto-reject timer', () {
    const timeout = Duration(seconds: 10);

    setUp(() => getCallReturns(metadata(autoRejectTimeout: timeout)));

    // A rejected call leaves on timers of its own, so the three tests that
    // reject run on real time.
    test('keeps running past a decline skipped for an accept', () async {
      // Long enough to fire only once the accept has failed.
      getCallReturns(
        metadata(autoRejectTimeout: const Duration(milliseconds: 300)),
      );
      final accepting = Completer<Result<None>>();
      when(
        () => fixture.client.acceptCall(cid: any(named: 'cid')),
      ).thenAnswer((_) => accepting.future);
      ringing()
        ..observeCallIncomingRingingEvent()
        ..observeCallDeclinedRingingEvent();
      incoming();
      await pumpEventQueue();
      final call = (await ringing().consumeIncomingCall(
        uuid: uuid,
        cid: cid,
      )).getDataOrNull()!;

      final accepted = call.accept();
      await pumpEventQueue();
      nativeEvents.add(
        const ActionCallDecline(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();
      accepting.complete(failureWithError('accept refused'));
      await accepted;

      await Future<void>.delayed(const Duration(seconds: 1));
      verifyNeverRejected(CallRejectReason.decline());
      verifyRejected(CallRejectReason.timeout()).called(1);
    });

    test('rejects a ring whose accept failed once it times out', () async {
      getCallReturns(
        metadata(autoRejectTimeout: const Duration(milliseconds: 300)),
      );
      ringing()
        ..observeCallIncomingRingingEvent()
        ..observeCallAcceptRingingEvent();
      incoming();
      await pumpEventQueue();

      // The accept is refused.
      accept();
      await pumpEventQueue();
      verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
      verifyNeverRejected(CallRejectReason.timeout());

      await Future<void>.delayed(const Duration(seconds: 1));
      verifyRejected(CallRejectReason.timeout()).called(1);
    });

    test('rejects a ring nobody answers', () async {
      getCallReturns(
        metadata(autoRejectTimeout: const Duration(milliseconds: 50)),
      );
      ringing().observeCallIncomingRingingEvent();

      incoming();
      await pumpEventQueue();
      verifyNeverRejected(CallRejectReason.timeout());

      await Future<void>.delayed(const Duration(seconds: 1));
      verifyRejected(CallRejectReason.timeout()).called(1);
    });

    test('is cancelled by a decline', () async {
      getCallReturns(
        metadata(autoRejectTimeout: const Duration(milliseconds: 50)),
      );
      ringing()
        ..observeCallIncomingRingingEvent()
        ..observeCallDeclinedRingingEvent();

      incoming();
      await pumpEventQueue();
      nativeEvents.add(
        const ActionCallDecline(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await Future<void>.delayed(const Duration(seconds: 1));

      verifyRejected(CallRejectReason.decline()).called(1);
      verifyNeverRejected(CallRejectReason.timeout());
    });

    test('is cancelled when the client is disposed', () {
      fakeAsync((async) {
        ringing().observeCallIncomingRingingEvent();
        incoming();
        async.flushMicrotasks();

        (ringing() as RingingFlowCoordinatorImpl).dispose();
        async.elapse(timeout * 2);

        verifyNeverRejected(CallRejectReason.timeout());
      });
    });

    test('waits for an accept while the user is connecting', () {
      fakeAsync((async) {
        acceptSucceeds();
        ringing().observeCallIncomingRingingEvent();
        incoming();
        async.flushMicrotasks();
        // Verifying the ring connected the user; start the accept from a
        // disconnected client.
        unawaited(fixture.streamVideo.disconnect());
        async.flushMicrotasks();
        clearInteractions(fixture.client);

        // A cold start: connecting outlasts the ring.
        final connecting = Completer<Result<None>>();
        when(
          () => fixture.client.connectUser(
            any(),
            includeUserDetails: any(named: 'includeUserDetails'),
          ),
        ).thenAnswer((_) => connecting.future);
        nativeCallAccepted();
        unawaited(ringing().consumeAndAcceptActiveCall());
        async.elapse(timeout * 2);

        verify(
          () => fixture.client.connectUser(
            any(),
            includeUserDetails: any(named: 'includeUserDetails'),
          ),
        ).called(1);
        verifyNeverRejected(CallRejectReason.timeout());

        connecting.complete(const Result.success(none));
        async.flushMicrotasks();
        verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
        verifyNeverRejected(CallRejectReason.timeout());
      });
    });
  });

  group('a ring the native call screen shows', () {
    CallMetadata rejectedByCaller() => metadata(
      session: CallSessionData(rejectedBy: {caller: DateTime.now()}),
    );

    test('is ended silently when the caller already cancelled', () async {
      getCallReturns(rejectedByCaller());
      ringing().observeCallIncomingRingingEvent();

      incoming();
      await pumpEventQueue();

      verify(() => push.onRingEnded(cid)).called(1);
    });

    test('is ended silently when the call already ended', () async {
      getCallReturns(
        metadata(session: CallSessionData(endedAt: DateTime.now())),
      );
      ringing().observeCallIncomingRingingEvent();

      incoming();
      await pumpEventQueue();

      verify(() => push.onRingEnded(cid)).called(1);
    });

    test('is kept when this device already accepted it', () async {
      final call = ring();
      fixture.streamVideo.state.markCallAcceptedOnThisDevice(callCid, call);
      getCallReturns(rejectedByCaller());
      ringing().observeCallIncomingRingingEvent();

      incoming();
      await pumpEventQueue();

      verifyNever(() => push.onRingEnded(any()));
      verifyNever(() => push.onCallLeft(any()));
    });

    test('is kept when it was accepted on the native call screen', () async {
      nativeCallAccepted();
      getCallReturns(rejectedByCaller());
      ringing().observeCallIncomingRingingEvent();

      incoming();
      await pumpEventQueue();

      verifyNever(() => push.onRingEnded(any()));
      verifyNever(() => push.onCallLeft(any()));
    });

    test('is verified once while a verification is in flight', () async {
      final fetching = Completer<Result<CallReceivedData>>();
      when(
        () => fixture.client.getCall(
          callCid: any(named: 'callCid'),
          membersLimit: any(named: 'membersLimit'),
          ringing: any(named: 'ringing'),
          notify: any(named: 'notify'),
          video: any(named: 'video'),
        ),
      ).thenAnswer((_) => fetching.future);
      ringing().observeCallIncomingRingingEvent();

      incoming();
      incoming();
      await pumpEventQueue();

      verify(
        () => fixture.client.getCall(
          callCid: any(named: 'callCid'),
          membersLimit: any(named: 'membersLimit'),
          ringing: any(named: 'ringing'),
          notify: any(named: 'notify'),
          video: any(named: 'video'),
        ),
      ).called(1);

      fetching.complete(
        Result.success(
          CallReceivedData(callCid: callCid, metadata: metadata()),
        ),
      );
      await pumpEventQueue();
    });
  });

  group('handleRingingFlowNotifications', () {
    Map<String, dynamic> pushOf(String type) => {
      'sender': 'stream.video',
      'type': type,
      'call_cid': cid,
      'created_by_id': caller,
      'created_by_display_name': 'Caller',
    };

    test('shows a ringing call that still rings', () async {
      final handled = await ringing().handleRingingFlowNotifications(
        pushOf('call.ring'),
      );

      expect(handled, isTrue);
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

    test('rings for as long as the call rings before rejecting', () async {
      getCallReturns(metadata(autoRejectTimeout: const Duration(seconds: 45)));

      await ringing().handleRingingFlowNotifications(pushOf('call.ring'));

      verify(
        () => push.showIncomingCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
          hasVideo: any(named: 'hasVideo'),
          ringTimeout: const Duration(seconds: 45),
        ),
      ).called(1);
    });

    test('rings for the platform default without a positive timeout', () async {
      getCallReturns(metadata(autoRejectTimeout: Duration.zero));

      await ringing().handleRingingFlowNotifications(pushOf('call.ring'));

      verify(
        () => push.showIncomingCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
          hasVideo: any(named: 'hasVideo'),
          ringTimeout: null,
        ),
      ).called(1);
    });

    test('does not show a ringing call that was cancelled', () async {
      getCallReturns(
        metadata(
          session: CallSessionData(rejectedBy: {caller: DateTime.now()}),
        ),
      );

      final handled = await ringing().handleRingingFlowNotifications(
        pushOf('call.ring'),
      );

      expect(handled, isFalse);
      verifyNever(
        () => push.showIncomingCall(
          uuid: any(named: 'uuid'),
          callCid: any(named: 'callCid'),
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
          hasVideo: any(named: 'hasVideo'),
          ringTimeout: any(named: 'ringTimeout'),
        ),
      );
    });

    test('shows a missed call', () async {
      final handled = await ringing().handleRingingFlowNotifications(
        pushOf('call.missed'),
      );

      expect(handled, isTrue);
      verify(
        () => push.showMissedCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: caller,
          callerName: 'Caller',
        ),
      ).called(1);
    });

    test(
      'shows a missed call under the id of its ringing native call',
      () async {
        when(push.activeCalls).thenAnswer(
          (_) async => [
            const CallData(uuid: 'other-call', callCid: 'default:other'),
            const CallData(uuid: uuid, callCid: cid),
          ],
        );

        await ringing().handleRingingFlowNotifications(pushOf('call.missed'));

        verify(
          () => push.showMissedCall(
            uuid: uuid,
            callCid: cid,
            handle: any(named: 'handle'),
            callerName: any(named: 'callerName'),
          ),
        ).called(1);
      },
    );

    test(
      'shows a missed call under the id of the newest unaccepted native call',
      () async {
        when(push.activeCalls).thenAnswer(
          (_) async => [
            // A ring a killed process never ended, then the one ringing now.
            const CallData(uuid: 'stale-ring', callCid: cid),
            const CallData(uuid: uuid, callCid: cid),
            const CallData(uuid: 'accepted', callCid: cid, isAccepted: true),
          ],
        );

        await ringing().handleRingingFlowNotifications(pushOf('call.missed'));

        verify(
          () => push.showMissedCall(
            uuid: uuid,
            callCid: cid,
            handle: any(named: 'handle'),
            callerName: any(named: 'callerName'),
          ),
        ).called(1);
      },
    );

    test('shows a missed call with no native call under a new id', () async {
      await ringing().handleRingingFlowNotifications(pushOf('call.missed'));

      final id =
          verify(
                () => push.showMissedCall(
                  uuid: captureAny(named: 'uuid'),
                  callCid: cid,
                  handle: any(named: 'handle'),
                  callerName: any(named: 'callerName'),
                ),
              ).captured.single
              as String;
      expect(id, isNot(uuid));
      expect(Uuid.isValidUUID(fromString: id), isTrue);
    });

    test('shows a missed call when the native calls cannot be read', () async {
      when(
        push.activeCalls,
      ).thenAnswer((_) => Future.error(StateError('no plugin')));

      await ringing().handleRingingFlowNotifications(pushOf('call.missed'));

      verify(
        () => push.showMissedCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
        ),
      ).called(1);
    });

    test(
      'is still reachable through the deprecated StreamVideo method',
      () async {
        // ignore: deprecated_member_use_from_same_package
        final handled = await fixture.streamVideo
            .handleRingingFlowNotifications(
              pushOf('call.ring'),
            );

        expect(handled, isTrue);
      },
    );

    test('handles the same push delivered twice once', () async {
      final first = ringing().handleRingingFlowNotifications(
        pushOf('call.ring'),
      );
      final second = ringing().handleRingingFlowNotifications(
        pushOf('call.ring'),
      );

      expect(await first, isTrue);
      expect(await second, isTrue);
      verify(
        () => push.showIncomingCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
          hasVideo: any(named: 'hasVideo'),
          ringTimeout: any(named: 'ringTimeout'),
        ),
      ).called(1);
    });

    test('handles a missed call after its ring', () async {
      await ringing().handleRingingFlowNotifications(pushOf('call.ring'));
      await ringing().handleRingingFlowNotifications(pushOf('call.missed'));

      verify(
        () => push.showMissedCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
        ),
      ).called(1);
    });

    test('counts the window from when the first handling finished', () async {
      final answered = Completer<Result<CallReceivedData>>();
      when(
        () => fixture.client.getCall(
          callCid: any(named: 'callCid'),
          membersLimit: any(named: 'membersLimit'),
          ringing: any(named: 'ringing'),
          notify: any(named: 'notify'),
          video: any(named: 'video'),
        ),
      ).thenAnswer((_) => answered.future);

      var now = DateTime(2026);
      await withClock(Clock(() => now), () async {
        final first = ringing().handleRingingFlowNotifications(
          pushOf('call.ring'),
        );
        now = now.add(const Duration(seconds: 6));
        final second = ringing().handleRingingFlowNotifications(
          pushOf('call.ring'),
        );

        answered.complete(
          Result.success(
            CallReceivedData(callCid: callCid, metadata: metadata()),
          ),
        );
        expect(await first, isTrue);
        expect(await second, isTrue);
      });

      verify(
        () => push.showIncomingCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
          hasVideo: any(named: 'hasVideo'),
          ringTimeout: any(named: 'ringTimeout'),
        ),
      ).called(1);
    });

    test(
      'rings again for a ring delivered after the first was handled',
      () async {
        await ringing().handleRingingFlowNotifications(pushOf('call.ring'));
        await ringing().handleRingingFlowNotifications(pushOf('call.ring'));

        verify(
          () => push.showIncomingCall(
            uuid: any(named: 'uuid'),
            callCid: cid,
            handle: any(named: 'handle'),
            callerName: any(named: 'callerName'),
            hasVideo: any(named: 'hasVideo'),
            ringTimeout: any(named: 'ringTimeout'),
          ),
        ).called(2);
      },
    );

    test('handles a missed call delivered again within seconds once', () async {
      var now = DateTime(2026);
      await withClock(Clock(() => now), () async {
        await ringing().handleRingingFlowNotifications(pushOf('call.missed'));
        now = now.add(const Duration(seconds: 4));
        await ringing().handleRingingFlowNotifications(pushOf('call.missed'));
      });

      verify(
        () => push.showMissedCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
        ),
      ).called(1);
    });

    test(
      'shows a missed call handled first without its notification',
      () async {
        var now = DateTime(2026);
        await withClock(Clock(() => now), () async {
          await ringing().handleRingingFlowNotifications(
            pushOf('call.missed'),
            handleMissedCall: false,
          );
          now = now.add(const Duration(seconds: 1));
          final handled = await ringing().handleRingingFlowNotifications(
            pushOf('call.missed'),
          );
          expect(handled, isTrue);
        });

        verify(
          () => push.showMissedCall(
            uuid: any(named: 'uuid'),
            callCid: cid,
            handle: any(named: 'handle'),
            callerName: any(named: 'callerName'),
          ),
        ).called(1);
      },
    );

    test('handles the same push again after a few seconds', () async {
      var now = DateTime(2026);
      await withClock(Clock(() => now), () async {
        await ringing().handleRingingFlowNotifications(pushOf('call.missed'));
        now = now.add(const Duration(seconds: 5));
        await ringing().handleRingingFlowNotifications(pushOf('call.missed'));
      });

      verify(
        () => push.showMissedCall(
          uuid: any(named: 'uuid'),
          callCid: cid,
          handle: any(named: 'handle'),
          callerName: any(named: 'callerName'),
        ),
      ).called(2);
    });

    test('ignores a push that is not from Stream', () async {
      final handled = await ringing().handleRingingFlowNotifications(const {
        'sender': 'some.other.app',
      });

      expect(handled, isFalse);
    });
  });

  group('getCallRingingState', () {
    test('reads the ringing state for the current user', () async {
      final state = await ringing().getCallRingingState(
        callType: StreamCallType.defaultType(),
        id: 'ringing-call',
      );

      expect(state, CallRingingState.ringing);
    });

    test('does not ring the call again', () async {
      await ringing().getCallRingingState(
        callType: StreamCallType.defaultType(),
        id: 'ringing-call',
      );

      verify(
        () => fixture.client.getCall(
          callCid: callCid,
          ringing: false,
          notify: false,
          video: false,
        ),
      ).called(1);
    });

    test('is ended when the call cannot be read', () async {
      when(
        () => fixture.client.getCall(
          callCid: any(named: 'callCid'),
          membersLimit: any(named: 'membersLimit'),
          ringing: any(named: 'ringing'),
          notify: any(named: 'notify'),
          video: any(named: 'video'),
        ),
      ).thenAnswer((_) async => failureWithError('not found'));

      final state = await ringing().getCallRingingState(
        callType: StreamCallType.defaultType(),
        id: 'ringing-call',
      );

      expect(state, CallRingingState.ended);
    });
  });

  group('accepting a call answered on the native call screen', () {
    test(
      'consumeAndAcceptActiveCall connects before it consumes the call',
      () async {
        when(push.activeCalls).thenAnswer(
          (_) async => [
            const CallData(uuid: uuid, callCid: cid, isAccepted: true),
          ],
        );

        final accepted = await ringing().consumeAndAcceptActiveCall();

        // The accept is refused, so the native call is ended.
        expect(accepted, isFalse);
        verifyInOrder([
          () => fixture.client.connectUser(
            any(),
            includeUserDetails: any(named: 'includeUserDetails'),
          ),
          () => fixture.client.getCall(callCid: callCid),
          () => fixture.client.acceptCall(cid: callCid),
          () => push.onCallLeft(cid),
        ]);
      },
    );

    test('an accept event while the app tells the native side of its own '
        'accept keeps the native call', () async {
      acceptSucceeds();
      final call = ring();
      final telling = Completer<void>();
      when(() => push.onCallAccepted(any())).thenAnswer((_) => telling.future);
      Call? handed;
      ringing().observeCallAcceptRingingEvent(
        onCallAccepted: (call) => handed = call,
      );

      final accepted = call.accept();
      await pumpEventQueue();
      accept();
      await pumpEventQueue();
      telling.complete();

      expect((await accepted).isSuccess, isTrue);
      await pumpEventQueue();
      expect(handed, same(call));
      verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
      verifyNever(() => push.onCallLeft(cid));
    });

    test('an accept event while the app tells the native side of its own '
        'accept waits for it', () async {
      acceptSucceeds();
      final call = ring();
      final telling = Completer<void>();
      when(() => push.onCallAccepted(any())).thenAnswer((_) => telling.future);
      Call? handed;
      ringing().observeCallAcceptRingingEvent(
        onCallAccepted: (call) => handed = call,
      );

      unawaited(call.accept());
      await pumpEventQueue();
      accept();
      await pumpEventQueue();

      expect(handed, isNull);
      telling.complete();
      await pumpEventQueue();
      expect(handed, same(call));
    });

    test('an accept event while the app accepts ends the native call when '
        'that accept fails', () async {
      when(
        () => fixture.client.acceptCall(cid: any(named: 'cid')),
      ).thenAnswer((_) async => failureWithError('accept refused'));
      final call = ring();
      final telling = Completer<void>();
      when(() => push.onCallAccepted(any())).thenAnswer((_) => telling.future);
      Call? handed;
      ringing().observeCallAcceptRingingEvent(
        onCallAccepted: (call) => handed = call,
      );

      final accepted = call.accept();
      await pumpEventQueue();
      accept();
      await pumpEventQueue();
      telling.complete();

      expect((await accepted).isFailure, isTrue);
      await pumpEventQueue();
      expect(handed, isNull);
      verify(() => push.onCallLeft(cid)).called(1);
    });

    test('an accept event accepts without connecting first', () async {
      ring();
      ringing().observeCallAcceptRingingEvent();

      nativeEvents.add(
        const ActionCallAccept(
          data: CallData(uuid: uuid, callCid: cid),
        ),
      );
      await pumpEventQueue();

      verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
      verify(() => push.onCallLeft(cid)).called(1);
      verifyNever(
        () => fixture.client.connectUser(
          any(),
          includeUserDetails: any(named: 'includeUserDetails'),
        ),
      );
    });

    test('an accept event joins the call once it is accepted', () async {
      acceptSucceeds();
      ring();
      Call? handed;
      ringing().observeCallAcceptRingingEvent(
        onCallAccepted: (call) => handed = call,
      );

      accept();
      await pumpEventQueue();

      expect(handed, isNotNull);
      // A refused join is retried, so it is reached at least once.
      verifyJoined().called(greaterThanOrEqualTo(1));
      verifyNever(() => push.onCallLeft(cid));
    });

    test('consumeAndAcceptActiveCall leaves joining to the app', () async {
      acceptSucceeds();
      nativeCallAccepted();

      final accepted = await ringing().consumeAndAcceptActiveCall();
      await pumpEventQueue();

      expect(accepted, isTrue);
      verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
      verifyNever(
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
        ),
      );
    });

    group('consumeAndAcceptActiveCall of a call that is no longer ringing', () {
      final noLongerRinging = <String, CallSessionData Function()>{
        'ended': () => CallSessionData(endedAt: DateTime.now()),
        'cancelled by the caller': () =>
            CallSessionData(rejectedBy: {caller: DateTime.now()}),
        'missed': () => CallSessionData(
          missedBy: {fixture.streamVideo.currentUser.id: DateTime.now()},
        ),
        'rejected by this user': () => CallSessionData(
          rejectedBy: {fixture.streamVideo.currentUser.id: DateTime.now()},
        ),
      };

      for (final MapEntry(key: name, value: session)
          in noLongerRinging.entries) {
        test('ends the native call without accepting when $name', () async {
          acceptSucceeds();
          nativeCallAccepted();
          getCallReturns(metadata(session: session()));

          final accepted = await ringing().consumeAndAcceptActiveCall();

          expect(accepted, isFalse);
          verifyNever(() => fixture.client.acceptCall(cid: any(named: 'cid')));
          verify(() => push.onCallLeft(cid)).called(1);
        });
      }
    });

    test(
      'consumeAndAcceptActiveCall accepts a call this user already accepted',
      () async {
        acceptSucceeds();
        nativeCallAccepted();
        getCallReturns(
          metadata(
            session: CallSessionData(
              acceptedBy: {fixture.streamVideo.currentUser.id: DateTime.now()},
            ),
          ),
        );

        final accepted = await ringing().consumeAndAcceptActiveCall();

        expect(accepted, isTrue);
        verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
        verifyNever(() => push.onCallLeft(cid));
      },
    );

    test(
      'consumeAndAcceptActiveCall ends the native call without accepting when '
      'the call cannot be read',
      () async {
        acceptSucceeds();
        nativeCallAccepted();
        when(
          () => fixture.client.getCall(
            callCid: any(named: 'callCid'),
            membersLimit: any(named: 'membersLimit'),
            ringing: any(named: 'ringing'),
            notify: any(named: 'notify'),
            video: any(named: 'video'),
          ),
        ).thenAnswer((_) async => failureWithError('get refused'));

        final accepted = await ringing().consumeAndAcceptActiveCall();

        expect(accepted, isFalse);
        verifyNever(() => fixture.client.acceptCall(cid: any(named: 'cid')));
        verify(() => push.onCallLeft(cid)).called(1);
      },
    );

    test('consumeAndAcceptActiveCall reads the call once', () async {
      acceptSucceeds();
      nativeCallAccepted();

      await ringing().consumeAndAcceptActiveCall();

      verify(
        () => fixture.client.getCall(
          callCid: any(named: 'callCid'),
          membersLimit: any(named: 'membersLimit'),
          ringing: any(named: 'ringing'),
          notify: any(named: 'notify'),
          video: any(named: 'video'),
        ),
      ).called(1);
    });

    test('an accept event of a call that ended ends the native call without '
        'accepting', () async {
      acceptSucceeds();
      getCallReturns(
        metadata(session: CallSessionData(endedAt: DateTime.now())),
      );
      ringing().observeCallAcceptRingingEvent();

      accept();
      await pumpEventQueue();

      verifyNever(() => fixture.client.acceptCall(cid: any(named: 'cid')));
      verify(() => push.onCallLeft(cid)).called(1);
    });

    test(
      'consumeAndAcceptActiveCall ends the native call when connecting fails',
      () async {
        when(
          () => fixture.client.connectUser(
            any(),
            includeUserDetails: any(named: 'includeUserDetails'),
          ),
        ).thenAnswer((_) async => failureWithError('offline'));
        nativeCallAccepted();

        final accepted = await ringing().consumeAndAcceptActiveCall();

        expect(accepted, isFalse);
        verify(() => push.onCallLeft(cid)).called(1);
        verifyNever(() => fixture.client.getCall(callCid: callCid));
        verifyNever(() => fixture.client.acceptCall(cid: any(named: 'cid')));
      },
    );

    test('two accepts at once accept the call once', () async {
      // Nothing rang in the app, so the accept fetches the call first.
      final fetching = Completer<Result<CallReceivedData>>();
      when(
        () => fixture.client.getCall(callCid: callCid),
      ).thenAnswer((_) => fetching.future);
      acceptSucceeds();
      ringing().observeCallAcceptRingingEvent();

      accept();
      accept();
      await pumpEventQueue();
      fetching.complete(
        Result.success(
          CallReceivedData(callCid: callCid, metadata: metadata()),
        ),
      );
      await pumpEventQueue();

      verify(() => fixture.client.getCall(callCid: callCid)).called(1);
      verify(() => fixture.client.acceptCall(cid: callCid)).called(1);
      verifyNever(() => push.onCallLeft(cid));
    });

    test('an accept on Android while the app is detached is ignored', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      (fixture.streamVideo.state as MutableClientState)
              .appLifecycleState
              .value =
          VideoLifecycleState.detached;
      ring();
      ringing().observeCallAcceptRingingEvent();

      accept();
      await pumpEventQueue();

      verifyNever(() => fixture.client.acceptCall(cid: any(named: 'cid')));
    });

    test('a call accepted elsewhere on this client is handed over', () async {
      final call = ring();
      fixture.streamVideo.state.markCallAcceptedOnThisDevice(callCid, call);
      when(push.activeCalls).thenAnswer(
        (_) async => [
          const CallData(uuid: uuid, callCid: cid, isAccepted: true),
        ],
      );

      Call? handed;
      final accepted = await ringing().consumeAndAcceptActiveCall(
        onCallAccepted: (call) => handed = call,
      );

      expect(accepted, isTrue);
      expect(handed, same(call));
      verifyNever(() => fixture.client.acceptCall(cid: any(named: 'cid')));
    });
  });

  group('accepting a ring', () {
    test('cancels the current user\'s outgoing ring of another call', () async {
      final outgoing = fixture.streamVideo.makeCall(
        callType: StreamCallType.defaultType(),
        id: 'outgoing-call',
      );
      await fixture.streamVideo.state.setOutgoingCall(outgoing);
      final incoming = ring();

      await incoming.accept();

      verify(
        () => fixture.client.rejectCall(
          cid: outgoing.callCid,
          reason: CallRejectReason.cancel().value,
        ),
      ).called(1);
      expect(fixture.streamVideo.state.outgoingCall.value, isNull);
    });

    test(
      "cancels the current user's ringing outgoing call without leaving it "
      'again when it is also the active call',
      () async {
        await fixture.dispose();
        fixture = buildFixture(allowMultipleActiveCalls: false);
        final outgoing = MockCall();
        when(() => outgoing.callCid).thenReturn(
          StreamCallCid(cid: 'default:outgoing-call'),
        );
        // Rejecting leaves the call, which takes it out of the active calls.
        when(
          () => outgoing.reject(
            reason: any(named: 'reason'),
            initiator: any(named: 'initiator'),
          ),
        ).thenAnswer((_) async {
          await fixture.streamVideo.state.removeActiveCall(outgoing);
          return const Result.success(none);
        });
        when(
          () => outgoing.leave(reason: any(named: 'reason')),
        ).thenAnswer((_) async => const Result.success(none));
        when(outgoing.dispose).thenAnswer((_) async {});
        // A ringing outgoing call has joined, so it is active as well.
        await fixture.streamVideo.state.setOutgoingCall(outgoing);
        await fixture.streamVideo.state.setActiveCall(outgoing);
        final incoming = ring();

        await incoming.accept();

        verify(
          () => outgoing.reject(
            reason: CallRejectReason.cancel(),
            initiator: LeaveInitiator.app,
          ),
        ).called(1);
        verifyNever(() => outgoing.leave(reason: any(named: 'reason')));
        expect(fixture.streamVideo.state.activeCalls.value, isEmpty);
      },
    );

    test('marks the call accepted in the same turn when nothing is '
        'replaced', () {
      final incoming = ring();

      unawaited(incoming.accept());

      final status = incoming.state.value.status as CallStatusIncoming;
      expect(status.acceptedByMe, isTrue);
    });
  });
}

/// A status disconnected by a reject that [initiator] made.
Matcher _rejectedBy(LeaveInitiator initiator) {
  return isA<CallStatusDisconnected>().having(
    (status) => status.reason,
    'reason',
    isA<DisconnectReasonRejected>().having(
      (rejected) => rejected.initiator,
      'initiator',
      initiator,
    ),
  );
}
