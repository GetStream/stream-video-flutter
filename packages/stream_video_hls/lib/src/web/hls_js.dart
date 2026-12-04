import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// The parts of hls.js 1.x the web player uses.
@JS('Hls')
extension type HlsJs._(JSObject _) implements JSObject {
  external factory HlsJs(JSObject config);

  external static bool isSupported();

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
abstract final class HlsJsEvents {
  static const manifestParsed = 'hlsManifestParsed';
  static const fragBuffered = 'hlsFragBuffered';
  static const error = 'hlsError';
}

/// The hls.js config: playlists and segments are retried with a 1 to 5 s
/// backoff until they load, except a 4xx other than 408 and 429.
JSObject hlsJsConfig() {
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
    ..['capLevelToPlayerSize'] = false.toJS;
}

/// Whether an HTTP [status] will not change on a retry.
bool isPermanentHttpError(int status) =>
    status >= 400 && status < 500 && status != 408 && status != 429;

Future<void>? _loading;

/// Loads hls.js from [url] once, by adding a script element to the page.
Future<void> loadHlsJs(String url) {
  if (globalContext.has('Hls')) return Future.value();
  return _loading ??= () async {
    final loaded = Completer<void>();
    final script = web.HTMLScriptElement()
      ..src = url
      ..async = true;
    script
      ..onload = ((web.Event _) => loaded.complete()).toJS
      ..onerror = ((web.Event _) {
        _loading = null;
        loaded.completeError(StateError('hls.js did not load from $url'));
      }).toJS;
    web.document.head!.append(script);
    await loaded.future;
  }();
}
