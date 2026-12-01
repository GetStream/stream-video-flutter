import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui';
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:stream_dart_webrtc/stream_dart_webrtc.dart'
    show MediaStreamTrackWeb;
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;
import 'package:web/web.dart' as web;

final _logger = taggedLogger(tag: 'SV:PictureInPictureWeb');

/// The property of a view's `initialData` that marks it as one this class
/// added for a picture-in-picture window.
const _viewMarker = 'streamVideoPictureInPicture';

/// The browser's picture-in-picture APIs: Document Picture-in-Picture, which
/// holds a Flutter view, and `<video>` picture-in-picture, which shows one
/// track.
@internal
class WebPictureInPictureBrowser {
  WebPictureInPictureBrowser({required this.flutterAppProperty});

  /// The global the app's `flutter_bootstrap.js` keeps its `FlutterApp` in.
  ///
  /// Only an app running in multi-view mode has one that can add views.
  final String? flutterAppProperty;

  /// Called when the window closes, whoever closed it.
  VoidCallback? onWindowClosed;

  JSObject? _documentWindow;
  int? _documentViewId;
  web.HTMLVideoElement? _video;
  JSFunction? _visibilityGuard;
  Size? _lastWindowSize;

  JSObject? get _documentPictureInPicture =>
      web.window.getProperty<JSObject?>('documentPictureInPicture'.toJS);

  JSObject? get _flutterApp {
    final property = flutterAppProperty;
    if (property == null) return null;
    final app = web.window.getProperty<JSAny?>(property.toJS);
    if (app == null || !app.isA<JSObject>()) return null;
    final object = app as JSObject;
    return object.has('addView') ? object : null;
  }

  bool get isDocumentWindowSupported =>
      _documentPictureInPicture != null && _flutterApp != null;

  bool get isVideoWindowSupported => web.document.pictureInPictureEnabled;

  bool get isOpen =>
      _documentWindow != null || web.document.pictureInPictureElement != null;

  Size? get lastWindowSize => _lastWindowSize;

  bool setActionHandler(String action, VoidCallback? handler) {
    try {
      web.window.navigator.mediaSession.setActionHandler(
        action,
        handler == null ? null : ((JSAny? _) => handler()).toJS,
      );
      return true;
    } catch (_) {
      // Browsers throw for an action they do not know.
      return false;
    }
  }

  void setCallState({required bool microphoneOn, required bool cameraOn}) {
    final session = web.window.navigator.mediaSession as JSObject;
    try {
      if (session.has('setMicrophoneActive')) {
        session.callMethod('setMicrophoneActive'.toJS, microphoneOn.toJS);
      }
      if (session.has('setCameraActive')) {
        session.callMethod('setCameraActive'.toJS, cameraOn.toJS);
      }
    } catch (e) {
      _logger.w(() => '[setCallState] failed: $e');
    }
  }

  Future<int?> openDocumentWindow({
    required Size size,
    required Color background,
  }) async {
    final api = _documentPictureInPicture;
    final app = _flutterApp;
    if (api == null || app == null) return null;

    final options = JSObject()
      ..setProperty('width'.toJS, size.width.round().toJS)
      ..setProperty('height'.toJS, size.height.round().toJS);
    final pipWindow = await api
        .callMethod<JSPromise<JSObject>>('requestWindow'.toJS, options)
        .toDart;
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
    final int viewId;
    try {
      viewId = app.callMethod<JSNumber>('addView'.toJS, viewOptions).toDartInt;
    } catch (e) {
      _logger.e(() => '[openDocumentWindow] addView failed: $e');
      pipWindow.callMethod('close'.toJS);
      return null;
    }

    _documentWindow = pipWindow;
    _documentViewId = viewId;
    _lastWindowSize = size;
    _keepVisible();

    pipWindow.callMethod(
      'addEventListener'.toJS,
      'resize'.toJS,
      ((web.Event _) {
        _lastWindowSize = Size(
          pipWindow.getProperty<JSNumber>('innerWidth'.toJS).toDartDouble,
          pipWindow.getProperty<JSNumber>('innerHeight'.toJS).toDartDouble,
        );
      }).toJS,
    );
    pipWindow.callMethod(
      'addEventListener'.toJS,
      'pagehide'.toJS,
      ((web.Event _) => _onDocumentWindowClosed()).toJS,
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

  void removeView(int viewId) {
    final app = _flutterApp;
    if (app == null) return;
    try {
      app.callMethod('removeView'.toJS, viewId.toJS);
    } catch (e) {
      _logger.w(() => '[removeView] failed: $e');
    }
    if (_documentViewId == viewId) _documentViewId = null;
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

  void _stopKeepingVisible() {
    final guard = _visibilityGuard;
    if (guard == null) return;
    _visibilityGuard = null;
    web.window.removeEventListener('visibilitychange', guard, true.toJS);
    // The engine missed the tab being hidden; tell it now.
    if (web.document.visibilityState == 'hidden') {
      web.document.dispatchEvent(web.Event('visibilitychange'));
    }
  }

  Future<bool> openVideoWindow(rtc.MediaStreamTrack track) async {
    final video = _video ??= _createVideo();
    setVideoTrack(track);
    try {
      if (video.readyState < web.HTMLMediaElement.HAVE_METADATA) {
        await video.onLoadedMetadata.first.timeout(const Duration(seconds: 3));
      }
      await video.play().toDart;
      await video.requestPictureInPicture().toDart;
      return true;
    } catch (e) {
      _logger.w(() => '[openVideoWindow] failed: $e');
      return false;
    }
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
      ((web.Event _) => onWindowClosed?.call()).toJS,
    );
    web.document.body!.append(video);
    return video;
  }

  String? _videoTrackId;

  void setVideoTrack(rtc.MediaStreamTrack? track) {
    final video = _video;
    if (video == null) return;
    final jsTrack = track is MediaStreamTrackWeb ? track.jsTrack : null;
    if (jsTrack?.id == _videoTrackId) return;
    _videoTrackId = jsTrack?.id;
    video.srcObject = jsTrack == null ? null : web.MediaStream([jsTrack].toJS);
  }

  void close() {
    final pipWindow = _documentWindow;
    if (pipWindow != null) {
      // Handled here rather than in its `pagehide` handler, which then finds
      // nothing left to do.
      pipWindow.callMethod('close'.toJS);
      _onDocumentWindowClosed();
    }
    final video = _video;
    if (video != null) {
      if (web.document.pictureInPictureElement == video) {
        unawaited(web.document.exitPictureInPicture().toDart);
      }
      video
        ..srcObject = null
        ..remove();
      _video = null;
      _videoTrackId = null;
    }
  }

  static bool isPictureInPictureView(int viewId) {
    try {
      final data = ui_web.views.getInitialData(viewId);
      if (data == null || !data.isA<JSObject>()) return false;
      final marker = (data as JSObject).getProperty<JSAny?>(_viewMarker.toJS);
      return marker.dartify() == true;
    } catch (_) {
      return false;
    }
  }
}
