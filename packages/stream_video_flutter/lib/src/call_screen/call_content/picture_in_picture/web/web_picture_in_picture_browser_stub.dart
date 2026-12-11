import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

import 'picture_in_picture_browser.dart';
import 'video_window_placeholder.dart';

/// The browser's picture-in-picture APIs. Off the web there are none, so
/// nothing is supported and every call does nothing.
@internal
final class WebPictureInPictureBrowser implements PictureInPictureBrowser {
  WebPictureInPictureBrowser({required this.flutterAppProperty});

  @override
  String? flutterAppProperty;

  @override
  VoidCallback? onWindowClosed;

  @override
  bool get isDocumentWindowSupported => false;

  @override
  bool get isVideoWindowSupported => false;

  @override
  bool get isOpen => false;

  @override
  bool get preparesVideoWindow => false;

  @override
  Size? get lastWindowSize => null;

  @override
  bool setActionHandler(String action, VoidCallback? handler) => false;

  @override
  void setCallState({required bool microphoneOn, required bool cameraOn}) {}

  @override
  Future<int?> openDocumentWindow({
    required Size size,
    required Color background,
  }) async => null;

  @override
  void prepareVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) {}

  @override
  Future<bool> loadVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) async => false;

  @override
  Future<bool> openVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) async => false;

  @override
  void close() {}

  @override
  void dispose() {}

  @override
  void removeView(int viewId) {}

  /// Whether [viewId] is a view this class added for a window.
  static bool isPictureInPictureView(int viewId) => false;
}
