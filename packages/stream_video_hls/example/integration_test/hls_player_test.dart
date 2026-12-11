// ignore_for_file: implementation_imports, invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_hls/src/method_channel_hls_player.dart';

/// A public HLS test stream.
const _playlistUrl =
    'https://devstreaming-cdn.apple.com/videos/streaming/examples/'
    'img_bipbop_adv_example_fmp4/master.m3u8';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plays an HLS stream into a texture', (tester) async {
    final player = MethodChannelHlsPlayer(playlistUrl: _playlistUrl);
    final events = <HlsPlayerEvent>[];
    final subscription = player.events.listen(events.add);
    addTearDown(subscription.cancel);

    Future<void> waitFor(bool Function() done) async {
      for (var i = 0; i < 300 && !done(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
      }
      expect(done(), isTrue, reason: 'events: $events');
    }

    bool reached(HlsPlaybackState state) =>
        events.contains(HlsPlayerStateChanged(state));

    await tester.runAsync(player.start);
    await waitFor(() => player.textureId.value != null);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Texture(textureId: player.textureId.value!),
      ),
    );

    await waitFor(() => events.contains(const HlsPlayerFirstFrame()));
    await waitFor(() => reached(HlsPlaybackState.playing));
    expect(events.first, const HlsPlayerStateChanged(HlsPlaybackState.loading));
    expect(player.videoSize.value, isNotNull);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 3)),
    );
    final metrics = (await tester.runAsync(player.metrics))!;
    expect(metrics.width, greaterThan(0));
    expect(metrics.height, greaterThan(0));
    expect(metrics.playedBits, greaterThan(0));
    expect(metrics.playedDurationMs, greaterThan(0));
    expect(metrics.bufferLengthMs, greaterThan(0));

    await tester.runAsync(player.pause);
    await waitFor(() => reached(HlsPlaybackState.paused));

    events.clear();
    await tester.runAsync(player.resume);
    await waitFor(() => reached(HlsPlaybackState.playing));

    await tester.runAsync(player.dispose);
    expect(player.textureId.value, isNull);
  });

  testWidgets('picture in picture becomes possible once playing on iOS', (
    tester,
  ) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    const channel = MethodChannel(
      'io.getstream.video.flutter/stream_video_hls',
    );
    // iOS simulators report no picture-in-picture support.
    final supported = await tester.runAsync<bool?>(
      () => channel.invokeMethod<bool>('isPictureInPictureSupported'),
    );
    if (supported != true) {
      markTestSkipped('This device does not support picture in picture.');
      return;
    }
    final player = MethodChannelHlsPlayer(playlistUrl: _playlistUrl);
    final playing = Completer<void>();
    final subscription = player.events.listen((event) {
      if (event == const HlsPlayerStateChanged(HlsPlaybackState.playing) &&
          !playing.isCompleted) {
        playing.complete();
      }
    });
    addTearDown(subscription.cancel);

    await tester.runAsync(player.start);
    await tester.runAsync(
      () => playing.future.timeout(const Duration(seconds: 30)),
    );
    await tester.runAsync(player.addPictureInPictureRequest);

    var possible = false;
    for (var i = 0; i < 50 && !possible; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      possible =
          await tester.runAsync<bool?>(
            () async => channel.invokeMethod<bool>(
              'isPictureInPicturePossible',
              {'playerId': await player.playerId},
            ),
          ) ??
          false;
    }
    expect(possible, isTrue);
    await tester.runAsync(player.dispose);
  });

  testWidgets('fails a playlist that does not exist', (tester) async {
    final player = MethodChannelHlsPlayer(
      playlistUrl: 'https://www.google.com/stream-video-hls-test.m3u8',
    );
    final failed = Completer<HlsPlayerFailed>();
    final subscription = player.events.listen((event) {
      if (event is HlsPlayerFailed && !failed.isCompleted) {
        failed.complete(event);
      }
    });
    addTearDown(subscription.cancel);

    await tester.runAsync(player.start);
    final event = await tester.runAsync(
      () => failed.future.timeout(const Duration(seconds: 30)),
    );

    expect(event!.error.code, 'IO_BAD_HTTP_STATUS');
    expect(event.error.reason, HlsPlaybackErrorReason.source);
    await tester.runAsync(player.dispose);
  });
}
