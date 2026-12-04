import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';

// ignore: subtype_of_sealed_class
/// A player of this package: plays an HLS playlist and shows its video.
///
/// `StreamHlsPlayerFactory` creates only these, so the call's player of a
/// call joined with it is one.
@internal
abstract base class StreamHlsPlayer extends HlsPlayer {
  /// The size of the video, once its first frame is known.
  ValueListenable<Size?> get videoSize;

  /// The video, filling its box as [fit] says. Shows nothing until the first
  /// frame.
  Widget buildVideo(BoxFit fit);
}
