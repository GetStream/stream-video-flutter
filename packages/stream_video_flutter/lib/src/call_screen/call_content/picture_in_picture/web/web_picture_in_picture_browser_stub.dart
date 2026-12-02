import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

import 'video_window_placeholder.dart';

/// The browser's picture-in-picture APIs. Off the web there are none, so
/// nothing is supported and every call does nothing.
@internal
class WebPictureInPictureBrowser {
  WebPictureInPictureBrowser({required this.flutterAppProperty});

  /// The global the app's `flutter_bootstrap.js` keeps its `FlutterApp` in.
  final String? flutterAppProperty;

  /// Called when the window closes, whoever closed it.
  VoidCallback? onWindowClosed;

  /// Whether a window holding a Flutter view can be opened.
  bool get isDocumentWindowSupported => false;

  /// Whether a window showing one video can be opened.
  bool get isVideoWindowSupported => false;

  /// Whether a window is open.
  bool get isOpen => false;

  /// Sets the media session handler for [action], returning whether the
  /// browser knows the action.
  bool setActionHandler(String action, VoidCallback? handler) => false;

  /// Tells the browser whether the microphone and the camera are on, which
  /// its own call buttons show.
  void setCallState({required bool microphoneOn, required bool cameraOn}) {}

  /// Opens a window and adds a Flutter view to it, returning the view's id.
  Future<int?> openDocumentWindow({
    required Size size,
    required Color background,
  }) async => null;

  /// Whether the video window has to be kept loaded before it is asked for.
  bool get preparesVideoWindow => false;

  /// Loads [track] into the video the window would show, or draws
  /// [placeholder] when there is no track.
  void prepareVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) {}

  /// Opens a window showing [track], or [placeholder] when there is none.
  Future<bool> openVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) async => false;

  /// Closes the open window.
  void close() {}

  /// Closes the open window and lets go of the video it shows.
  void dispose() {}

  /// Takes the view [viewId] out of the app, once nothing draws it.
  void removeView(int viewId) {}

  /// The size the last window had when it closed.
  Size? get lastWindowSize => null;

  /// Whether [viewId] is a view this class added for a window.
  static bool isPictureInPictureView(int viewId) => false;
}
