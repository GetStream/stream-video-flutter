import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';

import 'redact_urls.dart';
import 'stream_hls_player.dart';

/// The channel of the native HLS players.
///
/// Methods, each but `create` with a `playerId`:
/// - `create {url, isolate}` → `{playerId, textureId}`. A new `isolate` id
///   releases the players an earlier Dart isolate left, such as before a
///   hot restart.
/// - `start`, `pause`, `resume`, `dispose`
/// - `setMuted {muted}`
/// - `setPictureInPictureEnabled {enabled}` (iOS)
/// - `setPictureInPictureFrame {x, y, width, height, fill}` (iOS)
/// - `isPictureInPicturePossible` → bool (iOS, for tests)
/// - `isPictureInPictureSupported` → bool, without a `playerId` (iOS, for
///   tests)
/// - `metrics` → `{width, height, droppedFrames, bufferLengthMs, playedBits,
///   playedDurationMs, liveEdgeOffsetMs?, programDateTimeMs?}`
///
/// Events on `<channel>/events/<playerId>`, each a map with an `event`:
/// - `state {state}`: a [HlsPlaybackState] name
/// - `firstFrame`
/// - `videoSize {width, height}`
/// - `recoverableError {code}`
/// - `failed {code, message?}`: the reason follows from the code, see
///   [hlsErrorReasonOf]
/// - `warning {message}`: a problem that does not stop playback, such as an
///   audio session the player could not configure; only logged
@internal
const hlsChannelName = 'io.getstream.video.flutter/stream_video_hls';

// Tells the native players of this Dart isolate from those of an earlier
// one.
final _isolateId = DateTime.now().microsecondsSinceEpoch;

