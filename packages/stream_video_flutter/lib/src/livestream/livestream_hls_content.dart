import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../stream_video_flutter.dart';
import '../l10n/localization_extension.dart';
import 'livestream_status_card.dart';

/// Builds the video of a livestream the call plays over HLS, such as
/// `StreamHlsVideoRenderer.builder` from the `stream_video_hls` package.
typedef LivestreamHlsVideoBuilder =
    Widget Function(
      BuildContext context,
      LivestreamHlsVideoProperties properties,
    );

/// How the livestream UI shows a livestream the call plays over HLS, as
/// `LivestreamPlayer.hls`, `LivestreamContent.hls` and
/// `LivestreamHlsContent.hls`.
@immutable
class LivestreamHlsOptions {
  /// Creates HLS options that show the stream with [videoBuilder].
  const LivestreamHlsOptions({
    required this.videoBuilder,
    this.enablePausing = true,
  });

  /// Builds the video while the call plays the livestream over HLS, such as
  /// `StreamHlsVideoRenderer.builder` from the `stream_video_hls` package.
  final LivestreamHlsVideoBuilder videoBuilder;

  /// Whether the viewer can pause the stream by tapping the video.
  ///
  /// When false, a tap still resumes a stream that is paused, such as one the
  /// system paused when headphones were unplugged. Defaults to true.
  final bool enablePausing;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LivestreamHlsOptions &&
          other.videoBuilder == videoBuilder &&
          other.enablePausing == enablePausing;

  @override
  int get hashCode => Object.hash(videoBuilder, enablePausing);
}

/// What a [LivestreamHlsVideoBuilder] builds the HLS video of.
final class LivestreamHlsVideoProperties {
  /// Creates the properties of [call]'s HLS video.
  const LivestreamHlsVideoProperties({
    required this.call,
    this.videoFit = VideoFit.adaptive,
    this.enablePictureInPicture = false,
  });

  /// The call playing over HLS.
  final Call call;

  /// How the video fills its space, such as the player's `videoFit` or, in
  /// fullscreen, its `fullscreenVideoFit`.
  final VideoFit videoFit;

  /// Whether the video should move to a picture-in-picture window when the
  /// app goes to the background, or on the web when the user switches tabs.
  /// The iOS and web players set this up themselves; on Android the call UI
  /// shows the video in its own window.
  final bool enablePictureInPicture;
}

/// The livestream of a call the backend sent to HLS: the video from [hls],
/// a spinner while it loads, a play icon while it is paused, and a message
/// when it ended, failed or the browser waits for a tap to play.
///
/// Tapping the video pauses it, unless [LivestreamHlsOptions.enablePausing] is
/// false, and resumes it; resuming jumps to the live edge.
class LivestreamHlsContent extends StatefulWidget {
  /// Creates the HLS content of [call].
  const LivestreamHlsContent({
    super.key,
    required this.call,
    required this.hls,
    this.videoFit = VideoFit.adaptive,
    this.pictureInPictureConfiguration = const PictureInPictureConfiguration(),
  });

  /// The call playing over HLS.
  final Call call;

  /// How the HLS video is shown.
  final LivestreamHlsOptions hls;

  /// How the video fills its space.
  final VideoFit videoFit;

  /// Whether, and how, the video moves to a picture-in-picture window when
  /// the app goes to the background.
  final PictureInPictureConfiguration pictureInPictureConfiguration;

  @override
  State<LivestreamHlsContent> createState() => _LivestreamHlsContentState();
}

/// What is shown over the HLS video.
enum _HlsOverlay { none, waiting, paused, ended, blocked, failed }

class _LivestreamHlsContentState extends State<LivestreamHlsContent> {
  static final _logger = taggedLogger(tag: 'SV:LivestreamHlsContent');

  /// Whether a pause or resume is in flight.
  bool _toggling = false;

  static _HlsOverlay _overlay(CallState state) {
    if (state.hlsPlaybackError != null) return _HlsOverlay.failed;
    if (state.isWebAudioPlaybackBlocked) return _HlsOverlay.blocked;
    return switch (state.hlsPlaybackState) {
      HlsPlaybackState.paused => _HlsOverlay.paused,
      HlsPlaybackState.ended => _HlsOverlay.ended,
      HlsPlaybackState.playing => _HlsOverlay.none,
      _ => _HlsOverlay.waiting,
    };
  }

