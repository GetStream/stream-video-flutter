// ignore_for_file: invalid_use_of_internal_member

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' hide Finder;

import '../../test_utils/test_wrapper.dart';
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
  }) => hlsCall
      .copyWith(isWebAudioPlaybackBlocked: blocked)
      .copyWithHlsPlayback(state: state, error: error);

  late FakeLivestreamCall call;

  setUp(() {
    call = FakeLivestreamCall(withPlayback(HlsPlaybackState.playing));
    when(
      () => call.setHlsPlaybackPaused(any()),
    ).thenAnswer((_) async {});
  });

  Widget video(BuildContext context, Call call) =>
      const ColoredBox(key: ValueKey('hls-video'), color: Colors.black);

  Future<void> pumpContent(
    WidgetTester tester, {
    LivestreamHlsVideoBuilder? videoBuilder = _defaultVideo,
  }) async {
    await tester.pumpWidget(
      TestWrapper(
        child: LivestreamContent(
          call: call,
          hlsVideoBuilder: videoBuilder == _defaultVideo ? video : videoBuilder,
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

  testWidgets('says the livestream cannot play without a video builder', (
    tester,
  ) async {
    await pumpContent(tester, videoBuilder: null);

    expect(find.text('The livestream could not be played.'), findsOneWidget);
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

    await tester.tap(find.byKey(const ValueKey('hls-video')));
    verifyNever(() => call.setHlsPlaybackPaused(any()));
  });

  testWidgets('a stream the browser blocks asks for a tap to play', (
    tester,
  ) async {
    call.callState = withPlayback(HlsPlaybackState.paused, blocked: true);
    await pumpContent(tester);

    expect(find.widgetWithText(StreamButton, 'Tap to play'), findsOneWidget);
  });

  testWidgets('LivestreamPlayer hands its HLS video builder to the content', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestWrapper(
        child: LivestreamPlayer(
          call: call,
          joinBehaviour: LivestreamJoinBehaviour.manualJoin,
          hlsVideoBuilder: video,
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('hls-video')), findsOneWidget);
  });
}

Widget _defaultVideo(BuildContext context, Call call) => const SizedBox();
