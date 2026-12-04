import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/src/manager/push_token_source.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_platform_interface.dart';

// Pins where the VoIP, APNs and FCM token sources read from: the token the
// plugin answers for their kind, on the platform that issues it, and for VoIP
// and APNs every token the plugin sends on the event channel.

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
  Future<String?> getPushToken(PushTokenKind kind) async {
    asked.add(kind);
    await readGate?.future;
    return tokens[kind];
  }

  /// What [receivesPushTokenUpdates] answers, unless [receivesError] is set.
  bool receives = false;
  Exception? receivesError;

  @override
  Future<bool> receivesPushTokenUpdates(PushTokenKind kind) async {
    if (receivesError case final error?) throw error;
    return receives;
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

  group('VoIPTokenSource', () {
    setUp(() {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
    });

    test('emits the stored token, then each VoIP token the plugin sends, '
        'leaving out other kinds and the empty one of an invalidated '
        'token', () async {
      platform.tokens[PushTokenKind.voip] = 'stored';

      final result = await collect(const VoIPTokenSource(), [
        (kind: PushTokenKind.apns, token: 'APNS'),
        (kind: PushTokenKind.voip, token: 'first'),
        (kind: PushTokenKind.voip, token: ''),
        (kind: PushTokenKind.voip, token: 'second'),
      ]);

      expect(result.tokens, ['stored', 'first', 'second']);
      expect(result.done, isFalse);
      expect(platform.asked, [PushTokenKind.voip]);
    });

    test('a token that comes back after another one is emitted again, and '
        'a repeat of the last one is not', () async {
      platform.tokens[PushTokenKind.voip] = 'A';

      final result = await collect(const VoIPTokenSource(), [
        (kind: PushTokenKind.voip, token: 'A'),
        (kind: PushTokenKind.voip, token: 'B'),
        (kind: PushTokenKind.voip, token: 'B'),
        (kind: PushTokenKind.voip, token: 'A'),
      ]);

      expect(result.tokens, ['A', 'B', 'A']);
    });

    test('an empty token the platform answers counts as none', () async {
      platform.tokens[PushTokenKind.voip] = '';

      expect(await const VoIPTokenSource().token(), isNull);
    });

    test('a token PushKit issues before one was stored is the first '
        'emitted', () async {
      final result = await collect(const VoIPTokenSource(), [
        (kind: PushTokenKind.voip, token: 'first'),
      ]);

      expect(result.tokens, ['first']);
    });

    test('a refresh sent while the stored token is read follows it', () async {
      platform
        ..tokens[PushTokenKind.voip] = 'stored'
        ..readGate = Completer<void>();

      final tokens = <String>[];
      final subscription = const VoIPTokenSource().tokens.listen(tokens.add);
      await pumpEventQueue();

      platform.updates.add((kind: PushTokenKind.voip, token: 'rotated'));
      await pumpEventQueue();
      expect(tokens, isEmpty);

      platform.readGate!.complete();
      await pumpEventQueue();
      await subscription.cancel();

      expect(tokens, ['stored', 'rotated']);
    });

    test('is null and empty off iOS, without asking the plugin', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      platform.tokens[PushTokenKind.voip] = 'stored';

      expect(await const VoIPTokenSource().token(), isNull);
      final result = await collect(const VoIPTokenSource(), [
        (kind: PushTokenKind.voip, token: 'first'),
      ]);
      expect(result.tokens, isEmpty);
      expect(platform.asked, isEmpty);
    });
  });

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

    test('ends after the current token when the plugin hears no refresh, so '
        'the next registration reads it again', () async {
      platform.tokens[PushTokenKind.fcm] = 'fcm-token';

      final result = await collect(const FcmTokenSource(), [
        (kind: PushTokenKind.fcm, token: 'sent'),
      ]);

      expect(result.tokens, ['fcm-token']);
      expect(result.done, isTrue);
    });

    test('follows the FCM tokens the plugin hears Firebase issue', () async {
      platform
        ..tokens[PushTokenKind.fcm] = 'fcm-token'
        ..receives = true;

      final result = await collect(const FcmTokenSource(), [
        (kind: PushTokenKind.fcm, token: 'fcm-token'),
        (kind: PushTokenKind.apns, token: 'APNS'),
        (kind: PushTokenKind.fcm, token: ''),
        (kind: PushTokenKind.fcm, token: 'refreshed'),
      ]);

      expect(result.tokens, ['fcm-token', 'refreshed']);
      expect(result.done, isFalse);
    });

    test('keeps a token issued while the current one is read', () async {
      platform
        ..tokens[PushTokenKind.fcm] = 'fcm-token'
        ..receives = true
        ..readGate = Completer<void>();

      final tokens = <String>[];
      final subscription = const FcmTokenSource().tokens.listen(tokens.add);
      await pumpEventQueue();
      platform.updates.add((kind: PushTokenKind.fcm, token: 'refreshed'));
      platform.readGate!.complete();
      await pumpEventQueue();
      await subscription.cancel();

      expect(tokens, ['fcm-token', 'refreshed']);
    });

    test('ends without a token, so the next registration reads again, even '
        'when the plugin hears refreshes', () async {
      platform.receives = true;

      final result = await collect(const FcmTokenSource(), [
        (kind: PushTokenKind.fcm, token: 'refreshed'),
      ]);

      expect(result.tokens, isEmpty);
      expect(result.done, isTrue);
    });

    test('ends after the current token when the plugin cannot say', () async {
      platform
        ..tokens[PushTokenKind.fcm] = 'fcm-token'
        ..receivesError = PlatformException(code: 'error');

      final result = await collect(const FcmTokenSource(), [
        (kind: PushTokenKind.fcm, token: 'refreshed'),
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
