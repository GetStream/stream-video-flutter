import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/src/call_screen/call_content/picture_in_picture/web/picture_in_picture_browser.dart';
import 'package:stream_video_flutter/src/call_screen/call_content/picture_in_picture/web/video_window_placeholder.dart';
import 'package:stream_video_flutter/src/call_screen/call_content/picture_in_picture/web/web_picture_in_picture_browser.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

import '../../../../../test_utils/test_wrapper.dart';
import '../../../../mocks.dart';

typedef _Source = ({
  rtc.MediaStreamTrack? track,
  VideoWindowPlaceholder? placeholder,
});

/// A browser with `<video>` picture-in-picture and no Document
/// Picture-in-Picture, which records what the view asks of it.
class _FakeBrowser implements PictureInPictureBrowser {
  _FakeBrowser({required this.flutterAppProperty});

  // The page's media session, which every view shares.
  static final handlers = <String, VoidCallback?>{};
  static final instances = <_FakeBrowser>[];

  @override
  String? flutterAppProperty;

  @override
  VoidCallback? onWindowClosed;

  bool videoWindowOpen = false;
  _Source? opened;

  // When set, [openVideoWindow] waits for it before the window opens.
  Completer<void>? openGate;
  final prepared = <_Source>[];
  int disposeCount = 0;

  @override
  bool get isDocumentWindowSupported => false;

  @override
  bool get isVideoWindowSupported => true;

  @override
  bool get isOpen => videoWindowOpen;

  @override
  bool get preparesVideoWindow => false;

  @override
  Size? get lastWindowSize => null;

  @override
  bool setActionHandler(String action, VoidCallback? handler) {
    handlers[action] = handler;
    return true;
  }

  @override
  void setCallState({required bool microphoneOn, required bool cameraOn}) {}

  @override
  Future<int?> openDocumentWindow({
    required Size size,
    required Color background,
  }) async => null;

  @override
  void prepareVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) => prepared.add((track: track, placeholder: placeholder));

  @override
  Future<bool> openVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) async {
    if (track == null && placeholder == null) return false;
    await openGate?.future;
    opened = (track: track, placeholder: placeholder);
    videoWindowOpen = true;
    return true;
  }

  @override
  void close() {
    if (!videoWindowOpen) return;
    videoWindowOpen = false;
    onWindowClosed?.call();
  }

  @override
  void dispose() {
    disposeCount++;
    close();
  }

  @override
  void removeView(int viewId) {}
}

class _MockRtcTrack extends Mock implements RtcTrack {}

class _MockMediaStreamTrack extends Mock implements rtc.MediaStreamTrack {}

class _MockTrackState extends Mock implements TrackState {}

