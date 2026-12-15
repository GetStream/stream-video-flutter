import 'dart:async';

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
    await player.start();
    await player.setMuted(true);
    await player.pause();
    await player.resume();
    expect(player.textureId.value, 42);
    await player.dispose();

    expect(calls.first.method, 'create');
    expect(calls.first.arguments, {
      'url': _url,
      'isolate': isA<int>(),
    });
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

  group('a player that cannot be created', () {
    Future<List<HlsPlayerEvent>> createFailing(
      Future<Object?> Function() onCreate,
    ) async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'create') return onCreate();
        return null;
      });
      final player = MethodChannelHlsPlayer(playlistUrl: _url);
      final events = <HlsPlayerEvent>[];
      player.events.listen(events.add);
      await player.start();
      expect(await player.metrics(), const HlsPlayerMetrics());
      await player.dispose();
      return events;
    }

    void expectUnavailable(List<HlsPlayerEvent> events) {
      expect(events.single, isA<HlsPlayerFailed>());
      expect(
        (events.single as HlsPlayerFailed).error.code,
        'player_unavailable',
      );
    }

    test('is reported as failed and never called', () async {
      final events = await createFailing(
        () => throw PlatformException(code: 'unavailable'),
      );

      expectUnavailable(events);
      expect(calls.map((c) => c.method), ['create']);
    });

    test('without a player id is reported as failed', () async {
      expectUnavailable(await createFailing(() async => {'textureId': 1}));
    });

    test('without a texture is released and reported as failed', () async {
      final events = await createFailing(() async => {'playerId': 3});

      expectUnavailable(events);
      expect(calls.map((c) => c.method), ['create', 'dispose']);
    });

    test(
      'with a malformed texture is released and reported as failed',
      () async {
        final events = await createFailing(
          () async => {'playerId': 3, 'textureId': 'not a number'},
        );

        expectUnavailable(events);
        expect(calls.map((c) => c.method), ['create', 'dispose']);
        expect(calls.last.arguments, {'playerId': 3});
      },
    );
  });

  test('reports a native start that fails', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'create') return {'playerId': 7, 'textureId': 42};
      if (call.method == 'start') throw PlatformException(code: 'codec');
      return null;
    });
    final player = MethodChannelHlsPlayer(playlistUrl: _url);
    final events = <HlsPlayerEvent>[];
    player.events.listen(events.add);

    await player.start();
    await pumpEventQueue();

    expect((events.single as HlsPlayerFailed).error.code, 'player_error');
    await player.dispose();
  });

  test('does not report a start that fails while disposing', () async {
    final startAnswer = Completer<void>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'create') return {'playerId': 7, 'textureId': 42};
      if (call.method == 'start') {
        await startAnswer.future;
        throw PlatformException(code: 'codec');
      }
      return null;
    });
    final player = MethodChannelHlsPlayer(playlistUrl: _url);
    final events = <HlsPlayerEvent>[];
    player.events.listen(events.add);
    final starting = player.start();
    await pumpEventQueue();

    final disposing = player.dispose();
    startAnswer.complete();
    await Future.wait([starting, disposing]);

    expect(events, isEmpty);
  });

  test('disposes once, and calls nothing after', () async {
    final player = MethodChannelHlsPlayer(playlistUrl: _url);
    await Future.wait([player.dispose(), player.dispose()]);
    await player.start();
    await player.setMuted(true);

    expect(calls.map((c) => c.method), ['create', 'dispose']);
    expect(await player.metrics(), const HlsPlayerMetrics());
    expect(player.textureId.value, isNull);
  });

  group('the native events', () {
    const events7 = EventChannel('$hlsChannelName/events/7');
    late MockStreamHandlerEventSink sink;

    setUp(() {
      messenger.setMockStreamHandler(
        events7,
        MockStreamHandler.inline(
          onListen: (_, events) => sink = events,
        ),
      );
    });

    tearDown(() => messenger.setMockStreamHandler(events7, null));

    Future<(MethodChannelHlsPlayer, List<Object>)> listen() async {
      final player = MethodChannelHlsPlayer(playlistUrl: _url);
      final received = <Object>[];
      player.events.listen(received.add, onError: received.add);
      await pumpEventQueue();
      return (player, received);
    }

    test('reach the events and the video size', () async {
      final (player, received) = await listen();

      sink
        ..success({'event': 'state', 'state': 'loading'})
        ..success({'event': 'videoSize', 'width': 1280, 'height': 720})
        ..success({'event': 'videoSize', 'width': 0, 'height': 720})
        ..success({'event': 'firstFrame'});
      await pumpEventQueue();

      expect(received, [
        const HlsPlayerStateChanged(HlsPlaybackState.loading),
        const HlsPlayerFirstFrame(),
      ]);
      expect(player.videoSize.value, const Size(1280, 720));
      await player.dispose();
    });

    test('pass on a stream error and a malformed event as errors', () async {
      final (player, received) = await listen();

      sink
        ..error(code: 'broken')
        ..success({'event': 'failed', 'code': 404});
      await pumpEventQueue();

      expect(received, hasLength(2));
      expect(received.whereType<HlsPlayerEvent>(), isEmpty);
      await player.dispose();
    });

    test('drop what arrives while disposing', () async {
      final (player, received) = await listen();

      final disposing = player.dispose();
      sink
        ..success({'event': 'firstFrame'})
        ..error(code: 'broken');
      await disposing;
      await pumpEventQueue();

      expect(received, isEmpty);
    });

    test('pass on an error with its stack trace', () async {
      final player = MethodChannelHlsPlayer(playlistUrl: _url);
      final stackTraces = <StackTrace>[];
      player.events.listen(
        null,
        onError: (Object _, StackTrace stackTrace) =>
            stackTraces.add(stackTrace),
      );
      await pumpEventQueue();

      sink.success({'event': 'failed', 'code': 404});
      await pumpEventQueue();

      expect(stackTraces.single.toString(), contains('parseHlsPlayerEvent'));
      await player.dispose();
    });

    test('stop after dispose', () async {
      final (player, received) = await listen();
      await player.dispose();

      sink.success({'event': 'firstFrame'});
      await pumpEventQueue();

      expect(received, isEmpty);
    });
  });

  test('parseHlsPlayerMetrics rounds numbers and keeps missing ones '
      'unset', () {
    final metrics = parseHlsPlayerMetrics({
      'width': 1280.0,
      'bufferLengthMs': 3999.6,
    });

    expect(metrics.width, 1280);
    expect(metrics.bufferLengthMs, 4000);
    expect(metrics.height, 0);
    expect(metrics.liveEdgeOffsetMs, isNull);
    expect(metrics.programDateTime, isNull);
    expect(parseHlsPlayerMetrics(const {}), const HlsPlayerMetrics());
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
          'code': 'IO_BAD_HTTP_STATUS',
          'message': 'HTTP 404',
        }),
        const HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.source,
            code: 'IO_BAD_HTTP_STATUS',
            message: 'HTTP 404',
          ),
        ),
      );
    });

    test('leaves URLs out of a failure message', () {
      expect(
        parseHlsPlayerEvent({
          'event': 'failed',
          'code': 'IO_BAD_HTTP_STATUS',
          'message': 'HTTP 404 for https://cdn.example.com/live.m3u8?sig=abc',
        }),
        const HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.source,
            code: 'IO_BAD_HTTP_STATUS',
            message: 'HTTP 404 for <url>',
          ),
        ),
      );
    });

    test('fills in a failure without its details', () {
      expect(
        parseHlsPlayerEvent({'event': 'failed'}),
        const HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.other,
            code: 'unknown',
          ),
        ),
      );
    });

    test('takes the failure reason from the code', () {
      expect(
        hlsErrorReasonOf('IO_NETWORK_CONNECTION_TIMEOUT'),
        HlsPlaybackErrorReason.network,
      );
      expect(
        hlsErrorReasonOf('PARSING_MANIFEST_MALFORMED'),
        HlsPlaybackErrorReason.source,
      );
      expect(
        hlsErrorReasonOf('DECODING_FORMAT_UNSUPPORTED'),
        HlsPlaybackErrorReason.decoder,
      );
      expect(
        hlsErrorReasonOf('DRM_SYSTEM_ERROR'),
        HlsPlaybackErrorReason.other,
      );
    });

    test('drops what the call does not take', () {
      expect(parseHlsPlayerEvent({'event': 'recoverableError'}), isNull);
      expect(parseHlsPlayerEvent({'event': 'videoSize'}), isNull);
      expect(parseHlsPlayerEvent({'event': 'warning', 'message': 'x'}), isNull);
      expect(parseHlsPlayerEvent({'event': 'state', 'state': 'x'}), isNull);
      expect(parseHlsPlayerEvent({'event': 'other'}), isNull);
    });
  });

  test('the factory supports only the platforms with a player', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const supported = {
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    };
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(
        const StreamHlsPlayerFactory().isSupported,
        supported.contains(platform),
        reason: '$platform',
      );
    }
  });

  test('sends picture in picture on the first request and off after the '
      'last', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final player = MethodChannelHlsPlayer(playlistUrl: _url);

    await player.addPictureInPictureRequest();
    await player.addPictureInPictureRequest();
    await player.removePictureInPictureRequest();
    await player.removePictureInPictureRequest();
    await player.removePictureInPictureRequest();
    await player.dispose();

    final pip = calls.where((c) => c.method == 'setPictureInPictureEnabled');
    expect(pip.map((c) => (c.arguments as Map)['enabled']), [true, false]);
  });

  test('a failed picture-in-picture setup is not counted, also for a '
      'request made while it ran', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    var failSetUp = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'create') return {'playerId': 7, 'textureId': 42};
      if (call.method == 'setPictureInPictureEnabled' && failSetUp) {
        throw PlatformException(code: 'pip_setup_failed');
      }
      return null;
    });
    final player = MethodChannelHlsPlayer(playlistUrl: _url);

    final first = player.addPictureInPictureRequest();
    final second = player.addPictureInPictureRequest();
    await expectLater(first, throwsA(isA<PlatformException>()));
    await expectLater(second, throwsA(isA<PlatformException>()));

    failSetUp = false;
    await player.addPictureInPictureRequest();
    await player.removePictureInPictureRequest();
    await player.dispose();

    final pip = calls.where((c) => c.method == 'setPictureInPictureEnabled');
    expect(pip.map((c) => (c.arguments as Map)['enabled']), [
      true,
      true,
      false,
    ]);
  });

  test('sends the picture-in-picture frame on iOS only', () async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final player = MethodChannelHlsPlayer(playlistUrl: _url);
    const frame = Rect.fromLTWH(10, 20, 300, 200);

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await player.setPictureInPictureFrame(frame, fill: false);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await player.setPictureInPictureFrame(frame, fill: true);
    await player.dispose();

    final frames = calls.where((c) => c.method == 'setPictureInPictureFrame');
    expect(frames.map((c) => c.arguments), [
      {
        'playerId': 7,
        'x': 10.0,
        'y': 20.0,
        'width': 300.0,
        'height': 200.0,
        'fill': true,
      },
    ]);
  });
}
