@TestOn('browser')
library;

import 'dart:async';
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
    this.date = null;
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
  get playingDate() { return this.date; }
})
''';

extension type _FakeHls(JSObject _) implements JSObject {
  external void emit(String event, JSObject? data);
  external JSArray<JSString> get calls;
  external JSObject get config;
  external set date(JSObject? date);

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

  /// Fires the video event [type], with the video [paused] or not.
  Future<void> videoEvent(String type, {bool paused = false}) async {
    final element = video();
    stubProperty(element, 'paused', paused.toJS);
    element.dispatchEvent(web.Event(type));
    await pumpEventQueue();
  }

  List<HlsPlaybackState> states() => [
    for (final event in events.whereType<HlsPlayerStateChanged>()) event.state,
  ];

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
    stubMethod(
      video(),
      'play',
      "() => Promise.reject(new DOMException('blocked', 'NotAllowedError'))",
    );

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
    // Recovering plays again, which the autoplay policy refuses here.
    expect(events.last, const HlsPlayerAutoplayBlocked());

    hls.emit(
      HlsJsEvents.error,
      errorData(type: 'mediaError', details: 'bufferAppendError', fatal: true),
    );
    await pumpEventQueue();
    final failed = events.last as HlsPlayerFailed;
    expect(failed.error.reason, HlsPlaybackErrorReason.decoder);
  });

  test('a failure message leaves URLs out', () async {
    final throwingClass = globalContext.callMethod<JSFunction>(
      'eval'.toJS,
      '''
(class {
  static isSupported() { return true; }
  constructor() { throw new Error('no playlist at $_url?sig=1'); }
})'''
          .toJS,
    );
    await startPlayer(loadHlsJs: () async => throwingClass as HlsJsClass);

    final failed = events.whereType<HlsPlayerFailed>().single;
    expect(failed.error.code, 'startFailed');
    expect(failed.error.message, contains('no playlist at <url>'));
    expect(failed.error.message, isNot(contains('sig=1')));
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

  test('an error in an hls.js listener is reported as recoverable', () async {
    await startPlayer();

    lastHls().emit(
      HlsJsEvents.error,
      errorData(type: 'otherError', details: 'internalException'),
    );
    await pumpEventQueue();

    expect(events.last, const HlsPlayerRecoverableError('internalException'));
  });

  test('a play the browser accepts reports no autoplay block', () async {
    await startPlayer();
    stubMethod(video(), 'play', '() => Promise.resolve()');

    lastHls().emit(HlsJsEvents.manifestParsed, null);
    await pumpEventQueue();

    expect(events, isNot(contains(const HlsPlayerAutoplayBlocked())));
  });

  group('video events', () {
    test('waiting and seeking load until the video played', () async {
      await startPlayer();

      await videoEvent('waiting');
      await videoEvent('seeking');

      expect(states(), [HlsPlaybackState.loading]);
    });

    test('waiting while paused before playing stays paused', () async {
      await startPlayer();
      await videoEvent('pause', paused: true);

      await videoEvent('waiting', paused: true);

      expect(states(), [HlsPlaybackState.loading, HlsPlaybackState.paused]);
    });

    test('playing is ignored while the video is paused', () async {
      await startPlayer();

      await videoEvent('playing', paused: true);

      expect(states(), [HlsPlaybackState.loading]);
    });

    test(
      'after playing, waiting buffers and a seek ends where the video is',
      () async {
        await startPlayer();
        await videoEvent('playing');

        await videoEvent('waiting');
        await videoEvent('playing');
        await videoEvent('seeking');
        // A seek buffers on its own.
        await videoEvent('waiting');
        stubProperty(video(), 'readyState', 4.toJS);
        await videoEvent('seeked');
        await videoEvent('seeking');
        await videoEvent('seeked', paused: true);
        await videoEvent('ended', paused: true);

        expect(states(), [
          HlsPlaybackState.loading,
          HlsPlaybackState.playing,
          HlsPlaybackState.buffering,
          HlsPlaybackState.playing,
          HlsPlaybackState.seeking,
          HlsPlaybackState.playing,
          HlsPlaybackState.seeking,
          HlsPlaybackState.paused,
          HlsPlaybackState.ended,
        ]);
      },
    );

    test('a seek that ends without enough data waits for playing', () async {
      await startPlayer();
      await videoEvent('playing');
      await videoEvent('seeking');

      stubProperty(video(), 'readyState', 2.toJS);
      await videoEvent('seeked');

      expect(states().last, HlsPlaybackState.seeking);
    });
  });

  group('metrics', () {
    JSObject fragData({
      String id = 'main',
      required int loaded,
      required double duration,
      bool part = false,
    }) => JSObject()
      ..['id'] = id.toJS
      ..['stats'] = (JSObject()..['loaded'] = loaded.toJS)
      ..[part ? 'part' : 'frag'] = (JSObject()..['duration'] = duration.toJS);

    test('sum the main segments and parts buffered', () async {
      await startPlayer();

      lastHls()
        ..emit(HlsJsEvents.fragBuffered, fragData(loaded: 1000, duration: 2))
        ..emit(
          HlsJsEvents.fragBuffered,
          fragData(loaded: 500, duration: 0.5, part: true),
        )
        ..emit(
          HlsJsEvents.fragBuffered,
          fragData(id: 'audio', loaded: 4000, duration: 2),
        )
        ..emit(HlsJsEvents.fragBuffered, fragData(loaded: 0, duration: 2));
      final metrics = await player.metrics();

      expect(metrics.playedBits, 1500 * 8);
      expect(metrics.playedDurationMs, 2500);
    });

    test('carry the program date time hls.js reports', () async {
      await startPlayer();
      final date = DateTime.utc(2026, 12, 11, 10);
      lastHls().date = (globalContext['Date']! as JSFunction)
          .callAsConstructor<JSObject>(date.millisecondsSinceEpoch.toJS);

      final metrics = await player.metrics();

      expect(metrics.programDateTime, date.toLocal());
      expect(metrics.liveEdgeOffsetMs, isNull);
      expect(metrics.bufferLengthMs, 0);
    });

    test('are empty before the player starts', () async {
      player = WebHlsPlayer(
        _url,
        loadHlsJs: () async => fakeClass as HlsJsClass,
      );

      expect(await player.metrics(), const HlsPlayerMetrics());
    });
  });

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

  group('picture in picture', () {
    /// Records the media session's handlers in `globalThis.pipHandlers`.
    const recordHandlers = '''
