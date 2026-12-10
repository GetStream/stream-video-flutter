import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/protobuf/video/sfu/signal_rpc/signal.pb.dart'
    as sfu;
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import '../logger/impl/test_logger.dart';
import 'fixtures/call_test_helpers.dart';
import 'fixtures/connection_harness.dart';

// The registry answers for a track; this is the call acting on that answer.
// What every viewport adds up to has to reach the call state the UI reads and
// the subscription the SFU serves, and stop reaching them once nobody draws
// the track.

void main() {
  const aliceSession = 'alice-session';
  const localSession = 'local-session';
  const carolSession = 'carol-session';
  const bobSession = 'bob-session';

  CallParticipantState participant({
    required String sessionId,
    required String userId,
    bool isLocal = false,
    bool publishesVideo = true,
  }) {
    return CallParticipantState(
      userId: userId,
      roles: const [],
      name: userId,
      custom: const {},
      sessionId: sessionId,
      trackIdPrefix: userId,
      isLocal: isLocal,
      publishedTracks: {
        if (publishesVideo)
          SfuTrackType.video: isLocal
              ? TrackState.local()
              : TrackState.remote(),
      },
    );
  }

  ViewportTrack trackOf(String sessionId, String userId) => ViewportTrack(
    userId: userId,
    sessionId: sessionId,
    trackIdPrefix: userId,
    trackType: SfuTrackType.video,
  );

  ViewportMeasurement showing(int width, int height) => ViewportMeasurement(
    visibility: ViewportVisibility.visible,
    dimension: RtcVideoDimension(width: width, height: height),
  );

  late MockSfuClient sfuClient;
  late Call call;

  /// The viewports these are about: a grid tile, a filmstrip and a self-view.
  late ViewportHandle grid;
  late ViewportHandle strip;
  late ViewportHandle selfView;

  CallParticipantState? participantOf(String sessionId, [Call? of]) {
    for (final it in (of ?? call).state.value.callParticipants) {
      if (it.sessionId == sessionId) return it;
    }
    return null;
  }

  RemoteTrackState? videoOf(String sessionId) {
    final track = participantOf(sessionId)?.publishedTracks[SfuTrackType.video];
    return track is RemoteTrackState ? track : null;
  }

  // A subscription change is debounced before it reaches the SFU, and the
  // state it writes back comes after that.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 400));

  // A track the last viewport let go of waits out the registry's grace before
  // the call hears it is hidden.
  Future<void> settleRelease() => Future<void>.delayed(
    call.viewportVisibility.releaseGrace + const Duration(milliseconds: 400),
  );

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
    registerFallbackValue(sfu.UpdateSubscriptionsRequest());
  });

  setUp(() {
    sfuClient = MockSfuClient();
    when(() => sfuClient.updateSubscriptions(any())).thenAnswer(
      (_) async => Result.success(sfu.UpdateSubscriptionsResponse()),
    );

    call = createTestCallWithState(
      initialState: createActiveCallState().copyWith(
        callParticipants: [
          participant(sessionId: aliceSession, userId: 'alice'),
          participant(
            sessionId: localSession,
            userId: 'local',
            isLocal: true,
          ),
          participant(
            sessionId: carolSession,
            userId: 'carol',
            publishesVideo: false,
          ),
          participant(sessionId: bobSession, userId: 'bob'),
        ],
      ),
    );

    call.dynascaleManager.init(sfuClient: sfuClient, sessionId: 'sfu-session');

    grid = call.viewportVisibility.attach();
    strip = call.viewportVisibility.attach();
    selfView = call.viewportVisibility.attach();
  });

  test(
    'a viewport showing a remote track subscribes it at that size',
    () async {
      grid.report(trackOf(aliceSession, 'alice'), showing(640, 360));
      await settle();

      expect(
        participantOf(aliceSession)!.viewportVisibility,
        ViewportVisibility.visible,
      );
      expect(videoOf(aliceSession)!.subscribed, isTrue);
      expect(
        videoOf(aliceSession)!.videoDimension,
        const RtcVideoDimension(width: 640, height: 360),
      );
    },
  );

  test('the largest viewport showing a track sizes the subscription', () async {
    final track = trackOf(aliceSession, 'alice');

    strip.report(track, showing(160, 90));
    grid.report(track, showing(640, 360));
    await settle();

    expect(
      videoOf(aliceSession)!.videoDimension,
      const RtcVideoDimension(width: 640, height: 360),
      reason: 'the smaller viewport can scale down, the larger cannot scale up',
    );
  });

  test('the last viewport leaving unsubscribes the track', () async {
    final track = trackOf(aliceSession, 'alice');

    grid.report(track, showing(640, 360));
    await settle();

    grid.release();
    await settleRelease();

    expect(
      participantOf(aliceSession)!.viewportVisibility,
      ViewportVisibility.hidden,
    );
    expect(videoOf(aliceSession)!.subscribed, isFalse);
  });

  // The spotlight handing a participant to the bar below it: the tile drawing
  // them is torn down and another built, and the subscription has to survive
  // the gap or the new tile comes up on a placeholder.
  test('a track handed to another viewport is never unsubscribed', () async {
    final track = trackOf(aliceSession, 'alice');

    grid.report(track, showing(1280, 720));
    await settle();
    expect(videoOf(aliceSession)!.subscribed, isTrue);

    // The tile is gone before the one taking over has measured itself.
    grid.release();
    strip.report(track, showing(320, 180));
    await settleRelease();

    expect(
      videoOf(aliceSession)!.subscribed,
      isTrue,
      reason: 'another viewport took the track up within the grace',
    );
    expect(
      videoOf(aliceSession)!.videoDimension,
      const RtcVideoDimension(width: 320, height: 180),
      reason: 'resized for the viewport that took it, not dropped and re-added',
    );
  });

  test('a viewport keeping a hidden track leaves it subscribed', () async {
    final track = trackOf(aliceSession, 'alice');

    grid.report(track, showing(640, 360));
    await settle();

    grid.report(
      track,
      const ViewportMeasurement(
        visibility: ViewportVisibility.hidden,
        persistWhenHidden: true,
      ),
    );
    await settle();

    expect(
      videoOf(aliceSession)!.subscribed,
      isTrue,
      reason: 'a screen share off screen is still wanted',
    );
  });

  test('a local track is not subscribed', () async {
    selfView.report(trackOf(localSession, 'local'), showing(320, 180));
    await settle();

    expect(
      participantOf(localSession)!.viewportVisibility,
      ViewportVisibility.visible,
    );
    verifyNever(() => sfuClient.updateSubscriptions(any()));
  });

  test('a track nobody has published is not subscribed', () async {
    grid.report(trackOf(carolSession, 'carol'), showing(320, 180));
    await settle();

    verifyNever(() => sfuClient.updateSubscriptions(any()));
  });

  // A viewport draws one track at a time. What it stops drawing is not what
  // the call stops subscribing to — that depends on everyone else.
  test(
    'a viewport moved to another track unsubscribes the one it left',
    () async {
      grid.report(trackOf(aliceSession, 'alice'), showing(640, 360));
      await settle();
      expect(videoOf(aliceSession)!.subscribed, isTrue);

      grid.report(trackOf(bobSession, 'bob'), showing(640, 360));
      await settleRelease();

      expect(
        videoOf(aliceSession)!.subscribed,
        isFalse,
        reason: 'nobody draws the track it left',
      );
      expect(videoOf(bobSession)!.subscribed, isTrue);
    },
  );

  test('a track another viewport still shows keeps it, at that size', () async {
    final alice = trackOf(aliceSession, 'alice');

    grid.report(alice, showing(640, 360));
    strip.report(alice, showing(160, 90));
    await settle();

    expect(
      videoOf(aliceSession)!.videoDimension,
      const RtcVideoDimension(width: 640, height: 360),
      reason: 'the strip reported last, but the grid is the larger',
    );

    grid.report(trackOf(bobSession, 'bob'), showing(640, 360));
    await settle();

    expect(videoOf(aliceSession)!.subscribed, isTrue);
    expect(
      videoOf(aliceSession)!.videoDimension,
      const RtcVideoDimension(width: 160, height: 90),
      reason: 'the strip is the largest viewport left showing it',
    );
  });

  test('a visibility is recorded without a session but not applied', () async {
    final noSession = createTestCallWithState(
      initialState: createActiveCallState().copyWith(
        callParticipants: [
          participant(sessionId: aliceSession, userId: 'alice'),
        ],
      ),
    );

    final result = await noSession.updateViewportVisibility(
      sessionId: aliceSession,
      userId: 'alice',
      visibility: ViewportVisibility.visible,
      trackType: SfuTrackType.video,
    );

    expect(result.isFailure, isTrue);
    expect(
      participantOf(aliceSession, noSession)!.viewportVisibility,
      ViewportVisibility.visible,
    );
  });

  test('a call that was left acts on no viewport again', () async {
    final stateManager = CallStateNotifier(
      createActiveCallState().copyWith(
        callParticipants: [
          participant(sessionId: aliceSession, userId: 'alice'),
        ],
      ),
    );
    final leaving = createTestCall(
      stateManager: stateManager,
      sessionFactory: setupMockSessionFactory(),
    );
    leaving.dynascaleManager.init(
      sfuClient: sfuClient,
      sessionId: 'sfu-session',
    );

    leaving.viewportVisibility.attach().report(
      trackOf(aliceSession, 'alice'),
      showing(640, 360),
    );
    await settle();
    expect(
      participantOf(aliceSession, leaving)!.viewportVisibility,
      ViewportVisibility.visible,
    );

    await leaving.leave();

    // Takes back what the report recorded, so a reapply acted on would show.
    stateManager.state = stateManager.state.copyWith(
      callParticipants: [
        participant(sessionId: aliceSession, userId: 'alice'),
      ],
    );

    leaving.viewportVisibility.reapplyAll();
    await settle();

    expect(
      participantOf(aliceSession, leaving)!.viewportVisibility,
      ViewportVisibility.unknown,
      reason: 'a call that was left still had a viewport standing in it',
    );
  });

  test('a track for nobody in the call is not said to have landed', () async {
    final ghost = trackOf('ghost-session', 'ghost');

    grid.report(ghost, showing(640, 360));
    await settle();

    verifyNever(() => sfuClient.updateSubscriptions(any()));

    // Not remembered as said: a second viewport that does not move the answer
    // still has it offered again, so the track is subscribed once whoever
    // draws it joins the call.
    strip.report(ghost, showing(320, 180));
    await settle();

    expect(
      call.state.value.callParticipants.map((it) => it.sessionId),
      isNot(contains('ghost-session')),
    );
  });

  group('once the participant or the call is gone', () {
    late ConnectionHarness harness;
    late MockSfuClient sessionSfu;

    setUp(() {
      harness = ConnectionHarness();
      sessionSfu = harness.session.sfuClient as MockSfuClient;
      when(() => sessionSfu.updateSubscriptions(any())).thenAnswer(
        (_) async => Result.success(sfu.UpdateSubscriptionsResponse()),
      );
    });
    tearDown(() => harness.dispose());

    /// A joined call with Alice in it.
    Future<Call> joinedWithAlice() async {
      final joined = harness.buildCall();
      await joined.join();
      harness.stateManager.state = harness.stateManager.state.copyWith(
        callParticipants: [
          participant(sessionId: aliceSession, userId: 'alice'),
        ],
      );
      return joined;
    }

    test(
      'a track hidden as its participant leaves is dropped quietly',
      () async {
        final joined = await joinedWithAlice();
        final tile = joined.viewportVisibility.attach()
          ..report(trackOf(aliceSession, 'alice'), showing(640, 360));
        await settle();
        verify(() => sessionSfu.updateSubscriptions(any())).called(1);
        final logger = installRecordingLogger();

        // Alice leaves, and her tile goes with her.
        harness.stateManager.state = harness.stateManager.state.copyWith(
          callParticipants: [],
        );
        tile.release();
        await Future<void>.delayed(
          joined.viewportVisibility.releaseGrace +
              const Duration(milliseconds: 400),
        );

        verifyNever(() => sessionSfu.updateSubscriptions(any()));
        expect(logger.warnings, isEmpty);
      },
    );

    test('a viewport update while the call leaves sends nothing', () async {
      final joined = await joinedWithAlice();
      final tile = joined.viewportVisibility.attach();
      final logger = installRecordingLogger();

      // The leave is held in the session's dispose, with the status still
      // connected, as on a device while the SFU says goodbye.
      final disposeGate = Completer<void>();
      when(harness.session.dispose).thenAnswer((_) => disposeGate.future);
      final left = joined.leave();
      await pumpEventQueue();
      expect(joined.state.value.status.isDisconnected, isFalse);

      tile.report(trackOf(aliceSession, 'alice'), showing(640, 360));
      await settle();
      // Nothing is written into a call that is leaving either.
      expect(
        participantOf(aliceSession, joined)!.viewportVisibility,
        ViewportVisibility.unknown,
      );
      disposeGate.complete();
      await left;

      verifyNever(() => sessionSfu.updateSubscriptions(any()));
      expect(logger.warnings, isEmpty);
    });

    test(
      'a change waiting to be sent when the call leaves is not sent',
      () async {
        final joined = await joinedWithAlice();
        final tile = joined.viewportVisibility.attach();
        final logger = installRecordingLogger();
        final disposeGate = Completer<void>();
        when(harness.session.dispose).thenAnswer((_) => disposeGate.future);

        // Measured just before the leave, so the change is still debounced.
        tile.report(trackOf(aliceSession, 'alice'), showing(640, 360));
        await pumpEventQueue();
        final left = joined.leave();
        await settle();
        disposeGate.complete();
        await left;

        verifyNever(() => sessionSfu.updateSubscriptions(any()));
        expect(logger.warnings, isEmpty);
      },
    );
  });
}
