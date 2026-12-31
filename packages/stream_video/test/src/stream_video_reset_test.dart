// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/stream_video.dart';

class MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

void main() {
  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  group('StreamVideo.reset', () {
    late MockPushNotificationManager push;

    StreamVideo installClient() {
      final client = StreamVideo(
        'test-api-key',
        user: const User(id: 'test-user', name: 'Test User'),
        userToken:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiSm9obiBEb2UifQ.hrrtiYCtfs2cowE2sx2dypxoXhsEE8pQl-V6Nq4i8qU',
        options: StreamVideoOptions(autoConnect: false),
        pushNotificationManagerProvider: (_, _) => push,
      );
      addTearDown(client.dispose);
      return client;
    }

    void unregisterDeviceAnswers(Result<None> result) {
      when(push.unregisterDevice).thenAnswer((_) async => result);
    }

    setUp(() {
      push = MockPushNotificationManager();
      when(push.dispose).thenAnswer((_) async {});
      when(push.activeCalls).thenAnswer((_) async => []);
      unregisterDeviceAnswers(const Result.success(none));
    });

    tearDown(StreamVideo.reset);

    test('returns the failure of the disconnect', () async {
      final client = installClient();
      unregisterDeviceAnswers(failureWithError('offline'));

      final result = await StreamVideo.reset(disconnect: true);

      expect(result.isFailure, isTrue);
      // The instance is cleared anyway, so a new client can be created, and
      // the old one can still retry.
      expect(StreamVideo.isInitialized(), isFalse);

      unregisterDeviceAnswers(const Result.success(none));
      expect((await client.disconnect()).isSuccess, isTrue);
      verify(push.unregisterDevice).called(2);
    });

    test('succeeds when the disconnect succeeds', () async {
      installClient();

      final result = await StreamVideo.reset(disconnect: true);

      expect(result.isSuccess, isTrue);
      expect(StreamVideo.isInitialized(), isFalse);
      verify(push.unregisterDevice).called(1);
    });

    test('does not disconnect unless asked to', () async {
      installClient();

      final result = await StreamVideo.reset();

      expect(result.isSuccess, isTrue);
      expect(StreamVideo.isInitialized(), isFalse);
      verifyNever(push.unregisterDevice);
    });

    test('succeeds without a client', () async {
      final result = await StreamVideo.reset(disconnect: true);

      expect(result.isSuccess, isTrue);
    });
  });
}
