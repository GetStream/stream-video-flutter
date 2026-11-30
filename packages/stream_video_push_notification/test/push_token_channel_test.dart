import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/src/stream_video_call_event.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_method_channel.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_platform_interface.dart';

// Pins the method channel's side of the native push tokens: what
// `getPushToken` sends and answers, and which `DID_UPDATE_PUSH_TOKEN` events
// reach `onPushTokenUpdated`.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late MethodChannelStreamVideoPushNotification platform;

  setUp(() {
    platform = MethodChannelStreamVideoPushNotification();
  });

  tearDown(() {
    CurrentPlatform.debugCurrentPlatformOverride = null;
    messenger
      ..setMockMethodCallHandler(platform.methodChannel, null)
      ..setMockStreamHandler(platform.eventChannel, null);
  });

  group('getPushToken', () {
    final calls = <MethodCall>[];
    Object? answer;

    setUp(() {
      calls.clear();
      answer = 'token';
      messenger.setMockMethodCallHandler(platform.methodChannel, (call) async {
        calls.add(call);
        return answer;
      });
    });

    test('sends the kind and answers the token', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;

      expect(await platform.getPushToken(PushTokenKind.apns), 'token');
      expect(calls.single.method, 'getPushToken');
      expect(calls.single.arguments, {'kind': 'apns'});
    });

    test('sends the FCM kind on Android', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;

      await platform.getPushToken(PushTokenKind.fcm);
      expect(calls.single.arguments, {'kind': 'fcm'});
    });

    test('answers an empty string when the plugin answers nothing', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      answer = null;

      expect(await platform.getPushToken(PushTokenKind.fcm), isEmpty);
    });

    test('answers an empty string off mobile without asking', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.macOS;

      expect(await platform.getPushToken(PushTokenKind.apns), isEmpty);
      expect(calls, isEmpty);
    });
  });

  group('onPushTokenUpdated', () {
    /// Sends [messages] on the event channel once something listens. The
    /// channel stays open, as it does on device.
    void send(List<Object?> messages) {
      messenger.setMockStreamHandler(
        platform.eventChannel,
        MockStreamHandler.inline(
          onListen: (arguments, events) => messages.forEach(events.success),
        ),
      );
    }

    Map<String, Object?> tokenEvent(Object? body) => {
      'event': Event.actionDidUpdatePushToken.wireName,
      'body': body,
    };

    test('carries the kind and the token of each token event, and nothing '
        'else the channel sends', () async {
      send([
        tokenEvent({'kind': 'apns', 'token': 'APNS'}),
        {
          'event': Event.actionDidUpdateDevicePushTokenVoip.wireName,
          'body': {'deviceTokenVoIP': 'voip'},
        },
        tokenEvent({'kind': 'fcm', 'token': 'fcm'}),
        tokenEvent({'kind': 'somethingNew', 'token': 'x'}),
        tokenEvent({'kind': 'apns'}),
        tokenEvent({'kind': 'apns', 'error': 'no aps-environment entitlement'}),
        tokenEvent({'kind': 1, 'token': 'x'}),
        tokenEvent('not a map'),
        'not a map',
      ]);

      final updates = <PushTokenUpdate>[];
      final subscription = platform.onPushTokenUpdated.listen(updates.add);
      await pumpEventQueue();
      await subscription.cancel();

      expect(updates, [
        (kind: PushTokenKind.apns, token: 'APNS'),
        (kind: PushTokenKind.fcm, token: 'fcm'),
      ]);
    });

    test('reaches its listeners while ringing events are listened to, from '
        'the one channel subscription the native side keeps', () async {
      var listens = 0;
      messenger.setMockStreamHandler(
        platform.eventChannel,
        MockStreamHandler.inline(
          onListen: (arguments, events) {
            listens++;
            events.success(tokenEvent({'kind': 'apns', 'token': 'APNS'}));
          },
        ),
      );

      final ringingEvents = <RingingEvent?>[];
      final updates = <PushTokenUpdate>[];
      final subscriptions = [
        platform.onEvent.listen(ringingEvents.add),
        platform.onPushTokenUpdated.listen(updates.add),
      ];
      await pumpEventQueue();
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }

      expect(listens, 1);
      expect(ringingEvents, [isNull]);
      expect(updates, [(kind: PushTokenKind.apns, token: 'APNS')]);
    });

    test('listens on the channel again after every listener left', () async {
      var listens = 0;
      messenger.setMockStreamHandler(
        platform.eventChannel,
        MockStreamHandler.inline(
          onListen: (arguments, events) {
            listens++;
            events.success(tokenEvent({'kind': 'apns', 'token': 'T$listens'}));
          },
        ),
      );

      final updates = <PushTokenUpdate>[];
      var subscription = platform.onPushTokenUpdated.listen(updates.add);
      await pumpEventQueue();
      await subscription.cancel();

      subscription = platform.onPushTokenUpdated.listen(updates.add);
      await pumpEventQueue();
      await subscription.cancel();

      expect(listens, 2);
      expect(updates.map((update) => update.token), ['T1', 'T2']);
    });

    test('leaves out the errors the channel sends', () async {
      messenger.setMockStreamHandler(
        platform.eventChannel,
        MockStreamHandler.inline(
          onListen: (arguments, events) {
            events
              ..error(code: 'boom')
              ..success(tokenEvent({'kind': 'apns', 'token': 'APNS'}));
          },
        ),
      );

      final errors = <Object>[];
      final updates = <PushTokenUpdate>[];
      final subscription = platform.onPushTokenUpdated.listen(
        updates.add,
        onError: errors.add,
      );
      await pumpEventQueue();
      await subscription.cancel();

      expect(errors, isEmpty);
      expect(updates, [(kind: PushTokenKind.apns, token: 'APNS')]);
    });
  });
}
