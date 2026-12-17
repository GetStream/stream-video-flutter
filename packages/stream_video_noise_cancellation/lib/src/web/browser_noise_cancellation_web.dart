import 'dart:async';
import 'dart:developer' as developer;
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:stream_dart_webrtc/stream_dart_webrtc.dart' show MediaStreamWeb;
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;
import 'package:web/web.dart' as web;

import 'browser_noise_cancellation_base.dart';
import 'call_noise_cancellation_options.dart';
import 'web_noise_cancellation_options.dart';

export 'browser_noise_cancellation_base.dart';

/// Noise cancellation in this browser, with `@stream-io/audio-filters-web`.
BrowserNoiseCancellation? createBrowserNoiseCancellation(
  WebNoiseCancellationOptions options,
) => _WebNoiseCancellation(options);

/// Runs the `NoiseCancellation` router of `@stream-io/audio-filters-web`,
/// which runs the engine the call type selects.
///
/// The engine is initialized on the first microphone capture or the first
/// time noise cancellation is turned on, and runs for the rest of the page.
/// A call type that selects other options switches the engine once no
/// microphone capture uses it, keeping it on or off.
final class _WebNoiseCancellation implements BrowserNoiseCancellation {
  _WebNoiseCancellation(this._options);

  final WebNoiseCancellationOptions _options;

  @override
  late final rtc.AudioFilter filter = _NoiseCancellationFilter(this);

  /// The options of the call type that joined last.
  var _callOptions = const CallNoiseCancellationOptions();

  /// The options the running engine was initialized with, null while none
  /// runs.
  CallNoiseCancellationOptions? _initializedWith;

  /// Whether noise cancellation should be on, also across an engine switch.
  var _enabled = false;

  /// The microphone captures the running engine processes.
  var _activeFilters = 0;

  Future<_NoiseCancellation>? _router;

  /// The operations on the engine, run one after the other.
  Future<void> _queue = Future.value();

  @override
  void configure(Map<String, Object?> callExtraOptions) {
    _callOptions = CallNoiseCancellationOptions.fromExtraOptions(
      callExtraOptions,
      browser: BrowserSuffix.of(web.window.navigator.userAgent),
    );
  }

  @override
  Future<bool> canAutoEnable() => _serial(() async {
    if (!await _isSupported()) return false;
    final router = await _loadRouter();
    return (await router.canAutoEnable().toDart).toDart;
  });

  @override
  Future<bool> isEnabled() => _serial(() async {
    if (_initializedWith == null) return false;
    final router = await _loadRouter();
    return (await router.isEnabled().toDart).toDart;
  });

  @override
  Future<void> setEnabled(bool enabled) => _serial(() async {
    if (!enabled) {
      _enabled = false;
      if (_initializedWith == null) return;
      final router = await _loadRouter();
      await router.disable().toDart;
      return;
    }

    final router = await _runningEngine();
    if (router == null) {
      throw UnsupportedError('Noise cancellation is not supported here');
    }
    await router.enable().toDart;
    _enabled = true;
  });

  /// Runs the engine on [input], or returns null where it does not run.
  Future<_FilterOutput?> _filter(web.MediaStream input) => _serial(() async {
    final router = await _runningEngine();
    if (router == null) return null;
    final run = router.toFilter();
    final output = run.callAsFunction(null, input)! as _FilterOutput;
    _activeFilters++;
    return output;
  });

  void _release() => _activeFilters--;

  /// The engine, initialized with the latest call type options: the running
  /// one, or one switched to or started now.
  ///
  /// Null where this browser does not run the engine.
  Future<_NoiseCancellation?> _runningEngine() async {
    final router = await _loadRouter();
    final initializedWith = _initializedWith;
    if (initializedWith != null) {
      // A capture that runs the engine keeps it until it stops.
      if (initializedWith == _callOptions || _activeFilters > 0) {
        return router;
      }
      _log('Switching the noise cancellation engine');
      _initializedWith = null;
      await router.dispose().toDart;
    }

    if (!await _isSupported()) return null;
    final options = _callOptions;
    await router.init().toDart;
    _initializedWith = options;
    if (_enabled) await router.enable().toDart;
    return router;
  }

  /// Whether this browser runs the engine the latest call type options
  /// select. False when the browser files cannot be loaded.
  Future<bool> _isSupported() async {
    try {
      final router = await _loadRouter();
      if (_initializedWith == null) router.configure(_configuration());
      final supported = router.isSupported();
      if (supported.isA<JSPromise<JSBoolean>>()) {
        return (await (supported as JSPromise<JSBoolean>).toDart).toDart;
      }
      return (supported as JSBoolean).toDart;
    } catch (e, stackTrace) {
      _log('Noise cancellation is not available: $e', stackTrace);
      return false;
    }
  }

