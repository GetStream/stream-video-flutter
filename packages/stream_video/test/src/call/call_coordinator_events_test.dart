import 'dart:async';

import 'package:collection/collection.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../logger/impl/test_logger.dart';
import '../webrtc/fixtures/rtc_manager_fakes.dart';
import 'fixtures/call_test_helpers.dart';
import 'fixtures/data.dart';

void main() {
  setUpAll(() {
    registerMockFallbackValues();
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Future<({Call call, MutableSharedEmitter<StreamVideoEvent> events})>
  setupCallForEventTesting({
    CallStatus? status,
  }) async {
    final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

    final coordinatorClient = setupMockCoordinatorClient(
      events: coordinatorEvents,
    );

    final initialState = createActiveCallState(
      status: status ?? CallStatus.connected(),
    );
    final stateManager = CallStateNotifier(initialState);

    final call = createTestCall(
      coordinatorClient: coordinatorClient,
      stateManager: stateManager,
    );
    await call.getOrCreate();

    return (call: call, events: coordinatorEvents);
  }

  group('Basic coordinator events', () {
    // What a lobby stands on: it shows people arriving and leaving before
    // anyone has joined, and a call nobody joined has no other subscription to
    // the coordinator. Watching the call is what puts one in place.
    test('a watched call emits its events before it is joined', () async {
      final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();
      final coordinatorClient = setupMockCoordinatorClient(
        events: coordinatorEvents,
      );

      final call = createTestCall(coordinatorClient: coordinatorClient);
      await call.getOrCreate();

      final received = <StreamCallEvent>[];
      call.callEvents.listen(received.add);

      coordinatorEvents.emit(
        StreamCallSessionParticipantJoinedEvent(
          call.callCid,
          createdAt: DateTime.now(),
          sessionId: 'session',
          user: SampleCallData.defaultCallUser,
          participant: const CallParticipant(
            userSessionId: 'session-id',
            userId: 'id',
            role: 'user',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(call.state.value.status, isNot(isA<CallStatusJoined>()));
      expect(received, [isA<StreamCallSessionParticipantJoinedEvent>()]);
    });

    // The coordinator delivers the events of every call the user is involved
    // in, to every call. A call's stream is for that call alone, so an app
    // listening to one call is not handed another call's events.
    test('a call does not emit or apply events of another call', () async {
      final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();
      final coordinatorClient = setupMockCoordinatorClient(
        events: coordinatorEvents,
      );

      final call = createTestCall(coordinatorClient: coordinatorClient);
      await call.getOrCreate();

      final received = <StreamCallEvent>[];
      call.callEvents.listen(received.add);

      coordinatorEvents.emit(
        StreamCallRecordingStartedEvent(
          StreamCallCid(cid: 'default:another-call'),
          createdAt: DateTime.now(),
          recordingType: RecordingType.composite,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(received, isEmpty);
      expect(call.state.value.isRecording, isFalse);
    });

    test(
      'permission request event - onPermissionRequest is called when permission request event is emitted',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
        );

        final call = createTestCall(coordinatorClient: coordinatorClient);
        await call.getOrCreate();

        var permissionRequestCalled = false;
        call.onPermissionRequest = (event) {
          permissionRequestCalled = true;
        };

        coordinatorEvents.emit(
          StreamCallPermissionRequestEvent(
            call.callCid,
            createdAt: DateTime.now(),
            permissions: const [CallPermission.sendAudio],
            user: const CallUser(
              id: 'id',
              name: 'name',
              roles: [],
              image: 'image',
            ),
          ),
        );

        await Future<void>.delayed(Duration.zero);
        expect(permissionRequestCalled, isTrue);
      },
    );

    test('an error thrown while handling an event is logged', () async {
      final logger = installRecordingLogger();

      final uncaught = <Object>[];
      await runZonedGuarded(
        () async {
          final setup = await setupCallForEventTesting();
          setup.call.onPermissionRequest = (_) => throw StateError('boom');

          setup.events.emit(
            StreamCallPermissionRequestEvent(
              setup.call.callCid,
              createdAt: DateTime.now(),
              permissions: const [CallPermission.sendAudio],
              user: SampleCallData.defaultCallUser,
            ),
          );
          await Future<void>.delayed(Duration.zero);
        },
        (error, _) => uncaught.add(error),
      );

      expect(uncaught, isEmpty);
      expect(
        logger.errors,
        contains(
          allOf(
            contains('StreamCallPermissionRequestEvent'),
            contains('boom'),
          ),
        ),
      );
    });

    test(
      'call ended event - should disconnect with ended reason',
      () async {
        final setup = await setupCallForEventTesting();

        expect(setup.call.state.value.status, isA<CallStatusActive>());

        setup.events.emit(
          StreamCallEndedEvent(
            setup.call.callCid,
            endedBy: SampleCallData.defaultCallUser,
            type: 'call.ended',
            metadata: SampleCallData.createCallMetadata(),
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.status, isA<CallStatusDisconnected>());
        final status = setup.call.state.value.status as CallStatusDisconnected;
        expect(status.reason, isA<DisconnectReasonEnded>());
        expect(setup.call.state.value.callParticipants, isEmpty);
        expect(
          setup.call.state.value.endedBy,
          SampleCallData.defaultCallUser,
        );
      },
    );

    test(
      'call permissions updated event - should update ownCapabilities',
      () async {
        final setup = await setupCallForEventTesting();

        final initialCapabilities = setup.call.state.value.ownCapabilities;
        final newCapabilities = [
          CallPermission.sendAudio,
          CallPermission.sendVideo,
        ];

        setup.events.emit(
          StreamCallPermissionsUpdatedEvent(
            setup.call.callCid,
            user: SampleCallData.defaultCallUser,
            ownCapabilities: newCapabilities,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(
          setup.call.state.value.ownCapabilities,
          isNot(equals(initialCapabilities)),
        );
        expect(setup.call.state.value.ownCapabilities, equals(newCapabilities));
      },
    );

    test(
      'participant count updated event - should update counts when not connected',
      () async {
        final setup = await setupCallForEventTesting(
          status: CallStatus.idle(),
        );

        // Verify initial counts are zero
        expect(setup.call.state.value.participantCount, equals(0));
        expect(setup.call.state.value.anonymousParticipantCount, equals(0));

        // Emit participant count updated event
        setup.events.emit(
          StreamCallSessionParticipantCountUpdatedEvent(
            setup.call.callCid,
            sessionId: 'test-session-id',
            participantsCountByRole: const {
              'user': 3,
              'admin': 1,
            },
            anonymousParticipantCount: 2,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify counts are updated (sum of all roles + anonymous)
        expect(setup.call.state.value.participantCount, equals(6)); // 3 + 1 + 2
        expect(setup.call.state.value.anonymousParticipantCount, equals(2));
      },
    );

    test(
      'participant count updated event - should be ignored when connected',
      () async {
        final setup = await setupCallForEventTesting();

        // Verify call is in connected status
        expect(setup.call.state.value.status, isA<CallStatusConnected>());

        // Get initial counts
        final initialParticipantCount = setup.call.state.value.participantCount;
        final initialAnonymousCount =
            setup.call.state.value.anonymousParticipantCount;

        // Emit participant count updated event
        setup.events.emit(
          StreamCallSessionParticipantCountUpdatedEvent(
            setup.call.callCid,
            sessionId: 'test-session-id',
            participantsCountByRole: const {
              'user': 10,
              'admin': 2,
            },
            anonymousParticipantCount: 5,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify counts remain unchanged (event should be ignored)
        expect(
          setup.call.state.value.participantCount,
          equals(initialParticipantCount),
        );
        expect(
          setup.call.state.value.anonymousParticipantCount,
          equals(initialAnonymousCount),
        );
      },
    );

    test(
      'user blocked event - should add user to blocked list',
      () async {
        final setup = await setupCallForEventTesting();

        final userToBlock = SampleCallData.testCallUser1;

        expect(setup.call.state.value.blockedUserIds, isEmpty);

        // Emit user blocked event
        setup.events.emit(
          StreamCallUserBlockedEvent(
            setup.call.callCid,
            user: userToBlock,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify user was added to blocked list
        expect(setup.call.state.value.blockedUserIds, contains(userToBlock.id));
      },
    );

    test(
      'user blocked event - should disconnect if current user is blocked',
      () async {
        final setup = await setupCallForEventTesting();

        final currentUser = SampleCallData.defaultCallUser;

        expect(setup.call.state.value.status, isA<CallStatusActive>());

        // Emit user blocked event for current user
        setup.events.emit(
          StreamCallUserBlockedEvent(
            setup.call.callCid,
            user: currentUser,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify call was disconnected
        expect(setup.call.state.value.status, isA<CallStatusDisconnected>());
        final status = setup.call.state.value.status as CallStatusDisconnected;
        expect(status.reason, isA<DisconnectReasonBlocked>());
        expect(setup.call.state.value.blockedUserIds, contains(currentUser.id));
      },
    );

    test(
      'user unblocked event - should remove user from blocked list',
      () async {
        final setup = await setupCallForEventTesting();

        final userToUnblock = SampleCallData.testCallUser1;

        // First block the user
        setup.events.emit(
          StreamCallUserBlockedEvent(
            setup.call.callCid,
            user: userToUnblock,
            createdAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          setup.call.state.value.blockedUserIds,
          contains(userToUnblock.id),
        );

        // Now unblock the user
        setup.events.emit(
          StreamCallUserUnblockedEvent(
            setup.call.callCid,
            user: userToUnblock,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify user was removed from blocked list
        expect(
          setup.call.state.value.blockedUserIds,
          isNot(contains(userToUnblock.id)),
        );
      },
    );
  });

  group('Member change coordinator events', () {
    test(
      'member added event - should add new members to call',
      () async {
        final setup = await setupCallForEventTesting();

        final initialMemberCount = setup.call.state.value.callMembers.length;

        final newMember = SampleCallData.createCallMember(
          userId: SampleCallData.testCallUser2.id,
        );

        // Emit member added event
        setup.events.emit(
          StreamCallMemberAddedEvent(
            setup.call.callCid,
            members: [newMember],
            metadata: SampleCallData.createCallMetadata(
              members: {newMember.userId: newMember},
            ),
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify member was added
        expect(
          setup.call.state.value.callMembers.length,
          equals(initialMemberCount + 1),
        );
        expect(
          setup.call.state.value.callMembers.any(
            (m) => m.userId == SampleCallData.testCallUser2.id,
          ),
          isTrue,
        );
      },
    );

    test(
      'member removed event - should remove members from call',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final user1 = SampleCallData.testCallUser1;
        final user2 = SampleCallData.testCallUser2;

        final members = [
          SampleCallData.createCallMember(userId: user1.id),
          SampleCallData.createCallMember(userId: user2.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              user1.id: members[0],
              user2.id: members[1],
            },
          ),
        );

        final initialState = createActiveCallState(
          status: CallStatus.connected(),
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate();

        expect(call.state.value.callMembers.length, equals(2));

        // Emit member removed event
        coordinatorEvents.emit(
          StreamCallMemberRemovedEvent(
            call.callCid,
            removedMemberIds: [user1.id],
            metadata: SampleCallData.createCallMetadata(),
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify member was removed
        expect(call.state.value.callMembers.length, equals(1));
        expect(
          call.state.value.callMembers.any((m) => m.userId == user1.id),
          isFalse,
        );
        expect(
          call.state.value.callMembers.any((m) => m.userId == user2.id),
          isTrue,
        );
      },
    );

    test(
      'member updated event - should update member roles and custom data',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final user1 = SampleCallData.testCallUser1;

        final members = [
          SampleCallData.createCallMember(userId: user1.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              user1.id: members[0],
            },
          ),
        );

        final initialState = createActiveCallState(
          status: CallStatus.connected(),
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate();

        final initialMember = call.state.value.callMembers.firstWhere(
          (m) => m.userId == user1.id,
        );
        expect(initialMember.roles, equals(['user']));

        // Emit member updated event with new roles
        final updatedMember = CallMember(
          userId: user1.id,
          roles: const ['admin', 'user'],
          custom: const {'updated': true},
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        coordinatorEvents.emit(
          StreamCallMemberUpdatedEvent(
            call.callCid,
            members: [updatedMember],
            metadata: SampleCallData.createCallMetadata(),
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify member was updated
        final updatedMemberState = call.state.value.callMembers.firstWhere(
          (m) => m.userId == user1.id,
        );
        expect(updatedMemberState.roles, equals(['admin', 'user']));
        expect(updatedMemberState.custom, equals({'updated': true}));
      },
    );

    test(
      'member updated permission event - should update capabilities by role',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final user1 = SampleCallData.testCallUser1;

        final members = [
          SampleCallData.createCallMember(userId: user1.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              user1.id: members[0],
            },
          ),
        );

        final initialState = createActiveCallState(
          status: CallStatus.connected(),
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate();

        expect(call.state.value.capabilitiesByRole, isEmpty);

        // Emit member updated permission event
        final capabilitiesByRole = {
          'admin': ['send-audio', 'send-video', 'mute-users'],
          'user': ['send-audio', 'send-video'],
        };

        coordinatorEvents.emit(
          StreamCallMemberUpdatedPermissionEvent(
            call.callCid,
            capabilitiesByRole: capabilitiesByRole,
            updatedMembers: members,
            metadata: SampleCallData.createCallMetadata(),
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify capabilities were updated
        expect(call.state.value.capabilitiesByRole, equals(capabilitiesByRole));
      },
    );
  });

  group('Reaction coordinator events', () {
    test(
      'call reaction event - should set reaction on participant',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        final reactingUser = SampleCallData.testCallUser1;

        final participants = {
          'session-1': CallParticipant(
            userId: currentUser.id,
            userSessionId: 'session-1',
            role: 'user',
          ),
          'session-2': CallParticipant(
            userId: reactingUser.id,
            userSessionId: 'session-2',
            role: 'user',
          ),
        };

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            participants: participants,
          ),
        );

        // Create initial state with participants
        final initialState = createActiveCallState(
          currentByUser: currentUser,
          status: CallStatus.connected(),
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate();

        // Verify no reaction initially
        final participantBefore = call.state.value.callParticipants.firstWhere(
          (p) => p.userId == reactingUser.id,
        );
        expect(participantBefore.reaction, isNull);

        // Emit reaction event
        coordinatorEvents.emit(
          StreamCallReactionEvent(
            call.callCid,
            user: reactingUser,
            reactionType: 'like',
            emojiCode: '👍',
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify reaction is set on participant
        final participantAfter = call.state.value.callParticipants.firstWhere(
          (p) => p.userId == reactingUser.id,
        );
        expect(participantAfter.reaction, isNotNull);
        expect(participantAfter.reaction!.type, equals('like'));
        expect(participantAfter.reaction!.emojiCode, equals('👍'));
        expect(participantAfter.reaction!.user.id, equals(reactingUser.id));
      },
    );

    test(
      'call reaction event - should dismiss reaction after timeout',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        final reactingUser = SampleCallData.testCallUser1;

        final participants = {
          'session-1': CallParticipant(
            userId: currentUser.id,
            userSessionId: 'session-1',
            role: 'user',
          ),
          'session-2': CallParticipant(
            userId: reactingUser.id,
            userSessionId: 'session-2',
            role: 'user',
          ),
        };

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            participants: participants,
          ),
        );

        // Create initial state with custom timeout for faster testing
        final customPreferences = DefaultCallPreferences(
          reactionAutoDismissTime: const Duration(milliseconds: 100),
        );
        final initialState = createActiveCallState(
          currentByUser: currentUser,
          status: CallStatus.connected(),
        ).copyWith(preferences: customPreferences);

        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate();

        // Emit reaction event
        coordinatorEvents.emit(
          StreamCallReactionEvent(
            call.callCid,
            user: reactingUser,
            reactionType: 'like',
            emojiCode: '👍',
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify reaction is set
        var participant = call.state.value.callParticipants.firstWhere(
          (p) => p.userId == reactingUser.id,
        );
        expect(participant.reaction, isNotNull);
        expect(participant.reaction!.type, equals('like'));

        // Wait for reaction to be auto-dismissed
        await Future<void>.delayed(const Duration(milliseconds: 150));

        // Verify reaction is cleared
        participant = call.state.value.callParticipants.firstWhere(
          (p) => p.userId == reactingUser.id,
        );
        expect(participant.reaction, isNull);
      },
    );
  });

  group('State change coordinator events', () {
    test(
      'call recording started event - should set isRecording to true',
      () async {
        final setup = await setupCallForEventTesting();

        expect(setup.call.state.value.isRecording, isFalse);

        setup.events.emit(
          StreamCallRecordingStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
            recordingType: RecordingType.composite,
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isRecording, isTrue);
      },
    );

    test(
      'call recording stopped event - should set isRecording to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start recording
        setup.events.emit(
          StreamCallRecordingStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
            recordingType: RecordingType.composite,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isRecording, isTrue);

        // Then stop recording
        setup.events.emit(
          StreamCallRecordingStoppedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
            recordingType: RecordingType.composite,
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isRecording, isFalse);
      },
    );

    test(
      'call recording failed event - should set isRecording to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start recording
        setup.events.emit(
          StreamCallRecordingStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
            recordingType: RecordingType.composite,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isRecording, isTrue);

        // Then recording fails
        setup.events.emit(
          StreamCallRecordingFailedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
            recordingType: RecordingType.composite,
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isRecording, isFalse);
      },
    );

    test(
      'call transcription started event - should set isTranscribing to true',
      () async {
        final setup = await setupCallForEventTesting();

        expect(setup.call.state.value.isTranscribing, isFalse);

        setup.events.emit(
          StreamCallTranscriptionStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isTranscribing, isTrue);
      },
    );

    test(
      'call transcription stopped event - should set isTranscribing to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start transcription
        setup.events.emit(
          StreamCallTranscriptionStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isTranscribing, isTrue);

        // Then stop transcription
        setup.events.emit(
          StreamCallTranscriptionStoppedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isTranscribing, isFalse);
      },
    );

    test(
      'call transcription failed event - should set isTranscribing to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start transcription
        setup.events.emit(
          StreamCallTranscriptionStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isTranscribing, isTrue);

        // Then transcription fails
        setup.events.emit(
          StreamCallTranscriptionFailedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isTranscribing, isFalse);
      },
    );

    test(
      'call closed captions started event - should set isCaptioning to true',
      () async {
        final setup = await setupCallForEventTesting();

        expect(setup.call.state.value.isCaptioning, isFalse);

        setup.events.emit(
          StreamCallClosedCaptionsStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isCaptioning, isTrue);
      },
    );

    test(
      'call closed captions stopped event - should set isCaptioning to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start closed captions
        setup.events.emit(
          StreamCallClosedCaptionsStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isCaptioning, isTrue);

        // Then stop closed captions
        setup.events.emit(
          StreamCallClosedCaptionsStoppedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isCaptioning, isFalse);
      },
    );

    test(
      'call closed captions failed event - should set isCaptioning to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start closed captions
        setup.events.emit(
          StreamCallClosedCaptionsStartedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isCaptioning, isTrue);

        // Then closed captions fail
        setup.events.emit(
          StreamCallClosedCaptionsFailedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isCaptioning, isFalse);
      },
    );

    test(
      'call broadcasting started event - should set isBroadcasting to true',
      () async {
        final setup = await setupCallForEventTesting();

        expect(setup.call.state.value.isBroadcasting, isFalse);

        setup.events.emit(
          StreamCallBroadcastingStartedEvent(
            setup.call.callCid,
            hlsPlaylistUrl: 'https://example.com/hls/playlist.m3u8',
            metadata: SampleCallData.createCallMetadata(),
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isBroadcasting, isTrue);
      },
    );

    test(
      'call broadcasting stopped event - should set isBroadcasting to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start broadcasting
        setup.events.emit(
          StreamCallBroadcastingStartedEvent(
            setup.call.callCid,
            hlsPlaylistUrl: 'https://example.com/hls/playlist.m3u8',
            metadata: SampleCallData.createCallMetadata(),
            createdAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isBroadcasting, isTrue);

        // Then stop broadcasting
        setup.events.emit(
          StreamCallBroadcastingStoppedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isBroadcasting, isFalse);
      },
    );

    test(
      'call broadcasting failed event - should set isBroadcasting to false',
      () async {
        final setup = await setupCallForEventTesting();

        // First start broadcasting
        setup.events.emit(
          StreamCallBroadcastingStartedEvent(
            setup.call.callCid,
            hlsPlaylistUrl: 'https://example.com/hls/playlist.m3u8',
            metadata: SampleCallData.createCallMetadata(),
            createdAt: DateTime.now(),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(setup.call.state.value.isBroadcasting, isTrue);

        // Then broadcasting fails
        setup.events.emit(
          StreamCallBroadcastingFailedEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(setup.call.state.value.isBroadcasting, isFalse);
      },
    );
  });

  group('Call Metadata Events', () {
    Future<void> testMetadataEvent({
      required String eventName,
      required StreamCallEvent Function(
        StreamCallCid callCid,
        CallMetadata metadata,
        DateTime createdAt,
      )
      createEvent,
      Map<String, List<String>>? capabilitiesByRole,
    }) async {
      final setup = await setupCallForEventTesting();

      // Create metadata with changes
      final metadata = SampleCallData.createCallMetadata(
        recording: true,
        broadcasting: true,
      );

      // Emit the event
      setup.events.emit(
        createEvent(setup.call.callCid, metadata, DateTime.now()),
      );

      await Future<void>.delayed(Duration.zero);

      // Verify metadata was applied
      expect(setup.call.state.value.isRecording, isTrue);
      expect(setup.call.state.value.isBroadcasting, isTrue);

      if (capabilitiesByRole != null) {
        expect(
          setup.call.state.value.capabilitiesByRole,
          equals(capabilitiesByRole),
        );
      }
    }

    test(
      'call updated event - should update metadata and capabilities',
      () async {
        final capabilitiesByRole = {
          'admin': ['send-audio', 'send-video', 'mute-users'],
          'user': ['send-audio', 'send-video'],
        };

        await testMetadataEvent(
          eventName: 'call updated',
          createEvent: (callCid, metadata, createdAt) => StreamCallUpdatedEvent(
            callCid,
            metadata: metadata,
            capabilitiesByRole: capabilitiesByRole,
            createdAt: createdAt,
          ),
          capabilitiesByRole: capabilitiesByRole,
        );
      },
    );

    test(
      'call live started event - should update metadata',
      () async {
        await testMetadataEvent(
          eventName: 'call live started',
          createEvent: (callCid, metadata, createdAt) =>
              StreamCallLiveStartedEvent(
                callCid,
                metadata: metadata,
                createdAt: createdAt,
              ),
        );
      },
    );

    test(
      'call ringing event - should update metadata',
      () async {
        await testMetadataEvent(
          eventName: 'call ringing',
          createEvent: (callCid, metadata, createdAt) => StreamCallRingingEvent(
            callCid,
            video: true,
            sessionId: 'test-session-id',
            createdAt: createdAt,
            ringing: true,
            metadata: metadata,
          ),
        );
      },
    );

    test(
      'call missed event - should update metadata',
      () async {
        await testMetadataEvent(
          eventName: 'call missed',
          createEvent: (callCid, metadata, createdAt) => StreamCallMissedEvent(
            callCid,
            sessionId: 'test-session-id',
            metadata: metadata,
            callUser: SampleCallData.testCallUser1,
            members: const [],
            createdAt: createdAt,
          ),
        );
      },
    );

    test(
      'call session ended event - should update metadata but not members',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final user1 = SampleCallData.testCallUser1;
        final user2 = SampleCallData.testCallUser2;

        final members = [
          SampleCallData.createCallMember(userId: user1.id),
          SampleCallData.createCallMember(userId: user2.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              user1.id: members[0],
              user2.id: members[1],
            },
          ),
        );

        final initialState = createActiveCallState(
          status: CallStatus.connected(),
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate();

        // Verify we have 2 members initially
        expect(call.state.value.callMembers.length, equals(2));
        final initialMemberIds = call.state.value.callMembers
            .map((m) => m.userId)
            .toList();

        // Create metadata with empty members (this should NOT update members)
        final metadata = SampleCallData.createCallMetadata(
          recording: true,
        );

        // Emit session ended event
        coordinatorEvents.emit(
          StreamCallSessionEndedEvent(
            call.callCid,
            sessionId: 'test-session-id',
            metadata: metadata,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify metadata was updated (recording is true)
        expect(call.state.value.isRecording, isTrue);

        // Verify members were NOT updated (still have 2 members)
        expect(call.state.value.callMembers.length, equals(2));
        expect(
          call.state.value.callMembers.map((m) => m.userId).toList(),
          equals(initialMemberIds),
        );
      },
    );

    test(
      'call session started event - should update metadata but not members',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final user1 = SampleCallData.testCallUser1;
        final user2 = SampleCallData.testCallUser2;

        final members = [
          SampleCallData.createCallMember(userId: user1.id),
          SampleCallData.createCallMember(userId: user2.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              user1.id: members[0],
              user2.id: members[1],
            },
          ),
        );

        final initialState = createActiveCallState(
          status: CallStatus.connected(),
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate();

        // Verify we have 2 members initially
        expect(call.state.value.callMembers.length, equals(2));
        final initialMemberIds = call.state.value.callMembers
            .map((m) => m.userId)
            .toList();

        // Create metadata with empty members (this should NOT update members)
        final metadata = SampleCallData.createCallMetadata(
          broadcasting: true,
        );

        // Emit session started event
        coordinatorEvents.emit(
          StreamCallSessionStartedEvent(
            call.callCid,
            sessionId: 'test-session-id',
            metadata: metadata,
            createdAt: DateTime.now(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify metadata was updated (broadcasting is true)
        expect(call.state.value.isBroadcasting, isTrue);

        // Verify members were NOT updated (still have 2 members)
        expect(call.state.value.callMembers.length, equals(2));
        expect(
          call.state.value.callMembers.map((m) => m.userId).toList(),
          equals(initialMemberIds),
        );
      },
    );
  });

  group('Closed Captions Events', () {
    test('leaving clears the captions', () async {
      final setup = await setupCallForEventTesting();

      setup.events.emit(
        StreamCallClosedCaptionsEvent(
          setup.call.callCid,
          createdAt: DateTime.now(),
          startTime: DateTime.now(),
          endTime: DateTime.now().add(const Duration(seconds: 3)),
          speakerId: 'speaker1',
          text: 'Hello',
          user: SampleCallData.testCallUser1,
          language: 'en',
          translated: false,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(await setup.call.closedCaptions.first, hasLength(1));

      await setup.call.leave();

      expect(await setup.call.closedCaptions.first, isEmpty);
    });

    test(
      'closed caption event - should add caption to queue',
      () async {
        final setup = await setupCallForEventTesting();

        // Verify queue is initially empty
        expect(setup.call.closedCaptions, emits(isEmpty));

        // Emit a closed caption event
        setup.events.emit(
          StreamCallClosedCaptionsEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
            startTime: DateTime.now(),
            endTime: DateTime.now().add(const Duration(seconds: 3)),
            speakerId: 'speaker1',
            text: 'Hello, this is a test caption',
            user: SampleCallData.testCallUser1,
            language: 'en',
            translated: false,
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify caption was added to queue
        final captions = await setup.call.closedCaptions.first;
        expect(captions.length, equals(1));
        expect(captions.first.speakerId, equals('speaker1'));
        expect(captions.first.text, equals('Hello, this is a test caption'));
      },
    );

    test(
      'closed caption event - should ignore duplicate captions',
      () async {
        final setup = await setupCallForEventTesting();

        final startTime = DateTime.now();
        final event = StreamCallClosedCaptionsEvent(
          setup.call.callCid,
          createdAt: DateTime.now(),
          startTime: startTime,
          endTime: startTime.add(const Duration(seconds: 3)),
          speakerId: 'speaker1',
          text: 'Duplicate caption',
          user: SampleCallData.testCallUser1,
          language: 'en',
          translated: false,
        );

        // Emit the first caption
        setup.events.emit(event);
        await Future<void>.delayed(Duration.zero);

        var captions = await setup.call.closedCaptions.first;
        expect(captions.length, equals(1));

        // Emit the same caption again (duplicate)
        setup.events.emit(event);
        await Future<void>.delayed(Duration.zero);

        // Verify caption was not added again
        captions = await setup.call.closedCaptions.first;
        expect(captions.length, equals(1));
      },
    );

    test(
      'closed caption event - should limit queue to visible captions count',
      () async {
        final setup = await setupCallForEventTesting();

        // Default visibleCaptions is 2, so add 3 captions
        for (var i = 0; i < 3; i++) {
          setup.events.emit(
            StreamCallClosedCaptionsEvent(
              setup.call.callCid,
              createdAt: DateTime.now(),
              startTime: DateTime.now().add(Duration(milliseconds: i)),
              endTime: DateTime.now().add(
                Duration(seconds: 3, milliseconds: i),
              ),
              speakerId: 'speaker$i',
              text: 'Caption $i',
              user: SampleCallData.testCallUser1,
              language: 'en',
              translated: false,
            ),
          );
          await Future<void>.delayed(Duration.zero);
        }

        // Verify only the last 2 captions are kept (default visible count is 2)
        final captions = await setup.call.closedCaptions.first;
        expect(captions.length, equals(2));
        expect(captions[0].text, equals('Caption 1'));
        expect(captions[1].text, equals('Caption 2'));
      },
    );

    test(
      'closed caption event - should remove caption after visibility duration',
      () async {
        final setup = await setupCallForEventTesting();

        // Emit a caption
        setup.events.emit(
          StreamCallClosedCaptionsEvent(
            setup.call.callCid,
            createdAt: DateTime.now(),
            startTime: DateTime.now(),
            endTime: DateTime.now().add(const Duration(seconds: 3)),
            speakerId: 'speaker1',
            text: 'Temporary caption',
            user: SampleCallData.testCallUser1,
            language: 'en',
            translated: false,
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify caption was added
        var captions = await setup.call.closedCaptions.first;
        expect(captions.length, equals(1));

        // Wait for the visibility duration (default is 2700ms)
        await Future<void>.delayed(const Duration(milliseconds: 2800));

        // Verify caption was removed
        captions = await setup.call.closedCaptions.first;
        expect(captions, isEmpty);
      },
    );
  });

  group('Ringing Call Events', () {
    test(
      'call rejected event - should update rejected member with callRejectedAt timestamp',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final members = [
          SampleCallData.createCallMember(
            userId: SampleCallData.defaultUserInfo.id,
          ),
          SampleCallData.createCallMember(
            userId: SampleCallData.testCallUser1.id,
          ),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              SampleCallData.defaultUserInfo.id: members.first,
              SampleCallData.testCallUser1.id: members.last,
            },
          ),
        );

        final initialState = createActiveCallState(
          currentByUser: SampleCallData.defaultCallUser,
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate(
          memberIds: members.map((m) => m.userId).toList(),
        );

        expect(
          stateManager.callState.callMembers
              .firstWhereOrNull(
                (m) => m.userId == SampleCallData.testCallUser1.id,
              )
              ?.callRejectedAt,
          isNull,
        );

        final rejectedTime = DateTime.now();
        coordinatorEvents.emit(
          StreamCallRejectedEvent(
            call.callCid,
            rejectedBy: SampleCallData.testCallUser1,
            createdAt: rejectedTime,
            metadata: SampleCallData.createCallMetadata(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(
          stateManager.callState.callMembers
              .firstWhereOrNull(
                (m) => m.userId == SampleCallData.testCallUser1.id,
              )
              ?.callRejectedAt,
          equals(rejectedTime),
        );
      },
    );

    test(
      'call rejected event - should disconnect when user is creator and all other members rejected',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        final user1 = SampleCallData.testCallUser1;
        final user2 = SampleCallData.testCallUser2;

        final members = [
          SampleCallData.createCallMember(userId: currentUser.id),
          SampleCallData.createCallMember(userId: user1.id),
          SampleCallData.createCallMember(userId: user2.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              currentUser.id: members[0],
              user1.id: members[1],
              user2.id: members[2],
            },
            createdByUser: currentUser,
          ),
        );

        final initialState = createActiveCallState(
          currentByUser: currentUser,
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate(
          ringing: true,
          memberIds: members.map((m) => m.userId).toList(),
        );

        // All other members rejected
        final rejectedTime = DateTime.now();
        coordinatorEvents.emit(
          StreamCallRejectedEvent(
            call.callCid,
            rejectedBy: user1,
            createdAt: rejectedTime,
            metadata: SampleCallData.createCallMetadata(
              rejectedBy: {
                user1.id: rejectedTime,
                user2.id: rejectedTime,
              },
              createdByUser: currentUser,
            ),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(stateManager.callState.status, isA<CallStatusDisconnected>());
        final status = stateManager.callState.status as CallStatusDisconnected;
        expect(status.reason, isA<DisconnectReasonRejected>());
        expect(stateManager.callState.sessionId, isEmpty);
        expect(stateManager.callState.callParticipants, isEmpty);
      },
    );

    test(
      'call rejected event - should not disconnect when user is creator and some members have not rejected',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        final user1 = SampleCallData.testCallUser1;
        final user2 = SampleCallData.testCallUser2;

        final members = [
          SampleCallData.createCallMember(userId: currentUser.id),
          SampleCallData.createCallMember(userId: user1.id),
          SampleCallData.createCallMember(userId: user2.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              currentUser.id: members[0],
              user1.id: members[1],
              user2.id: members[2],
            },
            createdByUser: currentUser, // Current user is creator
          ),
        );

        final initialState = createActiveCallState(
          currentByUser: currentUser,
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate(
          ringing: true,
          memberIds: members.map((m) => m.userId).toList(),
        );

        // Only one member rejected, another hasn't
        final rejectedTime = DateTime.now();
        coordinatorEvents.emit(
          StreamCallRejectedEvent(
            call.callCid,
            rejectedBy: user1,
            createdAt: rejectedTime,
            metadata: SampleCallData.createCallMetadata(
              rejectedBy: {
                user1.id: rejectedTime, // Only user1 rejected, user2 hasn't
              },
              createdByUser: currentUser,
            ),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(stateManager.callState.status, isA<CallStatusActive>());
      },
    );

    test(
      'call rejected event - should disconnect when user is not creator and creator rejected',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        const creator = CallUser(
          id: 'creator-user-id',
          name: 'Creator',
          roles: ['creator'],
          image: 'creator-image',
        );

        final members = [
          SampleCallData.createCallMember(userId: creator.id),
          SampleCallData.createCallMember(userId: currentUser.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              creator.id: members[0],
              currentUser.id: members[1],
            },
            createdByUser: creator, // Creator is different from current user
          ),
        );

        final initialState = createActiveCallState(
          currentByUser: currentUser,
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate(
          ringing: true,
          memberIds: members.map((m) => m.userId).toList(),
        );

        // Current user is not the creator, and creator rejected
        final rejectedTime = DateTime.now();
        coordinatorEvents.emit(
          StreamCallRejectedEvent(
            call.callCid,
            rejectedBy: creator,
            createdAt: rejectedTime,
            metadata: SampleCallData.createCallMetadata(
              rejectedBy: {
                creator.id: rejectedTime,
              },
              createdByUser: creator,
            ),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        expect(stateManager.callState.status, isA<CallStatusDisconnected>());
        final status = stateManager.callState.status as CallStatusDisconnected;
        expect(status.reason, isA<DisconnectReasonRejected>());
        expect(stateManager.callState.sessionId, isEmpty);
        expect(stateManager.callState.callParticipants, isEmpty);
      },
    );

    test(
      'call rejected event - should preserve other members state when updating rejected member',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        final user1 = SampleCallData.testCallUser1;
        final user2 = SampleCallData.testCallUser2;

        final members = [
          SampleCallData.createCallMember(userId: currentUser.id),
          SampleCallData.createCallMember(userId: user1.id),
          SampleCallData.createCallMember(userId: user2.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              currentUser.id: members[0],
              user1.id: members[1],
              user2.id: members[2],
            },
            createdByUser: currentUser,
          ),
        );

        final initialState = createActiveCallState(
          currentByUser: currentUser,
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate(
          memberIds: members.map((m) => m.userId).toList(),
        );

        final initialMembersCount = stateManager.callState.callMembers.length;

        final rejectedTime = DateTime.now();
        coordinatorEvents.emit(
          StreamCallRejectedEvent(
            call.callCid,
            rejectedBy: user1,
            createdAt: rejectedTime,
            metadata: SampleCallData.createCallMetadata(
              rejectedBy: {user1.id: rejectedTime},
              createdByUser: currentUser,
            ),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Member count should remain the same
        expect(
          stateManager.callState.callMembers.length,
          equals(initialMembersCount),
        );

        // Only the rejected member should have callRejectedAt
        final rejectedMembers = stateManager.callState.callMembers
            .where((m) => m.callRejectedAt != null)
            .toList();
        expect(rejectedMembers.length, equals(1));
        expect(rejectedMembers.first.userId, equals(user1.id));
      },
    );

    test(
      'call rejected event - should not disconnect when not in ringing flow '
      '(member rung mid-call)',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        final user1 = SampleCallData.testCallUser1;

        final members = [
          SampleCallData.createCallMember(userId: currentUser.id),
          SampleCallData.createCallMember(userId: user1.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              currentUser.id: members[0],
              user1.id: members[1],
            },
            createdByUser: currentUser,
          ),
        );

        final initialState = createActiveCallState(
          currentByUser: currentUser,
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );

        // Non-ringing flow: the call is established normally and members are
        // rung mid-call via Call.ring(), so a rejection must not tear it down.
        await call.getOrCreate(
          memberIds: members.map((m) => m.userId).toList(),
        );

        expect(call.state.value.isRingingFlow, isFalse);
        expect(call.state.value.status, isA<CallStatusActive>());

        // Even though the creator is the current user and the only other member
        // rejects, the call should stay active outside the ringing flow.
        final rejectedTime = DateTime.now();
        coordinatorEvents.emit(
          StreamCallRejectedEvent(
            call.callCid,
            rejectedBy: user1,
            createdAt: rejectedTime,
            metadata: SampleCallData.createCallMetadata(
              rejectedBy: {user1.id: rejectedTime},
              createdByUser: currentUser,
            ),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Call stays active; only the member is marked as rejected.
        expect(call.state.value.status, isA<CallStatusActive>());
        expect(
          call.state.value.callMembers
              .firstWhereOrNull((m) => m.userId == user1.id)
              ?.callRejectedAt,
          equals(rejectedTime),
        );
      },
    );

    test(
      'call accepted event - should update accepted member with callAcceptedAt timestamp and status',
      () async {
        final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

        final currentUser = SampleCallData.defaultCallUser;
        final acceptingUser = SampleCallData.testCallUser1;

        final members = [
          SampleCallData.createCallMember(userId: currentUser.id),
          SampleCallData.createCallMember(userId: acceptingUser.id),
        ];

        final coordinatorClient = setupMockCoordinatorClient(
          events: coordinatorEvents,
          getOrCreateCallResult: SampleCallData.createCallReceivedOrCreatedData(
            members: {
              currentUser.id: members[0],
              acceptingUser.id: members[1],
            },
            createdByUser: currentUser,
          ),
        );

        final initialState = createActiveCallState(
          currentByUser: currentUser,
          status: CallStatus.outgoing(),
        );
        final stateManager = CallStateNotifier(initialState);

        final call = createTestCall(
          coordinatorClient: coordinatorClient,
          stateManager: stateManager,
        );
        await call.getOrCreate(
          memberIds: members.map((m) => m.userId).toList(),
        );

        expect(
          stateManager.callState.callMembers
              .firstWhereOrNull(
                (m) => m.userId == acceptingUser.id,
              )
              ?.callAcceptedAt,
          isNull,
        );

        final acceptedTime = DateTime.now();
        coordinatorEvents.emit(
          StreamCallAcceptedEvent(
            call.callCid,
            acceptedBy: acceptingUser,
            createdAt: acceptedTime,
            metadata: SampleCallData.createCallMetadata(),
          ),
        );

        await Future<void>.delayed(Duration.zero);

        // Verify the member's callAcceptedAt is updated
        expect(
          stateManager.callState.callMembers
              .firstWhereOrNull(
                (m) => m.userId == acceptingUser.id,
              )
              ?.callAcceptedAt,
          equals(acceptedTime),
        );

        // Verify status changed to outgoing with acceptedByCallee: true
        expect(stateManager.callState.status, isA<CallStatusOutgoing>());
        final status = stateManager.callState.status as CallStatusOutgoing;
        expect(status.acceptedByCallee, isTrue);
      },
    );
  });

  group('Video moderation events', () {
    final currentUserId = SampleCallData.defaultUserInfo.id;

    Future<({Call call, MutableSharedEmitter<StreamVideoEvent> events})>
    setupModeratedCall(VideoModerationConfig config) async {
      final coordinatorEvents = MutableSharedEmitter<StreamVideoEvent>();

      final initialState = createActiveCallState().copyWith(
        preferences: DefaultCallPreferences(videoModerationConfig: config),
      );

      final call = createTestCall(
        coordinatorClient: setupMockCoordinatorClient(
          events: coordinatorEvents,
        ),
        stateManager: CallStateNotifier(initialState),
      );
      await call.getOrCreate();

      return (call: call, events: coordinatorEvents);
    }

    StreamCallModerationBlurEvent blurEvent(Call call, String userId) {
      return StreamCallModerationBlurEvent(
        call.callCid,
        createdAt: DateTime.now(),
        userId: userId,
      );
    }

    test('a warning for the current user reaches onWarning', () async {
      final warnings = <String>[];
      final (:call, :events) = await setupModeratedCall(
        VideoModerationConfig(onWarning: warnings.add),
      );

      events
        ..emit(
          StreamCallModerationWarningEvent(
            call.callCid,
            createdAt: DateTime.now(),
            userId: 'someone-else',
            message: 'not for me',
          ),
        )
        ..emit(
          StreamCallModerationWarningEvent(
            call.callCid,
            createdAt: DateTime.now(),
            userId: currentUserId,
            message: 'for me',
          ),
        );
      await Future<void>.delayed(Duration.zero);

      expect(warnings, ['for me']);
    });

    test('a blur for the current user blurs the camera in use', () async {
      var applied = 0;
      final blur = _RecordingVideoFilter();
      final (:call, :events) = await setupModeratedCall(
        VideoModerationConfig(filter: blur, onApply: () => applied++),
      );
      await call.applyLocalFilters(fakeCameraTrack('cam'));

      events.emit(blurEvent(call, currentUserId));
      await Future<void>.delayed(Duration.zero);

      expect(call.state.value.isVideoModerated, isTrue);
      expect(applied, 1);
      expect(blur.applied, 1);
    });

    test('a blur that fails on the camera turns the camera off', () async {
      final logger = installRecordingLogger();
      final (:call, :events) = await setupModeratedCall(
        VideoModerationConfig(filter: _FailingVideoFilter()),
      );
      await call.applyLocalFilters(fakeCameraTrack('cam'));

      events.emit(blurEvent(call, currentUserId));
      await Future<void>.delayed(Duration.zero);

      expect(call.state.value.isVideoModerated, isTrue);
      expect(logger.errors, contains(contains('turning the camera off')));
    });

    test('a capture made while the blur fails is not sent', () async {
      final (:call, :events) = await setupModeratedCall(
        VideoModerationConfig(filter: _FailingVideoFilter()),
      );
      events.emit(blurEvent(call, currentUserId));
      await Future<void>.delayed(Duration.zero);

      await expectLater(
        call.applyLocalFilters(fakeCameraTrack('cam')),
        throwsException,
      );
    });

    test('a blur for another user is ignored', () async {
      var applied = 0;
      final (:call, :events) = await setupModeratedCall(
        VideoModerationConfig(
          filter: _RecordingVideoFilter(),
          onApply: () => applied++,
        ),
      );

      events.emit(blurEvent(call, 'someone-else'));
      await Future<void>.delayed(Duration.zero);

      expect(call.state.value.isVideoModerated, isFalse);
      expect(applied, 0);
    });

    test('a disabled config ignores a blur', () async {
      final (:call, :events) = await setupModeratedCall(
        const VideoModerationConfig.disabled(),
      );

      events.emit(blurEvent(call, currentUserId));
      await Future<void>.delayed(Duration.zero);

      expect(call.state.value.isVideoModerated, isFalse);
    });

    test('a muting blur blocks turning the camera and mic back on', () async {
      final (:call, :events) = await setupModeratedCall(
        const VideoModerationConfig.mute(),
      );

      events.emit(blurEvent(call, currentUserId));
      await Future<void>.delayed(Duration.zero);

      final camera = await call.setCameraEnabled(enabled: true);
      final mic = await call.setMicrophoneEnabled(enabled: true);

      expect(
        camera.getErrorOrNull()?.message,
        'Blocked by video moderation',
      );
      expect(mic.getErrorOrNull()?.message, 'Blocked by video moderation');
    });

    test('a blur with a duration clears itself', () {
      fakeAsync((async) {
        var cleared = 0;
        final blur = _RecordingVideoFilter();
        late final Call call;
        late final MutableSharedEmitter<StreamVideoEvent> events;
        setupModeratedCall(
          VideoModerationConfig(
            filter: blur,
            duration: const Duration(seconds: 5),
            onClear: () => cleared++,
          ),
        ).then((it) => (call: call, events: events) = it);
        async.flushMicrotasks();
        call.applyLocalFilters(fakeCameraTrack('cam'));
        async.flushMicrotasks();

        events.emit(blurEvent(call, currentUserId));
        async.flushMicrotasks();
        expect(call.state.value.isVideoModerated, isTrue);
        expect(blur.attached, 1);

        async.elapse(const Duration(seconds: 5));

        expect(call.state.value.isVideoModerated, isFalse);
        expect(cleared, 1);
        expect(blur.attached, 0);
      });
    });

    test('clearModerationBlur does nothing when not moderated', () async {
      var cleared = 0;
      final (:call, events: _) = await setupModeratedCall(
        VideoModerationConfig(
          filter: _RecordingVideoFilter(),
          onClear: () => cleared++,
        ),
      );

      call.clearModerationBlur();

      expect(cleared, 0);
    });

    test('leaving cancels a pending timed clear and stops the blur', () async {
      const duration = Duration(hours: 1);
      final timers = <Timer>[];
      final blur = _RecordingVideoFilter();

      // Records the timers the call creates, so the test can check the timed
      // clear is cancelled without waiting for it.
      await runZoned(
        () async {
          final (:call, :events) = await setupModeratedCall(
            VideoModerationConfig(filter: blur, duration: duration),
          );

          events.emit(blurEvent(call, currentUserId));
          await Future<void>.delayed(Duration.zero);
          await call.applyLocalFilters(fakeCameraTrack('cam'));
          await call.leave();
        },
        zoneSpecification: ZoneSpecification(
          createTimer: (self, parent, zone, timerDuration, callback) {
            final timer = parent.createTimer(zone, timerDuration, callback);
            if (timerDuration == duration) timers.add(timer);
            return timer;
          },
        ),
      );

      expect(timers, hasLength(1));
      expect(timers.single.isActive, isFalse);
      // Leaving stops the filters on the captures.
      expect(blur.stopped, 1);
    });
  });
}

final class _RecordingVideoFilter extends VideoFilter {
  int applied = 0;
  int stopped = 0;

  /// How many captures the filter is on now.
  int get attached => applied - stopped;

  @override
  Future<MediaStreamFilterResult> apply(MediaStreamFilterInput input) async {
    applied++;
    return MediaStreamFilterResult(input.stream, stop: (_) => stopped++);
  }
}

final class _FailingVideoFilter extends VideoFilter {
  @override
  Future<MediaStreamFilterResult> apply(MediaStreamFilterInput input) async {
    throw Exception('blur failed');
  }
}
