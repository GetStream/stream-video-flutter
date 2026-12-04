import 'package:flutter/widgets.dart';

/// A player of this package that can show its video.
// ignore: one_member_abstracts, implemented by both player kinds
abstract interface class HlsVideoView {
  /// The video, filling its box as [fit] says. Shows nothing until the first
  /// frame.
  Widget buildVideo(BoxFit fit);
}