  /// The router, loaded once. A failed load is tried again on the next call.
  Future<_NoiseCancellation> _loadRouter() {
    final loading = _router ??= _createRouter();
    loading.ignore();
    unawaited(
      loading.then<void>(
        (_) {},
        onError: (Object _) {
          if (identical(_router, loading)) _router = null;
        },
      ),
    );
    return loading;
  }

  Future<_NoiseCancellation> _createRouter() async {
    final url = _url(_options.moduleUrl);
    final _Module module;
    try {
      module = await importModule(url.toJS).toDart as _Module;
    } catch (e) {
      throw StateError('Could not load $url: $e');
    }
    final fastEnhancerModelsUrl = _options.fastEnhancerModelsUrl;
    final router = module.noiseCancellation
        .callAsConstructor<_NoiseCancellation>(
          _jsObject({
            'withSafariSupport': _options.withSafariSupport,
            'defaultEngine': _options.defaultEngine.name,
            'fastEnhancer': _jsObject({
              'model': _options.fastEnhancerModel.name,
              if (fastEnhancerModelsUrl != null)
                'basePath': _folder(fastEnhancerModelsUrl),
              'withSafariSupport': _options.withSafariSupport,
            }),
          }),
        );
    router.configure(_configuration());
    return router;
  }

  /// The configuration of the router for the latest call type options.
  JSObject _configuration() {
    final krispModelsUrl = _options.krispModelsUrl;
    return _jsObject({
      'engine': _callOptions.engine,
      'withSafariSupport': _callOptions.enabledInSafari,
      'modelPath':
          _callOptions.modelPath ??
          (krispModelsUrl == null
              ? null
              : '${_folder(krispModelsUrl)}/krisp-nc-o-med-v7.kef'),
    });
  }

  /// [url] as an absolute URL: the audio worklet cannot resolve relative
  /// ones.
  String _url(String url) => web.URL(url, web.document.baseURI).href;

  /// The folder at [url], absolute and without a trailing slash, as the
  /// library joins file names to it.
  String _folder(String url) {
    final absolute = _url(url);
    return absolute.endsWith('/')
        ? absolute.substring(0, absolute.length - 1)
        : absolute;
  }

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

/// Runs the engine on the microphone. Where it does not run, or cannot
/// start, the microphone is sent as it is.
final class _NoiseCancellationFilter extends rtc.AudioFilter {
  _NoiseCancellationFilter(this._noiseCancellation);

  final _WebNoiseCancellation _noiseCancellation;

  @override
  Future<rtc.MediaStreamFilterResult> apply(
    rtc.MediaStreamFilterInput input,
  ) async {
    final stream = input.stream;
    if (stream is! MediaStreamWeb || stream.getAudioTracks().isEmpty) {
      return rtc.MediaStreamFilterResult(stream);
    }

    final _FilterOutput? applied;
    try {
      applied = await _noiseCancellation._filter(stream.jsStream);
    } catch (e, stackTrace) {
      _log('Could not start noise cancellation: $e', stackTrace);
      return rtc.MediaStreamFilterResult(stream);
    }
    if (applied == null) return rtc.MediaStreamFilterResult(stream);

    final output = applied.output;
    return rtc.MediaStreamFilterResult(
      MediaStreamWeb(output, 'local'),
      stop: (_) {
        _noiseCancellation._release();
        try {
          applied!.stop?.callAsFunction();
        } catch (e, stackTrace) {
          _log('Could not stop noise cancellation: $e', stackTrace);
        } finally {
          for (final track in output.getTracks().toDart) {
            track.stop();
          }
        }
      },
    );
  }
}

JSObject _jsObject(Map<String, Object?> values) {
  final object = JSObject();
  values.forEach((key, value) {
    if (value == null) return;
    object.setProperty(
      key.toJS,
      value is JSAny ? value : value.jsify(),
    );
  });
  return object;
}

void _log(String message, [StackTrace? stackTrace]) {
  developer.log(
    message,
    name: 'stream_video_noise_cancellation',
    stackTrace: stackTrace,
  );
}

/// The exports of the browser module used here.
extension type _Module(JSObject _) implements JSObject {
  @JS('NoiseCancellation')
  external JSFunction get noiseCancellation;
}

/// A `NoiseCancellation` of `@stream-io/audio-filters-web`.
extension type _NoiseCancellation(JSObject _) implements JSObject {
  external void configure(JSObject configuration);

  /// A boolean, or a promise of one.
  external JSAny isSupported();

  external JSPromise<JSAny?> init();

  external JSPromise<JSBoolean> isEnabled();

  external JSPromise<JSBoolean> canAutoEnable();

  external JSPromise<JSAny?> enable();

  external JSPromise<JSAny?> disable();

  external JSPromise<JSAny?> dispose();

  /// A function that takes a `MediaStream` and returns a [_FilterOutput].
  external JSFunction toFilter();
}

/// What the filter of the engine made of a stream.
extension type _FilterOutput(JSObject _) implements JSObject {
  external web.MediaStream get output;

  external JSFunction? get stop;
}
