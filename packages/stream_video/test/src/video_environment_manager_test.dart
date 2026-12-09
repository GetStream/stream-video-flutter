// ignore_for_file: avoid_redundant_argument_values

import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/globals.dart';
import 'package:stream_video/src/video_environment.dart';
import 'package:stream_video/src/video_environment_collector.dart';
import 'package:stream_video/src/video_environment_manager.dart';
import 'package:stream_video/stream_video.dart';

const _token =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiSm9obiBEb2UifQ.hrrtiYCtfs2cowE2sx2dypxoXhsEE8pQl-V6Nq4i8qU';

const _collected = VideoEnvironment(
  sdkVersion: '1.0.0',
  osName: 'android',
  appName: 'test-app',
  appVersion: '2.3.4',
  osVersion: '17',
  deviceModel: 'Google Pixel 8',
);

void main() {
  tearDown(() {
    VideoEnvironmentCollector.override = null;
  });

  group('VideoEnvironmentManager', () {
    test('collects once for concurrent and later calls', () async {
      var calls = 0;
      VideoEnvironmentCollector.override = () async {
        calls++;
        return _collected;
      };
      final manager = VideoEnvironmentManager();

      await Future.wait([
        manager.collectAndUpdate(),
        manager.ensureCollected(),
        manager.collectAndUpdate(),
      ]);
      await manager.ensureCollected();

      expect(calls, 1);
      expect(manager.environment, _collected);
    });

    test('ensureCollected waits for a running collection', () async {
      final completer = Completer<VideoEnvironment>();
      VideoEnvironmentCollector.override = () => completer.future;
      final manager = VideoEnvironmentManager();

      unawaited(manager.collectAndUpdate());
      var done = false;
      unawaited(manager.ensureCollected().then((_) => done = true));
      await pumpEventQueue();
      expect(done, isFalse);

      completer.complete(_collected);
      await pumpEventQueue();
      expect(done, isTrue);
      expect(manager.xStreamClientHeader, contains('device_model='));
    });

    test(
      'ensureCollected completes with the fallback after a failure',
      () async {
        var calls = 0;
        VideoEnvironmentCollector.override = () async {
          calls++;
          throw Exception('collect failed');
        };
        final manager = VideoEnvironmentManager(
          environment: const VideoEnvironment(sdkVersion: '1.0.0', osName: 'x'),
        );

        await manager.ensureCollected();
        await manager.ensureCollected();

        expect(calls, 1);
        expect(manager.environment.osName, 'x');
        await expectLater(manager.collectAndUpdate(), throwsException);
        expect(calls, 2);
      },
    );

    test('retries a collector that throws synchronously', () async {
      var calls = 0;
      VideoEnvironmentCollector.override = () {
        calls++;
        throw Exception('collect failed');
      };
      final manager = VideoEnvironmentManager();

      await expectLater(manager.collectAndUpdate(), throwsException);
      await expectLater(manager.collectAndUpdate(), throwsException);

      expect(calls, 2);
    });

    test('ensureCollected stops waiting after the timeout', () {
      fakeAsync((async) {
        final completer = Completer<VideoEnvironment>();
        VideoEnvironmentCollector.override = () => completer.future;
        final manager = VideoEnvironmentManager();

        var done = false;
        unawaited(manager.ensureCollected().then((_) => done = true));
        async.elapse(VideoEnvironmentManager.collectionTimeout);
        expect(done, isTrue);

        // Later calls no longer wait, and a late collection still lands.
        var doneAgain = false;
        unawaited(manager.ensureCollected().then((_) => doneAgain = true));
        async.flushMicrotasks();
        expect(doneAgain, isTrue);

        completer.complete(_collected);
        async.flushMicrotasks();
        expect(manager.environment, _collected);
      });
    });
  });

  group('StreamVideo first connect', () {
    late HttpServer server;
    late Completer<Uri> wsRequest;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      videoEnvironmentManager.resetCollection();
      wsRequest = Completer<Uri>();
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) {
        if (!wsRequest.isCompleted) wsRequest.complete(request.uri);
        request.response.statusCode = HttpStatus.notFound;
        unawaited(request.response.close());
      });
    });

    tearDown(() async {
      videoEnvironmentManager.resetCollection();
      await StreamVideo.reset();
      await server.close(force: true);
    });

    // A WS request over loopback can take longer than the event queue.
    Future<void> waitForStrayRequest() =>
        Future<void>.delayed(const Duration(milliseconds: 200));

    test(
      'a disconnect during the wait keeps StreamVideo disconnected',
      () async {
        final collection = Completer<VideoEnvironment>();
        VideoEnvironmentCollector.override = () => collection.future;

        final streamVideo = StreamVideo.create(
          'test-api-key',
          user: User.regular(userId: 'test-user'),
          userToken: _token,
          options: StreamVideoOptions(
            autoConnect: false,
            coordinatorWsUrl:
                'ws://${server.address.host}:${server.port}/video/connect',
          ),
        );

        final connect = streamVideo.connect();
        await pumpEventQueue();
        await streamVideo.disconnect();

        collection.complete(_collected);
        expect(await connect, isA<Failure>());
        await pumpEventQueue();
        expect(streamVideo.state.connection.value.isDisconnected, isTrue);
        await waitForStrayRequest();
        expect(wsRequest.isCompleted, isFalse);
      },
    );

    test('a dispose during the wait keeps the WS closed', () async {
      final collection = Completer<VideoEnvironment>();
      VideoEnvironmentCollector.override = () => collection.future;

      final streamVideo = StreamVideo.create(
        'test-api-key',
        user: User.regular(userId: 'test-user'),
        userToken: _token,
        options: StreamVideoOptions(
          autoConnect: false,
          coordinatorWsUrl:
              'ws://${server.address.host}:${server.port}/video/connect',
        ),
      );

      final connect = streamVideo.connect();
      await pumpEventQueue();
      await streamVideo.dispose();

      collection.complete(_collected);
      expect(await connect, isA<Failure>());
      await pumpEventQueue();
      expect(streamVideo.state.connection.value.isConnected, isFalse);
      await waitForStrayRequest();
      expect(wsRequest.isCompleted, isFalse);
    });

    test(
      'a token failure after a disconnect keeps StreamVideo disconnected',
      () async {
        final token = Completer<String>();

        final streamVideo = StreamVideo.create(
          'test-api-key',
          user: User.regular(userId: 'test-user'),
          tokenLoader: (_) => token.future,
          options: StreamVideoOptions(
            autoConnect: false,
            coordinatorWsUrl:
                'ws://${server.address.host}:${server.port}/video/connect',
          ),
        );

        final connect = streamVideo.connect();
        await pumpEventQueue();
        await streamVideo.disconnect();

        token.completeError(Exception('token fetch failed'));
        expect(await connect, isA<Failure>());
        await pumpEventQueue();
        expect(streamVideo.state.connection.value.isDisconnected, isTrue);
      },
    );

    test('a stale connect keeps a newer connect connecting', () async {
      final collection = Completer<VideoEnvironment>();
      VideoEnvironmentCollector.override = () => collection.future;

      final streamVideo = StreamVideo.create(
        'test-api-key',
        user: User.regular(userId: 'test-user'),
        userToken: _token,
        options: StreamVideoOptions(
          autoConnect: false,
          coordinatorWsUrl:
              'ws://${server.address.host}:${server.port}/video/connect',
        ),
      );

      unawaited(streamVideo.connect());
      await pumpEventQueue();
      await streamVideo.disconnect();
      unawaited(streamVideo.connect());
      await pumpEventQueue();

      collection.complete(_collected);
      // The newer connect reaches the server after the stale one gave up.
      await wsRequest.future.timeout(const Duration(seconds: 5));
      expect(streamVideo.state.connection.value.isConnecting, isTrue);
    });

    test('sends the collected environment in X-Stream-Client', () async {
      final collection = Completer<VideoEnvironment>();
      VideoEnvironmentCollector.override = () => collection.future;

      final streamVideo = StreamVideo.create(
        'test-api-key',
        user: User.regular(userId: 'test-user'),
        userToken: _token,
        options: StreamVideoOptions(
          autoConnect: false,
          coordinatorWsUrl:
              'ws://${server.address.host}:${server.port}/video/connect',
        ),
      );

      // Connect before the collection finishes.
      unawaited(streamVideo.connect());
      await pumpEventQueue();
      await waitForStrayRequest();
      expect(wsRequest.isCompleted, isFalse);

      collection.complete(_collected);
      final uri = await wsRequest.future.timeout(const Duration(seconds: 5));

      final header = uri.queryParameters['X-Stream-Client'];
      expect(header, contains('app=test-app'));
      expect(header, contains('app_version=2.3.4'));
      expect(header, contains('os=android 17'));
      expect(header, contains('device_model=Google Pixel 8'));
    });
  });
}
