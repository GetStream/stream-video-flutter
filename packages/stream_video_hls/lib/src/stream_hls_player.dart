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

/// A player that moves its video to a picture-in-picture window of its own
/// when the app goes to the background.
@internal
abstract interface class HlsPictureInPictureControl {
  /// Asks for the picture-in-picture window. It stays set up until every
  /// request is withdrawn with [removePictureInPictureRequest]. Throws when
  /// the device has no picture in picture, or it could not be set up; a
  /// failed request is not counted.
  Future<void> addPictureInPictureRequest();

  /// Withdraws a request made with [addPictureInPictureRequest].
  Future<void> removePictureInPictureRequest();

  /// Tells the player where the video is on screen, in logical pixels from
  /// the top left of the Flutter view, so the picture-in-picture window
  /// returns there when it closes. [fill] is whether the video covers
  /// [frame], cropping its edges, rather than fitting inside it.
  Future<void> setPictureInPictureFrame(Rect frame, {required bool fill});
}
