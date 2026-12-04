import 'package:stream_video/stream_video.dart';

/// The id the HLS video of [callCid] reports its size under in
/// `RenderedVideoSizes`, so the Android picture-in-picture window takes its
/// shape.
String hlsVideoTrackId(StreamCallCid callCid) => 'hls:${callCid.value}';
