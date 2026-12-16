import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';
import 'package:web/web.dart' as web;

import '../redact_urls.dart';
import '../stream_hls_player.dart';
import 'hls_js.dart';

const _hlsMimeType = 'application/vnd.apple.mpegurl';

/// The hls.js build this package ships.
const _hlsJsAsset = 'packages/stream_video_hls/web_files/hls.min.js';

/// The worker hls.js transmuxes segments in, of the same version.
const _hlsJsWorkerAsset = 'packages/stream_video_hls/web_files/hls.worker.js';

/// Whether this browser can play HLS: through Media Source Extensions, which
/// hls.js needs, or natively.
@internal
bool get isWebHlsSupported {
  final window = web.window as JSObject;
  if (window.has('MediaSource') || window.has('ManagedMediaSource')) {
    return true;
  }
  return web.HTMLVideoElement().canPlayType(_hlsMimeType).isNotEmpty;
}

/// Creates the web player for [playlistUrl].
@internal
StreamHlsPlayer createWebHlsPlayer(String playlistUrl) =>
    WebHlsPlayer(playlistUrl);

/// Downloads hls.js where the browser plays HLS through it. A failure is
/// logged, and the player tries the download again when it starts.
@internal
Future<void> preloadWebHls() async {
  if (!WebHlsPlayer._hasMediaSource) return;
  try {
    await _loadBundledHlsJs();
  } catch (error, stackTrace) {
    taggedLogger(
      tag: 'SV:WebHlsPlayer',
    ).w(() => '[preload] hls.js did not load: $error\n$stackTrace');
  }
}

Future<HlsJsClass> _loadBundledHlsJs() =>
    loadHlsJs(ui_web.assetManager.getAssetUrl(_hlsJsAsset));

/// The URL of the hls.js worker, resolved against the page.
String get _hlsJsWorkerUrl => web
    .URL(
      ui_web.assetManager.getAssetUrl(_hlsJsWorkerAsset),
      web.document.baseURI,
    )
    .href;

/// The name of [error] when it is a `DOMException`.
String? _domExceptionName(Object error) {
  if (error is! JSObject || !error.isA<web.DOMException>()) return null;
  return (error as web.DOMException).name;
}

const _videoStates = {
  'playing': HlsPlaybackState.playing,
  'waiting': HlsPlaybackState.buffering,
  'seeking': HlsPlaybackState.seeking,
  'pause': HlsPlaybackState.paused,
  'ended': HlsPlaybackState.ended,
};

const _haveFutureData = 3;

