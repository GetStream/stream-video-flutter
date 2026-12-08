import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;
import 'package:visibility_detector/visibility_detector.dart';

import '../mocks.dart';

class _MockMediaStream extends Mock implements rtc.MediaStream {}

class _MockRtcRemoteTrack extends Mock implements RtcRemoteTrack {}

class _MockDynascaleManager extends Mock implements DynascaleManager {}

const _textureId = 1;

void main() {
  const methodChannel = MethodChannel('FlutterWebRTC.Method');
  const textureChannel = MethodChannel('FlutterWebRTC/Texture$_textureId');

  late Completer<void> createRenderer;
  late bool createFails;
  late List<MethodCall> calls;

  setUp(() {
    createRenderer = Completer<void>();
    createFails = false;
    calls = [];

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(methodChannel, (call) async {
      calls.add(call);
      if (call.method == 'createVideoRenderer') {
        await createRenderer.future;
        if (createFails) throw PlatformException(code: 'failed');
        return {'textureId': _textureId};
      }
      return null;
    });
    // The renderer listens to its texture's event channel once created.
    messenger.setMockMethodCallHandler(textureChannel, (_) async => null);
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(methodChannel, null);
    messenger.setMockMethodCallHandler(textureChannel, null);
  });

  RtcLocalVideoTrack track(String streamId) {
    final stream = _MockMediaStream();
    when(() => stream.id).thenReturn(streamId);
    when(() => stream.ownerTag).thenReturn('local');

    final track = MockRtcLocalVideoTrack();
    when(() => track.mediaStream).thenReturn(stream);
    return track;
  }

  // Platform messages complete outside the test's fake clock.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }

  int disposeCalls() =>
      calls.where((call) => call.method == 'videoRendererDispose').length;

  // Waits for the renderer's release, so no platform call outlives the test.
  Future<void> released(WidgetTester tester) async {
    for (var i = 0; i < 10 && disposeCalls() == 0; i++) {
      await settle(tester);
    }
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await released(tester);
  }

  List<String> setStreamIds() => [
    for (final call in calls)
      if (call.method == 'videoRendererSetSrcObject')
        (call.arguments as Map)['streamId'] as String,
  ];

  testWidgets(
    'sets the latest track once initialised when the track changes before',
    (tester) async {
      await tester.pumpWidget(VideoTrackRenderer(videoTrack: track('first')));

      // A migration replaces the track while the renderer is still being
      // created on the platform side.
      await tester.pumpWidget(VideoTrackRenderer(videoTrack: track('second')));
      expect(tester.takeException(), isNull);

      createRenderer.complete();
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(setStreamIds(), ['second']);

      await unmount(tester);
      expect(setStreamIds(), ['second', '']);
      expect(disposeCalls(), 1);
    },
  );

  testWidgets('sets a changed track once initialised', (tester) async {
    createRenderer.complete();
    await tester.pumpWidget(VideoTrackRenderer(videoTrack: track('first')));
    await settle(tester);

    await tester.pumpWidget(VideoTrackRenderer(videoTrack: track('second')));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(setStreamIds(), ['first', 'second']);

    await unmount(tester);
    expect(setStreamIds(), ['first', 'second', '']);
    expect(disposeCalls(), 1);
  });

  testWidgets(
    'releases the renderer without setting a stream when disposed before '
    'initialisation finishes',
    (tester) async {
      await tester.pumpWidget(VideoTrackRenderer(videoTrack: track('first')));
      await tester.pumpWidget(const SizedBox());

      createRenderer.complete();
      await released(tester);

      expect(tester.takeException(), isNull);
      expect(setStreamIds(), isEmpty);
      expect(disposeCalls(), 1);
    },
  );

  testWidgets('keeps the placeholder when initialisation fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      VideoTrackRenderer(
        videoTrack: track('first'),
        placeholderBuilder: (_) =>
            const Text('placeholder', textDirection: TextDirection.ltr),
      ),
    );

    createFails = true;
    createRenderer.complete();
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('placeholder'), findsOneWidget);
    expect(setStreamIds(), isEmpty);

    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  // After its publisher migrates, a remote screen share arrives again under the
  // same track id, as a new track. The call state then changes, so the tile
  // rebuilds (see `call_state_notifier_test.dart`); this pins that a rebuild
  // reaches the platform renderer it already has.
  testWidgets('a rebuilt StreamVideoRenderer shows the remote track it now '
      'gets under the same id', (
    tester,
  ) async {
    createRenderer.complete();
    // The renderer reports its visibility; with no delays, neither the
    // detector nor the registry leaves a timer behind.
    final updateInterval = VisibilityDetectorController.instance.updateInterval;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    addTearDown(
      () =>
          VisibilityDetectorController.instance.updateInterval = updateInterval,
    );

    RtcRemoteTrack remoteTrack(String streamId) {
      final stream = _MockMediaStream();
      when(() => stream.id).thenReturn(streamId);
      when(() => stream.ownerTag).thenReturn('remote');

      final track = _MockRtcRemoteTrack();
      when(() => track.mediaStream).thenReturn(stream);
      return track;
    }

    final dynascale = _MockDynascaleManager();
    when(() => dynascale.incomingVideoSettings).thenReturn(null);

    final call = MockCall();
    when(() => call.state).thenAnswer(
      (_) => MutableStateEmitter<CallState>(MockCallState(), sync: true),
    );
    when(() => call.dynascaleManager).thenReturn(dynascale);
    when(
      () => call.viewportVisibility,
    ).thenReturn(
      ViewportVisibilityRegistry(
        releaseGrace: Duration.zero,
        onAggregate: (_) async => true,
      ),
    );

    final participant = CallParticipantState(
      name: 'bob',
      userId: 'bob',
      sessionId: 'bob-session',
      custom: const {},
      roles: const [],
      trackIdPrefix: 'bob',
      publishedTracks: {
        SfuTrackType.screenShare: TrackState.remote(
          subscribed: true,
          received: true,
        ),
      },
    );

    Future<void> pumpWith(RtcRemoteTrack track) async {
      when(() => call.getTrack('bob', SfuTrackType.screenShare)).thenReturn(
        track,
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: StreamVideoRenderer(
            call: call,
            participant: participant,
            videoTrackType: SfuTrackType.screenShare,
            placeholderBuilder: (_) => const SizedBox(),
          ),
        ),
      );
      await settle(tester);
    }

    await pumpWith(remoteTrack('first'));
    await pumpWith(remoteTrack('second'));

    expect(tester.takeException(), isNull);
    // One renderer, kept across the rebuild, now showing the new stream.
    expect(setStreamIds(), ['first', 'second']);

    await unmount(tester);
    expect(disposeCalls(), 1);
  });
}
