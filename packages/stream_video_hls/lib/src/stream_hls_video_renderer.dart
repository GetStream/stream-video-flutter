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
class StreamHlsVideoRenderer extends StatelessWidget {
  /// Creates a renderer for the HLS stream of [call].
  const StreamHlsVideoRenderer({
    super.key,
    required this.call,
    this.fit = BoxFit.contain,
  });

  /// The call whose stream is shown.
  final Call call;

  /// How the video fills the renderer.
  final BoxFit fit;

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
        return _HlsVideo(key: ObjectKey(player), player: player, fit: fit);
      },
    );
  }
}

class _HlsVideo extends StatefulWidget {
  const _HlsVideo({super.key, required this.player, required this.fit});

  final HlsPlayer player;
  final BoxFit fit;

  @override
  State<_HlsVideo> createState() => _HlsVideoState();
}

class _HlsVideoState extends State<_HlsVideo> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.player.start());
  }

  @override
  Widget build(BuildContext context) {
    return (widget.player as HlsVideoView).buildVideo(widget.fit);
  }
}
