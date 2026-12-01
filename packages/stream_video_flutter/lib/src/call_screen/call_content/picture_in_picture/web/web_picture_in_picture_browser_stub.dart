import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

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

  /// Opens a window showing [track].
  Future<bool> openVideoWindow(rtc.MediaStreamTrack track) async => false;

  /// Swaps the track the video window shows.
  void setVideoTrack(rtc.MediaStreamTrack? track) {}

  /// Closes the open window.
  void close() {}

  /// Takes the view [viewId] out of the app, once nothing draws it.
  void removeView(int viewId) {}

  /// The size the last window had when it closed.
  Size? get lastWindowSize => null;

  /// Whether [viewId] is a view this class added for a window.
  static bool isPictureInPictureView(int viewId) => false;
}
