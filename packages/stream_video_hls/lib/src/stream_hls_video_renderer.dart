import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'hls_video_view.dart';

/// Shows the HLS stream of a call the backend sent to HLS.
///
/// Its player starts loading when the renderer first shows it, and keeps
/// playing when the renderer goes away; leaving the call stops it. Shows
/// nothing while the call is not on HLS.
///
/// In the livestream UI, pass [builder] as the HLS video builder:
///
/// ```dart
/// LivestreamPlayer(
///   call: call,
///   hls: const LivestreamHlsOptions(
///     videoBuilder: StreamHlsVideoRenderer.builder,
///   ),
/// )
/// ```
class StreamHlsVideoRenderer extends StatelessWidget {
  /// Creates a renderer for the HLS stream of [call].
  const StreamHlsVideoRenderer({
    super.key,
    required this.call,
    this.videoFit = VideoFit.adaptive,
  });

  /// A [LivestreamHlsVideoBuilder] that shows the renderer with the
  /// livestream player's [properties].
  static Widget builder(
    BuildContext context,
    LivestreamHlsVideoProperties properties,
  ) => StreamHlsVideoRenderer(
    call: properties.call,
    videoFit: properties.videoFit,
  );

  /// The call whose stream is shown.
  final Call call;

  /// How the video fills the renderer.
  final VideoFit videoFit;

  static PlaybackType _playbackType(CallState state) => state.playbackType;

  @override
  Widget build(BuildContext context) {
    return PartialCallStateBuilder(
      call: call,
      selector: _playbackType,
      builder: (context, playbackType) {
        final player = playbackType.isHls ? hlsPlayerOf(call) : null;
        if (player == null || player is! HlsVideoView) {
          return const SizedBox.shrink();
        }
        return _HlsVideo(
          key: ObjectKey(player),
          player: player,
          videoFit: videoFit,
        );
      },
    );
  }
}

class _HlsVideo extends StatefulWidget {
  const _HlsVideo({
    super.key,
    required this.player,
    required this.videoFit,
  });

  final HlsPlayer player;
  final VideoFit videoFit;

  @override
  State<_HlsVideo> createState() => _HlsVideoState();
}

class _HlsVideoState extends State<_HlsVideo> {
  HlsVideoView get _view => widget.player as HlsVideoView;

  @override
  void initState() {
    super.initState();
    unawaited(widget.player.start());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Size?>(
      valueListenable: _view.videoSize,
      builder: (context, videoSize, _) => LayoutBuilder(
        builder: (context, constraints) {
          final fit = videoSize == null || videoSize.isEmpty
              ? widget.videoFit
              : resolveVideoFit(
                  widget.videoFit,
                  videoAspectRatio: videoSize.aspectRatio,
                  viewSize: constraints.biggest,
                );
          return _view.buildVideo(
            fit == VideoFit.cover ? BoxFit.cover : BoxFit.contain,
          );
        },
      ),
    );
  }
}
