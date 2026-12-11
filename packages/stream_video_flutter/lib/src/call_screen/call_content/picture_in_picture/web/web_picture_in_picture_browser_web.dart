import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;
import 'dart:ui';
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:stream_dart_webrtc/stream_dart_webrtc.dart'
    show MediaStreamTrackWeb;
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;
import 'package:web/web.dart' as web;

import 'picture_in_picture_browser.dart';
import 'video_window_placeholder.dart';

final _logger = taggedLogger(tag: 'SV:PictureInPictureWeb');

/// The property of a view's `initialData` that marks it as one this class
/// added for a picture-in-picture window.
const _viewMarker = 'streamVideoPictureInPicture';

/// The browser's picture-in-picture APIs: Document Picture-in-Picture, which
/// holds a Flutter view, and `<video>` picture-in-picture, which shows one
/// track.
@internal
final class WebPictureInPictureBrowser implements PictureInPictureBrowser {
  WebPictureInPictureBrowser({required this.flutterAppProperty});

  /// Only an app running in multi-view mode has one that can add views.
  @override
  String? flutterAppProperty;

  @override
  VoidCallback? onWindowClosed;

  JSObject? _documentWindow;
  int? _documentViewId;
  // The app [_documentViewId] was added to.
  JSObject? _documentApp;
  web.HTMLVideoElement? _video;
  JSFunction? _visibilityGuard;
  Size? _lastWindowSize;

  JSObject? get _documentPictureInPicture =>
      web.window.getProperty<JSObject?>('documentPictureInPicture'.toJS);

  // The property a missing app was last reported for, so it is said once
  // for the page.
  static String? _reportedMissingApp;

  JSObject? get _flutterApp {
    final property = flutterAppProperty;
    if (property == null) return null;
    final app = web.window.getProperty<JSAny?>(property.toJS);
    if (app != null && app.isA<JSObject>()) {
      final object = app as JSObject;
      if (object.has('addView')) return object;
    }
    if (_reportedMissingApp != property) {
      _reportedMissingApp = property;
      _logger.i(
        () =>
            'window.$property is not a multi-view FlutterApp, so the '
            'picture-in-picture window shows one video. See '
            'WebPictureInPictureConfiguration.flutterAppProperty.',
      );
    }
    return null;
  }

  @override
  bool get isDocumentWindowSupported =>
      _documentPictureInPicture != null && _flutterApp != null;

  @override
  bool get isVideoWindowSupported =>
      (web.document as JSObject).has('pictureInPictureEnabled') &&
      web.document.pictureInPictureEnabled;

  @override
  bool get isOpen =>
      _documentWindow != null || web.document.pictureInPictureElement != null;

  @override
  Size? get lastWindowSize => _lastWindowSize;

  @override
  bool setActionHandler(String action, VoidCallback? handler) {
    try {
      web.window.navigator.mediaSession.setActionHandler(
        action,
        handler == null ? null : ((JSAny? _) => handler()).toJS,
      );
      return true;
    } catch (e) {
      // Browsers throw for an action they do not know.
      _logger.v(() => '[setActionHandler] $action: $e');
      return false;
    }
  }

  // Logs a promise's rejection instead of leaving it uncaught.
  void _logRejection(JSPromise<JSAny?> promise, String what) {
    unawaited(
      promise.toDart.then(
        (_) {},
        onError: (Object e) => _logger.v(() => '[$what] $e'),
      ),
    );
  }

  bool? _microphoneOn;
  bool? _cameraOn;

  @override
  void setCallState({required bool microphoneOn, required bool cameraOn}) {
    // In Safari these calls mute and unmute capture themselves, rather than
    // reporting what the page did. Only Chromium's windows, which have
    // Document Picture-in-Picture, show the buttons they are for.
    if (_documentPictureInPicture == null) return;
    if (microphoneOn != _microphoneOn) {
      _microphoneOn = microphoneOn;
      _setActive('setMicrophoneActive', microphoneOn);
    }
    if (cameraOn != _cameraOn) {
      _cameraOn = cameraOn;
      _setActive('setCameraActive', cameraOn);
    }
  }

  // A browser may return a promise and refuse; the call only tells it what
  // the page already did, so a refusal changes nothing.
  void _setActive(String method, bool active) {
    final session = web.window.navigator.mediaSession as JSObject;
    if (!session.has(method)) return;
    try {
      final result = session.callMethod<JSAny?>(method.toJS, active.toJS);
      if (result != null && result.isA<JSPromise>()) {
        _logRejection(result as JSPromise, method);
      }
    } catch (e) {
      _logger.v(() => '[$method] $e');
    }
  }

