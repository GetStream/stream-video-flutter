import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/src/manager/push_token_source.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_platform_interface.dart';

// Pins where the APNs and FCM token sources read from: the token the plugin
// answers for their kind, on the platform that issues it, and for APNs every
// token the plugin sends on the event channel.

class _FakePushPlatform extends StreamVideoPushNotificationPlatform {
  final tokens = <PushTokenKind, String>{};
  final asked = <PushTokenKind>[];

  /// When set, a read waits for it.
  Completer<void>? readGate;

  // Closed in the test's tearDown.
  // ignore: close_sinks
  final updates = StreamController<PushTokenUpdate>.broadcast();

  @override
  Stream<PushTokenUpdate> get onPushTokenUpdated => updates.stream;

  @override
  Future<String> getPushToken(PushTokenKind kind) async {
    asked.add(kind);
    await readGate?.future;
    return tokens[kind] ?? '';
  }
}

void main() {
  late _FakePushPlatform platform;

  setUp(() {
    platform = _FakePushPlatform();
    StreamVideoPushNotificationPlatform.instance = platform;
  });

  tearDown(() async {
    CurrentPlatform.debugCurrentPlatformOverride = null;
    await platform.updates.close();
  });

  /// What [source] emits while the platform sends [sent], and whether the
  /// stream ended by then.
  Future<({List<String> tokens, bool done})> collect(
    PushTokenSource source, [
    Iterable<PushTokenUpdate> sent = const [],
  ]) async {
    final tokens = <String>[];
    var done = false;
    final subscription = source.tokens.listen(
      tokens.add,
      onDone: () => done = true,
    );
    await pumpEventQueue();
    for (final update in sent) {
      platform.updates.add(update);
      await pumpEventQueue();
    }
    await subscription.cancel();
    return (tokens: tokens, done: done);
  }

  group('ApnsTokenSource', () {
    setUp(() {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
    });

    test('reads the APNs token the plugin stored', () async {
      platform.tokens[PushTokenKind.apns] = 'APNS';

      expect(await const ApnsTokenSource().token(), 'APNS');
      expect(platform.asked, [PushTokenKind.apns]);
    });

    test('has none before APNs issued one', () async {
      expect(await const ApnsTokenSource().token(), isNull);
    });

    test('emits the stored token, then each APNs token the plugin sends, '
        'leaving out other kinds and empty ones', () async {
      platform.tokens[PushTokenKind.apns] = 'STORED';

      final result = await collect(const ApnsTokenSource(), [
        (kind: PushTokenKind.fcm, token: 'fcm'),
        (kind: PushTokenKind.apns, token: ''),
        (kind: PushTokenKind.apns, token: 'ISSUED'),
      ]);

      expect(result.tokens, ['STORED', 'ISSUED']);
      expect(result.done, isFalse);
    });

    test('a token APNs issues after the read is the first emitted', () async {
      final result = await collect(const ApnsTokenSource(), [
        (kind: PushTokenKind.apns, token: 'ISSUED'),
      ]);

      expect(result.tokens, ['ISSUED']);
    });

    test('is null and empty off iOS, without asking the plugin', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      platform.tokens[PushTokenKind.apns] = 'APNS';

      expect(await const ApnsTokenSource().token(), isNull);
      final result = await collect(const ApnsTokenSource(), [
        (kind: PushTokenKind.apns, token: 'ISSUED'),
      ]);
      expect(result.tokens, isEmpty);
      expect(platform.asked, isEmpty);
    });
  });

  group('FcmTokenSource', () {
    setUp(() {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
    });

    test('reads the FCM token the plugin reads from Firebase', () async {
      platform.tokens[PushTokenKind.fcm] = 'fcm-token';

      expect(await const FcmTokenSource().token(), 'fcm-token');
      expect(platform.asked, [PushTokenKind.fcm]);
    });

    test('has none when Firebase issued none', () async {
      expect(await const FcmTokenSource().token(), isNull);
    });

    test('ends after the current token, so the next registration reads it '
        'again', () async {
      platform.tokens[PushTokenKind.fcm] = 'fcm-token';

      final result = await collect(const FcmTokenSource(), [
        (kind: PushTokenKind.fcm, token: 'sent'),
      ]);

      expect(result.tokens, ['fcm-token']);
      expect(result.done, isTrue);
    });

    test('is null off Android, without asking the plugin', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
      platform.tokens[PushTokenKind.fcm] = 'fcm-token';

      expect(await const FcmTokenSource().token(), isNull);
      expect(platform.asked, isEmpty);
    });

    test('a read the plugin never answers fails after the timeout', () {
      fakeAsync((async) {
        platform.readGate = Completer<void>();
        Object? error;
        unawaited(
          const FcmTokenSource().token().then<void>(
            (_) {},
            onError: (Object e) {
              error = e;
            },
          ),
        );

        async.elapse(nativeTokenReadTimeout - const Duration(seconds: 1));
        expect(error, isNull);

        async.elapse(const Duration(seconds: 1));
        expect(error, isA<TimeoutException>());
      });
    });
  });
}
