import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video_flutter/hls.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import 'stream_hls_player.dart';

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
    this.enablePictureInPicture = false,
  });

  /// A [LivestreamHlsVideoBuilder] that shows the renderer with the
  /// livestream player's [properties].
  static Widget builder(
    BuildContext context,
    LivestreamHlsVideoProperties properties,
  ) => StreamHlsVideoRenderer(
    call: properties.call,
    videoFit: properties.videoFit,
    enablePictureInPicture: properties.enablePictureInPicture,
  );

  /// The call whose stream is shown.
  final Call call;

  /// How the video fills the renderer.
  final VideoFit videoFit;

  /// Whether iOS moves the video to a picture-in-picture window when the app
  /// goes to the background, for which the app needs the `audio` background
  /// mode, and whether Chrome and Edge open one when the user switches tabs.
  /// On Android, the livestream UI shows the video in its own window.
  final bool enablePictureInPicture;

  static PlaybackType _playbackType(CallState state) => state.playbackType;

  @override
  Widget build(BuildContext context) {
    return PartialCallStateBuilder(
      call: call,
      selector: _playbackType,
      builder: (context, playbackType) {
        // A call joined with StreamHlsPlayerFactory has only players of
        // this package; one from another factory shows nothing.
        final player = playbackType.isHls ? hlsPlayerOf(call) : null;
        if (player is! StreamHlsPlayer) return const SizedBox.shrink();
        return _HlsVideo(
          key: ObjectKey(player),
          player: player,
          sizeId: hlsVideoTrackId(call.callCid),
          videoFit: videoFit,
          enablePictureInPicture: enablePictureInPicture,
        );
      },
    );
  }
}

class _HlsVideo extends StatefulWidget {
  const _HlsVideo({
    super.key,
    required this.player,
    required this.sizeId,
    required this.videoFit,
    required this.enablePictureInPicture,
  });

  final StreamHlsPlayer player;
  final String sizeId;
  final VideoFit videoFit;
  final bool enablePictureInPicture;

  @override
  State<_HlsVideo> createState() => _HlsVideoState();
}

class _HlsVideoState extends State<_HlsVideo> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    unawaited(widget.player.start());
    widget.player.videoSize.addListener(_reportSize);
    _setPictureInPicture();
    WidgetsBinding.instance.addObserver(this);
    // A renderer that mounts after the size is known gets no listener call.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportSize());
  }

  @override
  void didUpdateWidget(_HlsVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    _setPictureInPicture();
  }

  /// The player this renderer asked for picture in picture, if any.
  HlsPictureInPictureControl? _pictureInPicturePlayer;

  /// Completes with whether the request to [_pictureInPicturePlayer] was
  /// counted.
  Future<bool>? _pictureInPictureRequest;

  void _setPictureInPicture() {
    final wanted = widget.enablePictureInPicture;
    if (widget.player case final HlsPictureInPictureControl control
        when wanted) {
      if (_pictureInPicturePlayer != null) return;
      _requestPictureInPicture(control);
    } else {
      _withdrawPictureInPicture();
    }
  }

  void _requestPictureInPicture(HlsPictureInPictureControl control) {
    _pictureInPicturePlayer = control;
    _pictureInPictureRequest = control.addPictureInPictureRequest().then(
      (_) => true,
      onError: (Object e, StackTrace st) {
        streamLog.w(
          'SV:StreamHlsVideoRenderer',
          () => 'Setting up picture in picture failed: $e\n$st',
        );
        return false;
      },
    );
  }

  // The app becomes inactive before iOS opens the picture-in-picture window,
  // so the window knows where to return to when it closes.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) _reportPictureInPictureFrame();
  }

  void _reportPictureInPictureFrame() {
    final player = _pictureInPicturePlayer;
    final box = context.findRenderObject();
    if (player == null || box is! RenderBox || !box.hasSize) return;
    final videoSize = widget.player.videoSize.value;
    final fit = videoSize == null || videoSize.isEmpty
        ? widget.videoFit
        : resolveVideoFit(
            widget.videoFit,
            videoAspectRatio: videoSize.aspectRatio,
            viewSize: box.size,
          );
    unawaited(
      player
          .setPictureInPictureFrame(
            box.localToGlobal(Offset.zero) & box.size,
            fill: fit == VideoFit.cover,
          )
          .catchError(
            (Object e, StackTrace st) => streamLog.w(
              'SV:StreamHlsVideoRenderer',
              () => 'Reporting the picture-in-picture frame failed: $e\n$st',
            ),
          ),
    );
  }

  /// Withdraws this renderer's request, if it made one, once it was
  /// counted.
  void _withdrawPictureInPicture() {
    final player = _pictureInPicturePlayer;
    final request = _pictureInPictureRequest;
    _pictureInPicturePlayer = null;
    _pictureInPictureRequest = null;
    if (player == null || request == null) return;
    unawaited(
      request.then((counted) async {
        if (!counted) return;
        try {
          await player.removePictureInPictureRequest();
        } catch (e, st) {
          streamLog.w(
            'SV:StreamHlsVideoRenderer',
            () => 'Stopping picture in picture failed: $e\n$st',
          );
        }
      }),
    );
  }

  // Shares the video's size, so the Android picture-in-picture window takes
  // its shape.
  void _reportSize() {
    final size = widget.player.videoSize.value;
    if (size == null || size.isEmpty || !mounted) return;
    RenderedVideoSizes.instance.report(
      widget.sizeId,
      this,
      size,
      context: context,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // The player outlives the renderer; its window goes with this request.
    _withdrawPictureInPicture();
    widget.player.videoSize.removeListener(_reportSize);
    RenderedVideoSizes.instance.remove(widget.sizeId, this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Size?>(
      valueListenable: widget.player.videoSize,
      builder: (context, videoSize, _) => LayoutBuilder(
        builder: (context, constraints) {
          final fit = videoSize == null || videoSize.isEmpty
              ? widget.videoFit
              : resolveVideoFit(
                  widget.videoFit,
                  videoAspectRatio: videoSize.aspectRatio,
                  viewSize: constraints.biggest,
                );
          return widget.player.buildVideo(
            fit == VideoFit.cover ? BoxFit.cover : BoxFit.contain,
          );
        },
      ),
    );
  }
}
