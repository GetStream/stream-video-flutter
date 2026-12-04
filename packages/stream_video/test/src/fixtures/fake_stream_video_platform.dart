import 'package:stream_video/stream_video.dart';

/// Platform services with a settable screen size and battery saver read.
final class FakeStreamVideoPlatform extends StreamVideoPlatform {
  FakeStreamVideoPlatform({this.screen, this.batterySaveMode});

  /// The size [screenDimension] reports.
  RtcVideoDimension? screen;

  /// Answers [isInBatterySaveMode]; reports `false` when null.
  Future<bool?> Function()? batterySaveMode;

  @override
  RtcVideoDimension? screenDimension() => screen;

  @override
  Future<bool?> isInBatterySaveMode() async =>
      batterySaveMode == null ? false : await batterySaveMode!();
}
