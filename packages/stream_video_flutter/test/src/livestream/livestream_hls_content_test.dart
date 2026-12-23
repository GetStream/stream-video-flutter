// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/src/call_screen/call_diagnostics_content/call_diagnostics_content.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' hide Finder;

import '../../test_utils/test_wrapper.dart';
import '../mocks.dart';
import 'fake_livestream_call.dart';

void main() {
  const playlistUrl = 'https://hls.example.com/live.m3u8';
  final hlsCall =
      CallState(
        currentUserId: 'viewer',
        callCid: StreamCallCid(cid: 'livestream:test'),
        preferences: DefaultCallPreferences(),
      ).copyWith(
        status: CallStatus.connected(),
        playbackType: const PlaybackType.hls(playlistUrl: playlistUrl),
      );

  CallState withPlayback(
    HlsPlaybackState? state, {
    HlsPlaybackError? error,
    bool blocked = false,
  }) => hlsCall.copyWith(
    isWebAudioPlaybackBlocked: blocked,
    playbackType: PlaybackType.hls(
      playlistUrl: playlistUrl,
      status: error != null
          ? HlsPlaybackFailed(error)
          : state == null
          ? const HlsPlaybackNotStarted()
          : HlsPlaybackActive(state),
    ),
  );

  late FakeLivestreamCall call;
  late List<LivestreamHlsVideoProperties> built;

  setUp(() {
    built = [];
    call = FakeLivestreamCall(withPlayback(HlsPlaybackState.playing));
    when(
      () => call.setHlsPlaybackPaused(any()),
    ).thenAnswer((_) async => const Result.success(none));
  });

  Widget video(BuildContext context, LivestreamHlsVideoProperties properties) {
    built.add(properties);
    return const ColoredBox(key: ValueKey('hls-video'), color: Colors.black);
  }

  Future<void> pumpContent(
    WidgetTester tester, {
    bool withVideo = true,
    VideoFit videoFit = VideoFit.adaptive,
    WidgetBuilder? backButtonBuilder,
    TextDirection textDirection = TextDirection.ltr,
    bool enablePictureInPicture = false,
    bool enableAutomaticPictureInPicture = true,
    bool enablePausing = true,
  }) async {
    await tester.pumpWidget(
      TestWrapper(
        child: Directionality(
          textDirection: textDirection,
          child: LivestreamContent(
            call: call,
            hls: withVideo
                ? LivestreamHlsOptions(
                    videoBuilder: video,
                    enablePausing: enablePausing,
                  )
                : null,
            videoFit: videoFit,
            backButtonBuilder: backButtonBuilder,
            pictureInPictureConfiguration: PictureInPictureConfiguration(
              enablePictureInPicture: enablePictureInPicture,
              webPiPConfiguration: WebPictureInPictureConfiguration(
                enableAutomaticPictureInPicture:
                    enableAutomaticPictureInPicture,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows the HLS video instead of the hosts', (tester) async {
    await pumpContent(tester);

    expect(find.byKey(const ValueKey('hls-video')), findsOneWidget);
    expect(find.text("The host's video is not available."), findsNothing);
  });

  testWidgets('without HLS options says the livestream cannot play and '
      'reports the missing options', (tester) async {
    await pumpContent(tester, withVideo: false);

    expect(find.text('The livestream could not be played.'), findsOneWidget);
    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    expect('$error', contains('LivestreamPlayer.hls'));
  });

  testWidgets('an ended stream says so and the tap does nothing', (
    tester,
  ) async {
    call.callState = withPlayback(HlsPlaybackState.ended);
    await pumpContent(tester);

    expect(find.text('Livestream stopped'), findsOneWidget);
    expect(find.byType(StreamLoadingSpinner), findsNothing);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verifyNever(() => call.setHlsPlaybackPaused(any()));
  });

  testWidgets('a tap while a pause is in flight sends nothing more, and a '
      'failed pause lets the next tap try again', (tester) async {
    final pause = Completer<Result<None>>();
    when(
      () => call.setHlsPlaybackPaused(any()),
    ).thenAnswer((_) => pause.future);
    await pumpContent(tester);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verify(() => call.setHlsPlaybackPaused(true)).called(1);

    pause.complete(
      const Result.failure(StreamVideoException(message: 'cannot pause')),
    );
    await tester.pump();
    expect(find.bySemanticsLabel('Play'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verify(() => call.setHlsPlaybackPaused(true)).called(1);
  });

  testWidgets('shows a spinner while the stream loads or buffers', (
    tester,
  ) async {
    call.callState = withPlayback(HlsPlaybackState.buffering);
    await pumpContent(tester);

    expect(find.byType(StreamLoadingSpinner), findsOneWidget);

    call.callState = withPlayback(HlsPlaybackState.playing);
    await tester.pump();
    expect(find.byType(StreamLoadingSpinner), findsNothing);
  });

  testWidgets('a tap pauses, and a tap on the paused stream resumes it', (
    tester,
  ) async {
    await pumpContent(tester);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verify(() => call.setHlsPlaybackPaused(true)).called(1);

    call.callState = withPlayback(HlsPlaybackState.paused);
    await tester.pump();
    expect(find.bySemanticsLabel('Play'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verify(() => call.setHlsPlaybackPaused(false)).called(1);
  });

  testWidgets('without pausing a tap does not pause, and still resumes a '
      'paused stream', (tester) async {
    await pumpContent(tester, enablePausing: false);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    call.callState = withPlayback(HlsPlaybackState.buffering);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verifyNever(() => call.setHlsPlaybackPaused(any()));

    call.callState = withPlayback(HlsPlaybackState.paused);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verify(() => call.setHlsPlaybackPaused(false)).called(1);
  });

  testWidgets('a failure shows a message and the tap does nothing', (
    tester,
  ) async {
    call.callState = withPlayback(
      HlsPlaybackState.loading,
      error: const HlsPlaybackError(
        reason: HlsPlaybackErrorReason.network,
        code: 'load_timeout',
      ),
    );
    await pumpContent(tester);

    expect(find.text('The livestream could not be played.'), findsOneWidget);
    expect(find.byType(StreamLoadingSpinner), findsNothing);

    // Beside the card, which holds the retry button.
    await tester.tapAt(
      tester.getTopLeft(find.byKey(const ValueKey('hls-video'))) +
          const Offset(4, 4),
    );
    verifyNever(() => call.setHlsPlaybackPaused(any()));
  });

  testWidgets('a failure offers to try again', (tester) async {
    when(call.retryHlsPlayback).thenAnswer((_) async {});
    call.callState = withPlayback(
      HlsPlaybackState.loading,
      error: const HlsPlaybackError(
        reason: HlsPlaybackErrorReason.network,
        code: 'load_timeout',
      ),
    );
    await pumpContent(tester);

    await tester.tap(find.text('Try again'));
    verify(call.retryHlsPlayback).called(1);
  });

  testWidgets('a stream the browser blocks asks for a tap to play', (
    tester,
  ) async {
    call.callState = withPlayback(HlsPlaybackState.paused, blocked: true);
    await pumpContent(tester);

    expect(find.widgetWithText(StreamButton, 'Tap to play'), findsOneWidget);
  });

  testWidgets('hands the call and the video fit to the builder', (
    tester,
  ) async {
    await pumpContent(tester, videoFit: VideoFit.cover);

    expect(built.last.call, same(call));
    expect(built.last.videoFit, VideoFit.cover);
  });

  testWidgets('hands picture in picture to the builder', (tester) async {
    await pumpContent(tester);
    expect(built.last.enablePictureInPicture, isFalse);

    await pumpContent(tester, enablePictureInPicture: true);
    expect(built.last.enablePictureInPicture, isTrue);
  });

  group('on Android', () {
    setUp(
      () => CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android,
    );
    tearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);

    testWidgets('shows the picture-in-picture window until playback failed, '
        'and keeps the video', (tester) async {
      await pumpContent(tester, enablePictureInPicture: true);
      expect(find.byType(StreamPictureInPictureAndroidView), findsOneWidget);
      final video = tester.element(find.byKey(const ValueKey('hls-video')));

      call.callState = withPlayback(
        HlsPlaybackState.loading,
        error: const HlsPlaybackError(
          reason: HlsPlaybackErrorReason.network,
          code: 'load_timeout',
        ),
      );
      await tester.pump();

      expect(find.byType(StreamPictureInPictureAndroidView), findsNothing);
      expect(
        tester.element(find.byKey(const ValueKey('hls-video'))),
        same(video),
      );
    });
  });

  group('on the web', () {
    setUp(
      () => CurrentPlatform.debugCurrentPlatformOverride = PlatformType.web,
    );
    tearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);

    testWidgets('hands picture in picture to the builder only while the '
        'browser may open the window by itself', (tester) async {
      await pumpContent(tester, enablePictureInPicture: true);
      expect(built.last.enablePictureInPicture, isTrue);

      await pumpContent(
        tester,
        enablePictureInPicture: true,
        enableAutomaticPictureInPicture: false,
      );
      expect(built.last.enablePictureInPicture, isFalse);

      await pumpContent(tester);
      expect(built.last.enablePictureInPicture, isFalse);
    });
  });

  testWidgets('shows a spinner before the player reports a state', (
    tester,
  ) async {
    call.callState = withPlayback(null);
    await pumpContent(tester);

    expect(find.byType(StreamLoadingSpinner), findsOneWidget);
  });

  testWidgets('a failure wins over a blocked stream', (tester) async {
    call.callState = withPlayback(
      HlsPlaybackState.paused,
      blocked: true,
      error: const HlsPlaybackError(
        reason: HlsPlaybackErrorReason.source,
        code: 'IO_BAD_HTTP_STATUS',
      ),
    );
    await pumpContent(tester);

    expect(find.text('The livestream could not be played.'), findsOneWidget);
    expect(find.text('Tap to play'), findsNothing);
  });

  testWidgets('tap to play resumes the web audio, and the video ignores '
      'taps meanwhile', (tester) async {
    final audio = MockPlatformAudioController();
    when(audio.resumeWebAudioPlayback).thenAnswer((_) async {});
    PlatformAudioController.instance = audio;
    addTearDown(() => PlatformAudioController.instance = null);
    call.callState = withPlayback(HlsPlaybackState.paused, blocked: true);
    await pumpContent(tester);

    await tester.tap(find.widgetWithText(StreamButton, 'Tap to play'));
    verify(audio.resumeWebAudioPlayback).called(1);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verifyNever(() => call.setHlsPlaybackPaused(any()));
  });

  testWidgets('switches between the HLS video and the hosts', (tester) async {
    await pumpContent(tester);
    expect(find.byKey(const ValueKey('hls-video')), findsOneWidget);

    call.callState = call.callState.copyWith(
      playbackType: const PlaybackType.webRtc(),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('hls-video')), findsNothing);
    expect(find.text("The host's video is not available."), findsOneWidget);

    call.callState = call.callState.copyWith(
      playbackType: const PlaybackType.hls(playlistUrl: playlistUrl),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('hls-video')), findsOneWidget);
  });

  testWidgets('shows the connection status instead while not connected', (
    tester,
  ) async {
    call.callState = call.callState.copyWith(status: CallStatus.connecting());
    await pumpContent(tester);

    expect(find.byKey(const ValueKey('hls-video')), findsNothing);
    expect(find.text('Connecting…'), findsOneWidget);
  });

  testWidgets('keeps the back button while the body changes', (tester) async {
    Widget back(BuildContext context) => const _Back(key: ValueKey('back'));

    await pumpContent(tester, backButtonBuilder: back);
    final state = tester.state(find.byKey(const ValueKey('back')));

    call.callState = call.callState.copyWith(
      playbackType: const PlaybackType.webRtc(),
    );
    await tester.pump();
    await tester.pump();
    call.callState = call.callState.copyWith(status: CallStatus.connecting());
    await tester.pump();

    expect(find.text('Connecting…'), findsOneWidget);
    expect(tester.state(find.byKey(const ValueKey('back'))), same(state));
  });

  testWidgets('keeps the back button at the start, right to left too', (
    tester,
  ) async {
    Widget back(BuildContext context) =>
        const SizedBox.square(key: ValueKey('back'), dimension: 40);

    await pumpContent(
      tester,
      backButtonBuilder: back,
      textDirection: TextDirection.rtl,
    );

    final content = tester.getRect(find.byType(LivestreamContent));
    final button = tester.getRect(find.byKey(const ValueKey('back')));
    expect(button.right, content.right);
  });

  testWidgets('LivestreamPlayer hands its HLS video builder to the content', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestWrapper(
        child: LivestreamPlayer(
          call: call,
          joinBehaviour: LivestreamJoinBehaviour.manualJoin,
          hls: LivestreamHlsOptions(videoBuilder: video),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('hls-video')), findsOneWidget);
  });

  Future<void> pumpPlayer(
    WidgetTester tester, {
    required bool allowDiagnostics,
  }) async {
    await tester.pumpWidget(
      TestWrapper(
        child: LivestreamPlayer(
          call: call,
          joinBehaviour: LivestreamJoinBehaviour.manualJoin,
          hls: LivestreamHlsOptions(videoBuilder: video),
          allowDiagnostics: allowDiagnostics,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('without diagnostics a tap pauses at once', (tester) async {
    await pumpPlayer(tester, allowDiagnostics: false);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    await tester.pump();

    verify(() => call.setHlsPlaybackPaused(true)).called(1);
  });

  testWidgets('on HLS a tap pauses at once even with diagnostics allowed', (
    tester,
  ) async {
    await pumpPlayer(tester, allowDiagnostics: true);

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    await tester.pump();

    verify(() => call.setHlsPlaybackPaused(true)).called(1);
  });

  testWidgets('shows the diagnostics on WebRTC only', (tester) async {
    when(() => call.stats).thenAnswer((_) => MutableSharedEmitter());
    await tester.pumpWidget(
      TestWrapper(
        child: LivestreamContent(
          call: call,
          hls: LivestreamHlsOptions(videoBuilder: video),
          displayDiagnostics: true,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CallDiagnosticsContent), findsNothing);

    call.callState = call.callState.copyWith(
      playbackType: const PlaybackType.webRtc(),
    );
    await tester.pump();
    expect(find.byType(CallDiagnosticsContent), findsOneWidget);
  });

  test('LivestreamHlsOptions with the same builder are equal', () {
    expect(
      LivestreamHlsOptions(videoBuilder: video),
      LivestreamHlsOptions(videoBuilder: video),
    );
    expect(
      LivestreamHlsOptions(videoBuilder: video).hashCode,
      LivestreamHlsOptions(videoBuilder: video).hashCode,
    );
    expect(
      LivestreamHlsOptions(videoBuilder: video),
      isNot(LivestreamHlsOptions(videoBuilder: (_, _) => const SizedBox())),
    );
  });
}

class _Back extends StatefulWidget {
  const _Back({super.key});

  @override
  State<_Back> createState() => _BackState();
}

class _BackState extends State<_Back> {
  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 40);
}
