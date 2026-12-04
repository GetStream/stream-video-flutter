// ignore_for_file: missing_override_of_must_be_overridden

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/call/stats/stats_reporter.dart';
import 'package:stream_video/src/webrtc/rtc_manager.dart';
import 'package:stream_video/src/webrtc/traced_peer_connection.dart';
import 'package:stream_video/stream_video.dart';

import '../../fixtures/fake_stream_video_platform.dart';

class _MockRtcManager extends Mock implements RtcManager {}

class _MockPeerConnection extends Mock implements TracedStreamPeerConnection {}

void main() {
  late StatsReporter reporter;

  setUp(() {
    final subscriber = _MockPeerConnection();
    when(subscriber.getStats).thenAnswer(
      (_) async => (
        rtcStats: <RtcStats>[],
        printable: const RtcPrintableStats(local: '', remote: ''),
        rawStats: <Map<String, dynamic>>[],
      ),
    );
    final rtcManager = _MockRtcManager();
    when(() => rtcManager.publisher).thenReturn(null);
    when(() => rtcManager.subscriber).thenReturn(subscriber);

    reporter = StatsReporter(
      rtcManager: rtcManager,
      clientEnvironment: const ClientEnvironment(
        sfu: '',
        sdkVersion: '',
        webRtcVersion: '',
      ),
    );

    // A platform battery and thermal state are read on.
    CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
  });

  tearDown(() {
    CurrentPlatform.debugCurrentPlatformOverride = null;
    StreamVideoPlatform.debugUnregister();
    reporter.dispose();
  });

  Future<CallMetrics?> firstTick() async {
    // The first tick reads the battery and thermal state.
    await reporter.run(interval: const Duration(milliseconds: 1)).first;
    await pumpEventQueue();
    return reporter.currentMetrics;
  }

  test('records the battery level and thermal status it reads', () async {
    StreamVideoPlatform.instance = FakeStreamVideoPlatform(
      battery: 42,
      thermal: DeviceThermalStatus.severe,
    );

    final metrics = await firstTick();

    expect(metrics?.batteryLevelHistory, [42]);
    expect(metrics?.initialBatteryLevel, 42);
    expect(metrics?.thermalStatusHistory, [DeviceThermalStatus.severe.index]);
  });

  test(
    'records no sample when the battery and thermal state are unknown',
    () async {
      StreamVideoPlatform.instance = FakeStreamVideoPlatform();

      final metrics = await firstTick();

      expect(metrics?.batteryLevelHistory, isEmpty);
      expect(metrics?.thermalStatusHistory, isEmpty);
    },
  );

  test('reads only the battery level on macOS', () async {
    CurrentPlatform.debugCurrentPlatformOverride = PlatformType.macOS;
    StreamVideoPlatform.instance = FakeStreamVideoPlatform(
      battery: 80,
      thermal: DeviceThermalStatus.light,
    );

    final metrics = await firstTick();

    expect(metrics?.batteryLevelHistory, [80]);
    expect(metrics?.thermalStatusHistory, isEmpty);
  });
}
