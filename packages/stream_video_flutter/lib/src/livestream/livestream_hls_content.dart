import 'package:flutter/widgets.dart';

import '../../stream_video_flutter.dart';
import '../l10n/localization_extension.dart';
import 'livestream_status_card.dart';

/// Builds the video of a livestream the call plays over HLS, such as
/// `StreamHlsVideoRenderer` from the `stream_video_hls` package.
typedef LivestreamHlsVideoBuilder =
    Widget Function(
      BuildContext context,
      LivestreamHlsVideoProperties properties,
    );

/// What a [LivestreamHlsVideoBuilder] builds the HLS video of.
final class LivestreamHlsVideoProperties {
  /// Creates the properties of [call]'s HLS video.
  const LivestreamHlsVideoProperties({
    required this.call,
    this.videoFit = VideoFit.adaptive,
  });

  /// The call playing over HLS.
  final Call call;

  /// How the video fills its space, such as the player's `videoFit` or, in
  /// fullscreen, its `fullscreenVideoFit`.
  final VideoFit videoFit;
}

/// The livestream of a call the backend sent to HLS: the video from
/// [videoBuilder], a spinner while it loads, a play icon while it is paused,
/// and a message when it failed or the browser waits for a tap to play.
///
/// Tapping the video pauses and resumes it; resuming jumps to the live edge.
class LivestreamHlsContent extends StatelessWidget {
  /// Creates the HLS content of [call].
  const LivestreamHlsContent({
    super.key,
    required this.call,
    this.videoBuilder,
    this.videoFit = VideoFit.adaptive,
  });

  /// The call playing over HLS.
  final Call call;

  /// Builds the HLS video. Without it, the livestream shows that it cannot be
  /// played.
  final LivestreamHlsVideoBuilder? videoBuilder;

  /// How the video fills its space.
  final VideoFit videoFit;

  static ({HlsPlaybackState? state, bool failed, bool blocked}) _playback(
    CallState state,
  ) => (
    state: state.hlsPlaybackState,
    failed: state.hlsPlaybackError != null,
    blocked: state.isWebAudioPlaybackBlocked,
  );

  @override
  Widget build(BuildContext context) {
    final translations = context.translations;
    final video = videoBuilder?.call(
      context,
      LivestreamHlsVideoProperties(call: call, videoFit: videoFit),
    );
    if (video == null) {
      streamLog.w(
        'SV:LivestreamHlsContent',
        () => 'The call plays over HLS but no hlsVideoBuilder shows it',
      );
      return LivestreamStatusCard(title: translations.livestreamPlaybackFailed);
    }

    return PartialCallStateBuilder(
      call: call,
      selector: _playback,
      builder: (context, playback) {
        final paused = playback.state == HlsPlaybackState.paused;
        final waiting = switch (playback.state) {
          null ||
          HlsPlaybackState.loading ||
          HlsPlaybackState.buffering ||
          HlsPlaybackState.seeking => true,
          _ => false,
        };
        final canToggle = !playback.failed && !playback.blocked;

        return Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canToggle
                  ? () => call.setHlsPlaybackPaused(!paused)
                  : null,
              child: video,
            ),
            if (playback.failed)
              LivestreamStatusCard(
                title: translations.livestreamPlaybackFailed,
              )
            else if (playback.blocked)
              LivestreamStatusCard(
                title: translations.livestreamAutoplayBlocked,
                children: [
                  StreamButton(
                    type: StreamButtonType.ghost,
                    size: StreamButtonSize.small,
                    // Read on the tap, so building the button starts no
                    // audio controller.
                    onPressed: () => PlatformAudioController.instance
                        .resumeWebAudioPlayback(),
                    child: Text(translations.livestreamTapToPlay),
                  ),
                ],
              )
            else if (paused)
              IgnorePointer(
                child: Center(
                  child: Icon(
                    context.streamIcons.playFill,
                    size: 64,
                    color: context.streamColorScheme.textOnAccent,
                    semanticLabel: translations.livestreamPlay,
                  ),
                ),
              )
            else if (waiting)
              IgnorePointer(child: Center(child: StreamLoadingSpinner())),
          ],
        );
      },
    );
  }
}