(() => {
  globalThis.pipHandlers = {};
  navigator.mediaSession.setActionHandler = (action, handler) => {
    globalThis.pipHandlers[action] = handler;
  };
})()
''';

    JSFunction? handler() =>
        (globalContext['pipHandlers']! as JSObject)['enterpictureinpicture']
            as JSFunction?;

    int windowRequests() =>
        (globalContext['pipRequests'] as JSNumber?)?.toDartInt ?? 0;

    /// Gives the video a frame to show and records its window requests.
    void loadVideo() {
      final element = video();
      stubProperty(element, 'readyState', 2.toJS);
      stubMethod(
        element,
        'requestPictureInPicture',
        'function() { globalThis.pipRequests = (globalThis.pipRequests || 0) '
            '+ 1; return Promise.resolve({}); }',
      );
    }

    setUp(() {
      globalContext.callMethod<JSAny?>('eval'.toJS, recordHandlers.toJS);
      globalContext['pipRequests'] = null;
    });

    tearDown(() {
      final session = web.window.navigator.mediaSession as JSObject;
      (globalContext['Reflect']! as JSObject).callMethod<JSAny?>(
        'deleteProperty'.toJS,
        session,
        'setActionHandler'.toJS,
      );
      for (final name in [
        'pictureInPictureEnabled',
        'pictureInPictureElement',
        'exitPictureInPicture',
      ]) {
        (globalContext['Reflect']! as JSObject).callMethod<JSAny?>(
          'deleteProperty'.toJS,
          web.document,
          name.toJS,
        );
      }
    });

    /// Makes the document report [value] for the property [name].
    void stubDocument(String name, JSAny? value) {
      final descriptor = JSObject()
        ..['configurable'] = true.toJS
        ..['value'] = value;
      (globalContext['Object']! as JSObject).callMethod<JSAny?>(
        'defineProperty'.toJS,
        web.document,
        name.toJS,
        descriptor,
      );
    }

    /// Shows the video in a window, which `document.exitPictureInPicture`
    /// closes as [exit], a JS function, says.
    void openWindow(String exit) {
      stubDocument('pictureInPictureElement', video());
      stubDocument(
        'exitPictureInPicture',
        globalContext.callMethod<JSFunction>('eval'.toJS, '($exit)'.toJS),
      );
    }

    test('a request lets the browser open the video in a window', () async {
      await startPlayer();
      loadVideo();

      await player.addPictureInPictureRequest();
      handler()!.callAsFunction(null, JSObject());
      await pumpEventQueue();

      expect(windowRequests(), 1);
    });

    test('a video without a frame yet opens no window', () async {
      await startPlayer();
      stubMethod(
        video(),
        'requestPictureInPicture',
        'function() { globalThis.pipRequests = 1; '
            'return Promise.resolve({}); }',
      );

      await player.addPictureInPictureRequest();
      handler()!.callAsFunction(null, JSObject());
      await pumpEventQueue();

      expect(windowRequests(), 0);
    });

    test('the handler stays until the last request is withdrawn', () async {
      await startPlayer();

      await player.addPictureInPictureRequest();
      await player.addPictureInPictureRequest();
      await player.removePictureInPictureRequest();
      expect(handler(), isNotNull);

      await player.removePictureInPictureRequest();
      expect(handler(), isNull);
    });

    test('the video allows a window only while it is requested', () async {
      await startPlayer();
      expect(video().disablePictureInPicture, isTrue);

      await player.addPictureInPictureRequest();
      expect(video().disablePictureInPicture, isFalse);

      await player.removePictureInPictureRequest();
      expect(video().disablePictureInPicture, isTrue);
    });

    test('a video created after the request allows a window', () async {
      player = WebHlsPlayer(
        _url,
        loadHlsJs: () async => fakeClass as HlsJsClass,
      );
      events = [];
      await player.addPictureInPictureRequest();
      await player.start();
      await pumpEventQueue();

      expect(video().disablePictureInPicture, isFalse);
    });

    test('dispose clears the handler', () async {
      await startPlayer();
      await player.addPictureInPictureRequest();

      await player.dispose();

      expect(handler(), isNull);
    });

    test('a newer player keeps its handler when an older one stops', () async {
      await startPlayer();
      final older = player;
      await older.addPictureInPictureRequest();
      await startPlayer();
      await player.addPictureInPictureRequest();

      await older.dispose();

      expect(handler(), isNotNull);
    });

    test(
      'an older player gets the handler back when the newer one stops',
      () async {
        await startPlayer();
        final older = player;
        await older.addPictureInPictureRequest();
        await startPlayer();
        await player.addPictureInPictureRequest();

        await player.dispose();
        player = older;
        loadVideo();
        handler()!.callAsFunction(null, JSObject());
        await pumpEventQueue();

        expect(windowRequests(), 1);
      },
    );

    test('withdrawing the last request closes the window', () async {
      await startPlayer();
      await player.addPictureInPictureRequest();
      openWindow(
        'function() { globalThis.pipExits = 1; return Promise.resolve(); }',
      );
      globalContext['pipExits'] = null;

      await player.removePictureInPictureRequest();

      expect((globalContext['pipExits'] as JSNumber?)?.toDartInt, 1);
      expect(video().disablePictureInPicture, isTrue);
    });

    test('a request while the window closes keeps the video allowed', () async {
      await startPlayer();
      await player.addPictureInPictureRequest();
      openWindow(
        'function() { return new Promise((resolve) => '
        '{ globalThis.pipCloseWindow = resolve; }); }',
      );

      final removed = player.removePictureInPictureRequest();
      await player.addPictureInPictureRequest();
      (globalContext['pipCloseWindow']! as JSFunction).callAsFunction();
      await removed;

      expect(video().disablePictureInPicture, isFalse);
      expect(handler(), isNotNull);
    });

    test('a browser without picture in picture refuses the request', () async {
      await startPlayer();
      stubDocument('pictureInPictureEnabled', false.toJS);

      await expectLater(
        player.addPictureInPictureRequest(),
        throwsUnsupportedError,
      );
      expect(handler(), isNull);
    });
  });

  test('dispose while hls.js loads stops the start', () async {
    final loading = Completer<HlsJsClass>();
    player = WebHlsPlayer(_url, loadHlsJs: () => loading.future);
    events = [];
    player.events.listen(events.add);
    final videosBefore = web.document.querySelectorAll('video').length;

    final started = player.start();
    await pumpEventQueue();
    await player.dispose();
    loading.complete(fakeClass as HlsJsClass);
    await started;

    expect(fakeClass['last'], isNull);
    expect(web.document.querySelectorAll('video').length, videosBefore);
    expect(events, [const HlsPlayerStateChanged(HlsPlaybackState.loading)]);
  });

  test('dispose destroys hls.js', () async {
    await startPlayer();
    final hls = lastHls();

    await player.dispose();

    expect(hls.callNames, contains('destroy'));
  });
}
