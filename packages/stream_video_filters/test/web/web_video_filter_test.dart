@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_dart_webrtc/stream_dart_webrtc.dart'
    show MediaStreamTrackWeb, MediaStreamWeb;
import 'package:stream_video_filters/web.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;
import 'package:web/web.dart' as web;

/// A live video track drawn on a canvas, so no camera is needed.
web.MediaStreamTrack _canvasTrack() {
  final canvas = web.HTMLCanvasElement()
    ..width = 2
    ..height = 2;
  final track = canvas.captureStream().getVideoTracks().toDart.first;
  (canvas.getContext('2d')! as web.CanvasRenderingContext2D).fillRect(
    0,
    0,
    2,
    2,
  );
  return track;
}

rtc.MediaStreamFilterInput _input(web.MediaStream stream) =>
    rtc.MediaStreamFilterInput(
      stream: MediaStreamWeb(stream, 'local'),
      source: rtc.MediaStreamFilterSource.camera,
    );

const _stopDetails = rtc.MediaStreamFilterStopDetails(
  reason: rtc.MediaStreamFilterStopReason.chainChanged,
);

void main() {
  test('stops the processing and the output one second after the filter', () {
    fakeAsync((async) {
      final camera = _canvasTrack();
      final output = _canvasTrack();
      var stops = 0;
      final filter = CustomWebVideoFilter(
        'test',
        process: (_) async => WebVideoProcessing(output, stop: () => stops++),
      );

      late rtc.MediaStreamFilterResult result;
      unawaited(
        filter
            .apply(_input(web.MediaStream([camera].toJS)))
            .then((it) => result = it),
      );
      async.flushMicrotasks();
      expect(
        (result.output.getVideoTracks().single as MediaStreamTrackWeb)
            .jsTrack
            .id,
        output.id,
      );

      result.stop!(_stopDetails);
      async.elapse(const Duration(milliseconds: 999));
      expect(stops, 0);
      expect(output.readyState, 'live');

      async.elapse(const Duration(milliseconds: 1));
      expect(stops, 1);
      expect(output.readyState, 'ended');
      expect(camera.readyState, 'live');
      camera.stop();
    });
  });

  test('stops the output without a stop callback', () {
    fakeAsync((async) {
      final output = _canvasTrack();
      final filter = CustomWebVideoFilter(
        'test',
        process: (_) async => WebVideoProcessing(output),
      );

      late rtc.MediaStreamFilterResult result;
      unawaited(
        filter
            .apply(_input(web.MediaStream([_canvasTrack()].toJS)))
            .then((it) => result = it),
      );
      async.flushMicrotasks();
      result.stop!(_stopDetails);
      async.elapse(const Duration(seconds: 1));

      expect(output.readyState, 'ended');
    });
  });

  test('stops the output when the stop callback throws', () {
    fakeAsync((async) {
      final output = _canvasTrack();
      final filter = CustomWebVideoFilter(
        'test',
        process: (_) async => WebVideoProcessing(
          output,
          stop: () => throw StateError('stop failed'),
        ),
      );

      late rtc.MediaStreamFilterResult result;
      unawaited(
        filter
            .apply(_input(web.MediaStream([_canvasTrack()].toJS)))
            .then((it) => result = it),
      );
      async.flushMicrotasks();
      result.stop!(_stopDetails);
      async.elapse(const Duration(seconds: 1));

      expect(output.readyState, 'ended');
    });
  });

  test('leaves the camera running when the output is the camera track', () {
    fakeAsync((async) {
      final camera = _canvasTrack();
      final filter = CustomWebVideoFilter(
        'test',
        process: (input) async => WebVideoProcessing(input),
      );

      late rtc.MediaStreamFilterResult result;
      unawaited(
        filter
            .apply(_input(web.MediaStream([camera].toJS)))
            .then((it) => result = it),
      );
      async.flushMicrotasks();
      result.stop!(_stopDetails);
      async.elapse(const Duration(seconds: 1));

      expect(camera.readyState, 'live');
      camera.stop();
    });
  });

  test(
    'returns the input without a video track, and does not process it',
    () async {
      var processed = false;
      final filter = CustomWebVideoFilter(
        'test',
        process: (input) async {
          processed = true;
          return WebVideoProcessing(input);
        },
      );
      final input = _input(web.MediaStream());

      final result = await filter.apply(input);

      expect(result.output, same(input.stream));
      expect(processed, isFalse);
    },
  );
}
