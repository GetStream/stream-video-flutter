import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/src/background/background_dispatcher.dart';
import 'package:stream_video_push_notification/stream_video_push_notification.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_method_channel.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_platform_interface.dart';

// Pins what `registerBackgroundHandler` stores: callback handles that resolve
// back to the plugin's dispatcher and the app's functions, on Android only,
// and only for functions a background isolate can find.

@pragma('vm:entry-point')
Future<StreamVideo?> _createStreamVideo() async => null;

@pragma('vm:entry-point')
Future<void> _onDispose() async {}

class _FakePushPlatform extends StreamVideoPushNotificationPlatform {
  final registrations = <Map<String, int?>>[];
  int unregistrations = 0;

  @override
  Future<void> registerBackgroundHandler({
    required int dispatcher,
    required int factory,
    int? onDispose,
  }) async {
    registrations.add({
      'dispatcher': dispatcher,
      'factory': factory,
      'onDispose': onDispose,
    });
  }

  @override
  Future<void> unregisterBackgroundHandler() async => unregistrations++;
}

Function? _resolve(int? handle) => handle == null
    ? null
    : PluginUtilities.getCallbackFromHandle(
        CallbackHandle.fromRawHandle(handle),
      );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakePushPlatform platform;

  setUp(() {
    platform = _FakePushPlatform();
    StreamVideoPushNotificationPlatform.instance = platform;
    CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
  });

  tearDown(() {
    CurrentPlatform.debugCurrentPlatformOverride = null;
  });

  group('registerBackgroundHandler', () {
    test('stores handles of the dispatcher and the app functions', () async {
      await StreamVideoPushHandler.registerBackgroundHandler(
        _createStreamVideo,
        onDispose: _onDispose,
      );

      final stored = platform.registrations.single;
      expect(
        _resolve(stored['dispatcher']),
        same(streamVideoPushBackgroundDispatcher),
      );
      expect(_resolve(stored['factory']), same(_createStreamVideo));
      expect(_resolve(stored['onDispose']), same(_onDispose));
    });

    test('stores no onDispose handle without one', () async {
      await StreamVideoPushHandler.registerBackgroundHandler(
        _createStreamVideo,
      );

      expect(platform.registrations.single['onDispose'], isNull);
    });

    test('throws for a closure and stores nothing', () async {
      Future<StreamVideo?> closure() async => null;

      await expectLater(
        StreamVideoPushHandler.registerBackgroundHandler(closure),
        throwsArgumentError,
      );
      await expectLater(
        StreamVideoPushHandler.registerBackgroundHandler(
          _createStreamVideo,
          onDispose: () {},
        ),
        throwsArgumentError,
      );
      expect(platform.registrations, isEmpty);
    });

    test('does nothing off Android', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;

      await StreamVideoPushHandler.registerBackgroundHandler(
        _createStreamVideo,
      );

      expect(platform.registrations, isEmpty);
    });
  });

  test('unregisterBackgroundHandler forwards to the platform', () async {
    await StreamVideoPushHandler.unregisterBackgroundHandler();

    expect(platform.unregistrations, 1);
  });

  test('unregisterBackgroundHandler does nothing off Android', () async {
    CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;

    await StreamVideoPushHandler.unregisterBackgroundHandler();

    expect(platform.unregistrations, 0);
  });

  group('the method channel', () {
    final channel = MethodChannelStreamVideoPushNotification();
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel.methodChannel, (call) async {
            calls.add(call);
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel.methodChannel, null);
    });

    test('sends the handles, leaving out a missing onDispose', () async {
      await channel.registerBackgroundHandler(dispatcher: 1, factory: 2);
      await channel.registerBackgroundHandler(
        dispatcher: 1,
        factory: 2,
        onDispose: 3,
      );
      await channel.unregisterBackgroundHandler();

      expect(calls.map((call) => call.method), [
        'registerBackgroundHandler',
        'registerBackgroundHandler',
        'unregisterBackgroundHandler',
      ]);
      expect(calls[0].arguments, {'dispatcher': 1, 'factory': 2});
      expect(calls[1].arguments, {
        'dispatcher': 1,
        'factory': 2,
        'onDispose': 3,
      });
    });

    test('sends nothing off Android', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;

      await channel.registerBackgroundHandler(dispatcher: 1, factory: 2);
      await channel.unregisterBackgroundHandler();

      expect(calls, isEmpty);
    });
  });
}
