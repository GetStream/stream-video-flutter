import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_hls/src/method_channel_hls_player.dart';

/// The method and event names and keys the native players share with
/// [MethodChannelHlsPlayer]. The native unit tests read the same file.
final _contract =
    jsonDecode(
          File('test/fixtures/hls_channel_contract.json').readAsStringSync(),
        )
        as Map<String, Object?>;

Map<String, Object?> _map(Object? value) => value! as Map<String, Object?>;

List<String> _keys(Object? value) =>
    (value as List<Object?>? ?? const []).cast<String>();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel(hlsChannelName);
  final methods = _map(_contract['methods']);
  final events = _map(_contract['events']);

  List<String> argumentsOf(String method) =>
      _keys(_map(methods[method])['arguments']);
  List<String> resultOf(String method) =>
      _keys(_map(methods[method])['result']);

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('uses the channel names of the contract', () {
    expect(hlsChannelName, _contract['channel']);
    expect('$hlsChannelName/events/', _contract['eventChannelPrefix']);
  });

  test('calls the methods with the argument keys of the contract and reads '
      'the result keys', () async {
    final calls = <MethodCall>[];
    final createResult = resultOf('create');
    final metricsResult = resultOf('metrics');
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        // playerId 7, textureId 8.
        'create' => {
          for (final (i, key) in createResult.indexed) key: 7 + i,
        },
        // 1, 2, 3, ... in the order of the contract.
        'metrics' => {
          for (final (i, key) in metricsResult.indexed) key: 1 + i,
        },
        _ => null,
      };
    });

    final player = MethodChannelHlsPlayer(playlistUrl: 'https://a/b.m3u8');
    await player.start();
    await player.pause();
    await player.resume();
    await player.setMuted(true);
    final metrics = await player.metrics();
    expect(player.textureId.value, 8);
    await player.dispose();

    expect(calls.map((c) => c.method).toSet(), methods.keys.toSet());
    for (final call in calls) {
      final arguments = call.arguments as Map<Object?, Object?>;
      expect(
        arguments.keys.toSet(),
        argumentsOf(call.method).toSet(),
        reason: call.method,
      );
      if (call.method != 'create') expect(arguments['playerId'], 7);
    }
    expect(
      metrics,
      HlsPlayerMetrics(
        width: 1,
        height: 2,
        droppedFrames: 3,
        bufferLengthMs: 4,
        playedBits: 5,
        playedDurationMs: 6,
        liveEdgeOffsetMs: 7,
        programDateTime: DateTime.fromMillisecondsSinceEpoch(8),
      ),
    );
  });

  test('takes every event of the contract with its keys', () async {
    const eventChannel = EventChannel('$hlsChannelName/events/7');
    late MockStreamHandlerEventSink sink;
    messenger
      ..setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'create') return {'playerId': 7, 'textureId': 8};
        return null;
      })
      ..setMockStreamHandler(
        eventChannel,
        MockStreamHandler.inline(onListen: (_, events) => sink = events),
      );
    addTearDown(() => messenger.setMockStreamHandler(eventChannel, null));

    final player = MethodChannelHlsPlayer(playlistUrl: 'https://a/b.m3u8');
    final received = <Object>[];
    player.events.listen(received.add, onError: received.add);
    await pumpEventQueue();

    const values = <String, Object>{
      'state': 'buffering',
      'width': 640,
      'height': 360,
      'code': 'IO_BAD_HTTP_STATUS',
      'message': 'HTTP 404',
    };
    expect(events.keys, [
      'state',
      'firstFrame',
      'videoSize',
      'recoverableError',
      'failed',
      // Logged, not passed on.
      'warning',
    ]);
    for (final MapEntry(key: name, value: keys) in events.entries) {
      sink.success({
        _contract['eventKey']: name,
        for (final key in _keys(keys)) key: values[key],
      });
    }
    await pumpEventQueue();

    expect(received, [
      const HlsPlayerStateChanged(HlsPlaybackState.buffering),
      const HlsPlayerFirstFrame(),
      const HlsPlayerRecoverableError('IO_BAD_HTTP_STATUS'),
      const HlsPlayerFailed(
        HlsPlaybackError(
          reason: HlsPlaybackErrorReason.source,
          code: 'IO_BAD_HTTP_STATUS',
          message: 'HTTP 404',
        ),
      ),
    ]);
    expect(player.videoSize.value, const Size(640, 360));
    await player.dispose();
  });

  test('names the playback states of the contract', () {
    final states = _keys(_contract['states']);

    expect(states, HlsPlaybackState.values.map((s) => s.name));
    for (final state in states) {
      expect(
        parseHlsPlayerEvent({'event': 'state', 'state': state}),
        isA<HlsPlayerStateChanged>(),
      );
    }
  });
}
