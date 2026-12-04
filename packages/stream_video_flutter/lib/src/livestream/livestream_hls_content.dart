import 'package:flutter/widgets.dart';

import '../../stream_video_flutter.dart';
import '../l10n/localization_extension.dart';
import 'livestream_status_card.dart';

/// Builds the video of a livestream the call plays over HLS, such as
/// `StreamHlsVideoRenderer` from the `stream_video_hls` package.
typedef LivestreamHlsVideoBuilder =
    Widget Function(BuildContext context, Call call);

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
  });

  /// The call playing over HLS.
  final Call call;

  /// Builds the HLS video. Without it, the livestream shows that it cannot be
  /// played.
  final LivestreamHlsVideoBuilder? videoBuilder;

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
    final video = videoBuilder?.call(context, call);
    if (video == null) {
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
                title: translations.livestreamTapToPlay,
                children: [
                  StreamButton(
                    type: StreamButtonType.ghost,
                    size: StreamButtonSize.small,
                    onPressed:
                        PlatformAudioController.instance.resumeWebAudioPlayback,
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
