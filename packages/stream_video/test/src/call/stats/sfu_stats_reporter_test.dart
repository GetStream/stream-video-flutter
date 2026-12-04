import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/protobuf/video/sfu/models/models.pb.dart'
    show AndroidThermalState, PerformanceStats;
import 'package:stream_video/protobuf/video/sfu/signal_rpc/signal.pb.dart'
    as sfu;
import 'package:stream_video/src/call/stats/sfu_stats_reporter.dart';
import 'package:stream_video/src/call/stats/trace_record.dart';
import 'package:stream_video/src/call/stats/tracer.dart';
import 'package:stream_video/src/webrtc/rtc_manager.dart';
import 'package:stream_video/src/webrtc/traced_peer_connection.dart';
import 'package:stream_video/stream_video.dart';

import '../../../test_helpers.dart';
import '../../fixtures/fake_stream_video_platform.dart';

class MockRtcManager extends Mock implements RtcManager {
  @override
  Future<void> dispose() {
    return Future.value();
  }
}

class FakeSubscriber extends Fake implements TracedStreamPeerConnection {
  @override
  Future<void> dispose() {
    return Future.value();
  }

  @override
  final Tracer tracer = Tracer('subscriber');

  @override
  Future<void> traceStats(List<Map<String, dynamic>> newRtcStats) async {}

  @override
  List<PerformanceStats> getPerformanceStats(
    List<RtcStats> rtcStats,
    SfuTrackType? Function(String) trackIdToTrackType,
  ) => const [];

  @override
  Future<
    ({
      List<RtcStats> rtcStats,
      RtcPrintableStats printable,
      List<Map<String, dynamic>> rawStats,
    })
  >
  getStats() async {
    return (
      rtcStats: <RtcStats>[],
      printable: const RtcPrintableStats(local: '', remote: ''),
      rawStats: <Map<String, dynamic>>[
        {'type': 'test'},
      ],
    );
  }
}

/// A subscriber whose `getStats` never completes.
class UnresponsiveSubscriber extends FakeSubscriber {
  @override
  Future<void> dispose() {
    return Future.value();
  }

  @override
  Future<
    ({
      List<RtcStats> rtcStats,
      RtcPrintableStats printable,
      List<Map<String, dynamic>> rawStats,
    })
  >
  getStats() {
    return Completer<
          ({
            List<RtcStats> rtcStats,
            RtcPrintableStats printable,
            List<Map<String, dynamic>> rawStats,
          })
        >()
        .future;
  }
}

/// A subscriber whose first `getStats` never completes; later ones do.
class FirstUnresponsiveSubscriber extends FakeSubscriber {
  var _calls = 0;

  @override
  Future<void> dispose() {
    return Future.value();
  }

  @override
  Future<
    ({
      List<RtcStats> rtcStats,
      RtcPrintableStats printable,
      List<Map<String, dynamic>> rawStats,
    })
  >
  getStats() {
    if (_calls++ == 0) {
      return Completer<
            ({
              List<RtcStats> rtcStats,
              RtcPrintableStats printable,
              List<Map<String, dynamic>> rawStats,
            })
          >()
          .future;
    }
    return super.getStats();
  }
}

final class _ThrowingThermalPlatform extends StreamVideoPlatform {
  @override
  Stream<DeviceThermalStatus> thermalStatusChanges() {
    throw UnsupportedError('no thermal status');
  }
}

