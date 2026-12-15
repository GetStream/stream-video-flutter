// ignore_for_file: invalid_use_of_internal_member

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../test_utils/goldens.dart';
import 'fake_livestream_call.dart';

void main() {
  final base =
      CallState(
        currentUserId: 'viewer',
        callCid: StreamCallCid(cid: 'livestream:test'),
        preferences: DefaultCallPreferences(),
      ).copyWith(
        status: CallStatus.connected(),
        playbackType: const PlaybackType.hls(
          playlistUrl: 'https://hls.example.com/live.m3u8',
        ),
      );

  CallState playback(
    HlsPlaybackState? state, {
    bool failed = false,
    bool blocked = false,
  }) => base.copyWith(
    isWebAudioPlaybackBlocked: blocked,
    playbackType: PlaybackType.hls(
      playlistUrl: 'https://hls.example.com/live.m3u8',
      status: failed
          ? const HlsPlaybackFailed(
              HlsPlaybackError(
                reason: HlsPlaybackErrorReason.network,
                code: 'load_timeout',
              ),
            )
          : state == null
          ? const HlsPlaybackNotStarted()
          : HlsPlaybackActive(state),
    ),
  );

  // A stand-in for the video, so the overlays show against it.
  Widget video(BuildContext context, LivestreamHlsVideoProperties properties) =>
      const ColoredBox(color: Color(0xFF2F5F8F));

  Widget content(CallState state) => LivestreamHlsContent(
    call: FakeLivestreamCall(state),
    hls: LivestreamHlsOptions(videoBuilder: video),
  );

  for (final brightness in Brightness.values) {
    streamGoldenTest(
      'LivestreamHlsContent states',
      fileName: 'livestream_hls_content',
      brightness: brightness,
      builder: () => GoldenTestGroup(
        columns: 2,
        scenarioConstraints: const BoxConstraints.tightFor(
          width: 280,
          height: 240,
        ),
        children: [
          GoldenTestScenario(
            name: 'playing',
            child: content(playback(HlsPlaybackState.playing)),
          ),
          GoldenTestScenario(
            name: 'paused',
            child: content(playback(HlsPlaybackState.paused)),
          ),
          GoldenTestScenario(
            name: 'failed',
            child: content(playback(HlsPlaybackState.loading, failed: true)),
          ),
          GoldenTestScenario(
            name: 'blocked',
            child: content(playback(HlsPlaybackState.paused, blocked: true)),
          ),
        ],
      ),
    );
  }
}
