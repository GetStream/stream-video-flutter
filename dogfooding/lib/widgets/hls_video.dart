import 'package:flutter/widgets.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_hls/stream_video_hls.dart';

/// The livestream player's HLS video, for a viewer the backend sends to HLS.
Widget buildHlsVideo(
  BuildContext context,
  LivestreamHlsVideoProperties properties,
) => StreamHlsVideoRenderer(
  call: properties.call,
  videoFit: properties.videoFit,
  enablePictureInPicture: properties.enablePictureInPicture,
);