  /// Pauses or resumes the stream, one request at a time. A failure leaves
  /// the overlay as the player reports it.
  Future<void> _setPaused(bool paused) async {
    if (_toggling) return;
    _toggling = true;
    final result = await widget.call.setHlsPlaybackPaused(paused);
    _toggling = false;
    if (result case Failure(:final error)) {
      _logger.w(
        () => '[setPaused] could not ${paused ? 'pause' : 'resume'}: $error',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final call = widget.call;
    final translations = context.translations;
    final pipConfiguration = widget.pictureInPictureConfiguration;
    final pipEnabled = pipConfiguration.enablePictureInPicture;
    final video = widget.hls.videoBuilder(
      context,
      LivestreamHlsVideoProperties(
        call: call,
        videoFit: widget.videoFit,
        // On the web, the browser only opens the window by itself.
        enablePictureInPicture: CurrentPlatform.isWeb
            ? pipEnabled &&
                  pipConfiguration
                      .webPiPConfiguration
                      .enableAutomaticPictureInPicture
            : pipEnabled,
      ),
    );

    return PartialCallStateBuilder(
      call: call,
      selector: _overlay,
      builder: (context, overlay) {
        final paused = overlay == _HlsOverlay.paused;
        final canToggle = switch (overlay) {
          _HlsOverlay.none || _HlsOverlay.waiting => widget.hls.enablePausing,
          // The system can pause the stream too, so a tap always resumes it.
          _HlsOverlay.paused => true,
          _HlsOverlay.ended ||
          _HlsOverlay.blocked ||
          _HlsOverlay.failed => false,
        };

        return Stack(
          fit: StackFit.expand,
          children: [
            // A failed stream has no video for the window to show.
            if (CurrentPlatform.isAndroid &&
                pipEnabled &&
                overlay != _HlsOverlay.failed)
              StreamPictureInPictureAndroidView(
                call: call,
                configuration: hlsPictureInPictureConfiguration(
                  widget.pictureInPictureConfiguration,
                  widget.hls.videoBuilder,
                ),
              ),
            GestureDetector(
              // Keeps the video while the window above comes and goes.
              key: const ValueKey('LivestreamHlsContent.video'),
              behavior: HitTestBehavior.opaque,
              onTap: canToggle ? () => _setPaused(!paused) : null,
              child: video,
            ),
            switch (overlay) {
              _HlsOverlay.failed => LivestreamStatusCard(
                title: translations.livestreamPlaybackFailed,
                children: [
                  StreamButton(
                    type: StreamButtonType.ghost,
                    size: StreamButtonSize.small,
                    onPressed: call.retryHlsPlayback,
                    child: Text(translations.livestreamRetry),
                  ),
                ],
              ),
              _HlsOverlay.ended => LivestreamStatusCard(
                title: translations.livestreamEndedTitle,
                subtitle: translations.livestreamEndedSubtitle,
              ),
              _HlsOverlay.blocked => LivestreamStatusCard(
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
              ),
              _HlsOverlay.paused => IgnorePointer(
                child: Center(
                  child: Icon(
                    context.streamIcons.playFill,
                    size: 64,
                    color: context.streamColorScheme.textOnAccent,
                    semanticLabel: translations.livestreamPlay,
                  ),
                ),
              ),
              _HlsOverlay.waiting => IgnorePointer(
                child: Center(child: StreamLoadingSpinner()),
              ),
              _HlsOverlay.none => const SizedBox.shrink(),
            },
          ],
        );
      },
    );
  }
}

/// [configuration] with the HLS video from [videoBuilder] as the Android
/// window's content, unless it has a window builder of its own.
@internal
@visibleForTesting
PictureInPictureConfiguration hlsPictureInPictureConfiguration(
  PictureInPictureConfiguration configuration,
  LivestreamHlsVideoBuilder? videoBuilder,
) {
  final android = configuration.androidPiPConfiguration;
  if (android.callPictureInPictureWidgetBuilder != null ||
      videoBuilder == null) {
    return configuration;
  }
  return configuration.copyWith(
    androidPiPConfiguration: android.copyWith(
      callPictureInPictureWidgetBuilder: (context, call) => videoBuilder(
        context,
        LivestreamHlsVideoProperties(call: call, videoFit: VideoFit.contain),
      ),
    ),
  );
}