  @override
  Future<int?> openDocumentWindow({
    required Size size,
    required Color background,
  }) async {
    final api = _documentPictureInPicture;
    final app = _flutterApp;
    if (api == null || app == null) return null;
    final closes = _closes;

    final options = JSObject()
      ..setProperty('width'.toJS, size.width.round().toJS)
      ..setProperty('height'.toJS, size.height.round().toJS);
    final JSObject pipWindow;
    try {
      pipWindow = await api
          .callMethod<JSPromise<JSObject>>('requestWindow'.toJS, options)
          .toDart;
    } catch (e) {
      _logger.w(() => '[openDocumentWindow] requestWindow failed: $e');
      return null;
    }
    if (closes != _closes) {
      _logger.d(() => '[openDocumentWindow] closed while it opened');
      pipWindow.callMethod('close'.toJS);
      return null;
    }

    final int viewId;
    try {
      final pipDocument = pipWindow.getProperty<web.Document>('document'.toJS);
      final cssBackground =
          'rgb(${(background.r * 255).round()}, '
          '${(background.g * 255).round()}, '
          '${(background.b * 255).round()})';
      pipDocument.body!.style
        ..margin = '0'
        ..overflow = 'hidden'
        ..background = cssBackground;
      final host = pipDocument.createElement('div') as web.HTMLElement;
      host.style
        ..width = '100vw'
        ..height = '100vh';
      pipDocument.body!.append(host);

      final viewOptions = JSObject()
        ..setProperty('hostElement'.toJS, host)
        ..setProperty(
          'initialData'.toJS,
          JSObject()..setProperty(_viewMarker.toJS, true.toJS),
        );
      viewId = app.callMethod<JSNumber>('addView'.toJS, viewOptions).toDartInt;
    } catch (e, stackTrace) {
      _logger.e(() => '[openDocumentWindow] failed: $e\n$stackTrace');
      pipWindow.callMethod('close'.toJS);
      return null;
    }

    _documentWindow = pipWindow;
    _documentViewId = viewId;
    _documentApp = app;
    _lastWindowSize = size;
    _keepVisible();

    pipWindow.callMethod(
      'addEventListener'.toJS,
      'resize'.toJS,
      ((web.Event _) {
        if (!identical(_documentWindow, pipWindow)) return;
        _lastWindowSize = Size(
          pipWindow.getProperty<JSNumber>('innerWidth'.toJS).toDartDouble,
          pipWindow.getProperty<JSNumber>('innerHeight'.toJS).toDartDouble,
        );
      }).toJS,
    );
    pipWindow.callMethod(
      'addEventListener'.toJS,
      'pagehide'.toJS,
      ((web.Event _) {
        // A window closed before may report it after the next one opened.
        if (identical(_documentWindow, pipWindow)) _onDocumentWindowClosed();
      }).toJS,
    );

    _logger.i(() => '[openDocumentWindow] view $viewId');
    return viewId;
  }

  void _onDocumentWindowClosed() {
    if (_documentWindow == null) return;
    _documentWindow = null;
    _stopKeepingVisible();
    _logger.i(() => '[onDocumentWindowClosed] view $_documentViewId');
    onWindowClosed?.call();
  }

  @override
  void removeView(int viewId) {
    final app = viewId == _documentViewId ? _documentApp : _flutterApp;
    if (app != null) {
      try {
        app.callMethod('removeView'.toJS, viewId.toJS);
      } catch (e) {
        _logger.w(() => '[removeView] failed: $e');
      }
    }
    if (_documentViewId == viewId) {
      _documentViewId = null;
      _documentApp = null;
    }
    _replayVisibility();
  }

  // Flutter turns a hidden tab into `AppLifecycleState.hidden` and stops
  // drawing frames, which would freeze the window. While it is open the call
  // is still on screen, so the tab's `visibilitychange` events are kept from
  // the engine, which listens on the document: this listener runs first, on
  // the window, in the capture phase.
  void _keepVisible() {
    if (_visibilityGuard != null) return;
    final guard = ((web.Event event) {
      if (_documentWindow != null) event.stopImmediatePropagation();
    }).toJS;
    _visibilityGuard = guard;
    web.window.addEventListener('visibilitychange', guard, true.toJS);
  }

  // Whether the engine missed the tab being hidden while the guard was up.
  bool _visibilityToReplay = false;

  void _stopKeepingVisible() {
    final guard = _visibilityGuard;
    if (guard == null) return;
    _visibilityGuard = null;
    web.window.removeEventListener('visibilitychange', guard, true.toJS);
    _visibilityToReplay = true;
  }

  // Tells the engine the tab is hidden, once the window's view is removed:
  // removing a view makes the engine report the app resumed.
  void _replayVisibility() {
    if (!_visibilityToReplay) return;
    _visibilityToReplay = false;
    if (web.document.visibilityState == 'hidden') {
      web.document.dispatchEvent(web.Event('visibilitychange'));
    }
  }

