import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';

import 'hls_video_view.dart';

/// The channel of the native HLS players.
///
/// Methods, each but `create` with a `playerId`:
/// - `create {url}` → `{playerId, textureId}`
/// - `start`, `pause`, `resume`, `dispose`
/// - `setMuted {muted}`
/// - `setPictureInPictureEnabled {enabled}` (iOS)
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
/// - `failed {reason, code, message?}`
@internal
const hlsChannelName = 'io.getstream.video.flutter/stream_video_hls';

// ignore: subtype_of_sealed_class
/// An [HlsPlayer] that plays through a native player into a texture.
@internal
class MethodChannelHlsPlayer implements HlsPlayer, HlsVideoView {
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
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'create',
        {'url': playlistUrl},
      );
      final playerId = result?['playerId'] as int?;
      final textureId = result?['textureId'] as int?;
      if (playerId == null) throw StateError('no player id');
      // Disposed meanwhile: dispose() releases the native player.
      if (_disposed) return playerId;
      if (textureId == null) {
        await _channel.invokeMethod<void>('dispose', {'playerId': playerId});
        throw StateError('no texture id');
      }
      _textureId.value = textureId;
      _nativeEvents = EventChannel('$hlsChannelName/events/$playerId')
          .receiveBroadcastStream()
          .listen(_onNativeEvent, onError: _onNativeError);
      return playerId;
    } catch (error) {
      _logger.e(() => '[create] creating the native player failed: $error');
      if (_events.isClosed) return null;
      _events.add(
        HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.other,
            code: 'player_unavailable',
            message: '$error',
          ),
        ),
      );
      return null;
    }
  }

  void _onNativeEvent(Object? raw) {
    if (raw is! Map || _events.isClosed) return;
    try {
      if (raw['event'] == 'videoSize') {
        final width = raw['width'] as num?;
        final height = raw['height'] as num?;
        if (width != null && height != null && width > 0 && height > 0) {
          _videoSize.value = Size(width.toDouble(), height.toDouble());
        }
      }
      final event = parseHlsPlayerEvent(raw);
      if (event != null) _events.add(event);
    } catch (error) {
      _onNativeError(error);
    }
  }

  void _onNativeError(Object error) {
    _logger.e(() => '[events] native event stream failed: $error');
    if (!_events.isClosed) _events.addError(error);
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
    } catch (error) {
      _logger.e(() => '[start] starting the native player failed: $error');
      if (_events.isClosed) return;
      _events.add(
        HlsPlayerFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.other,
            code: 'player_error',
            message: '$error',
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

  /// The native players follow the system's audio route.
  @override
  Future<void> setAudioOutput(String? deviceId) async {}

  /// Asks iOS to move the video to a picture-in-picture window when the app
  /// goes to the background, or withdraws one such request: the window stays
  /// set up while any renderer asks for it. Throws when the device has no
  /// picture in picture. Android's window is the call UI's.
  Future<void> setPictureInPictureEnabled(bool enabled) async {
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

/// The [HlsPlayerEvent] of a native event, or null for an event the call
/// does not take, such as `videoSize`.
@internal
@visibleForTesting
HlsPlayerEvent? parseHlsPlayerEvent(Map<Object?, Object?> raw) {
  switch (raw['event']) {
    case 'state':
      final state = HlsPlaybackState.values.asNameMap()[raw['state']];
      return state == null ? null : HlsPlayerStateChanged(state);
    case 'firstFrame':
      return const HlsPlayerFirstFrame();
    case 'recoverableError':
      final code = raw['code'] as String?;
      return code == null ? null : HlsPlayerRecoverableError(code);
    case 'failed':
      return HlsPlayerFailed(
        HlsPlaybackError(
          reason: HlsPlaybackErrorReason(raw['reason'] as String? ?? 'other'),
          code: raw['code'] as String? ?? 'unknown',
          message: raw['message'] as String?,
        ),
      );
  }
  return null;
}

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
