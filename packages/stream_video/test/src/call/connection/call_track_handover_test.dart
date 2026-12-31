// ignore_for_file: missing_override_of_must_be_overridden

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/call/stats/stats_reporter.dart';
import 'package:stream_video/src/sfu/data/events/sfu_events.dart';
import 'package:stream_video/src/webrtc/rtc_manager.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;

import '../../../test_helpers.dart';
import '../fixtures/call_test_helpers.dart';
import '../fixtures/connection_harness.dart';

class _MockRtcManager extends Mock implements RtcManager {
  @override
  Future<void> dispose() async {}
}

class _MockStatsReporter extends Mock implements StatsReporter {}

class _FakeMediaStreamTrack extends Fake implements rtc.MediaStreamTrack {
  int stopCallCount = 0;

  @override
  bool enabled = true;

  @override
  set onEnded(void Function()? callback) {}

  @override
  Future<void> stop() async {
    stopCallCount++;
  }
}

class _FakeMediaStream extends Fake implements rtc.MediaStream {
  @override
  Future<void> dispose() async {}
}

/// Pins how a session that replaces another takes over its live local
/// tracks, so the camera, microphone and screen share are published again
/// without being opened again.
///
/// Each migration and rejoin waits out the reconnect's three second network
/// stability window, so these tests run for several seconds.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
    registerFallbackValue(MockRtcLocalTrack());
    registerFallbackValue(Duration.zero);
  });

  late ConnectionHarness harness;

  tearDown(() => harness.dispose());

  RtcLocalTrack<T> liveTrack<T extends MediaConstraints>(
    SfuTrackType trackType,
    T constraints,
  ) {
    return RtcLocalTrack<T>(
      trackIdPrefix: kLocalTrackIdPrefix,
      trackType: trackType,
      mediaStream: _FakeMediaStream(),
      mediaTrack: _FakeMediaStreamTrack(),
      mediaConstraints: constraints,
    );
  }

  // The default mock never runs the callback that applies the connect
  // options, so each session hands it an rtc manager itself.
  void startInvokesRtcManagerCreated(
    MockCallSession session, {
    bool succeeds = true,
  }) {
    when(
      () => session.start(
        reconnectDetails: any(named: 'reconnectDetails'),
        onRtcManagerCreatedCallback: any(named: 'onRtcManagerCreatedCallback'),
        isAnonymousUser: any(named: 'isAnonymousUser'),
        capabilities: any(named: 'capabilities'),
        unifiedSessionId: any(named: 'unifiedSessionId'),
        clientEventRetryCount: any(named: 'clientEventRetryCount'),
      ),
    ).thenAnswer((invocation) async {
      final onCreated =
          invocation.namedArguments[#onRtcManagerCreatedCallback]
              as FutureOr<void> Function(RtcManager)?;
      await onCreated?.call(_MockRtcManager());

      if (!succeeds) {
        return const Result.failure(
          StreamVideoException(message: 'sfu unreachable'),
        );
      }
      return Result.success((
        callState: createTestSfuCallState(),
        fastReconnectDeadline: Duration.zero,
      ));
    });
  }

  void stubDevices(MockCallSession session) {
    final published = MockRtcLocalTrack();
    when(() => published.mediaTrack).thenReturn(_FakeMediaStreamTrack());
    when(
      () => session.setCameraEnabled(
        any(),
        constraints: any(named: 'constraints'),
      ),
    ).thenAnswer((_) async => Result.success(published));
    when(
      () => session.setMicrophoneEnabled(
        any(),
        constraints: any(named: 'constraints'),
        stopTrackOnMute: any(named: 'stopTrackOnMute'),
      ),
    ).thenAnswer((_) async => Result.success(published));
    when(
      () => session.setScreenShareEnabled(
        any(),
        constraints: any(named: 'constraints'),
      ),
    ).thenAnswer((_) async => Result.success(published));
    when(
      () => session.setLocalTrack(any()),
    ).thenAnswer((_) async => const Result.success(none));
  }

  ConnectionHarness setUpHarness(int sessionCount) {
    harness = ConnectionHarness(sessionCount: sessionCount);
    for (final permission in CallPermission.values) {
      when(
        () => harness.permissionsManager.hasPermission(permission),
      ).thenReturn(true);
    }
    for (final session in harness.sessions) {
      startInvokesRtcManagerCreated(session);
      stubDevices(session);
    }
    return harness;
  }

  Future<void> goAway(MockCallSession session) {
    return harness.emitSfu(
      session,
      const SfuGoAwayEvent(goAwayReason: SfuGoAwayReason.rebalance),
    );
  }

  int stopCount(RtcLocalTrack track) {
    return (track.mediaTrack as _FakeMediaStreamTrack).stopCallCount;
  }

  /// Joins with [connectOptions], has `sessions.first` hand over [tracks],
  /// and migrates to the next session.
  Future<Call> migrateWith(
    List<RtcLocalTrack> tracks,
    CallConnectOptions connectOptions,
  ) async {
    when(harness.sessions.first.handOverLocalTracks).thenReturn(tracks);
    final call = harness.buildCall();
    await call.join(connectOptions: connectOptions);

    await goAway(harness.sessions.first);
    await waitUntil(() => harness.reconnectionCallbacks.length == 2);
    await waitUntil(() => call.state.value.status is CallStatusConnected);
    await pumpEventQueue();
    return call;
  }

  test(
    'a migration takes the old session\'s camera before the old one closes, '
    'and publishes it on the new one',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      when(first.handOverLocalTracks).thenReturn([camera]);
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(camera: TrackOption.enabled()),
      );

      await goAway(first);
      await waitUntil(() => harness.reconnectionCallbacks.length == 2);
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verifyInOrder([
        first.handOverLocalTracks,
        first.dispose,
      ]);
      verify(() => second.setLocalTrack(camera)).called(1);
      // Only unmutes the published track; a new one is never captured.
      verify(
        () => second.setCameraEnabled(
          true,
          constraints: any(named: 'constraints'),
        ),
      ).called(1);
      expect(stopCount(camera), 0);
      verifyNever(second.handOverLocalTracks);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a rejoin takes the old session\'s tracks before the old one is '
    'disposed, and publishes them on the new one',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      final microphone = liveTrack(
        SfuTrackType.audio,
        const AudioConstraints(),
      );
      when(first.handOverLocalTracks).thenReturn([camera, microphone]);
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(
          camera: TrackOption.enabled(),
          microphone: TrackOption.enabled(),
        ),
      );

      harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
      await waitUntil(() => harness.reconnectionCallbacks.length == 2);
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verifyInOrder([first.handOverLocalTracks, first.dispose]);
      verify(() => second.setLocalTrack(camera)).called(1);
      verify(() => second.setLocalTrack(microphone)).called(1);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  for (final (moment, muteDuring) in [
    ('before its turn', SfuTrackType.video),
    ('while it is published', SfuTrackType.audio),
  ]) {
    test(
      'an inherited microphone turned off $moment does not go live on the new '
      'session',
      () async {
        final [first, second] = setUpHarness(2).sessions;
        final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
        final microphone = liveTrack(
          SfuTrackType.audio,
          const AudioConstraints(),
        );
        when(first.handOverLocalTracks).thenReturn([camera, microphone]);

        final publishes = Completer<void>();
        var publishing = false;
        var microphonePublished = false;
        when(() => second.setLocalTrack(any())).thenAnswer((invocation) async {
          final track = invocation.positionalArguments.first as RtcLocalTrack;
          if (track.trackType == muteDuring) {
            publishing = true;
            await publishes.future;
          }
          if (track.trackType == SfuTrackType.audio) microphonePublished = true;
          return const Result.success(none);
        });
        when(
          () => second.setMicrophoneEnabled(
            any(),
            constraints: any(named: 'constraints'),
            stopTrackOnMute: any(named: 'stopTrackOnMute'),
          ),
        ).thenAnswer(
          (_) async => microphonePublished
              ? Result.success(microphone)
              : failureWithError('Track not found'),
        );

        final call = harness.buildCall();
        await call.join(
          connectOptions: CallConnectOptions(
            camera: TrackOption.enabled(),
            microphone: TrackOption.enabled(),
          ),
        );
        await goAway(first);
        await waitUntil(() => publishing);

        final result = await call.setMicrophoneEnabled(enabled: false);
        expect(result.isSuccess, isTrue);
        publishes.complete();
        await waitUntil(() => call.state.value.status is CallStatusConnected);
        await pumpEventQueue();

        verifyNever(
          () => second.setMicrophoneEnabled(
            true,
            constraints: any(named: 'constraints'),
            stopTrackOnMute: any(named: 'stopTrackOnMute'),
          ),
        );
        expect(call.connectOptions.microphone.isDisabled, isTrue);
        if (muteDuring == SfuTrackType.video) {
          verifyNever(() => second.setLocalTrack(microphone));
          expect(stopCount(microphone), 1);
        }
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );
  }

  for (final (name, inBackground) in [
    ('off and on again', false),
    ('off by the background and on again by the resume', true),
  ]) {
    test(
      'an inherited microphone turned $name before its turn is published, not '
      'captured again',
      () async {
        final [first, second] = setUpHarness(2).sessions;
        when(() => harness.streamVideo.options).thenReturn(
          StreamVideoOptions(
            muteAudioWhenInBackground: true,
            networkMonitorSettings: const NetworkMonitorSettings(
              offlineCheckInterval: testReconnectSettleDelay,
            ),
          ),
        );
        final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
        final microphone = liveTrack(
          SfuTrackType.audio,
          const AudioConstraints(),
        );
        when(first.handOverLocalTracks).thenReturn([camera, microphone]);
        final publishes = Completer<void>();
        var publishing = false;
        when(() => second.setLocalTrack(camera)).thenAnswer((_) async {
          publishing = true;
          await publishes.future;
          return const Result.success(none);
        });

        final call = harness.buildCall();
        await call.join(
          connectOptions: CallConnectOptions(
            camera: TrackOption.enabled(),
            microphone: TrackOption.enabled(),
          ),
        );
        await goAway(first);
        await waitUntil(() => publishing);

        if (inBackground) {
          harness.stateManager.state = harness.stateManager.callState.copyWith(
            callParticipants: [
              CallParticipantState(
                userId: harness.stateManager.callState.currentUserId,
                roles: const [],
                name: 'me',
                custom: const {},
                sessionId: 'session-1',
                trackIdPrefix: 'me',
                isLocal: true,
                publishedTracks: {SfuTrackType.audio: TrackState.local()},
              ),
            ],
          );
          harness.stateManager.participantSetMicrophoneEnabled(enabled: true);
          (harness.streamVideo.state.activeCalls
                  as MutableStateEmitter<List<Call>>)
              .value = [
            call,
          ];
          final appState =
              harness.streamVideo.state.appLifecycleState
                  as MutableStateEmitter<VideoLifecycleState?>;
          appState.value = VideoLifecycleState.paused;
          await pumpEventQueue();
          expect(call.connectOptions.microphone.isDisabled, isTrue);
          appState.value = VideoLifecycleState.resumed;
          await pumpEventQueue();
        } else {
          await call.setMicrophoneEnabled(enabled: false);
          await call.setMicrophoneEnabled(enabled: true);
        }
        verifyNever(
          () => second.setMicrophoneEnabled(
            true,
            constraints: any(named: 'constraints'),
            stopTrackOnMute: any(named: 'stopTrackOnMute'),
          ),
        );

        publishes.complete();
        await waitUntil(() => call.state.value.status is CallStatusConnected);
        await pumpEventQueue();

        verify(() => second.setLocalTrack(microphone)).called(1);
        expect(stopCount(microphone), 0);
        expect(call.connectOptions.microphone.isEnabled, isTrue);
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );
  }

  test(
    'a microphone turned off before the new session starts silences the old '
    'one, which still sends',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final microphone = liveTrack(
        SfuTrackType.audio,
        const AudioConstraints(),
      );
      when(first.handOverLocalTracks).thenReturn([microphone]);
      when(
        () => second.setMicrophoneEnabled(
          any(),
          constraints: any(named: 'constraints'),
          stopTrackOnMute: any(named: 'stopTrackOnMute'),
        ),
      ).thenAnswer((_) async => failureWithError('Call not connected'));
      final starts = Completer<void>();
      var starting = false;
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
      ).thenAnswer((invocation) async {
        final onCreated =
            invocation.namedArguments[#onRtcManagerCreatedCallback]
                as FutureOr<void> Function(RtcManager)?;
        starting = true;
        await starts.future;
        await onCreated?.call(_MockRtcManager());
        return sessionStartSuccess();
      });

      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(microphone: TrackOption.enabled()),
      );
      await goAway(first);
      await waitUntil(() => starting);

      final result = await call.setMicrophoneEnabled(enabled: false);
      expect(result.isSuccess, isTrue);
      verify(() => first.silence(SfuTrackType.audio)).called(1);

      starts.complete();
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verifyNever(() => second.setLocalTrack(any()));
      expect(stopCount(microphone), 1);
      expect(call.connectOptions.microphone.isDisabled, isTrue);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'inherited tracks whose options are disabled are stopped, not published',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      final microphone = liveTrack(
        SfuTrackType.audio,
        const AudioConstraints(),
      );
      when(first.handOverLocalTracks).thenReturn([camera, microphone]);
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(
          camera: TrackOption.disabled(),
          microphone: TrackOption.disabled(),
        ),
      );

      await goAway(first);
      await waitUntil(() => harness.reconnectionCallbacks.length == 2);
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verifyNever(() => second.setLocalTrack(any()));
      expect(stopCount(camera), 1);
      expect(stopCount(microphone), 1);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a live screen share is published again without capturing a new screen',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final screenShare = liveTrack(
        SfuTrackType.screenShare,
        const ScreenShareConstraints(),
      );
      when(first.handOverLocalTracks).thenReturn([screenShare]);
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(screenShare: TrackOption.enabled()),
      );

      await goAway(first);
      await waitUntil(() => harness.reconnectionCallbacks.length == 2);
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verify(() => second.setLocalTrack(screenShare)).called(1);
      verifyNever(
        () => second.setScreenShareEnabled(
          any(),
          constraints: any(named: 'constraints'),
        ),
      );
      expect(call.connectOptions.screenShare, isA<TrackEnabled>());
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a screen share started from the system picker is not kept for replay',
    () async {
      setUpHarness(1);
      final call = harness.buildCall();
      await call.join();

      await call.setScreenShareEnabled(
        enabled: true,
        constraints: const ScreenShareConstraints(
          sourceId: ScreenShareConstraints.systemPickerSourceId,
        ),
      );
      expect(call.connectOptions.screenShare, isA<TrackDisabled>());

      await call.setScreenShareEnabled(
        enabled: true,
        constraints: const ScreenShareConstraints(sourceId: 'screen:1'),
      );
      expect(call.connectOptions.screenShare, isA<TrackEnabled>());
    },
  );

  test(
    'a handed over system picker screen share is not kept for replay',
    () async {
      final [_, second] = setUpHarness(2).sessions;
      final screenShare = liveTrack(
        SfuTrackType.screenShare,
        const ScreenShareConstraints(
          sourceId: ScreenShareConstraints.systemPickerSourceId,
        ),
      );

      final call = await migrateWith(
        [screenShare],
        CallConnectOptions(screenShare: TrackOption.enabled()),
      );

      verify(() => second.setLocalTrack(screenShare)).called(1);
      expect(call.connectOptions.screenShare, isA<TrackDisabled>());
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a migration whose first attempt fails still takes the tracks from the '
    'session it started from',
    () async {
      final [first, second, third] = setUpHarness(3).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      when(first.handOverLocalTracks).thenReturn([camera]);
      harness.stubSessionStart(
        second,
        () async => const Result.failure(
          StreamVideoException(message: 'sfu unreachable'),
        ),
      );
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(camera: TrackOption.enabled()),
      );

      await goAway(first);
      await waitUntil(
        () => harness.reconnectionCallbacks.length == 3,
        timeout: const Duration(seconds: 15),
      );
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verify(() => third.setLocalTrack(camera)).called(1);
      verify(first.handOverLocalTracks).called(1);
      verify(second.handOverLocalTracks).called(1);
    },
    timeout: const Timeout(Duration(seconds: 40)),
  );

  test(
    'an inherited track the new session fails to publish is stopped and its '
    'option turned off',
    () async {
      final [_, second] = setUpHarness(2).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      when(() => second.setLocalTrack(camera)).thenAnswer(
        (_) async => const Result.failure(
          StreamVideoException(message: 'Call not connected'),
        ),
      );

      final call = await migrateWith(
        [camera],
        CallConnectOptions(camera: TrackOption.enabled()),
      );

      expect(stopCount(camera), 1);
      expect(call.connectOptions.camera, isA<TrackDisabled>());
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'an inherited track the call may no longer send is stopped, not '
    'published',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      final screenShare = liveTrack(
        SfuTrackType.screenShare,
        const ScreenShareConstraints(),
      );
      when(first.handOverLocalTracks).thenReturn([camera, screenShare]);
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(
          camera: TrackOption.enabled(),
          screenShare: TrackOption.enabled(),
        ),
      );
      for (final permission in [
        CallPermission.sendVideo,
        CallPermission.screenshare,
      ]) {
        when(
          () => harness.permissionsManager.hasPermission(permission),
        ).thenReturn(false);
      }

      await goAway(first);
      await waitUntil(() => harness.reconnectionCallbacks.length == 2);
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verifyNever(() => second.setLocalTrack(any()));
      expect(stopCount(camera), 1);
      expect(stopCount(screenShare), 1);
      expect(call.connectOptions.camera, isA<TrackDisabled>());
      expect(call.connectOptions.screenShare, isA<TrackDisabled>());
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a publish that throws still stops the inherited tracks not yet published',
    () async {
      final [_, second] = setUpHarness(2).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      final microphone = liveTrack(
        SfuTrackType.audio,
        const AudioConstraints(),
      );
      when(
        () => second.setLocalTrack(camera),
      ).thenThrow(StateError('publisher closed'));

      await migrateWith(
        [camera, microphone],
        CallConnectOptions(
          camera: TrackOption.enabled(),
          microphone: TrackOption.enabled(),
        ),
      );

      expect(stopCount(camera), 1);
      expect(stopCount(microphone), 1);
      verifyNever(() => second.setLocalTrack(microphone));
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'an inherited track is not published once the call has moved on to '
    'another session',
    () async {
      final [first, second, third] = setUpHarness(3).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      final microphone = liveTrack(
        SfuTrackType.audio,
        const AudioConstraints(),
      );
      when(first.handOverLocalTracks).thenReturn([camera, microphone]);
      final cameraPublished = Completer<Result<None>>();
      when(
        () => second.setLocalTrack(camera),
      ).thenAnswer((_) => cameraPublished.future);
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(
          camera: TrackOption.enabled(),
          microphone: TrackOption.enabled(),
        ),
      );

      await goAway(first);
      await waitUntil(() => harness.reconnectionCallbacks.length == 2);
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      harness.requestReconnect(1, SfuReconnectionStrategy.rejoin);
      await waitUntil(() => harness.reconnectionCallbacks.length == 3);
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      cameraPublished.complete(const Result.success(none));
      await pumpEventQueue();

      verifyNever(() => second.setLocalTrack(microphone));
      verifyNever(() => third.setLocalTrack(microphone));
      expect(stopCount(microphone), 1);
    },
    timeout: const Timeout(Duration(seconds: 40)),
  );

  test(
    'a migration retried after a failed attempt that took the tracks takes '
    'them from that attempt\'s session',
    () async {
      final [first, second, third] = setUpHarness(3).sessions;
      startInvokesRtcManagerCreated(second, succeeds: false);
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      final cameraOnSecond = liveTrack(
        SfuTrackType.video,
        const CameraConstraints(),
      );
      var firstHandOvers = 0;
      when(first.handOverLocalTracks).thenAnswer(
        (_) => firstHandOvers++ == 0 ? [camera] : const [],
      );
      when(second.handOverLocalTracks).thenReturn([cameraOnSecond]);
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(camera: TrackOption.enabled()),
      );

      await goAway(first);
      await waitUntil(
        () => harness.reconnectionCallbacks.length == 3,
        timeout: const Duration(seconds: 15),
      );
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verify(() => second.setLocalTrack(camera)).called(1);
      verify(() => third.setLocalTrack(cameraOnSecond)).called(1);
      verifyNever(() => third.setLocalTrack(camera));
    },
    timeout: const Timeout(Duration(seconds: 40)),
  );

  Result<SessionStartResult> unreachable() => const Result.failure(
    StreamVideoException(message: 'sfu unreachable'),
  );

  test(
    'a rejoin whose first attempt fails still takes the tracks from the '
    'session it started from, and disposes both',
    () async {
      final [first, second, third] = setUpHarness(3).sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      when(first.handOverLocalTracks).thenReturn([camera]);
      harness.stubSessionStart(second, () async => unreachable());
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(camera: TrackOption.enabled()),
      );

      harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
      await waitUntil(
        () => harness.reconnectionCallbacks.length == 3,
        timeout: const Duration(seconds: 15),
      );
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      verify(() => third.setLocalTrack(camera)).called(1);
      verify(first.dispose).called(1);
      verify(second.dispose).called(1);
      verifyNever(third.dispose);
    },
    timeout: const Timeout(Duration(seconds: 40)),
  );

  test(
    'a migration whose join fails hands the old session to the rejoin that '
    'follows, which takes its tracks and disposes it',
    () async {
      final sessions = setUpHarness(5).sessions;
      final [first, second, third, fourth, fifth] = sessions;
      final camera = liveTrack(SfuTrackType.video, const CameraConstraints());
      when(first.handOverLocalTracks).thenReturn([camera]);
      for (final failing in [second, third, fourth]) {
        harness.stubSessionStart(failing, () async => unreachable());
      }
      final call = harness.buildCall();
      await call.join(
        connectOptions: CallConnectOptions(camera: TrackOption.enabled()),
      );
      final statuses = recordStatuses(call);

      await goAway(first);
      await waitUntil(
        () => harness.reconnectionCallbacks.length == 5,
        timeout: const Duration(seconds: 40),
      );
      await waitUntil(() => call.state.value.status is CallStatusConnected);
      await pumpEventQueue();

      expect(
        statuses,
        containsAllInOrder([
          isA<CallStatusMigrating>(),
          isA<CallStatusReconnecting>(),
          isA<CallStatusConnected>(),
        ]),
      );
      verify(() => fifth.setLocalTrack(camera)).called(1);
      verify(() => first.leave(reason: any(named: 'reason'))).called(1);
      for (final released in [first, second, third, fourth]) {
        verify(released.dispose).called(1);
      }
      verifyNever(fifth.dispose);
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  test(
    'a leave during a reconnect attempt sends the SFU leave on the '
    "attempt's session and the one it started from, and disposes both",
    () async {
      final [first, second, _] = setUpHarness(3).sessions;
      final startGate = Completer<Result<SessionStartResult>>();
      var starting = false;
      harness.stubSessionStart(second, () {
        starting = true;
        return startGate.future;
      });
      final call = harness.buildCall();
      await call.join();

      harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
      await waitUntil(() => starting);
      final left = call.leave();
      startGate.complete(unreachable());
      await left;
      await pumpEventQueue();

      // Both get the SFU leave, then are disposed.
      verify(() => first.leave(reason: any(named: 'reason'))).called(1);
      verify(() => second.leave(reason: any(named: 'reason'))).called(1);
      verify(first.dispose).called(1);
      verify(second.dispose).called(1);
      harness.verifyMakeCallSessionCount(2);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a leave while a reconnect creates its session disposes that session '
    'and never installs it',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final gate = Completer<void>();
      var made = 0;
      var creating = false;
      // Holds only the reconnect's session, not the join's.
      harness.stubMakeCallSession(() async {
        if (made++ == 0) return;
        creating = true;
        await gate.future;
      });
      final call = harness.buildCall();
      await call.join();

      harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
      await waitUntil(() => creating);
      await call.leave();
      gate.complete();
      await pumpEventQueue();

      verify(first.dispose).called(1);
      verify(second.dispose).called(1);
      expect(call.callSession, same(first));
      verifyNever(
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
      );
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a session that starts after a leave gets no stats subscription',
    () async {
      final [first, second] = setUpHarness(2).sessions;
      final statsReporter = _MockStatsReporter();
      when(() => second.statsReporter).thenReturn(statsReporter);
      final startGate = Completer<Result<SessionStartResult>>();
      var starting = false;
      harness.stubSessionStart(second, () {
        starting = true;
        return startGate.future;
      });
      final call = harness.buildCall();
      await call.join();

      harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
      await waitUntil(() => starting);
      final left = call.leave();
      startGate.complete(sessionStartSuccess());
      await left;
      await pumpEventQueue();

      verifyNever(() => statsReporter.run(interval: any(named: 'interval')));
      verify(first.dispose).called(1);
      verify(second.dispose).called(1);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
