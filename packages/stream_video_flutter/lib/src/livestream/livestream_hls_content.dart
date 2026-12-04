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

/// How `LivestreamPlayer` plays a livestream over HLS.
@immutable
class LivestreamHlsOptions {
  /// Creates HLS options that show the stream with [videoBuilder].
  const LivestreamHlsOptions({required this.videoBuilder});

  /// Builds the video while the call plays the livestream over HLS, such as
  /// `StreamHlsVideoRenderer.builder` from the `stream_video_hls` package.
  final LivestreamHlsVideoBuilder videoBuilder;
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
  /// app goes to the background. The iOS player sets this up itself; on
  /// Android the call UI shows the video in its own window.
  final bool enablePictureInPicture;
}

/// The livestream of a call the backend sent to HLS: the video from
/// [videoBuilder], a spinner while it loads, a play icon while it is paused,
/// and a message when it failed or the browser waits for a tap to play.
///
/// Tapping the video pauses and resumes it; resuming jumps to the live edge.
class LivestreamHlsContent extends StatefulWidget {
  /// Creates the HLS content of [call].
  const LivestreamHlsContent({
    super.key,
    required this.call,
    this.videoBuilder,
    this.videoFit = VideoFit.adaptive,
    this.pictureInPictureConfiguration = const PictureInPictureConfiguration(),
  });

  /// The call playing over HLS.
  final Call call;

  /// Builds the HLS video. Without it, the livestream shows that it cannot be
  /// played.
  final LivestreamHlsVideoBuilder? videoBuilder;

  /// How the video fills its space.
  final VideoFit videoFit;

  /// Whether, and how, the video moves to a picture-in-picture window when
  /// the app goes to the background.
  final PictureInPictureConfiguration pictureInPictureConfiguration;

  @override
  State<LivestreamHlsContent> createState() => _LivestreamHlsContentState();
}

/// What is shown over the HLS video.
enum _HlsOverlay { none, waiting, paused, blocked, failed }

class _LivestreamHlsContentState extends State<LivestreamHlsContent> {
  @override
  void initState() {
    super.initState();
    _warnWithoutVideoBuilder();
  }

  @override
  void didUpdateWidget(LivestreamHlsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoBuilder != null) _warnWithoutVideoBuilder();
  }

  void _warnWithoutVideoBuilder() {
    if (widget.videoBuilder != null) return;
    streamLog.w(
      'SV:LivestreamHlsContent',
      () => 'The call plays over HLS but no hlsVideoBuilder shows it',
    );
  }

  static _HlsOverlay _overlay(CallState state) {
    if (state.hlsPlaybackError != null) return _HlsOverlay.failed;
    if (state.isWebAudioPlaybackBlocked) return _HlsOverlay.blocked;
    return switch (state.hlsPlaybackState) {
      HlsPlaybackState.paused => _HlsOverlay.paused,
      null ||
      HlsPlaybackState.loading ||
      HlsPlaybackState.buffering ||
      HlsPlaybackState.seeking => _HlsOverlay.waiting,
      _ => _HlsOverlay.none,
    };
  }

  @override
  Widget build(BuildContext context) {
    final call = widget.call;
    final translations = context.translations;
    final pipEnabled =
        widget.pictureInPictureConfiguration.enablePictureInPicture;
    final video = widget.videoBuilder?.call(
      context,
      LivestreamHlsVideoProperties(
        call: call,
        videoFit: widget.videoFit,
        enablePictureInPicture: pipEnabled,
      ),
    );
    if (video == null) {
      return LivestreamStatusCard(title: translations.livestreamPlaybackFailed);
    }

    return PartialCallStateBuilder(
      call: call,
      selector: _overlay,
      builder: (context, overlay) {
        final paused = overlay == _HlsOverlay.paused;
        final canToggle =
            overlay != _HlsOverlay.failed && overlay != _HlsOverlay.blocked;

        return Stack(
          fit: StackFit.expand,
          children: [
            if (CurrentPlatform.isAndroid && pipEnabled)
              StreamPictureInPictureAndroidView(
                call: call,
                configuration: hlsPictureInPictureConfiguration(
                  widget.pictureInPictureConfiguration,
                  widget.videoBuilder,
                ),
              ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canToggle
                  ? () => call.setHlsPlaybackPaused(!paused)
                  : null,
              child: video,
            ),
            switch (overlay) {
              _HlsOverlay.failed => LivestreamStatusCard(
                title: translations.livestreamPlaybackFailed,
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
