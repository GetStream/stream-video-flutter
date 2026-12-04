// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_flutter/src/platform/flutter_video_platform.dart';
import 'package:stream_video_flutter/src/plugin_registrant.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart';

void main() {
  tearDown(StreamVideoPlatform.debugUnregister);

  test('registers the WebRTC plugin engine', () {
    WebRtcEngine.debugUnregister();

    StreamVideoFlutterRegistrant.registerWith();

    expect(WebRtcEngine.instance, isA<NativeWebRtcEngine>());
  });

  test('keeps an engine registered before it', () {
    final engine = NativeWebRtcEngine();
    WebRtcEngine.instance = engine;

    StreamVideoFlutterRegistrant.registerWith();

    expect(WebRtcEngine.instance, same(engine));
  });

  test('registers the Flutter platform services', () {
    StreamVideoPlatform.debugUnregister();

    StreamVideoFlutterRegistrant.registerWith();

    expect(StreamVideoPlatform.instance, isA<FlutterVideoPlatform>());
  });

  test('keeps platform services registered before it', () {
    final platform = _CustomPlatform();
    StreamVideoPlatform.instance = platform;

    StreamVideoFlutterRegistrant.registerWith();

    expect(StreamVideoPlatform.instance, same(platform));
  });
}

final class _CustomPlatform extends StreamVideoPlatform {}
