import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'method_channel_hls_player.dart';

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
        if (player is! MethodChannelHlsPlayer) return const SizedBox.shrink();
        return _HlsTexture(key: ObjectKey(player), player: player, fit: fit);
      },
    );
  }
}

class _HlsTexture extends StatefulWidget {
  const _HlsTexture({super.key, required this.player, required this.fit});

  final MethodChannelHlsPlayer player;
  final BoxFit fit;

  @override
  State<_HlsTexture> createState() => _HlsTextureState();
}

class _HlsTextureState extends State<_HlsTexture> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.player.start());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: widget.player.textureId,
      builder: (context, textureId, _) {
        if (textureId == null) return const SizedBox.shrink();
        return ValueListenableBuilder<Size?>(
          valueListenable: widget.player.videoSize,
          builder: (context, size, _) {
            final texture = Texture(textureId: textureId);
            if (size == null) return const SizedBox.expand();
            return ClipRect(
              child: SizedBox.expand(
                child: FittedBox(
                  fit: widget.fit,
                  child: SizedBox.fromSize(size: size, child: texture),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
