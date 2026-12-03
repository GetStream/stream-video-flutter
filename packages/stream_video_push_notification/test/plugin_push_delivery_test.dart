import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: implementation_imports
import 'package:stream_video/src/core/client_state.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/stream_video_push_notification.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_method_channel.dart';
import 'package:stream_video_push_notification/stream_video_push_notification_platform_interface.dart';

// Pins the Dart side of the plugin's own push delivery on Android: the
// manager taking foreground pushes, the method channel carrying them, and the
// app's own Firebase handler leaving alone a push the plugin ran.

class _FakePushPlatform extends StreamVideoPushNotificationPlatform {
  final handlers = <PushHandler>[];
  final removed = <PushHandler>[];
  PushClaim claim = PushClaim.unknown;
  Exception? claimError;
  final claimQueries = <({String callCid, String? type})>[];

  @override
  Future<void> init(Map<String, dynamic> pushConfiguration) async {}

  @override
  Future<List<CallData>> activeCalls() async => const [];

  @override
  Stream<RingingEvent?> get onEvent => const Stream.empty();

  @override
  Future<String?> getPushToken(PushTokenKind kind) async =>
      kind == PushTokenKind.voip ? 'token' : null;

  @override
  Future<List<String>> telecomCallCids() async => const [];

  @override
  void setPushHandler(PushHandler handler) => handlers.add(handler);

  @override
  void removePushHandler(PushHandler handler) => removed.add(handler);

  @override
  Future<PushClaim> pushClaim({required String callCid, String? type}) async {
    claimQueries.add((callCid: callCid, type: type));
    if (claimError case final error?) throw error;
    return claim;
  }
}

class _MockCoordinatorClient extends Mock implements CoordinatorClient {}

// ignore: subtype_of_sealed_class
class _MockStreamVideo extends Mock implements StreamVideo {
  @override
  StreamVideoOptions get options => StreamVideoOptions();