// ignore: subtype_of_sealed_class
/// An [HlsPlayer] that plays through a native player into a texture.
@internal
base class MethodChannelHlsPlayer extends StreamHlsPlayer {
  MethodChannelHlsPlayer({
    required this.playlistUrl,
    this._channel = const MethodChannel(hlsChannelName),
  }) {
    _created = _create();
  }

  final String playlistUrl;
  final MethodChannel _channel;
  final _logger = taggedLogger(tag: 'SV:MethodChannelHlsPlayer');

  late final Future<int?> _created;

  /// The native player's id, once created; null when it could not be.
  @visibleForTesting
  Future<int?> get playerId => _created;
  final _events = StreamController<HlsPlayerEvent>.broadcast();
  StreamSubscription<Object?>? _nativeEvents;
  bool _disposed = false;
  bool _started = false;

  /// The texture the player draws into, once the native player exists.
  ValueListenable<int?> get textureId => _textureId;
  final _textureId = ValueNotifier<int?>(null);

  @override
  ValueListenable<Size?> get videoSize => _videoSize;
  final _videoSize = ValueNotifier<Size?>(null);

  @override
  Stream<HlsPlayerEvent> get events => _events.stream;

  Future<int?> _create() async {
    int? playerId;
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'create',
        {'url': playlistUrl, 'isolate': _isolateId},
      );
      playerId = result?['playerId'] as int?;
      if (playerId == null) throw StateError('no player id');
      // Disposed meanwhile: dispose() releases the native player.
      if (_disposed) return playerId;
      final textureId = result?['textureId'] as int?;
      if (textureId == null) throw StateError('no texture id');
      _textureId.value = textureId;
      _nativeEvents = EventChannel('$hlsChannelName/events/$playerId')
          .receiveBroadcastStream()
          .listen(_onNativeEvent, onError: _onNativeError);
      return playerId;
    } catch (error, stackTrace) {
      _logger.e(
        () => '[create] creating the native player failed: $error\n$stackTrace',
      );
      // The native player exists but cannot be used: release it here, since
      // dispose() gets no player id.
      if (playerId != null) await _release(playerId);
      if (_disposed) return null;
      _events.add(
        HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.other,
            code: 'player_unavailable',
            message: redactUrls(error),
          ),
        ),
      );
      return null;
    }
  }

  void _onNativeEvent(Object? raw) {
    if (raw is! Map || _disposed) return;
    try {
      if (raw['event'] == 'videoSize') {
        final width = raw['width'] as num?;
        final height = raw['height'] as num?;
        if (width != null && height != null && width > 0 && height > 0) {
          _videoSize.value = Size(width.toDouble(), height.toDouble());
        }
      }
      if (raw['event'] == 'warning') {
        _logger.w(() => '[events] native warning: ${raw['message']}');
      }
      final event = parseHlsPlayerEvent(raw);
      if (event != null) _events.add(event);
    } catch (error, stackTrace) {
      _onNativeError(error, stackTrace);
    }
  }

  void _onNativeError(Object error, [StackTrace? stackTrace]) {
    _logger.e(
      () => '[events] native event stream failed: $error\n$stackTrace',
    );
    if (!_disposed) _events.addError(error, stackTrace);
  }

  Future<void> _call(String method, [Map<String, Object?>? arguments]) async {
    final playerId = await _created;
    if (playerId == null || _disposed) return;
    await _channel.invokeMethod<void>(method, {
      'playerId': playerId,
      ...?arguments,
    });
  }

  /// Starts playback; calling it again does nothing. A native failure is
  /// reported as [HlsPlayerFailed].
  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await _call('start');
    } catch (error, stackTrace) {
      _logger.e(
        () => '[start] starting the native player failed: $error\n$stackTrace',
      );
      if (_disposed) return;
      _events.add(
        HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.other,
            code: 'player_error',
            message: redactUrls(error),
          ),
        ),
      );
    }
  }

  @override
  Future<void> pause() => _call('pause');

  @override
  Future<void> resume() => _call('resume');

  @override
  Future<void> setMuted(bool muted) => _call('setMuted', {'muted': muted});

  /// Renderers that asked for picture in picture and still want it.
  int _pictureInPictureRequests = 0;

  /// Asks iOS to move the video to a picture-in-picture window when the app
  /// goes to the background. The window stays set up until every request is
  /// withdrawn with [removePictureInPictureRequest]. Throws when the device
  /// has no picture in picture, or iOS could not set it up. Android's window
  /// is the call UI's.
  Future<void> addPictureInPictureRequest() async {
    if (++_pictureInPictureRequests == 1) {
      await _setPictureInPictureEnabled(true);
    }
  }

  /// Withdraws a request made with [addPictureInPictureRequest].
  Future<void> removePictureInPictureRequest() async {
    if (_pictureInPictureRequests == 0) return;
    if (--_pictureInPictureRequests == 0) {
      await _setPictureInPictureEnabled(false);
    }
  }

  /// Tells iOS where the video is on screen, in logical pixels from the top
  /// left of the Flutter view, so the picture-in-picture window returns
  /// there when it closes. [fill] is whether the video covers [frame],
  /// cropping its edges, rather than fitting inside it.
  Future<void> setPictureInPictureFrame(
    Rect frame, {
    required bool fill,
  }) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    await _call('setPictureInPictureFrame', {
      'x': frame.left,
      'y': frame.top,
      'width': frame.width,
      'height': frame.height,
      'fill': fill,
    });
  }

  Future<void> _setPictureInPictureEnabled(bool enabled) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    await _call('setPictureInPictureEnabled', {'enabled': enabled});
  }

  @override
  Widget buildVideo(BoxFit fit) {
    return ValueListenableBuilder<int?>(
      valueListenable: _textureId,
      builder: (context, textureId, _) {
        if (textureId == null) return const SizedBox.shrink();
        return ValueListenableBuilder<Size?>(
          valueListenable: _videoSize,
          builder: (context, size, _) {
            if (size == null) return const SizedBox.expand();
            return ClipRect(
              child: SizedBox.expand(
                child: FittedBox(
                  fit: fit,
                  child: SizedBox.fromSize(
                    size: size,
                    child: Texture(textureId: textureId),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Future<HlsPlayerMetrics> metrics() async {
    final playerId = await _created;
    if (playerId == null || _disposed) return const HlsPlayerMetrics();
    final raw = await _channel.invokeMapMethod<String, Object?>('metrics', {
      'playerId': playerId,
    });
    return parseHlsPlayerMetrics(raw ?? const {});
  }

  Future<void> _release(int playerId) async {
    _textureId.value = null;
    await _nativeEvents?.cancel();
    _nativeEvents = null;
    try {
      await _channel.invokeMethod<void>('dispose', {'playerId': playerId});
    } catch (error, stackTrace) {
      _logger.e(
        () =>
            '[create] releasing the native player failed: $error\n$stackTrace',
      );
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final playerId = await _created;
    // A renderer stops showing the released texture.
    _textureId.value = null;
    _videoSize.value = null;
    await _nativeEvents?.cancel();
    await _events.close();
    if (playerId != null) {
      await _channel.invokeMethod<void>('dispose', {'playerId': playerId});
    }
  }
}

final _parseLogger = taggedLogger(tag: 'SV:MethodChannelHlsPlayer');

/// The [HlsPlayerEvent] of a native event, or null for an event the call
/// does not take, such as `videoSize`. An unknown event or state is logged
/// and dropped.
@internal
@visibleForTesting
HlsPlayerEvent? parseHlsPlayerEvent(Map<Object?, Object?> raw) {
  switch (raw['event']) {
    case 'state':
      final state = HlsPlaybackState.values.asNameMap()[raw['state']];
      if (state == null) {
        _parseLogger.w(() => '[events] unknown state: ${raw['state']}');
        return null;
      }
      return HlsPlayerStateChanged(state);
    case 'firstFrame':
      return const HlsPlayerFirstFrame();
    case 'videoSize':
      return null;
    case 'recoverableError':
      final code = raw['code'] as String?;
      if (code == null) {
        _parseLogger.w(() => '[events] recoverableError without a code');
        return null;
      }
      return HlsPlayerRecoverableError(code);
    case 'failed':
      final code = raw['code'] as String? ?? 'unknown';
      return HlsPlayerFailed(
        HlsPlaybackError(
          reason: hlsErrorReasonOf(code),
          code: code,
          message: switch (raw['message']) {
            final String message => redactUrls(message),
            _ => null,
          },
        ),
      );
    case final event:
      _parseLogger.w(() => '[events] unknown event: $event');
      return null;
  }
}

/// The [HlsPlaybackErrorReason] of a native error [code]: Media3's
/// `PlaybackException` error name without its `ERROR_CODE_` prefix, which
/// the iOS player uses too.
@internal
@visibleForTesting
HlsPlaybackErrorReason hlsErrorReasonOf(String code) => switch (code) {
  'TIMEOUT' ||
  'IO_UNSPECIFIED' ||
  'IO_NETWORK_CONNECTION_FAILED' ||
  'IO_NETWORK_CONNECTION_TIMEOUT' => HlsPlaybackErrorReason.network,
  'IO_INVALID_HTTP_CONTENT_TYPE' ||
  'IO_BAD_HTTP_STATUS' ||
  'IO_FILE_NOT_FOUND' ||
  'IO_NO_PERMISSION' ||
  'IO_CLEARTEXT_NOT_PERMITTED' ||
  'IO_READ_POSITION_OUT_OF_RANGE' ||
  'PARSING_CONTAINER_MALFORMED' ||
  'PARSING_MANIFEST_MALFORMED' ||
  'PARSING_CONTAINER_UNSUPPORTED' ||
  'PARSING_MANIFEST_UNSUPPORTED' => HlsPlaybackErrorReason.source,
  'DECODER_INIT_FAILED' ||
  'DECODER_QUERY_FAILED' ||
  'DECODING_FAILED' ||
  'DECODING_FORMAT_EXCEEDS_CAPABILITIES' ||
  'DECODING_FORMAT_UNSUPPORTED' ||
  'AUDIO_TRACK_INIT_FAILED' ||
  'AUDIO_TRACK_WRITE_FAILED' => HlsPlaybackErrorReason.decoder,
  _ => HlsPlaybackErrorReason.other,
};

/// The [HlsPlayerMetrics] of a native `metrics` answer.
@internal
@visibleForTesting
HlsPlayerMetrics parseHlsPlayerMetrics(Map<String, Object?> raw) {
  int count(String key) => (raw[key] as num?)?.round() ?? 0;
  final programDateTimeMs = (raw['programDateTimeMs'] as num?)?.round();
  return HlsPlayerMetrics(
    width: count('width'),
    height: count('height'),
    droppedFrames: count('droppedFrames'),
    bufferLengthMs: count('bufferLengthMs'),
    playedBits: count('playedBits'),
    playedDurationMs: count('playedDurationMs'),
    liveEdgeOffsetMs: (raw['liveEdgeOffsetMs'] as num?)?.round(),
    programDateTime: programDateTimeMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(programDateTimeMs),
  );
}
