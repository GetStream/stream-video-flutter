// ignore_for_file: missing_override_of_must_be_overridden

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_core/stream_core.dart';
import 'package:stream_video/protobuf/video/sfu/event/events.pb.dart'
    as sfu_events;
import 'package:stream_video/src/call/session/call_session.dart';
import 'package:stream_video/src/call/session/call_session_config.dart';
import 'package:stream_video/src/call/stats/tracer.dart';
import 'package:stream_video/src/sfu/data/events/sfu_events.dart';
import 'package:stream_video/src/sfu/ws/sfu_ws.dart';
import 'package:stream_video/src/webrtc/peer_connection_factory.dart';
import 'package:stream_video/src/webrtc/rtc_manager.dart';
import 'package:stream_video/src/webrtc/rtc_manager_factory.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;

import '../../../test_helpers.dart';
import '../fixtures/call_test_helpers.dart';
import '../fixtures/data.dart';

class _MockSfuWebSocket extends Mock implements SfuWebSocket {}

class _MockRtcManagerFactory extends Mock implements RtcManagerFactory {}

class _MockStreamPeerConnectionFactory extends Mock
    implements StreamPeerConnectionFactory {}

// A CallSession whose SFU socket answers the join at once, and whose
// RtcManager is created when rtcManager completes.
CallSession _buildSession({
  required Completer<RtcManager> rtcManager,
}) {
  final callCid = SampleCallData.defaultCid;
  final stateManager = createTestCallStateManager();

  final events = MutableSharedEmitter<SfuEvent>();
  final sfuWS = _MockSfuWebSocket();
  when(() => sfuWS.events).thenAnswer((_) => events);
  when(sfuWS.connect).thenAnswer((_) async => const Result.success(none));
  when(
    () => sfuWS.disconnect(any(), any()),
  ).thenAnswer((_) async => const Result.success(none));
  when(
    () => sfuWS.send(any()),
  ).thenReturn(const Result<void>.success(null));
  when(
    () => sfuWS.waitForJoinResponse(timeLimit: any(named: 'timeLimit')),
  ).thenAnswer(
    (_) async => Result.success(
      SfuJoinResponseEvent(callState: createTestSfuCallState()),
    ),
  );

  final pcFactory = _MockStreamPeerConnectionFactory();
  when(
    () => pcFactory.getGenericSdp(any()),
  ).thenAnswer((_) async => 'v=0');

  final rtcManagerFactory = _MockRtcManagerFactory();
  when(() => rtcManagerFactory.pcFactory).thenReturn(pcFactory);
  when(
    () => rtcManagerFactory.makeRtcManager(
      sfuClient: any(named: 'sfuClient'),
      stateManager: any(named: 'stateManager'),
      host: any(named: 'host'),
      clientDetails: any(named: 'clientDetails'),
      publisherId: any(named: 'publisherId'),
      sessionSequence: any(named: 'sessionSequence'),
      publishOptions: any(named: 'publishOptions'),
      statsOptions: any(named: 'statsOptions'),
      callSessionConfig: any(named: 'callSessionConfig'),
      clientEventRetryCount: any(named: 'clientEventRetryCount'),
      e2eeManager: any(named: 'e2eeManager'),
    ),
  ).thenAnswer((_) => rtcManager.future);

  final host = setupMockCallHost();
  when(() => host.apiKey).thenReturn('test-api-key');
  when(() => host.webrtcInitialized).thenAnswer((_) async {});

  return CallSession(
    retryPolicy: const RetryPolicy(),
    callCid: callCid,
    sessionSeq: 0,
    sessionId: 'test-session',
    config: const CallSessionConfig(
      sfuName: 'test-sfu',
      sfuToken: 'test-token',
      sfuUrl: 'https://test.example.com',
      sfuWsEndpoint: 'wss://test.example.com/ws',
      rtcConfig: RTCConfiguration(),
    ),
    stateManager: stateManager,
    dynascaleManager: DynascaleManager(stateManager: stateManager),
    onReconnectionNeeded: (_, _, _) {},
    onIceConnected: (_) {},
    onSuspendedAudioTrackRecorded: (_) {},
    sdpEditor: MockSdpEditor(),
    networkMonitor: setupMockInternetConnection(),
    statsOptions: const StatsOptions(
      enableRtcStats: false,
      reportingIntervalMs: 500,
    ),
    host: host,
    tracer: Tracer(null),
    pcFactory: pcFactory,
    sfuWS: sfuWS,
    rtcManagerFactory: rtcManagerFactory,
  );
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
    registerFallbackValue(sfu_events.SfuRequest());
    registerFallbackValue(rtc.TransceiverDirection.RecvOnly);
    registerFallbackValue(MockSfuClient());
    registerFallbackValue(Duration.zero);
  });

  test(
    'a close while the rtcManager is being made disposes it once made',
    () async {
      final made = Completer<RtcManager>();
      final session = _buildSession(rtcManager: made);
      final rtcManager = MockRtcManager();
      when(rtcManager.dispose).thenAnswer((_) async {});

      var callbackRan = false;
      final start = session.start(
        isAnonymousUser: true,
        onRtcManagerCreatedCallback: (_) => callbackRan = true,
      );
      await pumpEventQueue();

      await session.close(CloseCode.normalClosure);
      made.complete(rtcManager);
      final result = await start;

      expect(result.isFailure, isTrue);
      verify(rtcManager.dispose).called(1);
      expect(session.rtcManager, isNull);
      expect(session.statsReporter, isNull);
      expect(callbackRan, isFalse);
    },
  );

  test(
    'a close while the created callback runs ends the start',
    () async {
      final made = Completer<RtcManager>();
      final session = _buildSession(rtcManager: made);
      final rtcManager = MockRtcManager();
      when(rtcManager.dispose).thenAnswer((_) async {});
      when(rtcManager.flushPendingDecryptors).thenAnswer((_) async {});
      made.complete(rtcManager);

      final callbackEntered = Completer<void>();
      final callbackDone = Completer<void>();
      final start = session.start(
        isAnonymousUser: true,
        onRtcManagerCreatedCallback: (_) {
          callbackEntered.complete();
          return callbackDone.future;
        },
      );
      await callbackEntered.future;

      await session.close(CloseCode.normalClosure);
      callbackDone.complete();
      final result = await start;

      expect(result.isFailure, isTrue);
      expect(session.statsReporter, isNull);
      verify(rtcManager.dispose).called(1);
    },
  );

  for (final (name, end) in <(String, Future<void> Function(CallSession))>[
    ('close', (session) => session.close(CloseCode.normalClosure)),
    ('leave', (session) async => session.leave(reason: 'test')),
  ]) {
    test('a $name while the events are being listened to ends the start '
        'before the join', () async {
      final session = _buildSession(rtcManager: Completer<RtcManager>());

      final start = session.start(isAnonymousUser: true);
      await end(session);
      final result = await start;

      expect(result.isFailure, isTrue);
      expect(session.debugIsRtcManagerSubjectClosed, isTrue);
      verifyNever(() => session.sfuWS.send(any()));
    });
  }

  test('a start nothing closes keeps the rtcManager', () async {
    final made = Completer<RtcManager>();
    final session = _buildSession(rtcManager: made);
    final rtcManager = MockRtcManager();
    when(rtcManager.dispose).thenAnswer((_) async {});

    when(rtcManager.flushPendingDecryptors).thenAnswer((_) async {});

    final start = session.start(isAnonymousUser: true);
    await pumpEventQueue();
    made.complete(rtcManager);
    final result = await start;

    expect(result.isSuccess, isTrue);
    expect(session.rtcManager, same(rtcManager));
    verifyNever(rtcManager.dispose);
  });
}
