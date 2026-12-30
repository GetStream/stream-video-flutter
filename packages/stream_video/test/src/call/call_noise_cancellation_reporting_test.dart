import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/debug.dart';
import 'package:stream_video/src/call/media/call_noise_cancellation.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/models/call_joined_data.dart';
import 'package:stream_video/src/sfu/data/models/sfu_call_state.dart';
import 'package:stream_video/stream_video.dart';

import 'fixtures/call_test_helpers.dart';
import 'fixtures/connection_harness.dart';
import 'fixtures/data.dart';

/// Pins when the SFU is told noise cancellation started and stopped: only to
/// a session whose join it answered, again to each new session after a
/// rejoin or migration, and the stop ahead of the leave.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
    registerFallbackValue(const AudioProcessorConfiguration());
  });

  late ConnectionHarness harness;

  /// What the SFU sessions were sent, in order, as `<what>:<sessionId>`.
  late List<String> sent;

  void setUpHarness({int sessionCount = 1}) {
    harness = ConnectionHarness(sessionCount: sessionCount);
    sent = [];
    for (final session in harness.sessions) {
      final id = session.sessionId;
      when(session.notifyNoiseCancellationStarted).thenAnswer((_) async {
        sent.add('started:$id');
        return const Result.success(none);
      });
      when(session.notifyNoiseCancellationStopped).thenAnswer((_) async {
        sent.add('stopped:$id');
        return const Result.success(none);
      });
      when(
        () => session.leave(reason: any(named: 'reason')),
      ).thenAnswer((_) => sent.add('leave:$id'));
    }

    final host = harness.streamVideo;
    when(host.isAudioProcessorConfigured).thenReturn(true);
    when(
      host.deviceSupportsAdvancedAudioProcessing,
    ).thenAnswer((_) async => const Result.success(true));
    when(
      () => host.setAudioProcessingEnabled(any()),
    ).thenAnswer((_) async => const Result.success(none));
    when(
      () => harness.permissionsManager.hasPermission(
        CallPermission.enableNoiseCancellation,
      ),
    ).thenReturn(true);
  }

  tearDown(() => harness.dispose());

  group('autoOn at join', () {
    void stubAutoOnJoin() {
      harness.stubJoinCall(
        () async => Result.success(
          _joinedWithSettings(
            const CallSettings(
              audio: StreamAudioSettings(
                noiseCancellation: StreamNoiceCancellingSettings(
                  mode: FeatureActivationMode.autoOn,
                ),
              ),
            ),
          ),
        ),
      );
    }

    test('tells the SFU only once it has answered the join', () async {
      setUpHarness();
      stubAutoOnJoin();
      final sfuJoined =
          Completer<
            Result<({SfuCallState callState, Duration fastReconnectDeadline})>
          >();
      when(
        () => harness.session.start(
          reconnectDetails: any(named: 'reconnectDetails'),
          onRtcManagerCreatedCallback: any(
            named: 'onRtcManagerCreatedCallback',
          ),
          isAnonymousUser: any(named: 'isAnonymousUser'),
          capabilities: any(named: 'capabilities'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
          clientEventRetryCount: any(named: 'clientEventRetryCount'),
        ),
      ).thenAnswer((_) => sfuJoined.future);
      final call = harness.buildCall();

      final join = call.join();
      await waitUntil(() => call.state.value.isAudioProcessing);
      await pumpEventQueue();
      expect(sent, isEmpty);

      sfuJoined.complete(
        Result.success(
          (
            callState: createTestSfuCallState(),
            fastReconnectDeadline: Duration.zero,
          ),
        ),
      );
      await join;
      await pumpEventQueue();

      expect(sent, ['started:session-0']);
    });

    test('hands the call type client options to the audio processor', () async {
      setUpHarness();
      const extraOptions = {
        'noise_cancellation': {'engine': 'stream'},
      };
      harness.stubJoinCall(
        () async => Result.success(
          _joinedWithSettings(const CallSettings(extraOptions: extraOptions)),
        ),
      );
      final call = harness.buildCall();

      await call.join();

      final configuration =
          verify(
                () => harness.streamVideo.configureAudioProcessor(
                  captureAny(),
                ),
              ).captured.single
              as AudioProcessorConfiguration;
      expect(configuration.callExtraOptions, extraOptions);
    });

    test('does not tell the SFU when the device cannot run it', () async {
      setUpHarness();
      stubAutoOnJoin();
      when(
        harness.streamVideo.deviceSupportsAdvancedAudioProcessing,
      ).thenAnswer((_) async => const Result.success(false));
      final call = harness.buildCall();

      await call.join();
      await pumpEventQueue();

      expect(call.state.value.isAudioProcessing, isFalse);
      expect(sent, isEmpty);
    });
  });

  group('manual toggle', () {
    test('tells the joined session each start and stop', () async {
      setUpHarness();
      final call = harness.buildCall();
      await call.join();

      await call.startAudioProcessing();
      await call.stopAudioProcessing();
      await call.startAudioProcessing();
      await pumpEventQueue();

      expect(sent, [
        'started:session-0',
        'stopped:session-0',
        'started:session-0',
      ]);
    });

    test('started before the join is told once the SFU answers', () async {
      setUpHarness();
      final call = harness.buildCall();

      await call.startAudioProcessing();
      await pumpEventQueue();
      expect(sent, isEmpty);

      await call.join();
      await pumpEventQueue();

      expect(sent, ['started:session-0']);
    });

    test('started and stopped before the join is never told', () async {
      setUpHarness();
      final call = harness.buildCall();

      await call.startAudioProcessing();
      await call.stopAudioProcessing();
      await call.join();
      await pumpEventQueue();

      expect(sent, isEmpty);
    });

    test(
      'quick toggles while the SFU is slow end on the latest state',
      () async {
        setUpHarness();
        final started = Completer<Result<None>>();
        when(harness.session.notifyNoiseCancellationStarted).thenAnswer((_) {
          sent.add('started:session-0');
          return started.future;
        });
        final call = harness.buildCall();
        await call.join();

        await call.startAudioProcessing();
        await Future.wait([
          call.stopAudioProcessing(),
          call.startAudioProcessing(),
          call.stopAudioProcessing(),
        ]);
        started.complete(const Result.success(none));
        await pumpEventQueue();

        expect(sent, ['started:session-0', 'stopped:session-0']);
      },
    );

    test('a start the SFU refused is sent again on the next start', () async {
      setUpHarness();
      var refuse = true;
      when(harness.session.notifyNoiseCancellationStarted).thenAnswer((
        _,
      ) async {
        sent.add('started:session-0');
        return refuse
            ? const Result.failure(StreamVideoException(message: 'refused'))
            : const Result.success(none);
      });
      final call = harness.buildCall();
      await call.join();

      await call.startAudioProcessing();
      await pumpEventQueue();
      // Not told, so the stop has nothing to undo.
      await call.stopAudioProcessing();
      refuse = false;
      await call.startAudioProcessing();
      await pumpEventQueue();

      expect(sent, ['started:session-0', 'started:session-0']);
    });
  });

  group('new SFU session', () {
    test(
      'a rejoin tells the new session it is running',
      () async {
        setUpHarness(sessionCount: 2);
        final call = harness.buildCall();
        await call.join();
        await call.startAudioProcessing();
        await pumpEventQueue();

        call.debugReceiveSfuError(SfuReconnectionStrategy.rejoin);

        await waitUntil(() => sent.contains('started:session-1'));
        await pumpEventQueue();
        expect(sent.where((s) => !s.startsWith('leave')), [
          'started:session-0',
          'started:session-1',
        ]);
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test(
      'a rejoin while it is off tells the new session nothing',
      () async {
        setUpHarness(sessionCount: 2);
        final call = harness.buildCall();
        await call.join();
        await call.startAudioProcessing();
        await call.stopAudioProcessing();

        call.debugReceiveSfuError(SfuReconnectionStrategy.rejoin);

        await waitUntil(() => call.state.value.status is CallStatusConnected);
        await waitUntil(() => harness.reconnectionCallbacks.length == 2);
        await pumpEventQueue();
        expect(sent.where((s) => s.endsWith('session-1')), isEmpty);
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test(
      'a fast reconnect keeps the session, which is not told again',
      () async {
        setUpHarness();
        final call = harness.buildCall();
        await call.join();
        await call.startAudioProcessing();
        await pumpEventQueue();
        var fastReconnects = 0;
        harness.stubFastReconnect(harness.session, () async {
          fastReconnects++;
          return sessionStartSuccess();
        });

        await harness.emitSfu(harness.session, sfuSocketDropped);
        await waitUntil(() => fastReconnects == 1);
        await waitUntil(() => call.state.value.status is CallStatusConnected);
        await pumpEventQueue();

        expect(sent, ['started:session-0']);
      },
    );

    test(
      'a stop the old session never answers does not hold up the new one',
      () async {
        setUpHarness(sessionCount: 2);
        when(harness.session.notifyNoiseCancellationStopped).thenAnswer((_) {
          sent.add('stopped:session-0');
          return Completer<Result<None>>().future;
        });
        final call = harness.buildCall();
        await call.join();
        await call.startAudioProcessing();
        await call.stopAudioProcessing();
        await call.startAudioProcessing();

        call.debugReceiveSfuError(SfuReconnectionStrategy.rejoin);

        await waitUntil(() => sent.contains('started:session-1'));
        expect(sent.where((s) => !s.startsWith('leave')), [
          'started:session-0',
          'stopped:session-0',
          'started:session-1',
        ]);
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test(
      'reports queued for the replaced session are not sent to the new one',
      () async {
        setUpHarness(sessionCount: 2);
        final [first, second] = harness.sessions;
        final stopped = Completer<Result<None>>();
        when(first.notifyNoiseCancellationStopped).thenAnswer((_) {
          sent.add('stopped:session-0');
          return stopped.future;
        });
        when(second.notifyNoiseCancellationStarted).thenAnswer((_) async {
          sent.add('started:session-1');
          return const Result.failure(StreamVideoException(message: 'refused'));
        });
        final call = harness.buildCall();
        await call.join();
        await call.startAudioProcessing();
        await call.stopAudioProcessing();
        // Queued behind the stop that session-0 does not answer.
        await call.startAudioProcessing();

        call.debugReceiveSfuError(SfuReconnectionStrategy.rejoin);
        await waitUntil(() => sent.contains('started:session-1'));
        stopped.complete(const Result.success(none));
        await pumpEventQueue();

        expect(sent.where((s) => s.endsWith('session-1')), [
          'started:session-1',
        ]);
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test(
      'a migration tells the session on the new SFU it is running',
      () async {
        setUpHarness(sessionCount: 2);
        final [first, _] = harness.sessions;
        when(
          first.waitForMigrationComplete,
        ).thenAnswer((_) async => const Result.success(none));
        final call = harness.buildCall();
        await call.join();
        await call.startAudioProcessing();
        await pumpEventQueue();

        call.debugReceiveGoAway();

        await waitUntil(() => sent.contains('started:session-1'));
        await pumpEventQueue();
        expect(sent.where((s) => !s.startsWith('leave')), [
          'started:session-0',
          'started:session-1',
        ]);
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );
  });

  group('leave', () {
    test('tells the SFU it stopped before the leave', () async {
      setUpHarness();
      final call = harness.buildCall();
      await call.join();
      await call.startAudioProcessing();
      await pumpEventQueue();

      await call.leave();
      await pumpEventQueue();

      expect(sent, [
        'started:session-0',
        'stopped:session-0',
        'leave:session-0',
      ]);
    });

    test(
      'a start still running at the leave is not stopped after it',
      () async {
        setUpHarness();
        final started = Completer<Result<None>>();
        when(harness.session.notifyNoiseCancellationStarted).thenAnswer((_) {
          sent.add('started:session-0');
          return started.future;
        });
        final call = harness.buildCall();
        await call.join();
        await call.startAudioProcessing();
        await pumpEventQueue();

        await call.leave();
        started.complete(const Result.success(none));
        await pumpEventQueue();

        expect(sent, ['started:session-0', 'leave:session-0']);
      },
    );

    test('a leave before the SFU answers the join sends nothing', () async {
      setUpHarness();
      final sfuJoined =
          Completer<
            Result<({SfuCallState callState, Duration fastReconnectDeadline})>
          >();
      when(
        () => harness.session.start(
          reconnectDetails: any(named: 'reconnectDetails'),
          onRtcManagerCreatedCallback: any(
            named: 'onRtcManagerCreatedCallback',
          ),
          isAnonymousUser: any(named: 'isAnonymousUser'),
          capabilities: any(named: 'capabilities'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
          clientEventRetryCount: any(named: 'clientEventRetryCount'),
        ),
      ).thenAnswer((_) => sfuJoined.future);
      final call = harness.buildCall();
      await call.startAudioProcessing();

      final join = call.join();
      await waitUntil(
        () => call.state.value.status is CallStatusConnecting,
      );
      await pumpEventQueue();
      await call.leave();
      sfuJoined.complete(
        Result.success(
          (
            callState: createTestSfuCallState(),
            fastReconnectDeadline: Duration.zero,
          ),
        ),
      );
      await join;
      await pumpEventQueue();

      expect(sent.where((s) => !s.startsWith('leave')), isEmpty);
    });

    test('sends no stop when the SFU was never told it started', () async {
      setUpHarness();
      final call = harness.buildCall();
      await call.join();

      await call.leave();
      await pumpEventQueue();

      expect(sent, ['leave:session-0']);
    });

    test('does not wait on a slow SFU for long', () async {
      setUpHarness();
      when(harness.session.notifyNoiseCancellationStopped).thenAnswer((_) {
        sent.add('stopped:session-0');
        return Completer<Result<None>>().future;
      });
      final call = harness.buildCall();
      await call.join();
      await call.startAudioProcessing();
      await pumpEventQueue();

      final stopwatch = Stopwatch()..start();
      await call.leave();

      expect(
        stopwatch.elapsed,
        lessThan(
          CallNoiseCancellation.stopBeforeLeaveTimeout * 2,
        ),
      );
      expect(sent, [
        'started:session-0',
        'stopped:session-0',
        'leave:session-0',
      ]);
    });
  });
}

CoordinatorJoined _joinedWithSettings(CallSettings settings) {
  return CoordinatorJoined(
    wasCreated: true,
    members: const {},
    users: const {},
    duration: '0',
    statsOptions: const StatsOptions(
      enableRtcStats: true,
      reportingIntervalMs: 5000,
    ),
    ownCapabilities: const [CallPermission.enableNoiseCancellation],
    metadata: CallMetadata(
      cid: SampleCallData.defaultCid,
      details: SampleCallData.defaultCallMetadata.details,
      settings: settings,
      session: const CallSessionData(),
      users: const {},
      members: const {},
    ),
    transport: CallJoinTransportSfu(SampleCallData.defaultCredentials),
  );
}