  @override
  Future<void> dispose() =>
      noSuchMethod(Invocation.method(#dispose, const [])) as Future<void>;
}

class _MockClientState extends Mock implements ClientState {}

// ignore: subtype_of_sealed_class
class _MockRinging extends Mock implements RingingFlowCoordinator {}

const _ringingPush = {
  'sender': 'stream.video',
  'type': 'call.ring',
  'call_cid': 'default:a',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakePushPlatform platform;

  setUp(() {
    platform = _FakePushPlatform();
    StreamVideoPushNotificationPlatform.instance = platform;
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    CurrentPlatform.debugCurrentPlatformOverride = null;
  });

  group('the manager', () {
    late _MockStreamVideo streamVideo;
    late _MockRinging ringing;

    setUp(() {
      streamVideo = _MockStreamVideo();
      ringing = _MockRinging();
      final state = _MockClientState();
      when(() => state.activeCalls).thenAnswer(
        (_) => MutableStateEmitter<List<Call>>(const <Call>[]),
      );
      when(() => state.outgoingCall).thenAnswer(
        (_) => MutableStateEmitter<Call?>(null),
      );
      when(() => streamVideo.state).thenReturn(state);
      when(() => streamVideo.ringing).thenReturn(ringing);
      when(
        () => ringing.handleRingingFlowNotifications(any()),
      ).thenAnswer((_) async => true);
    });

    StreamVideoPushNotificationManager createManager() =>
        StreamVideoPushNotificationManager.create(
          iosPushProvider: const StreamVideoPushProvider.apn(name: 'apn'),
          androidPushProvider: const StreamVideoPushProvider.firebase(
            name: 'fcm',
          ),
        )(_MockCoordinatorClient(), streamVideo);

    test(
      'on Android takes foreground pushes into its client until disposed',
      () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;

        final manager = createManager();
        await pumpEventQueue();

        final handler = platform.handlers.single;
        expect(await handler(Map.of(_ringingPush)), isTrue);
        verify(
          () => ringing.handleRingingFlowNotifications(_ringingPush),
        ).called(1);

        await manager.dispose();
        expect(platform.removed.single, same(handler));
      },
    );
  });

  group('handleBackgroundMessage on Android', () {
    var built = 0;

    setUp(() {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      built = 0;
    });

    Future<bool> handle(Map<String, dynamic> data) =>
        StreamVideoPushHandler.handleBackgroundMessage(
          data,
          createStreamVideo: () async {
            built++;
            return null;
          },
        );

    test(
      'answers true for a push the plugin handled, without running it',
      () async {
        platform.claim = PushClaim.handled;

        expect(await handle(Map.of(_ringingPush)), isTrue);
        expect(built, 0);
        expect(platform.claimQueries.single, (
          callCid: 'default:a',
          type: 'call.ring',
        ));
      },
    );

    test(
      'answers false for a push the plugin ran and did not handle',
      () async {
        platform.claim = PushClaim.unhandled;

        expect(await handle(Map.of(_ringingPush)), isFalse);
        expect(built, 0);
      },
    );

    test('handles a push the plugin left to it or never took', () async {
      platform.claim = PushClaim.unknown;

      await handle(Map.of(_ringingPush));

      expect(built, 1);
    });

    test('handles a push the plugin could not be asked about', () async {
      platform.claimError = MissingPluginException('no pushClaim');
      await handle(Map.of(_ringingPush));

      platform.claimError = PlatformException(code: 'error');
      await handle(Map.of(_ringingPush));

      expect(built, 2);
    });

    test("does not ask about a push the plugin doesn't route", () async {
      await handle(const {'sender': 'other'});
      await handle({..._ringingPush, 'type': 'call.notification'});

      expect(platform.claimQueries, isEmpty);
    });
  });

  group('the method channel', () {
    final channel = MethodChannelStreamVideoPushNotification();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    Object? claimAnswer;

    setUp(() {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      calls.clear();
      claimAnswer = 'handled';
      messenger.setMockMethodCallHandler(channel.methodChannel, (call) async {
        calls.add(call);
        return call.method == 'pushClaim' ? claimAnswer : null;
      });
    });

    tearDown(() {
      channel.methodChannel.setMethodCallHandler(null);
      messenger.setMockMethodCallHandler(channel.methodChannel, null);
    });

    /// Sends a call from the native side, as the plugin does, and decodes the
    /// answer.
    Future<Object?> fromNative(MethodCall call) async {
      const codec = StandardMethodCodec();
      ByteData? reply;
      await messenger.handlePlatformMessage(
        channel.methodChannel.name,
        codec.encodeMethodCall(call),
        (data) => reply = data,
      );
      return reply == null ? null : codec.decodeEnvelope(reply!);
    }

    test('passes the native pushes to the handler', () async {
      final received = <Map<String, dynamic>>[];
      channel.setPushHandler((data) async {
        received.add(data);
        return true;
      });

      final answer = await fromNative(
        const MethodCall('handlePush', _ringingPush),
      );

      expect(answer, isTrue);
      expect(received, [_ringingPush]);
      expect(calls, isEmpty);
    });

    test('without a handler answers no push, so the plugin runs it '
        'itself', () async {
      expect(
        await fromNative(const MethodCall('handlePush', _ringingPush)),
        isNull,
      );
    });

    test('removes only the handler that is taking the pushes', () async {
      Future<bool> mine(Map<String, dynamic> _) async => true;
      Future<bool> other(Map<String, dynamic> _) async => true;
      channel.setPushHandler(mine);

      channel.removePushHandler(other);
      expect(
        await fromNative(const MethodCall('handlePush', _ringingPush)),
        isTrue,
      );

      channel.removePushHandler(mine);
      expect(
        await fromNative(const MethodCall('handlePush', _ringingPush)),
        isNull,
      );
    });

    test('asks about a push by its call and type', () async {
      expect(
        await channel.pushClaim(callCid: 'default:a', type: 'call.ring'),
        PushClaim.handled,
      );
      expect(calls.single.arguments, {
        'callCid': 'default:a',
        'type': 'call.ring',
      });

      claimAnswer = 'something new';
      expect(
        await channel.pushClaim(callCid: 'default:a'),
        PushClaim.unknown,
      );
    });

    test('does nothing off Android', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;

      channel.setPushHandler((_) async => true);
      expect(await channel.pushClaim(callCid: 'default:a'), PushClaim.unknown);

      expect(calls, isEmpty);
      expect(
        await fromNative(const MethodCall('handlePush', _ringingPush)),
        isNull,
      );
    });
  });
}