  /// Safari allows the window only while the user's tap is being handled,
  /// so it has to be asked for before anything is waited on, from a
  /// `<video>` that has already loaded. Browsers with Document
  /// Picture-in-Picture keep the tap for long enough.
  @override
  bool get preparesVideoWindow =>
      _documentPictureInPicture == null && isVideoWindowSupported;

  @override
  void prepareVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) {
    _video ??= _createVideo();
    _setVideoSource(track, placeholder);
  }

  static const _loadTimeout = Duration(seconds: 3);

  @override
  Future<bool> loadVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) async {
    if (track == null && placeholder == null) return false;
    final video = _video ??= _createVideo();
    _setVideoSource(track, placeholder);
    if (video.readyState >= web.HTMLMediaElement.HAVE_METADATA) return true;
    try {
      await video.onLoadedMetadata.first.timeout(_loadTimeout);
      return true;
    } on TimeoutException {
      _logger.w(() => '[loadVideoWindow] the video did not load');
      return false;
    }
  }

  @override
  Future<bool> openVideoWindow(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) async {
    if (track == null && placeholder == null) return false;
    final video = _video ??= _createVideo();
    final closes = _closes;
    try {
      if (video.readyState >= web.HTMLMediaElement.HAVE_METADATA) {
        // Asked for before anything is awaited, from what the video already
        // shows: Safari allows the window only while the user's tap is being
        // handled, and Chromium a window it asks for itself only while its
        // request is. A new source would have to load first, so it is swapped
        // in once the window is open.
        final request = video.requestPictureInPicture();
        unawaited(
          video.play().toDart.then(
            (_) {},
            onError: (Object e) => _logger.w(
              () =>
                  '[openVideoWindow] play failed, the window may not '
                  'update: $e',
            ),
          ),
        );
        await request.toDart;
        if (closes == _closes) _setVideoSource(track, placeholder);
      } else {
        // Nothing is loaded yet. A tap lasts long enough to load the source
        // first, except in Safari, which is asked anyway and may refuse.
        _setVideoSource(track, placeholder);
        await video.onLoadedMetadata.first.timeout(_loadTimeout);
        await video.play().toDart;
        await video.requestPictureInPicture().toDart;
      }
    } catch (e, stackTrace) {
      _logger.w(
        () =>
            '[openVideoWindow] failed: $e (readyState: ${video.readyState}, '
            'paused: ${video.paused}, '
            'hasSource: ${video.srcObject != null})\n$stackTrace',
      );
      if (!preparesVideoWindow) _setVideoSource(null, null);
      return false;
    }
    if (closes != _closes) {
      _logger.d(() => '[openVideoWindow] closed while it opened');
      _exitVideoWindow(video);
      return false;
    }
    _videoWindowOpen = true;
    return true;
  }

  bool _videoWindowOpen = false;

  void _onVideoWindowClosed() {
    _exitingVideoWindow = false;
    if (!_videoWindowOpen) return;
    _videoWindowOpen = false;
    // Only Safari needs the video loaded before the next window.
    if (!preparesVideoWindow) _setVideoSource(null, null);
    onWindowClosed?.call();
  }

  // Kept in the page, out of sight: a `<video>` the page does not show can
  // still go into picture-in-picture, and one in the page keeps playing
  // while it is there.
  web.HTMLVideoElement _createVideo() {
    final video = web.HTMLVideoElement()
      ..autoplay = true
      ..muted = true
      ..playsInline = true;
    video.style
      ..position = 'fixed'
      ..right = '0'
      ..bottom = '0'
      ..width = '1px'
      ..height = '1px'
      ..opacity = '0'
      ..pointerEvents = 'none';
    video.addEventListener(
      'leavepictureinpicture',
      ((web.Event _) => _onVideoWindowClosed()).toJS,
    );
    // Safari also reports the window closing through its own event.
    video.addEventListener(
      'webkitpresentationmodechanged',
      ((web.Event _) {
        final mode = (video as JSObject).getProperty<JSAny?>(
          'webkitPresentationMode'.toJS,
        );
        if (mode.dartify() == 'inline') _onVideoWindowClosed();
      }).toJS,
    );
    web.document.body!.append(video);
    return video;
  }

  // What the video shows: a track's id, or the placeholder it draws.
  Object? _videoSource;
  web.HTMLCanvasElement? _placeholderCanvas;
  web.MediaStream? _placeholderStream;
  Timer? _placeholderRedraw;

  void _setVideoSource(
    rtc.MediaStreamTrack? track,
    VideoWindowPlaceholder? placeholder,
  ) {
    final video = _video;
    if (video == null) return;
    final jsTrack = track is MediaStreamTrackWeb ? track.jsTrack : null;

    if (jsTrack != null) {
      _stopPlaceholder();
      if (_videoSource == jsTrack.id) return;
      _videoSource = jsTrack.id;
      video.srcObject = web.MediaStream([jsTrack].toJS);
      return;
    }

    if (placeholder != null) {
      if (_videoSource == placeholder) return;
      final switching = _videoSource is! VideoWindowPlaceholder;
      _videoSource = placeholder;
      _drawPlaceholder(placeholder);
      if (switching) video.srcObject = _placeholderStream;
      return;
    }

    _stopPlaceholder();
    _videoSource = null;
    video.srcObject = null;
  }

  static const _placeholderWidth = 640;
  static const _placeholderHeight = 360;

  void _drawPlaceholder(VideoWindowPlaceholder placeholder) {
    final canvas = _placeholderCanvas ??= web.HTMLCanvasElement()
      ..width = _placeholderWidth
      ..height = _placeholderHeight;
    _placeholderStream ??= canvas.captureStream();

    void draw() {
      final context = canvas.getContext('2d')! as web.CanvasRenderingContext2D;
      const width = _placeholderWidth;
      const height = _placeholderHeight;
      context
        ..fillStyle = _css(placeholder.background).toJS
        ..fillRect(0, 0, width, height)
        ..fillStyle = _css(placeholder.avatarBackground).toJS
        ..beginPath()
        ..arc(width / 2, height / 2 - 24, 72, 0, 2 * math.pi)
        ..fill()
        ..textAlign = 'center'
        ..textBaseline = 'middle'
        ..fillStyle = _css(placeholder.avatarForeground).toJS
        ..font = '600 52px system-ui, sans-serif'
        ..fillText(placeholder.initials, width / 2, height / 2 - 24)
        ..fillStyle = _css(placeholder.textColor).toJS
        ..font = '500 28px system-ui, sans-serif'
        ..fillText(placeholder.name, width / 2, height / 2 + 84, width - 48);
    }

    draw();
    // A canvas stream only has a frame when the canvas is drawn on, and the
    // window needs a steady supply to keep showing it.
    _placeholderRedraw?.cancel();
    _placeholderRedraw = Timer.periodic(
      const Duration(seconds: 1),
      (_) => draw(),
    );
  }

  void _stopPlaceholder() {
    _placeholderRedraw?.cancel();
    _placeholderRedraw = null;
  }

  static String _css(Color color) =>
      'rgba(${(color.r * 255).round()}, ${(color.g * 255).round()}, '
      '${(color.b * 255).round()}, ${color.a})';

  // Whether the video window was asked to close and has not yet.
  bool _exitingVideoWindow = false;

  // How often [close] was called, which tells a window that is opening that
  // it is no longer wanted.
  int _closes = 0;

  @override
  void close() {
    _closes++;
    final pipWindow = _documentWindow;
    if (pipWindow != null) {
      // Handled here rather than in its `pagehide` handler, which then finds
      // nothing left to do.
      pipWindow.callMethod('close'.toJS);
      _onDocumentWindowClosed();
    }
    final video = _video;
    if (video != null && web.document.pictureInPictureElement == video) {
      _exitVideoWindow(video);
    } else {
      // Already gone without the browser saying so.
      _onVideoWindowClosed();
    }
  }

  void _exitVideoWindow(web.HTMLVideoElement video) {
    if (web.document.pictureInPictureElement != video) return;
    if (_exitingVideoWindow) return;
    _exitingVideoWindow = true;
    unawaited(
      web.document.exitPictureInPicture().toDart.then(
        (_) {},
        onError: (Object e) {
          _exitingVideoWindow = false;
          _logger.w(() => '[close] exitPictureInPicture failed: $e');
        },
      ),
    );
  }

  @override
  void dispose() {
    close();
    _stopPlaceholder();
    _placeholderStream?.getTracks().toDart.forEach((track) => track.stop());
    _placeholderStream = null;
    _placeholderCanvas = null;
    final video = _video;
    if (video != null) {
      video
        ..srcObject = null
        ..remove();
      _video = null;
      _videoSource = null;
    }
  }

  static bool isPictureInPictureView(int viewId) {
    try {
      final data = ui_web.views.getInitialData(viewId);
      if (data == null || !data.isA<JSObject>()) return false;
      final marker = (data as JSObject).getProperty<JSAny?>(_viewMarker.toJS);
      return marker.dartify() == true;
    } catch (e) {
      _logger.v(() => '[isPictureInPictureView] $viewId: $e');
      return false;
    }
  }
}
