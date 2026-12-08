import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A player of this package that can show its video.
@internal
abstract interface class HlsVideoView {
  /// The size of the video, once its first frame is known.
  ValueListenable<Size?> get videoSize;

  /// The video, filling its box as [fit] says. Shows nothing until the first
  /// frame.
  Widget buildVideo(BoxFit fit);
}
