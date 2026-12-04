import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_push_notification/src/background/background_push_router.dart';

// Pins what the router answers when the app's factory throws: false for the
// app's own handler, an error for the plugin's background engine, which then
// hands the push back.

const _ringingPush = {
  'sender': 'stream.video',
  'type': 'call.ring',
  'call_cid': 'default:a',
};

void main() {
  late BackgroundPushRouter router;
  late int disposed;

  setUp(() {
    router = BackgroundPushRouter(ownsClientLifecycle: () => true);
    disposed = 0;
  });

  Future<bool> handle({required bool rethrowStartFailure}) => router.handle(
    Map.of(_ringingPush),
    createStreamVideo: () async => throw StateError('no credentials'),
    onDispose: () => disposed++,
    rethrowStartFailure: rethrowStartFailure,
  );

  test('answers false by default', () async {
    expect(await handle(rethrowStartFailure: false), isFalse);
    expect(disposed, 1);
  });

  test('rethrows for the plugin, after cleaning up', () async {
    await expectLater(
      handle(rethrowStartFailure: true),
      throwsA(isA<StateError>()),
    );
    expect(disposed, 1);
  });

  test('a factory that finds nobody logged in is not a failure', () async {
    final handled = await router.handle(
      Map.of(_ringingPush),
      createStreamVideo: () async => null,
      onDispose: () => disposed++,
      rethrowStartFailure: true,
    );

    expect(handled, isFalse);
    expect(disposed, 1);
  });
}
