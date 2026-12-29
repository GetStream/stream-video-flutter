import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:meta/meta.dart';
import 'package:web/web.dart' as web;

/// The `Hls` class of hls.js 1.x, the default export of its module.
@internal
extension type HlsJsClass._(JSFunction _) implements JSFunction {
  /// Whether the browser has the Media Source Extensions hls.js needs.
  bool isSupported() =>
      (this as JSObject).callMethod<JSBoolean>('isSupported'.toJS).toDart;

  /// A new player with [config].
  HlsJs create(JSObject config) => callAsConstructor<HlsJs>(config);
}

/// The parts of an hls.js player the web player uses.
@internal
extension type HlsJs._(JSObject _) implements JSObject {
  external void loadSource(String url);
  external void attachMedia(web.HTMLMediaElement media);
  external void on(String event, JSFunction listener);
  external void recoverMediaError();
  external void stopLoad();
  external void destroy();

  /// Where live playback should be, in seconds of media time, or null before
  /// the playlist loaded.
  external JSNumber? get liveSyncPosition;

  /// When the frame playing was recorded, from `EXT-X-PROGRAM-DATE-TIME`.
  external JSObject? get playingDate;
}

/// hls.js event names.
@internal
abstract final class HlsJsEvents {
  static const manifestParsed = 'hlsManifestParsed';
  static const fragBuffered = 'hlsFragBuffered';
  static const error = 'hlsError';
}

/// The hls.js config: playlists and segments are retried with a 1 to 5 s
/// backoff until they load, except a 4xx other than 408 and 429. Segments
/// are transmuxed in the worker at [workerPath], or on the main thread when
/// it does not load.
@internal
JSObject hlsJsConfig({String? workerPath}) {
  final retryUntilLoaded = JSObject()
    ..['maxNumRetry'] = double.infinity.toJS
    ..['retryDelayMs'] = 1000.toJS
    ..['maxRetryDelayMs'] = 5000.toJS
    ..['backoff'] = 'exponential'.toJS
    ..['shouldRetry'] =
        ((
              JSAny? retryConfig,
              JSNumber retryCount,
              JSBoolean isTimeout,
              JSObject? response,
              JSBoolean retry,
            ) {
              final code = (response?['code'] as JSNumber?)?.toDartInt;
              return (code == null ? retry.toDart : !isPermanentHttpError(code))
                  .toJS;
            })
            .toJS;

  JSObject loadPolicy(int maxLoadTimeMs) =>
      JSObject()
        ..['default'] = (JSObject()
          ..['maxTimeToFirstByteMs'] = 10000.toJS
          ..['maxLoadTimeMs'] = maxLoadTimeMs.toJS
          ..['timeoutRetry'] = retryUntilLoaded
          ..['errorRetry'] = retryUntilLoaded);

  return JSObject()
    ..['manifestLoadPolicy'] = loadPolicy(20000)
    ..['playlistLoadPolicy'] = loadPolicy(20000)
    ..['fragLoadPolicy'] = loadPolicy(120000)
    ..['initialLiveManifestSize'] = 1.toJS
    ..['liveSyncDurationCount'] = 3.toJS
    ..['liveMaxLatencyDurationCount'] = 6.toJS
    ..['backBufferLength'] = 10.toJS
    ..['capLevelToPlayerSize'] = false.toJS
    ..['workerPath'] = workerPath?.toJS;
}

/// Whether an HTTP [status] will not change on a retry.
@internal
bool isPermanentHttpError(int status) =>
    status >= 400 && status < 500 && status != 408 && status != 429;

Future<HlsJsClass>? _loading;

/// Imports the hls.js module at [url] once. A failed import is tried again
/// on the next call.
@internal
Future<HlsJsClass> loadHlsJs(String url) {
  return _loading ??= () async {
    try {
      // Resolved against the page, as `import()` treats a bare path as a
      // package name.
      final absolute = web.URL(url, web.document.baseURI).href;
      final module = await importModule(absolute.toJS).toDart;
      return HlsJsClass._(module['default']! as JSFunction);
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }();
}
