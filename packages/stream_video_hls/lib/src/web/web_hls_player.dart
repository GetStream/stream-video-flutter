import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';
import 'package:web/web.dart' as web;

import '../hls_video_view.dart';
import 'hls_js.dart';

const _hlsMimeType = 'application/vnd.apple.mpegurl';

/// The hls.js build this package ships.
const _hlsJsAsset = 'packages/stream_video_hls/web_files/hls.min.js';

/// Whether this browser can play HLS: through Media Source Extensions, which
/// hls.js needs, or natively.
bool get isWebHlsSupported {
  final window = web.window as JSObject;
  if (window.has('MediaSource') || window.has('ManagedMediaSource')) {
    return true;
  }
  return web.HTMLVideoElement().canPlayType(_hlsMimeType).isNotEmpty;
}

/// Creates the web player for [playlistUrl].
HlsPlayer createWebHlsPlayer(String playlistUrl) => WebHlsPlayer(playlistUrl);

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
base class WebHlsPlayer extends HlsPlayer implements HlsVideoView {
  WebHlsPlayer(this.playlistUrl);

  final String playlistUrl;
  final _logger = taggedLogger(tag: 'SV:WebHlsPlayer');
  final _events = StreamController<HlsPlayerEvent>.broadcast();
  final _frame = ValueNotifier<ui.Image?>(null);
  final _listeners = <(String, JSFunction)>[];

  web.HTMLVideoElement? _video;
  HlsJs? _hls;
  HlsPlaybackState? _state;
  bool _started = false;
  bool _disposed = false;
  bool _failed = false;
  bool _hasPlayed = false;
  bool _hasRecoveredMedia = false;
  bool _muted = false;
  String? _audioOutput;
  String? _lastRecoverableError;
  int? _frameCallbackId;
  num? _lastFrameTime;
  bool _sentFirstFrame = false;
  int _loadedBytes = 0;
  double _loadedSeconds = 0;

  @override
  Stream<HlsPlayerEvent> get events => _events.stream;

  @override
  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    _setState(HlsPlaybackState.loading);

    final video = _createVideo();
    _video = video;
    for (final type in [..._videoStates.keys, 'seeked']) {
      _listen(video, type, _onVideoEvent);
    }
    _requestFrame(video);

    try {
      await loadHlsJs(ui_web.assetManager.getAssetUrl(_hlsJsAsset));
    } catch (error) {
      _logger.w(() => '[start] hls.js did not load: $error');
    }
    if (_disposed) return;

    if (globalContext.has('Hls') && HlsJs.isSupported()) {
      _startHlsJs(video);
    } else if (video.canPlayType(_hlsMimeType).isNotEmpty) {
      // Native playback; the frames are copied, so the playlist and segments
      // need CORS headers.
      _listen(video, 'error', (_) => _onNativeError());
      video
        ..crossOrigin = 'anonymous'
        ..src = playlistUrl;
      _play();
    } else {
      _fail('hlsNotSupported', HlsPlaybackErrorReason.source);
    }
  }

  web.HTMLVideoElement _createVideo() {
    final video = web.HTMLVideoElement()
      ..playsInline = true
      ..muted = _muted
      ..autoplay = false;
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
      unawaited(_setSinkId(video, deviceId));
    }
    return video;
  }

  void _startHlsJs(web.HTMLVideoElement video) {
    final hls = HlsJs(hlsJsConfig());
    _hls = hls;
    hls
      ..on(
        HlsJsEvents.manifestParsed,
        ((JSAny? _, JSAny? _) {
          _play();
        }).toJS,
      )
      ..on(
        HlsJsEvents.fragBuffered,
        ((JSAny? _, JSObject data) {
          if ((data['id'] as JSString?)?.toDart != 'main') return;
          final stats = data['stats'] as JSObject?;
          final segment = (data['part'] ?? data['frag']) as JSObject?;
          final loaded = (stats?['loaded'] as JSNumber?)?.toDartDouble ?? 0;
          final seconds =
              (segment?['duration'] as JSNumber?)?.toDartDouble ?? 0;
          if (loaded <= 0 || seconds <= 0) return;
          _loadedBytes += loaded.round();
          _loadedSeconds += seconds;
        }).toJS,
      )
      ..on(
        HlsJsEvents.error,
        ((JSAny? _, JSObject data) {
          _onHlsError(hls, data);
        }).toJS,
      )
      ..loadSource(playlistUrl)
      ..attachMedia(video);
  }

  void _onHlsError(HlsJs hls, JSObject data) {
    if (_stopped) return;
    final type = (data['type'] as JSString?)?.toDart;
    final details = (data['details'] as JSString?)?.toDart ?? 'unknown';
    final fatal = (data['fatal'] as JSBoolean?)?.toDart ?? false;
    final status =
        ((data['response'] as JSObject?)?['code'] as JSNumber?)?.toDartInt;
    final isNetwork = type == 'networkError';

    if (isNetwork &&
        const {
          'manifestLoadError',
          'levelLoadError',
          'audioTrackLoadError',
        }.contains(details) &&
        status != null &&
        isPermanentHttpError(status)) {
      hls.stopLoad();
      _fail('$details $status', HlsPlaybackErrorReason.source);
      return;
    }
    if (!fatal) {
      if (isNetwork) {
        _reportRecoverable(
          status != null && status >= 400 ? '$details $status' : details,
        );
      }
      return;
    }
    if (type == 'mediaError' && !_hasRecoveredMedia) {
      _hasRecoveredMedia = true;
      _reportRecoverable(details);
      hls.recoverMediaError();
      return;
    }
    _fail(
      details,
      isNetwork
          ? HlsPlaybackErrorReason.network
          : type == 'mediaError'
          ? HlsPlaybackErrorReason.decoder
          : HlsPlaybackErrorReason.other,
    );
  }

  void _onNativeError() {
    final code = _video?.error?.code ?? 0;
    _fail(
      'mediaError $code',
      code == 3
          ? HlsPlaybackErrorReason.decoder
          : HlsPlaybackErrorReason.source,
    );
  }

  void _play() {
    final video = _video;
    if (video == null || _stopped) return;
    video.play().toDart.catchError((Object error) {
      if (_stopped) return null;
      final name = error is web.DOMException ? error.name : '$error';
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
    final paused = video.paused;
    if (event.type == 'playing' && paused) return;
    if (event.type == 'seeked') {
      if (paused) {
        if (_hasPlayed) _setState(HlsPlaybackState.paused);
      } else if (video.readyState >= _haveFutureData) {
        _setState(HlsPlaybackState.playing);
      }
      return;
    }
    var state = _videoStates[event.type];
    if (state == null) return;
    if (state == HlsPlaybackState.buffering &&
        _state == HlsPlaybackState.seeking) {
      return;
    }
    if (!_hasPlayed &&
        (state == HlsPlaybackState.buffering ||
            state == HlsPlaybackState.seeking)) {
      if (_state == HlsPlaybackState.paused && paused) return;
      state = HlsPlaybackState.loading;
    }
    _setState(state);
  }

  void _setState(HlsPlaybackState state) {
    if (state == _state) return;
    _state = state;
    if (state == HlsPlaybackState.playing) {
      _hasPlayed = true;
      _lastRecoverableError = null;
    }
    _add(HlsPlayerStateChanged(state));
  }

  void _reportRecoverable(String code) {
    if (code == _lastRecoverableError) return;
    _lastRecoverableError = code;
    _add(HlsPlayerRecoverableError(code));
  }

  void _fail(String code, HlsPlaybackErrorReason reason) {
    if (_stopped) return;
    _failed = true;
    _add(
      HlsPlayerFailed(
        HlsPlaybackError(reason: reason, code: code),
      ),
    );
  }

  bool get _stopped => _disposed || _failed;

  void _add(HlsPlayerEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  @override
  Future<void> pause() async => _video?.pause();

  /// Resumes at the live edge. From a user gesture, it also plays a stream
  /// the browser's autoplay policy blocked.
  @override
  Future<void> resume() async {
    final video = _video;
    if (video == null || _stopped) return;
    final live = _hls?.liveSyncPosition?.toDartDouble;
    if (live != null && live > video.currentTime) video.currentTime = live;
    _play();
  }

  @override
  Future<void> setMuted(bool muted) async {
    _muted = muted;
    _video?.muted = muted;
  }

  @override
  Future<void> setAudioOutput(String? deviceId) async {
    _audioOutput = deviceId;
    final video = _video;
    if (video != null) await _setSinkId(video, deviceId ?? '');
  }

  Future<void> _setSinkId(web.HTMLVideoElement video, String deviceId) async {
    if (!(video as JSObject).has('setSinkId')) return;
    try {
      await video.setSinkId(deviceId).toDart;
    } catch (error) {
      _logger.w(() => '[setAudioOutput] setSinkId failed: $error');
    }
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
    if (_disposed) return;
    if (video.readyState < 2 || video.currentTime == _lastFrameTime) {
      _requestFrame(video);
      return;
    }
    _lastFrameTime = video.currentTime;
    unawaited(_capture(video).whenComplete(() => _requestFrame(video)));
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
      final previous = _frame.value;
      _frame.value = image;
      previous?.dispose();
      if (!_sentFirstFrame) {
        _sentFirstFrame = true;
        _add(const HlsPlayerFirstFrame());
      }
    } on web.DOMException catch (error) {
      // Not enough data yet, or a cross-origin frame the native fallback
      // played without CORS headers.
      _lastFrameTime = null;
      if (error.name != 'InvalidStateError') {
        _logger.w(() => '[capture] copying a frame failed: ${error.name}');
      }
    }
  }

  @override
  Widget buildVideo(BoxFit fit) {
    return ValueListenableBuilder<ui.Image?>(
      valueListenable: _frame,
      builder: (context, image, _) {
        if (image == null) return const SizedBox.expand();
        return SizedBox.expand(
          child: RawImage(image: image, fit: fit),
        );
      },
    );
  }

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
    _disposed = true;
    final video = _video;
    _hls?.destroy();
    _hls = null;
    if (video != null) {
      _cancelFrame(video);
      for (final (type, function) in _listeners) {
        video.removeEventListener(type, function);
      }
      video
        ..pause()
        ..removeAttribute('src')
        ..load()
        ..remove();
    }
    _listeners.clear();
    _video = null;
    await _events.close();
    final frame = _frame.value;
    _frame.value = null;
    frame?.dispose();
  }
}
