import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/shared_emitter.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';
import 'fixtures/data.dart';

/// Pins the ring id a call keeps and sends back: taken from the ring that
/// built it, from a newer ring event and from the responses to the requests
/// that ring, sent on the call's accept, reject and join, and forgotten once
/// the call is left. A call that knows of no ring sends none.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  group('an incoming call', () {
    final callCid = StreamCallCid.from(
      id: 'ringing-call',
      type: StreamCallType.defaultType(),
    );

    late StreamVideo streamVideo;
    late MockCoordinatorClient client;
    late MutableSharedEmitterImpl<CoordinatorEvent> events;

    CallMetadata metadata() => CallMetadata(
      cid: callCid,
      details: createTestCallDetails(createdByUserId: 'other-user'),
      settings: const CallSettings(),
      session: const CallSessionData(),
      users: const {},
      members: const {},
    );

    CallRingingData ring({String? ringId}) => CallRingingData(
      callCid: callCid,
      ringing: true,
      metadata: metadata(),
      ringId: ringId,
    );

    Call incomingCall({String? ringId}) => Call.fromRinging(
      data: ring(ringId: ringId),
      coordinatorClient: client,
      streamVideo: streamVideo,
      networkMonitor: InternetConnection.createInstance(),
    );

    setUp(() {
      events = MutableSharedEmitterImpl<CoordinatorEvent>();
      client = setupMockCoordinatorClient(events: events);
      when(
        () => client.acceptCall(
          cid: any(named: 'cid'),
          ringId: any(named: 'ringId'),
        ),
      ).thenAnswer((_) async => const Result.success(none));
      when(
        () => client.rejectCall(
          cid: any(named: 'cid'),
          reason: any(named: 'reason'),
          ringId: any(named: 'ringId'),
        ),
      ).thenAnswer((_) async => const Result.success(none));

      streamVideo = StreamVideo.create(
        'test-api-key',
        user: User.regular(userId: 'test-user', name: 'Test User'),
        userToken:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiSm9obiBEb2UifQ.hrrtiYCtfs2cowE2sx2dypxoXhsEE8pQl-V6Nq4i8qU',
        options: StreamVideoOptions(
          allowMultipleActiveCalls: true,
          autoConnect: false,
        ),
      );
    });

    tearDown(() async {
      await events.close();
      await StreamVideo.reset();
    });

    test('keeps the ring id of the ring that built it', () {
      final call = incomingCall(ringId: 'ring-1');

      expect(call.state.value.ringId, 'ring-1');
    });

    test('the accept sends the ring id', () async {
      final call = incomingCall(ringId: 'ring-1');

      await call.accept();

      verify(
        () => client.acceptCall(cid: callCid, ringId: 'ring-1'),
      ).called(1);
    });

    test('the reject sends the ring id, then the leave forgets it', () async {
      final call = incomingCall(ringId: 'ring-1');

      await call.reject(reason: CallRejectReason.decline());

      verify(
        () => client.rejectCall(
          cid: callCid,
          reason: 'decline',
          ringId: 'ring-1',
        ),
      ).called(1);
      expect(call.state.value.ringId, isNull);
    });

    test('without a ring id, nothing is sent for it', () async {
      final call = incomingCall();

      await call.accept();
      await call.reject(reason: CallRejectReason.decline());

      verify(() => client.acceptCall(cid: callCid)).called(1);
      verify(
        () => client.rejectCall(cid: callCid, reason: 'decline'),
      ).called(1);
    });
  });

  group('a ring event the client receives', () {
    final callCid = StreamCallCid(cid: 'default:ringing-call');
    late StreamVideo streamVideo;

    CoordinatorCallRingingEvent ring({String? ringId}) =>
        CoordinatorCallRingingEvent(
          data: CallRingingData(
            callCid: callCid,
            ringing: true,
            metadata: CallMetadata(
              cid: callCid,
              details: createTestCallDetails(createdByUserId: 'other-user'),
              settings: const CallSettings(),
              session: const CallSessionData(),
              users: const {},
              members: const {},
            ),
            ringId: ringId,
          ),
          video: false,
          sessionId: 'session-id',
          createdAt: DateTime.now(),
        );

    setUp(() {
      streamVideo = StreamVideo.create(
        'test-api-key',
        user: User.regular(userId: 'test-user', name: 'Test User'),
        userToken:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiSm9obiBEb2UifQ.hrrtiYCtfs2cowE2sx2dypxoXhsEE8pQl-V6Nq4i8qU',
        options: StreamVideoOptions(
          allowMultipleActiveCalls: true,
          autoConnect: false,
        ),
      );
    });

    tearDown(StreamVideo.reset);

    String? incomingRingId() =>
        streamVideo.state.incomingCall.valueOrNull?.state.value.ringId;

    test('leaves its ring id on the incoming call it builds', () {
      streamVideo.debugHandleCoordinatorEvent(ring(ringId: 'ring-1'));

      expect(incomingRingId(), 'ring-1');
    });

    test('a newer ring of the call replaces the ring id', () {
      streamVideo
        ..debugHandleCoordinatorEvent(ring(ringId: 'ring-1'))
        ..debugHandleCoordinatorEvent(ring(ringId: 'ring-2'));

      expect(incomingRingId(), 'ring-2');
    });

    test('a newer ring without a ring id clears the one held', () {
      streamVideo
        ..debugHandleCoordinatorEvent(ring(ringId: 'ring-1'))
        ..debugHandleCoordinatorEvent(ring());

      expect(incomingRingId(), isNull);
    });
  });

  group('a call', () {
    late MockCoordinatorClient client;
    late CallStateNotifier stateManager;

    Call buildCall() => createTestCall(
      coordinatorClient: client,
      stateManager: stateManager,
      sessionFactory: setupMockSessionFactory(
        callSession: setupMockCallSession(),
      ),
      streamVideo: setupMockStreamVideo(),
    );

    VerificationResult verifyJoinedWith(String? ringId) => verify(
      () => client.joinCall(
        callCid: any(named: 'callCid'),
        create: any(named: 'create'),
        migratingFrom: any(named: 'migratingFrom'),
        migratingFromList: any(named: 'migratingFromList'),
        video: any(named: 'video'),
        membersLimit: any(named: 'membersLimit'),
        e2ee: any(named: 'e2ee'),
        ringId: ringId,
        enableHlsPlayback: any(named: 'enableHlsPlayback'),
        unifiedSessionId: any(named: 'unifiedSessionId'),
      ),
    );

    setUp(() {
      client = setupMockCoordinatorClient();
      stateManager = CallStateNotifier(
        CallState(
          preferences: DefaultCallPreferences(),
          currentUserId: SampleCallData.defaultUserInfo.id,
          callCid: SampleCallData.defaultCid,
        ),
      );
    });

    test('sends its ring id on the join', () async {
      final call = buildCall();
      stateManager.updateRingId('ring-1');

      await call.join();

      verifyJoinedWith('ring-1').called(1);
    });

    test('sends no ring id on the join when it knows of no ring', () async {
      final call = buildCall();

      await call.join();

      verifyJoinedWith(null).called(1);
    });

    test('keeps the ring id the join response carries', () async {
      final joined = SampleCallData.coordinatorJoinedSuccess;
      when(
        () => client.joinCall(
          callCid: any(named: 'callCid'),
          create: any(named: 'create'),
          migratingFrom: any(named: 'migratingFrom'),
          migratingFromList: any(named: 'migratingFromList'),
          video: any(named: 'video'),
          membersLimit: any(named: 'membersLimit'),
          e2ee: any(named: 'e2ee'),
          ringId: any(named: 'ringId'),
          enableHlsPlayback: any(named: 'enableHlsPlayback'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          CoordinatorJoined(
            wasCreated: joined.wasCreated,
            metadata: joined.metadata,
            credentials: joined.credentials,
            members: joined.members,
            users: joined.users,
            duration: joined.duration,
            statsOptions: joined.statsOptions,
            ownCapabilities: joined.ownCapabilities,
            ringId: 'ring-2',
          ),
        ),
      );
      final call = buildCall();

      await call.join();

      expect(call.state.value.ringId, 'ring-2');
    });

    test('leaving the joined call forgets the ring id', () async {
      final call = buildCall();
      stateManager.updateRingId('ring-1');
      await call.join();

      await call.leave();

      expect(call.state.value.ringId, isNull);
    });

    test('a leave during the join keeps the ring id cleared', () async {
      final joined = SampleCallData.coordinatorJoinedSuccess;
      final requested = Completer<void>();
      final answer = Completer<Result<CoordinatorJoined>>();
      when(
        () => client.joinCall(
          callCid: any(named: 'callCid'),
          create: any(named: 'create'),
          migratingFrom: any(named: 'migratingFrom'),
          migratingFromList: any(named: 'migratingFromList'),
          video: any(named: 'video'),
          membersLimit: any(named: 'membersLimit'),
          e2ee: any(named: 'e2ee'),
          ringId: any(named: 'ringId'),
          enableHlsPlayback: any(named: 'enableHlsPlayback'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
        ),
      ).thenAnswer((_) {
        requested.complete();
        return answer.future;
      });
      final call = buildCall();
      stateManager.updateRingId('ring-1');

      final joining = call.join();
      await requested.future;
      await call.leave();
      answer.complete(
        Result.success(
          CoordinatorJoined(
            wasCreated: joined.wasCreated,
            metadata: joined.metadata,
            credentials: joined.credentials,
            members: joined.members,
            users: joined.users,
            duration: joined.duration,
            statsOptions: joined.statsOptions,
            ownCapabilities: joined.ownCapabilities,
            ringId: 'ring-2',
          ),
        ),
      );
      await joining;
      await pumpEventQueue();

      expect(call.state.value.ringId, isNull);
    });

    test('keeps the ring id of a get-or-create that rang', () async {
      final created = SampleCallData.createCallReceivedOrCreatedData();
      when(
        () => client.getOrCreateCall(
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
      final call = buildCall();

      await call.getOrCreate(memberIds: ['callee'], ringing: true);

      expect(call.state.value.ringId, 'ring-1');
    });
  });
}
