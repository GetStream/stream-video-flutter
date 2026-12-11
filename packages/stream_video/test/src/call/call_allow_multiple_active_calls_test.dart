// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();

    // Register fallback values for types used with any() matchers
    registerFallbackValue(
      StreamCallCid.from(
        type: StreamCallType.defaultType(),
        id: 'fallback-call-id',
      ),
    );

    registerFallbackValue(DisconnectReasonReplaced());
  });

  group('Call - allowMultipleActiveCalls functionality', () {
    late User user;
    late String userToken;
    late MockCoordinatorClient mockCoordinatorClient;

    setUp(() {
      user = const User(
        id: 'test-user',
        name: 'Test User',
      );

      userToken =
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiSm9obiBEb2UifQ.hrrtiYCtfs2cowE2sx2dypxoXhsEE8pQl-V6Nq4i8qU';

      mockCoordinatorClient = MockCoordinatorClient();

      // Mock coordinator client methods and events that might be called
      when(
        () => mockCoordinatorClient.events,
      ).thenAnswer((_) => MutableSharedEmitter<StreamVideoEvent>());
      when(
        () => mockCoordinatorClient.acceptCall(cid: any(named: 'cid')),
      ).thenAnswer((_) async => const Result.success(none));
      when(
        () => mockCoordinatorClient.rejectCall(
          cid: any(named: 'cid'),
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) async => const Result.success(none));
      when(
        () => mockCoordinatorClient.joinCall(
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
      ).thenAnswer(
        (_) async => const Result.failure('join not implemented in test'),
      );
    });

    group('when allowMultipleActiveCalls is false', () {
      late StreamVideo streamVideo;
      late Call call1;
      late Call call2;

      setUp(() {
        streamVideo = StreamVideo.create(
          'test-api-key',
          user: user,
          userToken: userToken,
          options: StreamVideoOptions(
            allowMultipleActiveCalls: false,
            autoConnect: false,
          ),
        );

        call1 = streamVideo.makeCall(
          callType: StreamCallType.defaultType(),
          id: 'call-1',
        );

        call2 = streamVideo.makeCall(
          callType: StreamCallType.defaultType(),
          id: 'call-2',
        );
      });

      tearDown(() async {
        await StreamVideo.reset();
      });

      test('isActiveCall returns true when call is in activeCalls', () async {
        // Arrange - add call to active calls
        await streamVideo.state.setActiveCall(call1);

        // Assert
        expect(call1.isActiveCall, true);
        expect(call2.isActiveCall, false);
      });

      test('a call that was left does not evict the live one', () async {
        // The live call holds the single active slot.
        await streamVideo.state.setActiveCall(call2);
        expect(call2.isActiveCall, isTrue);

        // The other call ended while the app was backgrounded - declined from
        // the notification, or cancelled by the caller.
        await call1.leave();

        // Its screen was queued while it was still ringing, so it builds on
        // resume and connects. Joining fails either way; what matters is that
        // it does not take the live call with it by claiming the active slot
        // on the way down.
        final result = await call1.join();

        expect(result, isA<Failure>());
        expect(streamVideo.activeCalls, [call2]);
        expect(call2.state.value.status.isDisconnected, isFalse);
      });

      test(
        'isActiveCall returns false when call is not in activeCalls',
        () async {
          // Arrange - ensure no active calls
          expect(streamVideo.activeCalls, <Call>[]);

          // Assert
          expect(call1.isActiveCall, false);
          expect(call2.isActiveCall, false);
        },
      );

      test('call correctly identifies when it becomes inactive', () async {
        // Arrange - set call as active
        await streamVideo.state.setActiveCall(call1);
        expect(call1.isActiveCall, true);

        // Act - remove call from active
        await streamVideo.state.removeActiveCall(call1);

        // Assert
        expect(call1.isActiveCall, false);
      });

      test(
        'accepting call replaces existing active call when single call mode',
        () async {
          // Arrange - create and set a mock call as active first
          final mockActiveCall = MockCall();
          when(() => mockActiveCall.callCid).thenReturn(
            StreamCallCid.from(
              id: 'active-call',
              type: StreamCallType.defaultType(),
            ),
          );
          when(
            () => mockActiveCall.leave(reason: any(named: 'reason')),
          ).thenAnswer((_) async => const Result.success(none));

          await streamVideo.state.setActiveCall(mockActiveCall);
          expect(streamVideo.activeCalls, [mockActiveCall]);

          // Create a second call using Call.fromRinging (simulating incoming call)
          final ringingCallCid = StreamCallCid.from(
            id: 'ringing-call',
            type: StreamCallType.defaultType(),
          );

          final ringingCallMetadata = CallMetadata(
            cid: ringingCallCid,
            details: createTestCallDetails(createdByUserId: 'other-user'),
            settings: const CallSettings(),
            session: const CallSessionData(),
            users: const {},
            members: const {},
          );

          final ringingData = CallRingingData(
            callCid: ringingCallCid,
            ringing: true,
            metadata: ringingCallMetadata,
          );

          final ringingCall = Call.fromRinging(
            data: ringingData,
            coordinatorClient: mockCoordinatorClient,
            streamVideo: streamVideo,
            networkMonitor: InternetConnection.createInstance(),
          );

          // Act - accept the ringing call (should remove existing active call but not make ringing call active yet)
          await ringingCall.accept();

          // Assert - the existing active call was removed and leave was called on it
          // The ringing call should NOT be active after just accepting (it needs to be joined)
          expect(streamVideo.activeCalls, <Call>[]);
          verify(
            () => mockActiveCall.leave(reason: any(named: 'reason')),
          ).called(1);

          // The ringing call should be in incoming state, not active
          expect(ringingCall.state.value.status, isA<CallStatusIncoming>());
        },
      );

      // An app can open the incoming call's screen as the ring arrives, and
      // the screen joins it while it still rings, before the user answers.
      group('an incoming ring joined before it is accepted', () {
        late MockCall currentCall;
        late Call ringingCall;

        setUp(() {
          currentCall = MockCall();
          when(() => currentCall.callCid).thenReturn(
            StreamCallCid.from(
              id: 'current-call',
              type: StreamCallType.defaultType(),
            ),
          );
          when(
            () => currentCall.leave(reason: any(named: 'reason')),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            () => currentCall.reject(
              reason: any(named: 'reason'),
              initiator: any(named: 'initiator'),
            ),
          ).thenAnswer((_) async => const Result.success(none));

          final ringingCallCid = StreamCallCid.from(
            id: 'ringing-call',
            type: StreamCallType.defaultType(),
          );

          ringingCall = Call.fromRinging(
            data: CallRingingData(
              callCid: ringingCallCid,
              ringing: true,
              metadata: CallMetadata(
                cid: ringingCallCid,
                details: createTestCallDetails(createdByUserId: 'other-user'),
                settings: const CallSettings(),
                session: const CallSessionData(),
                users: const {},
                members: const {},
              ),
            ),
            coordinatorClient: mockCoordinatorClient,
            streamVideo: streamVideo,
            networkMonitor: InternetConnection.createInstance(),
          );
        });

        test('does not replace the call the user is in', () async {
          await streamVideo.state.setActiveCall(currentCall);

          final joining = ringingCall.join();
          await pumpEventQueue();

          expect(streamVideo.activeCalls, [currentCall]);
          expect(ringingCall.isActiveCall, isFalse);
          verifyNever(() => currentCall.leave(reason: any(named: 'reason')));

          // Declining the ring leaves the call alone as well.
          await ringingCall.reject(reason: CallRejectReason.decline());

          expect(await joining, isA<Failure>());
          expect(streamVideo.activeCalls, [currentCall]);
          verifyNever(() => currentCall.leave(reason: any(named: 'reason')));
        });

        test("does not cancel the user's own outgoing ring", () async {
          // The user's outgoing ring is active from the moment it is joined,
          // while it waits for the callee to answer.
          await streamVideo.state.setActiveCall(currentCall);
          await streamVideo.state.setOutgoingCall(currentCall);

          final joining = ringingCall.join();
          await pumpEventQueue();

          expect(streamVideo.activeCalls, [currentCall]);
          expect(streamVideo.state.outgoingCall.value, currentCall);
          verifyNever(() => currentCall.leave(reason: any(named: 'reason')));
          verifyNever(
            () => currentCall.reject(
              reason: any(named: 'reason'),
              initiator: any(named: 'initiator'),
            ),
          );

          await ringingCall.reject(reason: CallRejectReason.decline());

          expect(await joining, isA<Failure>());
          expect(streamVideo.activeCalls, [currentCall]);
          expect(streamVideo.state.outgoingCall.value, currentCall);
          verifyNever(
            () => currentCall.reject(
              reason: any(named: 'reason'),
              initiator: any(named: 'initiator'),
            ),
          );
        });

        test('leaves the call the user is in alone when left', () async {
          await streamVideo.state.setActiveCall(currentCall);

          final joining = ringingCall.join();
          await pumpEventQueue();

          await ringingCall.leave();

          expect(await joining, isA<Failure>());
          expect(streamVideo.activeCalls, [currentCall]);
          verifyNever(() => currentCall.leave(reason: any(named: 'reason')));
        });

        test('replaces the call the user is in once accepted', () async {
          await streamVideo.state.setActiveCall(currentCall);

          final activeCalls = <List<Call>>[];
          final subscription = streamVideo.state.activeCalls.listen(
            activeCalls.add,
          );
          addTearDown(subscription.cancel);

          final joining = ringingCall.join(maxJoinRetries: 1);
          await pumpEventQueue();

          verifyNever(() => currentCall.leave(reason: any(named: 'reason')));

          await ringingCall.accept();
          // The join itself fails here, as the test coordinator cannot join.
          await joining;

          verify(
            () => currentCall.leave(
              reason: any(
                named: 'reason',
                that: isA<DisconnectReasonReplaced>(),
              ),
            ),
          ).called(1);
          // The accepted call took the active slot before its join failed.
          expect(activeCalls, contains(equals([ringingCall])));
        });

        test(
          "cancels the user's own outgoing ring once accepted",
          () async {
            await streamVideo.state.setActiveCall(currentCall);
            await streamVideo.state.setOutgoingCall(currentCall);

            final joining = ringingCall.join(maxJoinRetries: 1);
            await pumpEventQueue();

            await ringingCall.accept();
            await joining;

            verify(
              () => currentCall.reject(
                reason: CallRejectReason.cancel(),
                initiator: LeaveInitiator.app,
              ),
            ).called(1);
            expect(streamVideo.state.outgoingCall.value, isNull);
          },
        );
      });
    });

    group('when allowMultipleActiveCalls is true', () {
      late StreamVideo streamVideo;
      late Call call1;
      late Call call2;
      late Call call3;

      setUp(() {
        streamVideo = StreamVideo.create(
          'test-api-key',
          user: user,
          userToken: userToken,
          options: StreamVideoOptions(
            allowMultipleActiveCalls: true,
            autoConnect: false,
          ),
        );

        call1 = streamVideo.makeCall(
          callType: StreamCallType.defaultType(),
          id: 'call-1',
        );

        call2 = streamVideo.makeCall(
          callType: StreamCallType.defaultType(),
          id: 'call-2',
        );

        call3 = streamVideo.makeCall(
          callType: StreamCallType.defaultType(),
          id: 'call-3',
        );
      });

      tearDown(() async {
        await StreamVideo.reset();
      });

      test('isActiveCall returns true when call is in activeCalls', () async {
        // Arrange - add multiple calls to active calls
        await streamVideo.state.setActiveCall(call1);
        await streamVideo.state.setActiveCall(call2);

        // Assert
        expect(call1.isActiveCall, true);
        expect(call2.isActiveCall, true);
        expect(call3.isActiveCall, false);
      });

      test('activeCall getter throws exception', () {
        // Act & Assert
        expect(
          () => streamVideo.activeCall,
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains(
                'Multiple active calls are enabled, use activeCalls instead',
              ),
            ),
          ),
        );
      });

      test('call correctly identifies when it becomes inactive', () async {
        // Arrange - set calls as active
        await streamVideo.state.setActiveCall(call1);
        await streamVideo.state.setActiveCall(call2);
        expect(call1.isActiveCall, true);
        expect(call2.isActiveCall, true);

        // Act - remove calls from active
        await streamVideo.state.removeActiveCall(call1);
        await streamVideo.state.removeActiveCall(call2);

        // Assert
        expect(call1.isActiveCall, false);
        expect(call2.isActiveCall, false);
      });

      test(
        'accepting call does not replace existing active calls when multiple calls enabled',
        () async {
          // Arrange - create and set a mock call as active first
          final mockActiveCall = MockCall();
          when(() => mockActiveCall.callCid).thenReturn(
            StreamCallCid.from(
              id: 'active-call',
              type: StreamCallType.defaultType(),
            ),
          );
          when(
            () => mockActiveCall.leave(reason: any(named: 'reason')),
          ).thenAnswer((_) async => const Result.success(none));

          await streamVideo.state.setActiveCall(mockActiveCall);
          expect(streamVideo.activeCalls, [mockActiveCall]);

          // Create a second call using Call.fromRinging (simulating incoming call)
          final ringingCallCid = StreamCallCid.from(
            id: 'ringing-call',
            type: StreamCallType.defaultType(),
          );

          final ringingCallMetadata = CallMetadata(
            cid: ringingCallCid,
            details: createTestCallDetails(createdByUserId: 'other-user'),
            settings: const CallSettings(),
            session: const CallSessionData(),
            users: const {},
            members: const {},
          );

          final ringingData = CallRingingData(
            callCid: ringingCallCid,
            ringing: true,
            metadata: ringingCallMetadata,
          );

          final ringingCall = Call.fromRinging(
            data: ringingData,
            coordinatorClient: mockCoordinatorClient,
            streamVideo: streamVideo,
            networkMonitor: InternetConnection.createInstance(),
          );

          // Act - accept the ringing call (should NOT remove existing active call in multiple calls mode)
          await ringingCall.accept();

          // Assert - previous active call should still be active (ringing call is not active yet, requires join)
          expect(streamVideo.activeCalls, contains(mockActiveCall));
          expect(streamVideo.activeCalls.length, 1);
          verifyNever(() => mockActiveCall.leave(reason: any(named: 'reason')));

          // The ringing call should be in incoming state, not joined
          expect(ringingCall.state.value.status, isA<CallStatusIncoming>());
        },
      );
    });
  });
}
