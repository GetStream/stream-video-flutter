import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/src/background/background_dispatcher.dart';

// Pins the plugin's background dispatcher: it says it listens, then runs each
// push with the functions the handles stand for, and answers what the router
// answered, or an error the plugin releases the push on.

Future<StreamVideo?> _createStreamVideo() async => null;

void _onDispose() {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(backgroundChannelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late List<Map<String, Object?>> runs;
  late bool answer;

  final functions = <int, Function>{1: _createStreamVideo, 2: _onDispose};

  BackgroundDispatcher dispatcher({Map<int, Function>? lookup}) =>
      BackgroundDispatcher(
        channel,
        lookup: (handle) => (lookup ?? functions)[handle],
        runPush: (data, {required createStreamVideo, onDispose}) async {
          runs.add({
            'data': data,
            'createStreamVideo': createStreamVideo,
            'onDispose': onDispose,
          });
          return answer;
        },
      );

  MethodCall push({int factory = 1, int? onDispose = 2}) =>
      MethodCall('handlePush', {
        'data': const {'sender': 'stream.video', 'call_cid': 'default:a'},
        'factory': factory,
        'onDispose': onDispose,
      });

  setUp(() {
    runs = [];
    answer = true;
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('says it listens once its handler is in place', () async {
    final received = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      received.add(call.method);
      return null;
    });

    await dispatcher().start();

    expect(received, ['initialized']);
  });

  test(
    'runs a push with the registered functions and answers the result',
    () async {
      answer = false;

      final result = await dispatcher().handleCall(push());

      expect(result, isFalse);
      expect(runs.single['data'], {
        'sender': 'stream.video',
        'call_cid': 'default:a',
      });
      expect(runs.single['createStreamVideo'], same(_createStreamVideo));
      expect(runs.single['onDispose'], same(_onDispose));
    },
  );

  test('runs without onDispose when none was registered', () async {
    await dispatcher().handleCall(push(onDispose: null));

    expect(runs.single['onDispose'], isNull);
  });

  test('fails, without running, when the registered onDispose cannot be '
      'found', () async {
    await expectLater(
      dispatcher(lookup: {1: _createStreamVideo}).handleCall(push()),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'no-on-dispose'),
      ),
    );
    expect(runs, isEmpty);
  });

  test('by default fails the call when the app cannot build a client, so '
      'the plugin releases the push', () async {
    CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
    addTearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);
    Future<StreamVideo?> failingFactory() async =>
        throw StateError('no credentials');

    final handled =
        BackgroundDispatcher(
          channel,
          lookup: (handle) => {1: failingFactory, 2: _onDispose}[handle],
        ).handleCall(
          const MethodCall('handlePush', {
            'data': {
              'sender': 'stream.video',
              'type': 'call.ring',
              'call_cid': 'default:a',
            },
            'factory': 1,
            'onDispose': 2,
          }),
        );

    await expectLater(handled, throwsA(isA<StateError>()));
  });

  test('fails, without running, when the factory cannot be found', () async {
    await expectLater(
      dispatcher(lookup: {}).handleCall(push()),
      throwsA(isA<PlatformException>()),
    );
    await expectLater(
      dispatcher(lookup: {1: _onDispose}).handleCall(push()),
      throwsA(isA<PlatformException>()),
    );
    expect(runs, isEmpty);
  });

  test('rejects any other method', () async {
    await expectLater(
      dispatcher().handleCall(const MethodCall('other')),
      throwsA(isA<MissingPluginException>()),
    );
  });
}
