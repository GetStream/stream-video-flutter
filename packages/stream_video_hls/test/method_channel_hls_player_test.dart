import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_hls/src/method_channel_hls_player.dart';
import 'package:stream_video_hls/stream_video_hls.dart';

const _url = 'https://hls.example.com/live.m3u8';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel(hlsChannelName);
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'create':
          return {'playerId': 7, 'textureId': 42};
        case 'metrics':
          return {
            'width': 1280,
            'height': 720,
            'droppedFrames': 3,
            'bufferLengthMs': 4000,
            'playedBits': 8000000,
            'playedDurationMs': 4000,
            'liveEdgeOffsetMs': 6000,
            'programDateTimeMs': 1700000000000,
          };
      }
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('creates the native player and calls it by its id', () async {
    final player = MethodChannelHlsPlayer(playlistUrl: _url);
    await player.start();
    await player.setMuted(true);
    await player.pause();
    await player.resume();
    await player.dispose();

    expect(player.textureId.value, 42);
    expect(calls.first.method, 'create');
    expect(calls.first.arguments, {'url': _url});
    expect(calls.skip(1).map((c) => c.method), [
      'start',
      'setMuted',
      'pause',
      'resume',
      'dispose',
    ]);
    expect(calls[2].arguments, {'playerId': 7, 'muted': true});
  });

  test('reads the metrics', () async {
    final player = MethodChannelHlsPlayer(playlistUrl: _url);

    final metrics = await player.metrics();

    expect(metrics.width, 1280);
    expect(metrics.playedBits, 8000000);
    expect(metrics.liveEdgeOffsetMs, 6000);
    expect(
      metrics.programDateTime,
      DateTime.fromMillisecondsSinceEpoch(1700000000000),
    );
    await player.dispose();
  });

  test('reports a player that cannot be created as failed', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'unavailable');
    });
    final player = MethodChannelHlsPlayer(playlistUrl: _url);
    final events = <HlsPlayerEvent>[];
    player.events.listen(events.add);

    await player.start();
    await pumpEventQueue();

    expect(events.single, isA<HlsPlayerFailed>());
    expect(
      (events.single as HlsPlayerFailed).error.code,
      'player_unavailable',
    );
  });

  group('parseHlsPlayerEvent', () {
    test('maps the native events', () {
      expect(
        parseHlsPlayerEvent({'event': 'state', 'state': 'buffering'}),
        const HlsPlayerStateChanged(HlsPlaybackState.buffering),
      );
      expect(
        parseHlsPlayerEvent({'event': 'firstFrame'}),
        const HlsPlayerFirstFrame(),
      );
      expect(
        parseHlsPlayerEvent({'event': 'recoverableError', 'code': 'http_503'}),
        const HlsPlayerRecoverableError('http_503'),
      );
      expect(
        parseHlsPlayerEvent({
          'event': 'failed',
          'reason': 'network',
          'code': 'http_404',
        }),
        const HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.network,
            code: 'http_404',
          ),
        ),
      );
    });

    test('drops what the call does not take', () {
      expect(parseHlsPlayerEvent({'event': 'videoSize'}), isNull);
      expect(parseHlsPlayerEvent({'event': 'state', 'state': 'x'}), isNull);
      expect(parseHlsPlayerEvent({'event': 'other'}), isNull);
    });
  });

  test('the factory supports only the platforms with a player', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final previous = StreamHlsPlayerFactory.supportedPlatforms;
    addTearDown(() => StreamHlsPlayerFactory.supportedPlatforms = previous);

    expect(const StreamHlsPlayerFactory().isSupported, isFalse);

    StreamHlsPlayerFactory.supportedPlatforms = {TargetPlatform.android};
    expect(const StreamHlsPlayerFactory().isSupported, isTrue);
  });
}