SfuStatsReporter _createReporter({
  required MockCallSession callSession,
  required MockSfuClient sfuClient,
  required FakeSubscriber subscriber,
  bool enableRtcStats = false,
}) {
  final rtcManager = MockRtcManager();
  when(() => rtcManager.subscriber).thenReturn(subscriber);
  when(() => rtcManager.publisher).thenReturn(null);
  when(() => callSession.rtcManager).thenReturn(rtcManager);

  when(
    () => sfuClient.sendStats(any()),
  ).thenAnswer(
    (_) async => Result.success(sfu.SendStatsResponse()),
  );

  return SfuStatsReporter(
    callSession: callSession,
    statsOptions: StatsOptions(
      enableRtcStats: enableRtcStats,
      reportingIntervalMs: 500,
    ),
  );
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(sfu.SendStatsRequest());
  });

  group('SfuStatsReporter.flush', () {
    late MockCallSession callSession;
    late MockSfuClient sfuClient;
    late FakeSubscriber subscriber;

    setUp(() {
      callSession = MockCallSession();
      sfuClient = MockSfuClient();
      subscriber = FakeSubscriber();

      when(() => callSession.sessionId).thenReturn('test-session-id');
      when(() => callSession.sfuClient).thenReturn(sfuClient);
      when(callSession.getTrace).thenReturn(
        [
          TraceSlice(
            snapshot: [],
            rollback: () {},
          ),
        ],
      );
    });

    test('sends stats on flush before stop', () async {
      final reporter = _createReporter(
        callSession: callSession,
        sfuClient: sfuClient,
        subscriber: subscriber,
      );

      await reporter.flush();
      reporter.stop();

      verify(() => sfuClient.sendStats(any())).called(1);
    });

    group('device state', () {
      setUp(() {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      });

      tearDown(() {
        CurrentPlatform.debugCurrentPlatformOverride = null;
        StreamVideoPlatform.debugUnregister();
      });

      sfu.SendStatsRequest sentRequest() {
        return verify(
              () => sfuClient.sendStats(captureAny()),
            ).captured.single
            as sfu.SendStatsRequest;
      }

      test(
        'sends the thermal status and battery saver mode it reads',
        () async {
          final thermal = StreamController<DeviceThermalStatus>.broadcast();
          addTearDown(thermal.close);
          StreamVideoPlatform.instance = FakeStreamVideoPlatform(
            batterySaveMode: () async => true,
            thermalChanges: thermal.stream,
          );

          final reporter = _createReporter(
            callSession: callSession,
            sfuClient: sfuClient,
            subscriber: subscriber,
          );
          thermal.add(DeviceThermalStatus.severe);
          await pumpEventQueue();

          await reporter.flush();
          reporter.stop();

          final request = sentRequest();
          expect(
            request.android.thermalState,
            AndroidThermalState.ANDROID_THERMAL_STATE_SEVERE,
          );
          expect(request.android.isPowerSaverMode, isTrue);
        },
      );

      test('is created when the thermal status changes throw', () async {
        StreamVideoPlatform.instance = _ThrowingThermalPlatform();

        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: subscriber,
        );

        await reporter.flush();
        reporter.stop();

        expect(sentRequest().android.hasThermalState(), isFalse);
      });

      test('still sends when the battery saver read fails', () async {
        StreamVideoPlatform.instance = FakeStreamVideoPlatform(
          batterySaveMode: () async => throw Exception('no battery'),
        );

        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: subscriber,
        );

        await reporter.flush();
        reporter.stop();

        expect(sentRequest().android.hasIsPowerSaverMode(), isFalse);
      });
    });

    group("the platform audio controller's trace", () {
      late bool rolledBack;

      setUp(() {
        rolledBack = false;
        final audio = MockPlatformAudioController();
        when(audio.getTrace).thenReturn(
          TraceSlice(
            snapshot: const [
              TraceRecord(
                tag: 'platformAudioTraceProbe',
                data: null,
                timestamp: 1,
              ),
            ],
            rollback: () => rolledBack = true,
          ),
        );
        PlatformAudioController.instance = audio;
        addTearDown(() => PlatformAudioController.instance = null);
      });

      test('is sent with the stats', () async {
        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: subscriber,
          enableRtcStats: true,
        );

        await reporter.flush();
        reporter.stop();

        final request =
            verify(() => sfuClient.sendStats(captureAny())).captured.single
                as sfu.SendStatsRequest;
        expect(request.rtcStats, contains('platformAudioTraceProbe'));
        expect(rolledBack, isFalse);
      });

      test('is rolled back when the stats are not sent', () async {
        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: subscriber,
          enableRtcStats: true,
        );
        when(
          () => sfuClient.sendStats(any()),
        ).thenAnswer((_) async => failureWithError('sfu down'));

        await reporter.flush();
        reporter.stop();

        expect(rolledBack, isTrue);
      });
    });

    test('flush is a no-op after stop', () async {
      final reporter = _createReporter(
        callSession: callSession,
        sfuClient: sfuClient,
        subscriber: subscriber,
      );

      reporter.stop();
      await reporter.flush();

      verifyNever(() => sfuClient.sendStats(any()));
    });

    test('a getStats that never completes does not hold up reports', () {
      fakeAsync((async) {
        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: UnresponsiveSubscriber(),
        );

        var firstDone = false;
        var secondDone = false;
        reporter.sendSfuStats().then((_) => firstDone = true);
        reporter.sendSfuStats().then((_) => secondDone = true);

        async.elapse(const Duration(seconds: 6));
        expect(firstDone, isTrue);
        expect(secondDone, isFalse, reason: 'it waits for the lock');

        async.elapse(const Duration(seconds: 5));
        expect(secondDone, isTrue);
      });
    });

    test('sends only the flush once stopped, not a send queued before it', () {
      fakeAsync((async) {
        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: FirstUnresponsiveSubscriber(),
        );
        // A publisher that answers, so a send whose subscriber stats time
        // out still has something to send.
        final rtcManager = callSession.rtcManager!;
        when(() => rtcManager.publisher).thenReturn(FakeSubscriber());

        // Waits for the subscriber's stats until they time out.
        unawaited(reporter.sendSfuStats());
        async.flushMicrotasks();

        var flushed = false;
        reporter.flush().then((_) => flushed = true);
        async.elapse(const Duration(seconds: 2));
        expect(flushed, isTrue, reason: 'the flush gives up waiting');
        reporter.stop();

        async.elapse(const Duration(seconds: 10));

        verify(() => sfuClient.sendStats(any())).called(1);
      });
    });

    test(
      'does not send once stopped while the battery read is pending',
      () async {
        // A platform the battery saver mode is read on, and the thermal
        // status is not, whatever runs the test.
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.macOS;
        addTearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);

        final batteryRead = Completer<bool>();
        var batteryAsked = false;
        StreamVideoPlatform.instance = FakeStreamVideoPlatform(
          batterySaveMode: () {
            batteryAsked = true;
            return batteryRead.future;
          },
        );
        addTearDown(StreamVideoPlatform.debugUnregister);

        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: subscriber,
        );

        final send = reporter.sendSfuStats();
        await pumpEventQueue();
        expect(batteryAsked, isTrue);

        reporter.stop();
        batteryRead.complete(false);
        await send;

        verifyNever(() => sfuClient.sendStats(any()));
      },
    );

    test(
      'still sends a send kept after stop once the battery read is done',
      () async {
        // A platform the battery saver mode is read on, and the thermal
        // status is not, whatever runs the test.
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.macOS;
        addTearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);

        final batteryRead = Completer<bool>();
        var batteryAsked = false;
        StreamVideoPlatform.instance = FakeStreamVideoPlatform(
          batterySaveMode: () {
            batteryAsked = true;
            return batteryRead.future;
          },
        );
        addTearDown(StreamVideoPlatform.debugUnregister);

        final reporter = _createReporter(
          callSession: callSession,
          sfuClient: sfuClient,
          subscriber: subscriber,
        );

        final send = reporter.sendSfuStats(keepAfterStop: true);
        await pumpEventQueue();
        expect(batteryAsked, isTrue);

        reporter.stop();
        batteryRead.complete(false);
        await send;

        verify(() => sfuClient.sendStats(any())).called(1);
      },
    );
  });
}
