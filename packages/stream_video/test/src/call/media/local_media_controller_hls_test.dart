import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/src/call/hls/call_hls_playback.dart';
import 'package:stream_video/src/call/media/local_media_controller.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../../../test_helpers.dart';
import '../fixtures/call_test_helpers.dart';
import '../fixtures/fake_hls_player.dart';

void main() {
  late CallStateNotifier stateManager;
  late FakeHlsPlayerFactory playerFactory;
  late StreamController<StreamCallEvent> callEvents;
  late StreamController<bool> playoutPaused;
  late CallHlsPlayback playback;
  late LocalMediaController controller;

  const speaker = RtcMediaDevice(
    id: 'speaker-2',
    label: 'Speaker 2',
    kind: RtcMediaDeviceKind.audioOutput,
  );

  setUp(() {
    stateManager = CallStateNotifier(
      createTestCallState().copyWith(status: CallStatus.connected()),
    );
    playerFactory = FakeHlsPlayerFactory();
    callEvents = StreamController.broadcast(sync: true);
    playoutPaused = StreamController.broadcast(sync: true);
    playback = CallHlsPlayback(
      stateManager: stateManager,
      playerFactory: playerFactory,
      playlistUrl: 'https://hls.example.com/live/playlist.m3u8',
      callEvents: callEvents.stream,
      audioPlayoutPaused: playoutPaused.stream,
    )..start();
    controller = LocalMediaController(
      stateManager: stateManager,
      session: () => null,
      sfuStatsReporter: () => null,
      hasPermission: (_) => true,
      rtcMediaDeviceNotifier: MockRtcMediaDeviceNotifier.new,
      audioConfigurationPolicy: () =>
          const AudioConfigurationPolicy.broadcaster(),
      muteVideoWhenInBackground: () => false,
      muteAudioWhenInBackground: () => false,
      onMicrophoneMuted: (_) async {},
      onAudioOutputDeviceSet: (_) async {},
      activeCalls: () => [],
      onCallEvent: (_) {},
      logger: taggedLogger(tag: 'test'),
      hlsPlayback: () => playback,
    );
  });

  tearDown(() async {
    await playback.dispose();
    await callEvents.close();
    await playoutPaused.close();
  });

  group('setAudioOutputDevice on an HLS call', () {
    test('switches the player, then the state', () async {
      final result = await controller.setAudioOutputDevice(speaker);

      expect(result.isSuccess, isTrue);
      expect(playerFactory.last.audioOutput, speaker.id);
      expect(stateManager.callState.audioOutputDevice, speaker);
    });

    test('fails, keeping the state, when the player cannot switch', () async {
      playerFactory.last.audioOutputError = UnsupportedError('no sink');

      final result = await controller.setAudioOutputDevice(speaker);

      expect(result.isFailure, isTrue);
      expect(stateManager.callState.audioOutputDevice, isNot(speaker));
      expect(stateManager.audioOutputSelectedByUser, isFalse);
    });
  });
}
