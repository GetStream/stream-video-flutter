import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

import 'video_window_placeholder.dart';
import 'web_picture_in_picture_browser.dart';

/// Builds the browser `StreamPictureInPictureWebView` uses. Tests replace it
/// with a fake.
@internal
PictureInPictureBrowser Function({required String? flutterAppProperty})
createPictureInPictureBrowser = WebPictureInPictureBrowser.new;

/// The browser's picture-in-picture APIs, as `StreamPictureInPictureWebView`
/// uses them: Document Picture-in-Picture, which holds a Flutter view, and
/// `<video>` picture-in-picture, which shows one track.
@internal
abstract interface class PictureInPictureBrowser {
  /// The global the app's `flutter_bootstrap.js` keeps its `FlutterApp` in.
  abstract String? flutterAppProperty;

  /// Called when the window closes, whoever closed it.
  abstract VoidCallback? onWindowClosed;

  /// Whether a window holding a Flutter view can be opened.
  bool get isDocumentWindowSupported;

  /// Whether a window showing one video can be opened.
  bool get isVideoWindowSupported;

  /// Whether a window is open.
  bool get isOpen;

  /// Whether the video window has to be kept loaded before it is asked for,
  /// even from a tap.
  bool get preparesVideoWindow;

  /// The size the last participants window had when it closed.
  Size? get lastWindowSize;

  /// Sets the media session handler for [action], returning whether the
  /// browser knows the action.
  bool setActionHandler(String action, VoidCallback? handler);

  /// Tells the browser whether the microphone and the camera are on, which
  /// Chromium's own call buttons show.
  void setCallState({required bool microphoneOn, required bool cameraOn});

  /// Opens a window and adds a Flutter view to it, returning the view's id,
  /// or null when no window opened. A window [close] was called for while it
  /// opened does not open.
  Future<int?> openDocumentWindow({
    required Size size,
    required Color background,
  });

  /// Loads [track] into the video the window would show, or draws
  /// [placeholder] when there is no track.
  void prepareVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  );

  /// Loads [track] into the video the window would show, or draws
  /// [placeholder] when there is no track, returning whether it loaded.
  Future<bool> loadVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  );

  /// Opens a window showing [track], or [placeholder] when there is none,
  /// returning whether it opened. A window [close] was called for while it
  /// opened does not open.
  Future<bool> openVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  );

  /// Closes the open window.
  void close();

  /// Closes the open window and lets go of the video it shows.
  void dispose();

  /// Takes the view [viewId] out of the app. The caller first stops drawing
  /// it.
  void removeView(int viewId);
}