void main() {
  late MockCall call;
  late MutableStateEmitter<CallState> emitter;

  // The participants in the order given: the tests set the order themselves.
  final keepOrder = CallParticipantSort<CallParticipantState>((a, b) => 0);

  CallState stateWith(
    List<CallParticipantState> participants, {
    CallStatus? status,
    CallParticipantState? local,
  }) {
    final state = MockCallState();
    when(() => state.status).thenReturn(status ?? CallStatus.connected());
    when(() => state.callParticipants).thenReturn(participants);
    when(() => state.localParticipant).thenReturn(local);
    return state;
  }

  MockCallParticipantState participant(
    String key, {
    String? name,
    bool video = false,
    bool screenShare = false,
    bool audio = false,
  }) {
    final participant = MockCallParticipantState();
    when(() => participant.uniqueParticipantKey).thenReturn(key);
    when(() => participant.userId).thenReturn(key);
    when(() => participant.sessionId).thenReturn('session-$key');
    when(() => participant.name).thenReturn(name ?? key);
    when(() => participant.trackIdPrefix).thenReturn('prefix-$key');
    when(() => participant.isVideoEnabled).thenReturn(video);
    when(() => participant.isAudioEnabled).thenReturn(audio);
    when(() => participant.isScreenShareEnabled).thenReturn(screenShare);
    when(
      () => participant.screenShareTrack,
    ).thenReturn(screenShare ? _MockTrackState() : null);
    when(() => participant.isLocal).thenReturn(false);
    return participant;
  }

  // A track [call] returns for [key]'s [type].
  rtc.MediaStreamTrack trackOf(String key, SfuTrackType type) {
    final mediaTrack = _MockMediaStreamTrack();
    final track = _MockRtcTrack();
    when(() => track.mediaTrack).thenReturn(mediaTrack);
    when(() => call.getTrack('prefix-$key', type)).thenReturn(track);
    return mediaTrack;
  }

  setUp(() {
    _FakeBrowser.handlers.clear();
    _FakeBrowser.instances.clear();
    createPictureInPictureBrowser = ({required flutterAppProperty}) {
      final browser = _FakeBrowser(flutterAppProperty: flutterAppProperty);
      _FakeBrowser.instances.add(browser);
      return browser;
    };
    call = MockCall();
    // No grace, so nothing is left pending when the window closes.
    when(() => call.viewportVisibility).thenReturn(
      ViewportVisibilityRegistry(
        releaseGrace: Duration.zero,
        onAggregate: (_) async => true,
      ),
    );
    emitter = MutableStateEmitter<CallState>(stateWith([]), sync: true);
    when(() => call.state).thenAnswer((_) => emitter);
  });

  tearDown(
    () => createPictureInPictureBrowser = WebPictureInPictureBrowser.new,
  );

  _FakeBrowser browser() => _FakeBrowser.instances.last;

  Future<StreamPictureInPictureWebController> pumpView(
    WidgetTester tester, {
    PictureInPictureConfiguration? configuration,
    Key? key,
  }) async {
    late StreamPictureInPictureWebController controller;
    await tester.pumpWidget(
      TestWrapper(
        child: StreamPictureInPictureWebView(
          key: key,
          call: call,
          configuration:
              configuration ??
              PictureInPictureConfiguration(
                enablePictureInPicture: true,
                sort: keepOrder,
              ),
          child: Builder(
            builder: (context) {
              controller = StreamPictureInPictureWebController.maybeOf(
                context,
              )!;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    return controller;
  }

  group('the video window', () {
    testWidgets('shows the first participant by the sort with video on', (
      tester,
    ) async {
      final b = trackOf('b', SfuTrackType.video);
      emitter.value = stateWith([
        participant('a'),
        participant('b', video: true),
      ]);
      final controller = await pumpView(tester);

      expect(await controller.open(), isTrue);
      expect(browser().opened?.track, b);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('shows the first participant initials with no video on', (
      tester,
    ) async {
      emitter.value = stateWith([
        participant('a', name: 'Rene Floor'),
        participant('b'),
      ]);
      final controller = await pumpView(tester);

      await controller.open();
      expect(browser().opened?.track, isNull);
      expect(browser().opened?.placeholder?.name, 'Rene Floor');
    });

    testWidgets('names the placeholder by user id without a name', (
      tester,
    ) async {
      emitter.value = stateWith([participant('user-1', name: '')]);
      final controller = await pumpView(tester);

      await controller.open();
      expect(browser().opened?.placeholder?.name, 'user-1');
    });

    testWidgets('prefers a screen share by default', (tester) async {
      trackOf('a', SfuTrackType.video);
      final screenShare = trackOf('a', SfuTrackType.screenShare);
      emitter.value = stateWith([
        participant('a', video: true, screenShare: true),
      ]);
      final controller = await pumpView(tester);

      await controller.open();
      expect(browser().opened?.track, screenShare);
    });

    testWidgets('prefers the camera when asked', (tester) async {
      final camera = trackOf('a', SfuTrackType.video);
      trackOf('a', SfuTrackType.screenShare);
      emitter.value = stateWith([
        participant('a', video: true, screenShare: true),
      ]);
      final controller = await pumpView(
        tester,
        configuration: PictureInPictureConfiguration(
          enablePictureInPicture: true,
          sort: keepOrder,
          pipTrackPriority: PipTrackPriority.camera,
        ),
      );

      await controller.open();
      expect(browser().opened?.track, camera);
    });

    testWidgets('keeps the participant it shows subscribed while open', (
      tester,
    ) async {
      final aggregates = <ViewportAggregate>[];
      when(() => call.viewportVisibility).thenReturn(
        ViewportVisibilityRegistry(
          releaseGrace: Duration.zero,
          onAggregate: (aggregate) async {
            aggregates.add(aggregate);
            return true;
          },
        ),
      );
      trackOf('b', SfuTrackType.video);
      emitter.value = stateWith([
        participant('a'),
        participant('b', video: true),
      ]);
      final controller = await pumpView(tester);

      await controller.open();
      expect(aggregates.last.track.trackIdPrefix, 'prefix-b');
      expect(aggregates.last.track.trackType, SfuTrackType.video);
      expect(aggregates.last.visibility, ViewportVisibility.visible);
      expect(aggregates.last.persistWhenHidden, isTrue);

      controller.close();
      await tester.pump();
      expect(aggregates.last.visibility, ViewportVisibility.hidden);
    });

    testWidgets('opens once when asked again while opening', (tester) async {
      emitter.value = stateWith([participant('a')]);
      final controller = await pumpView(tester);
      final gate = browser().openGate = Completer<void>();

      final first = controller.open();
      expect(await controller.open(), isFalse);
      gate.complete();

      expect(await first, isTrue);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('closes a window the call ended while it opened', (
      tester,
    ) async {
      emitter.value = stateWith([participant('a')]);
      final controller = await pumpView(tester);
      final gate = browser().openGate = Completer<void>();

      final opening = controller.open();
      emitter.value = stateWith(
        [],
        status: CallStatus.disconnected(const DisconnectReason.ended()),
      );
      gate.complete();

      expect(await opening, isFalse);
      expect(browser().videoWindowOpen, isFalse);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('closes when the call ends, and does not open again', (
      tester,
    ) async {
      final a = participant('a');
      emitter.value = stateWith([a]);
      final controller = await pumpView(tester);
      await controller.open();

      emitter.value = stateWith(
        [],
        status: CallStatus.disconnected(const DisconnectReason.ended()),
      );
      await tester.pump();

      expect(browser().videoWindowOpen, isFalse);
      expect(controller.isOpen, isFalse);
      expect(await controller.open(), isFalse);
      expect(await controller.openFor(a), isFalse);
    });

    testWidgets('does not open while sharing the screen', (tester) async {
      final local = participant('me', screenShare: true);
      emitter.value = stateWith([local], local: local);
      final controller = await pumpView(tester);

      expect(await controller.open(), isFalse);
      expect(controller.isOpen, isFalse);
    });
  });

  group('openFor', () {
    testWidgets('shows that participant, and their initials without video', (
      tester,
    ) async {
      trackOf('a', SfuTrackType.video);
      final b = participant('b');
      emitter.value = stateWith([participant('a', video: true), b]);
      final controller = await pumpView(tester);

      expect(await controller.openFor(b), isTrue);
      expect(browser().opened?.track, isNull);
      expect(browser().opened?.placeholder?.name, 'b');
      expect(controller.isOpenFor(b), isTrue);

      // Their camera comes on: the window switches to it.
      final bTrack = trackOf('b', SfuTrackType.video);
      final bWithVideo = participant('b', video: true);
      emitter.value = stateWith([participant('a', video: true), bWithVideo]);
      await tester.pump();
      expect(browser().prepared.last.track, bTrack);
      expect(controller.isOpenFor(bWithVideo), isTrue);
    });

    testWidgets('closes the window when that participant leaves', (
      tester,
    ) async {
      final b = participant('b');
      emitter.value = stateWith([participant('a'), b]);
      final controller = await pumpView(tester);
      await controller.openFor(b);

      emitter.value = stateWith([participant('a')]);
      await tester.pump();

      expect(browser().videoWindowOpen, isFalse);
      expect(controller.isOpen, isFalse);
      expect(controller.isOpenFor(b), isFalse);
    });
  });

  group('the media session', () {
    testWidgets('acts on the call', (tester) async {
      final local = participant('me');
      emitter.value = stateWith([local], local: local);
      when(
        () => call.setMicrophoneEnabled(enabled: any(named: 'enabled')),
      ).thenAnswer((_) async => const Result.success(none));
      when(
        () => call.setCameraEnabled(enabled: any(named: 'enabled')),
      ).thenAnswer((_) async => const Result.success(none));
      when(call.leave).thenAnswer((_) async => const Result.success(none));
      await pumpView(tester);

      _FakeBrowser.handlers['togglemicrophone']!();
      _FakeBrowser.handlers['togglecamera']!();
      _FakeBrowser.handlers['hangup']!();

      verify(() => call.setMicrophoneEnabled(enabled: true)).called(1);
      verify(() => call.setCameraEnabled(enabled: true)).called(1);
      verify(call.leave).called(1);
    });

    testWidgets('is cleared once when the call ends', (tester) async {
      await pumpView(tester);
      expect(_FakeBrowser.handlers['hangup'], isNotNull);

      emitter.value = stateWith(
        [],
        status: CallStatus.disconnected(const DisconnectReason.ended()),
      );
      await tester.pump();
      emitter.value = stateWith(
        [participant('a')],
        status: CallStatus.disconnected(const DisconnectReason.ended()),
      );
      await tester.pump();

      expect(_FakeBrowser.handlers.values, everyElement(isNull));
      expect(browser().disposeCount, 1);
    });

    testWidgets('is left alone by a view another one replaced', (
      tester,
    ) async {
      await pumpView(tester, key: const ValueKey('first'));
      await pumpView(tester, key: const ValueKey('second'));

      // The first view is disposed after the second registered.
      expect(_FakeBrowser.instances, hasLength(2));
      expect(_FakeBrowser.handlers['hangup'], isNotNull);
    });

    testWidgets('stays cleared when the configuration changes after the end', (
      tester,
    ) async {
      await pumpView(tester);
      emitter.value = stateWith(
        [],
        status: CallStatus.disconnected(const DisconnectReason.ended()),
      );
      await tester.pump();

      await pumpView(
        tester,
        configuration: PictureInPictureConfiguration(
          enablePictureInPicture: true,
          sort: keepOrder,
          webPiPConfiguration: const WebPictureInPictureConfiguration(
            enableAutomaticPictureInPicture: false,
          ),
        ),
      );
      expect(_FakeBrowser.handlers.values, everyElement(isNull));
    });

    testWidgets('drops the automatic trigger when it is turned off', (
      tester,
    ) async {
      await pumpView(tester);
      expect(_FakeBrowser.handlers['enterpictureinpicture'], isNotNull);

      await pumpView(
        tester,
        configuration: PictureInPictureConfiguration(
          enablePictureInPicture: true,
          sort: keepOrder,
          webPiPConfiguration: const WebPictureInPictureConfiguration(
            enableAutomaticPictureInPicture: false,
          ),
        ),
      );
      expect(_FakeBrowser.handlers['enterpictureinpicture'], isNull);
    });
  });

  testWidgets('is not above widgets outside it', (tester) async {
    StreamPictureInPictureWebController? controller;

    await tester.pumpWidget(
      TestWrapper(
        child: Builder(
          builder: (context) {
            controller = StreamPictureInPictureWebController.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(controller, isNull);
  });

  testWidgets('offers no window off the web', (tester) async {
    createPictureInPictureBrowser = WebPictureInPictureBrowser.new;
    final controller = await pumpView(tester);

    expect(controller.isSupported, isFalse);
    expect(await controller.open(), isFalse);
    expect(await controller.openFor(participant('a')), isFalse);
  });

  test('no view is a picture-in-picture window off the web', () {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    expect(StreamPictureInPictureWebView.isPictureInPictureView(view), isFalse);
  });
}
