@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_hls/src/web/hls_js.dart';
import 'package:stream_video_hls/src/web/web_hls_player.dart';
import 'package:web/web.dart' as web;

const _url = 'https://example.com/playlist.m3u8';

/// An hls.js stand-in that records its calls and lets a test fire events.
const _fakeHlsJs = '''
(class FakeHls {
  static isSupported() { return true; }
  constructor(config) {
    this.config = config;
    this.listeners = {};
    this.calls = [];
    FakeHls.last = this;
  }
  on(event, listener) { this.listeners[event] = listener; }
  emit(event, data) { this.listeners[event](event, data); }
  loadSource(url) { this.calls.push('loadSource'); }
  attachMedia(media) { this.calls.push('attachMedia'); }
  recoverMediaError() { this.calls.push('recoverMediaError'); }
  stopLoad() { this.calls.push('stopLoad'); }
  destroy() { this.calls.push('destroy'); }
  get liveSyncPosition() { return null; }
  get playingDate() { return null; }
})
''';

extension type _FakeHls(JSObject _) implements JSObject {
  external void emit(String event, JSObject? data);
  external JSArray<JSString> get calls;
  external JSObject get config;

  List<String> get callNames => calls.toDart.map((c) => c.toDart).toList();
}

void main() {
  late JSFunction fakeClass;
  late WebHlsPlayer player;
  late List<HlsPlayerEvent> events;

  _FakeHls lastHls() => _FakeHls(fakeClass['last']! as JSObject);

  Future<void> startPlayer({Future<HlsJsClass> Function()? loadHlsJs}) async {
    player = WebHlsPlayer(
      _url,
      loadHlsJs: loadHlsJs ?? () async => fakeClass as HlsJsClass,
    );
    events = [];
    player.events.listen(events.add);
    await player.start();
    await pumpEventQueue();
  }

  /// The `<video>` the player plays in.
  web.HTMLVideoElement video() {
    final videos = web.document.querySelectorAll('video');
    return videos.item(videos.length - 1)! as web.HTMLVideoElement;
  }

  /// Makes [element] report [value] for the property [name].
  void stubProperty(web.HTMLVideoElement element, String name, JSAny value) {
    final descriptor = JSObject()
      ..['configurable'] = true.toJS
      ..['value'] = value;
    (globalContext['Object']! as JSObject).callMethod<JSAny?>(
      'defineProperty'.toJS,
      element,
      name.toJS,
      descriptor,
    );
  }

  /// Replaces the method [name] of [element] with [script], a JS function.
  void stubMethod(web.HTMLVideoElement element, String name, String script) =>
      stubProperty(
        element,
        name,
        globalContext.callMethod<JSFunction>('eval'.toJS, '($script)'.toJS),
      );

  JSObject errorData({
    required String type,
    required String details,
    bool fatal = false,
    int? status,
  }) {
    final data = JSObject()
      ..['type'] = type.toJS
      ..['details'] = details.toJS
      ..['fatal'] = fatal.toJS;
    if (status != null) {
      data['response'] = JSObject()..['code'] = status.toJS;
    }
    return data;
  }

  setUp(() {
    fakeClass = globalContext.callMethod<JSFunction>(
      'eval'.toJS,
      _fakeHlsJs.toJS,
    );
  });

  tearDown(() => player.dispose());

  test('plays the playlist through hls.js', () async {
    await startPlayer();

    expect(lastHls().callNames, ['loadSource', 'attachMedia']);
    expect(events.first, const HlsPlayerStateChanged(HlsPlaybackState.loading));
  });

  test('a pause before the playlist loads holds once it does', () async {
    await startPlayer();
    await player.pause();

    lastHls().emit(HlsJsEvents.manifestParsed, null);
    await pumpEventQueue();

    expect(events.last, const HlsPlayerStateChanged(HlsPlaybackState.paused));
  });

  test('passes the bundled worker to hls.js', () async {
    await startPlayer();

    final workerPath = (lastHls().config['workerPath']! as JSString).toDart;
    expect(Uri.parse(workerPath).isAbsolute, isTrue);
    expect(
      workerPath,
      endsWith('packages/stream_video_hls/web_files/hls.worker.js'),
    );
  });

  test('a decoder error is recovered once, then fails', () async {
    await startPlayer();
    final hls = lastHls();

    hls.emit(
      HlsJsEvents.error,
      errorData(type: 'mediaError', details: 'bufferAppendError', fatal: true),
    );
    await pumpEventQueue();
    expect(hls.callNames, contains('recoverMediaError'));
    expect(
      events,
      contains(const HlsPlayerRecoverableError('bufferAppendError')),
    );
    // Recovering plays again, which headless Chrome refuses unmuted.
    expect(events.last, const HlsPlayerAutoplayBlocked());

    hls.emit(
      HlsJsEvents.error,
      errorData(type: 'mediaError', details: 'bufferAppendError', fatal: true),
    );
    await pumpEventQueue();
    final failed = events.last as HlsPlayerFailed;
    expect(failed.error.reason, HlsPlaybackErrorReason.decoder);
  });

  test('a missing playlist fails as a source error', () async {
    await startPlayer();
    final hls = lastHls();

    hls.emit(
      HlsJsEvents.error,
      errorData(
        type: 'networkError',
        details: 'manifestLoadError',
        status: 404,
      ),
    );
    await pumpEventQueue();

    expect(hls.callNames, contains('stopLoad'));
    final failed = events.last as HlsPlayerFailed;
    expect(failed.error.reason, HlsPlaybackErrorReason.source);
    expect(failed.error.code, 'manifestLoadError 404');
  });

  test('a non-fatal network error is reported once until playing', () async {
    await startPlayer();
    final hls = lastHls();
    final error = errorData(type: 'networkError', details: 'fragLoadError');

    hls
      ..emit(HlsJsEvents.error, error)
      ..emit(HlsJsEvents.error, error);
    await pumpEventQueue();

    expect(events.whereType<HlsPlayerRecoverableError>(), hasLength(1));
  });

  test(
    'falls back to native playback, or fails, when hls.js does not load',
    () async {
      await startPlayer(loadHlsJs: () async => throw StateError('offline'));

      final native = web.HTMLVideoElement()
          .canPlayType('application/vnd.apple.mpegurl')
          .isNotEmpty;
      final failures = events.whereType<HlsPlayerFailed>();
      if (native) {
        // The browser plays the playlist itself, with CORS for the frame
        // copies. The fake playlist URL may still fail to load.
        final videos = web.document.querySelectorAll('video');
        final video = videos.item(videos.length - 1)! as web.HTMLVideoElement;
        expect(video.src, _url);
        expect(video.crossOrigin, 'anonymous');
        expect(
          failures.map((f) => f.error.code),
          isNot(contains('hlsNotSupported')),
        );
      } else {
        expect(failures.single.error.code, 'hlsJsLoadFailed');
      }
    },
  );

  group('the audio output', () {
    test('switches the video to the device', () async {
      await startPlayer();
      final calls = <String>[];
      stubProperty(
        video(),
        'setSinkId',
        ((JSString id) {
          calls.add(id.toDart);
          return Future<void>.value().toJS;
        }).toJS,
      );

      await player.setAudioOutput('speaker-2');
      await player.setAudioOutput(null);

      expect(calls, ['speaker-2', '']);
    });

    test('throws when the browser refuses the device', () async {
      await startPlayer();
      stubMethod(
        video(),
        'setSinkId',
        "() => Promise.reject(new DOMException('gone', 'NotFoundError'))",
      );

      await expectLater(player.setAudioOutput('gone'), throwsA(anything));
    });
  });

  test('dispose destroys hls.js', () async {
    await startPlayer();
    final hls = lastHls();

    await player.dispose();

    expect(hls.callNames, contains('destroy'));
  });
}