// ignore: subtype_of_sealed_class
/// Plays an HLS playlist in a hidden `<video>`, with hls.js where the
/// browser supports Media Source Extensions and natively otherwise, and
/// copies its frames into images Flutter paints.
///
/// While picture in picture is requested, the browser can move that
/// `<video>` to a picture-in-picture window: Chromium asks for one through
/// the page's media session when the user switches tabs.
@internal
base class WebHlsPlayer extends StreamHlsPlayer
    implements HlsPictureInPictureControl {
  WebHlsPlayer(
    this.playlistUrl, {
    @visibleForTesting Future<HlsJsClass> Function()? loadHlsJs,
  }) : _loadHlsJs = loadHlsJs ?? _loadBundledHlsJs;

  final String playlistUrl;
  final Future<HlsJsClass> Function() _loadHlsJs;
  final _logger = taggedLogger(tag: 'SV:WebHlsPlayer');
  final _events = StreamController<HlsPlayerEvent>.broadcast();
  final _frame = ValueNotifier<ui.Image?>(null);
  final _videoSize = ValueNotifier<Size?>(null);

  @override
  ValueListenable<Size?> get videoSize => _videoSize;
  final _listeners = <(String, JSFunction)>[];

  web.HTMLVideoElement? _video;
  HlsJs? _hls;
  HlsPlaybackState? _state;
  _Lifecycle _lifecycle = _Lifecycle.created;
  bool _hasPlayed = false;
  bool _hasRecoveredMedia = false;

  /// Whether playback should run: false after [pause] until [resume], so a
  /// pause made before the playlist loaded holds.
  bool _playWanted = true;
  bool _muted = false;
  String? _audioOutput;
  String? _lastRecoverableError;
  int? _frameCallbackId;
  num? _lastFrameTime;
  bool _sentFirstFrame = false;
  int _loadedBytes = 0;
  double _loadedSeconds = 0;
  int _frameCopyFailures = 0;

  // The mounted views of [buildVideo]. Frames are copied only while there is
  // one to show them.
  int _views = 0;

  /// The requests made with [addPictureInPictureRequest] and not withdrawn.
  int _pictureInPictureRequests = 0;

  /// The players with picture in picture requested, the latest last. The
  /// page's media session has one handler, the latest player's; when that
  /// player releases it, the one before takes it over.
  static final _pictureInPicturePlayers = <WebHlsPlayer>[];

  /// Frame copies that may fail in a row before playback fails.
  static const _maxFrameCopyFailures = 10;

  @override
  Stream<HlsPlayerEvent> get events => _events.stream;

  @override
  Future<void> start() async {
    if (_lifecycle != _Lifecycle.created) return;
    _lifecycle = _Lifecycle.started;
    _setState(HlsPlaybackState.loading);
    try {
      await _start();
    } catch (error, stackTrace) {
      _logger.e(() => '[start] starting playback failed: $error\n$stackTrace');
      _fail('startFailed', HlsPlaybackErrorReason.other, '$error');
    }
  }

  Future<void> _start() async {
    final video = _createVideo();
    _video = video;
    for (final type in [..._videoStates.keys, 'seeked']) {
      _listen(video, type, _onVideoEvent);
    }
    _requestFrame(video);

    HlsJsClass? hlsJs;
    Object? loadError;
    if (_hasMediaSource) {
      try {
        hlsJs = await _loadHlsJs();
      } catch (error, stackTrace) {
        loadError = error;
        _logger.e(() => '[start] hls.js did not load: $error\n$stackTrace');
      }
    }
    if (_disposed) return;

    if (hlsJs != null && hlsJs.isSupported()) {
      _startHlsJs(hlsJs, video);
    } else if (video.canPlayType(_hlsMimeType).isNotEmpty) {
      // Native playback; the frames are copied, so the playlist and segments
      // need CORS headers.
      _listen(video, 'error', (_) => _onNativeError());
      video
        ..crossOrigin = 'anonymous'
        ..src = playlistUrl;
      _play();
    } else if (loadError != null) {
      _fail('hlsJsLoadFailed', HlsPlaybackErrorReason.other, '$loadError');
    } else {
      _fail('hlsNotSupported', HlsPlaybackErrorReason.source);
    }
  }

  static bool get _hasMediaSource {
    final window = web.window as JSObject;
    return window.has('MediaSource') || window.has('ManagedMediaSource');
  }

  /// Runs [body], turning an exception into a playback failure, so an error
  /// in a JS callback is not lost.
  void _guarded(void Function() body) {
    try {
      body();
    } catch (error, stackTrace) {
      _logger.e(() => '[callback] failed: $error\n$stackTrace');
      _fail('callbackFailed', HlsPlaybackErrorReason.other, '$error');
    }
  }

  web.HTMLVideoElement _createVideo() {
    final video = web.HTMLVideoElement()
      ..playsInline = true
      ..muted = _muted
      ..autoplay = false
      // Chrome's media controls offer a window for any video that allows it.
      ..disablePictureInPicture = _pictureInPictureRequests == 0;
    video.style
      ..position = 'fixed'
      ..width = '1px'
      ..height = '1px'
      ..opacity = '0'
      ..pointerEvents = 'none'
      ..left = '0'
      ..top = '0';
    web.document.body!.append(video);
    if (_audioOutput case final deviceId?) {
      unawaited(
        _setSinkId(video, deviceId).catchError(
          (Object e, StackTrace stk) =>
              _logger.w(() => '[audioOutput] setSinkId failed: $e\n$stk'),
        ),
      );
    }
    return video;
  }

  void _startHlsJs(HlsJsClass hlsJs, web.HTMLVideoElement video) {
    final hls = hlsJs.create(hlsJsConfig(workerPath: _hlsJsWorkerUrl));
    _hls = hls;
    hls
      ..on(
        HlsJsEvents.manifestParsed,
        ((JSAny? _, JSAny? _) {
          _guarded(_play);
        }).toJS,
      )
      ..on(
        HlsJsEvents.fragBuffered,
        ((JSAny? _, JSObject data) {
          _guarded(() => _onFragBuffered(data));
        }).toJS,
      )
      ..on(
        HlsJsEvents.error,
        ((JSAny? _, JSObject data) {
          _guarded(() => _onHlsError(hls, data));
        }).toJS,
      )
      ..loadSource(playlistUrl)
      ..attachMedia(video);
  }

  void _onFragBuffered(JSObject data) {
    if ((data['id'] as JSString?)?.toDart != 'main') return;
    final stats = data['stats'] as JSObject?;
    final segment = (data['part'] ?? data['frag']) as JSObject?;
    final loaded = (stats?['loaded'] as JSNumber?)?.toDartDouble ?? 0;
    final seconds = (segment?['duration'] as JSNumber?)?.toDartDouble ?? 0;
    if (loaded <= 0 || seconds <= 0) return;
    _loadedBytes += loaded.round();
    _loadedSeconds += seconds;
  }

  void _onHlsError(HlsJs hls, JSObject data) {
    if (_stopped) return;
    final type = (data['type'] as JSString?)?.toDart;
    final details = (data['details'] as JSString?)?.toDart ?? 'unknown';
    final fatal = (data['fatal'] as JSBoolean?)?.toDart ?? false;
    final status =
        ((data['response'] as JSObject?)?['code'] as JSNumber?)?.toDartInt;

    if (_isPermanentLoadError(type, details, status)) {
      hls.stopLoad();
      _fail('$details $status', HlsPlaybackErrorReason.source);
      return;
    }
    if (!fatal) {
      _onRecoverableHlsError(type, details, status, data['error']);
      return;
    }
    if (type == 'mediaError' && !_hasRecoveredMedia) {
      _hasRecoveredMedia = true;
      _reportRecoverable(details);
      hls.recoverMediaError();
      // Recovering detaches the media, which pauses it.
      _play();
      return;
    }
    _fail(details, _fatalHlsErrorReason(type));
  }

  /// Reports an error hls.js recovers from on its own. Errors of other types
  /// are left out.
  void _onRecoverableHlsError(
    String? type,
    String details,
    int? status,
    JSAny? error,
  ) {
    switch (type) {
      case 'networkError':
        _reportRecoverable(
          status != null && status >= 400 ? '$details $status' : details,
        );
      case 'otherError':
        // Such as an exception hls.js caught in one of its listeners.
        _logger.w(() => '[hls] $details: $error');
        _reportRecoverable(details);
    }
  }

  void _onNativeError() {
    final error = _video?.error;
    final code = error?.code ?? 0;
    // MEDIA_ERR_NETWORK, MEDIA_ERR_DECODE, MEDIA_ERR_SRC_NOT_SUPPORTED.
    final reason = switch (code) {
      2 => HlsPlaybackErrorReason.network,
      3 => HlsPlaybackErrorReason.decoder,
      4 => HlsPlaybackErrorReason.source,
      _ => HlsPlaybackErrorReason.other,
    };
    _fail('mediaError $code', reason, error?.message);
  }

  void _play() {
    final video = _video;
    if (video == null || _stopped) return;
    if (!_playWanted) {
      // Paused before the playlist loaded: the video never played, so it
      // reports no pause of its own.
      if (!_hasPlayed) _setState(HlsPlaybackState.paused);
      return;
    }
    video.play().toDart.catchError((Object error) {
      if (_stopped) return null;
      final name = _domExceptionName(error) ?? '$error';
      if (name == 'AbortError' || name == 'NotSupportedError') return null;
      if (name == 'NotAllowedError') {
        _setState(HlsPlaybackState.paused);
        _add(const HlsPlayerAutoplayBlocked());
        return null;
      }
      _fail(name, HlsPlaybackErrorReason.other);
      return null;
    });
  }

  void _onVideoEvent(web.Event event) {
    final video = _video;
    if (video == null || _stopped) return;
    if (event.type == 'seeked') {
      _onSeeked(video);
      return;
    }
    final state = _stateForVideoEvent(event.type, paused: video.paused);
    if (state != null) _setState(state);
  }

  /// A finished seek resumes the state the video is in.
  void _onSeeked(web.HTMLVideoElement video) {
    if (video.paused) {
      if (_hasPlayed) _setState(HlsPlaybackState.paused);
    } else if (video.readyState >= _haveFutureData) {
      _setState(HlsPlaybackState.playing);
    }
  }

  /// The state a video event of [type] moves the player to, or null when it
  /// changes nothing.
  HlsPlaybackState? _stateForVideoEvent(String type, {required bool paused}) {
    if (type == 'playing' && paused) return null;
    final state = _videoStates[type];
    if (state == null) return null;
    // A seek buffers on its own; it ends with `seeked`.
    if (state == HlsPlaybackState.buffering &&
        _state == HlsPlaybackState.seeking) {
      return null;
    }
    final isWaiting =
        state == HlsPlaybackState.buffering ||
        state == HlsPlaybackState.seeking;
    if (_hasPlayed || !isWaiting) return state;
    // Before it played, waiting is still loading, unless paused.
    if (_state == HlsPlaybackState.paused && paused) return null;
    return HlsPlaybackState.loading;
  }

  void _setState(HlsPlaybackState state) {
    if (state == _state) return;
    _state = state;
    if (state == HlsPlaybackState.playing) {
      _hasPlayed = true;
      // A later decoder error gets its own recovery.
      _hasRecoveredMedia = false;
      _lastRecoverableError = null;
    }
    _add(HlsPlayerStateChanged(state));
  }

  void _reportRecoverable(String code) {
    if (code == _lastRecoverableError) return;
    _lastRecoverableError = code;
    _add(HlsPlayerRecoverableError(code));
  }

  void _fail(String code, HlsPlaybackErrorReason reason, [String? message]) {
    if (_stopped) return;
    _lifecycle = _Lifecycle.failed;
    _hls?.stopLoad();
    _add(
      HlsPlayerFailed(
        HlsPlaybackError(
          reason: reason,
          code: code,
          message: message == null ? null : redactUrls(message),
        ),
      ),
    );
  }

  bool get _stopped =>
      _lifecycle == _Lifecycle.failed || _lifecycle == _Lifecycle.disposed;

  bool get _disposed => _lifecycle == _Lifecycle.disposed;

  void _add(HlsPlayerEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  @override
  Future<void> pause() async {
    _playWanted = false;
    _video?.pause();
  }

  /// Resumes at the live edge. From a user gesture, it also plays a stream
  /// the browser's autoplay policy blocked.
  @override
  Future<void> resume() async {
    _playWanted = true;
    final video = _video;
    if (video == null || _stopped) return;
    final seekable = video.seekable;
    final live =
        _hls?.liveSyncPosition?.toDartDouble ??
        (seekable.length > 0 ? seekable.end(seekable.length - 1) : null);
    if (live != null && live > video.currentTime) video.currentTime = live;
    _play();
  }

  @override
  Future<void> setMuted(bool muted) async {
    _muted = muted;
    _video?.muted = muted;
  }

  /// Plays the audio on [deviceId], or the default output when null.
  /// Before the video exists, the output is kept for it. Throws, keeping the
  /// previous output, when the browser refuses it.
  @override
  Future<void> setAudioOutput(String? deviceId) async {
    final video = _video;
    if (video == null) {
      if (!_canSetSinkId) throw _sinkIdUnsupported();
      _audioOutput = deviceId;
      return;
    }
    await _setSinkId(video, deviceId ?? '');
    _audioOutput = deviceId;
  }

  static bool get _canSetSinkId {
    final mediaElement = web.window['HTMLMediaElement'] as JSObject?;
    final prototype = mediaElement?['prototype'] as JSObject?;
    return prototype?.has('setSinkId') ?? false;
  }

  static UnsupportedError _sinkIdUnsupported() =>
      UnsupportedError('This browser cannot choose the audio output.');

  /// Plays the audio on [deviceId]. Throws when the browser refuses it.
  Future<void> _setSinkId(web.HTMLVideoElement video, String deviceId) async {
    if (!(video as JSObject).has('setSinkId')) throw _sinkIdUnsupported();
    await video.setSinkId(deviceId).toDart;
  }

  @override
  Future<HlsPlayerMetrics> metrics() async {
    final video = _video;
    if (video == null) return const HlsPlayerMetrics();
    final quality = (video as JSObject).has('getVideoPlaybackQuality')
        ? video.getVideoPlaybackQuality()
        : null;
    final playingDate = _hls?.playingDate;
    final playingDateMs = playingDate
        ?.callMethod<JSNumber>('getTime'.toJS)
        .toDartDouble;
    return HlsPlayerMetrics(
      width: video.videoWidth,
      height: video.videoHeight,
      droppedFrames: quality?.droppedVideoFrames ?? 0,
      bufferLengthMs: _bufferLengthMs(video),
      playedBits: _loadedBytes * 8,
      playedDurationMs: (_loadedSeconds * 1000).round(),
      liveEdgeOffsetMs: _liveEdgeOffsetMs(video),
      programDateTime: playingDateMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(playingDateMs.round()),
    );
  }

  static int _bufferLengthMs(web.HTMLVideoElement video) {
    final buffered = video.buffered;
    final time = video.currentTime;
    for (var i = 0; i < buffered.length; i++) {
      if (buffered.start(i) <= time && time <= buffered.end(i)) {
        return ((buffered.end(i) - time) * 1000).round();
      }
    }
    return 0;
  }

  static int? _liveEdgeOffsetMs(web.HTMLVideoElement video) {
    final seekable = video.seekable;
    if (seekable.length == 0) return null;
    final edge = seekable.end(seekable.length - 1);
    final offset = ((edge - video.currentTime) * 1000).round();
    return offset < 0 ? 0 : offset;
  }

  // Frames.

  void _requestFrame(web.HTMLVideoElement video) {
    if (_disposed) return;
    if ((video as JSObject).has('requestVideoFrameCallback')) {
      _frameCallbackId = video
          .callMethod<JSNumber>(
            'requestVideoFrameCallback'.toJS,
            ((JSAny? _, JSAny? _) {
              _onFrame(video);
            }).toJS,
          )
          .toDartInt;
    } else {
      _frameCallbackId = web.window.requestAnimationFrame(
        ((JSNumber _) {
          _onFrame(video);
        }).toJS,
      );
    }
  }

  void _cancelFrame(web.HTMLVideoElement video) {
    final id = _frameCallbackId;
    if (id == null) return;
    if ((video as JSObject).has('cancelVideoFrameCallback')) {
      video.callMethod<JSAny?>('cancelVideoFrameCallback'.toJS, id.toJS);
    } else {
      web.window.cancelAnimationFrame(id);
    }
  }

  void _onFrame(web.HTMLVideoElement video) {
    if (_stopped) return;
    if (video.readyState < 2 || video.currentTime == _lastFrameTime) {
      _requestFrame(video);
      return;
    }
    // Without a view nothing is copied, and the next view copies the frame
    // it is shown with.
    if (_views == 0) {
      _reportFirstFrame();
      _requestFrame(video);
      return;
    }
    _lastFrameTime = video.currentTime;
    unawaited(_capture(video).whenComplete(() => _requestFrame(video)));
  }

  // The first view copies the current frame itself: a paused video presents
  // no new frame to copy.
  void _addView() {
    _views++;
    final video = _video;
    if (_views != 1 || video == null || _stopped || video.readyState < 2) {
      return;
    }
    _lastFrameTime = video.currentTime;
    unawaited(_capture(video));
  }

  void _reportFirstFrame() {
    if (_sentFirstFrame) return;
    _sentFirstFrame = true;
    _add(const HlsPlayerFirstFrame());
  }

  Future<void> _capture(web.HTMLVideoElement video) async {
    final width = video.videoWidth;
    final height = video.videoHeight;
    if (width == 0 || height == 0) return;
    try {
      final image = await ui_web.createImageFromTextureSource(
        video,
        width: width,
        height: height,
        transferOwnership: true,
      );
      if (_disposed) {
        image.dispose();
        return;
      }
      _frameCopyFailures = 0;
      final size = Size(width.toDouble(), height.toDouble());
      if (_videoSize.value != size) _videoSize.value = size;
      final previous = _frame.value;
      _frame.value = image;
      previous?.dispose();
      _reportFirstFrame();
    } catch (error, stackTrace) {
      _lastFrameTime = null;
      // Not enough data yet.
      if (_domExceptionName(error) == 'InvalidStateError') return;
      // Playback fails once copies keep failing in a row.
      _logger.w(
        () => '[capture] copying a frame failed: $error\n$stackTrace',
      );
      if (++_frameCopyFailures >= _maxFrameCopyFailures) {
        _fail('frameCopyFailed', HlsPlaybackErrorReason.other, '$error');
      }
    }
  }

  // Picture in picture.

  static bool get _isPictureInPictureSupported =>
      (web.document as JSObject).has('pictureInPictureEnabled') &&
      web.document.pictureInPictureEnabled;

  /// Lets Chromium open a picture-in-picture window with the video when the
  /// user switches tabs, and the browser's media controls open one. Without a
  /// request, the video allows no window. Throws in browsers without picture
  /// in picture, or whose media session cannot ask for it.
  @override
  Future<void> addPictureInPictureRequest() async {
    if (_disposed) throw StateError('The player is disposed.');
    if (_pictureInPictureRequests == 0) {
      if (!_isPictureInPictureSupported) {
        throw UnsupportedError('This browser has no picture in picture.');
      }
      _setEnterPictureInPictureHandler(_onEnterPictureInPicture);
      _pictureInPicturePlayers.add(this);
      _video?.disablePictureInPicture = false;
    }
    _pictureInPictureRequests++;
  }

  /// Withdraws a request; with the last one, the window closes and the
  /// browser no longer opens one.
  @override
  Future<void> removePictureInPictureRequest() async {
    if (_pictureInPictureRequests == 0) return;
    if (--_pictureInPictureRequests > 0) return;
    _releasePictureInPicture();
    final video = _video;
    if (video == null) return;
    try {
      if (web.document.pictureInPictureElement == video) {
        await web.document.exitPictureInPicture().toDart;
      }
    } finally {
      // Unless a new request came in while the window closed.
      if (_pictureInPictureRequests == 0) video.disablePictureInPicture = true;
    }
  }

  /// The browser places its window itself.
  @override
  Future<void> setPictureInPictureFrame(
    Rect frame, {
    required bool fill,
  }) async {}

  /// Sets the media session's `enterpictureinpicture` handler. Throws when
  /// the browser does not know the action.
  static void _setEnterPictureInPictureHandler(void Function()? handler) {
    web.window.navigator.mediaSession.setActionHandler(
      'enterpictureinpicture',
      handler == null ? null : ((JSAny? _) => handler()).toJS,
    );
  }

  /// Hands the media session's handler, if this player had it, to the
  /// player that requested picture in picture before it, or clears it.
  void _releasePictureInPicture() {
    _pictureInPictureRequests = 0;
    final players = _pictureInPicturePlayers;
    final hadHandler = players.isNotEmpty && identical(players.last, this);
    players.remove(this);
    if (!hadHandler) return;
    try {
      _setEnterPictureInPictureHandler(
        players.lastOrNull?._onEnterPictureInPicture,
      );
    } catch (error) {
      _logger.w(() => '[pictureInPicture] moving the handler failed: $error');
    }
  }

  void _onEnterPictureInPicture() {
    final video = _video;
    if (video == null || _stopped || video.readyState < 1) {
      _logger.d(() => '[pictureInPicture] nothing to show yet');
      return;
    }
    // Asked for at once: the browser allows it only while its request is
    // being handled.
    unawaited(
      video.requestPictureInPicture().toDart.then(
        (_) {},
        onError: (Object error) => _logger.w(
          () => '[pictureInPicture] opening the window failed: $error',
        ),
      ),
    );
  }

  @override
  Widget buildVideo(BoxFit fit) => _WebHlsVideoView(player: this, fit: fit);

  void _listen(
    web.EventTarget target,
    String type,
    void Function(web.Event) listener,
  ) {
    final function = listener.toJS;
    target.addEventListener(type, function);
    _listeners.add((type, function));
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _lifecycle = _Lifecycle.disposed;
    // Removing the video closes its window.
    _releasePictureInPicture();
    final video = _video;
    final hls = _hls;
    _hls = null;
    _video = null;
    try {
      hls?.destroy();
    } catch (error, stackTrace) {
      _logger.e(
        () => '[dispose] destroying hls.js failed: $error\n$stackTrace',
      );
    }
    try {
      if (video != null) {
        _cancelFrame(video);
        for (final (type, function) in _listeners) {
          video.removeEventListener(type, function);
        }
        video
          ..pause()
          ..removeAttribute('src')
          ..load();
      }
    } catch (error, stackTrace) {
      _logger.e(
        () => '[dispose] tearing down the player failed: $error\n$stackTrace',
      );
    } finally {
      // The hidden element leaves the page even when a step above threw.
      video?.remove();
      _listeners.clear();
    }
    await _events.close();
    final frame = _frame.value;
    _frame.value = null;
    frame?.dispose();
  }
}

/// Where a player is in its life. Each step only moves forward.
enum _Lifecycle {
  /// Not started yet.
  created,

  /// Loading or playing.
  started,

  /// Gave up; reports nothing more.
  failed,

  /// Disposed.
  disposed,
}

/// Whether hls.js could not load a playlist because the server refused it
/// for good.
bool _isPermanentLoadError(String? type, String details, int? status) =>
    type == 'networkError' &&
    const {
      'manifestLoadError',
      'levelLoadError',
      'audioTrackLoadError',
    }.contains(details) &&
    status != null &&
    isPermanentHttpError(status);

/// Why a fatal hls.js error of [type] stopped playback.
HlsPlaybackErrorReason _fatalHlsErrorReason(String? type) => switch (type) {
  'networkError' => HlsPlaybackErrorReason.network,
  'mediaError' => HlsPlaybackErrorReason.decoder,
  _ => HlsPlaybackErrorReason.other,
};

/// Shows a [WebHlsPlayer]'s frames, which it copies only while a view is
/// mounted.
class _WebHlsVideoView extends StatefulWidget {
  const _WebHlsVideoView({required this.player, required this.fit});

  final WebHlsPlayer player;
  final BoxFit fit;

  @override
  State<_WebHlsVideoView> createState() => _WebHlsVideoViewState();
}

class _WebHlsVideoViewState extends State<_WebHlsVideoView> {
  @override
  void initState() {
    super.initState();
    widget.player._addView();
  }

  @override
  void didUpdateWidget(_WebHlsVideoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.player == widget.player) return;
    oldWidget.player._views--;
    widget.player._addView();
  }

  @override
  void dispose() {
    widget.player._views--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ui.Image?>(
      valueListenable: widget.player._frame,
      builder: (context, image, _) {
        if (image == null) return const SizedBox.expand();
        return SizedBox.expand(
          child: RawImage(image: image, fit: widget.fit),
        );
      },
    );
  }
}
