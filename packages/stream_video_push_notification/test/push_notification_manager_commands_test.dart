// The commands under test are deprecated forwarders.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/stream_video_push_notification.dart';

class _MockSdkManager extends Mock
    implements StreamVideoPushNotificationManager {}

/// A manager of the app's own without the commands.
class _AppManager extends PushNotificationManager {
  @override
  Stream<RingingEvent> get onCallEvent => const Stream.empty();

  @override
  Future<Result<None>> registerDevice() async => const Result.success(none);

  @override
  Future<Result<None>> unregisterDevice() async => const Result.success(none);

  @override
  Future<void> showIncomingCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
    Duration? ringTimeout,
  }) async {}

  @override
  Future<void> showMissedCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
  }) async {}

  @override
  Future<void> onRingEnded(String cid) async {}

  @override
  Future<void> onCallLeft(String cid) async {}

  @override
  Future<void> setCallMutedByCid(String cid, bool isMuted) async {}

  @override
  Future<List<CallData>> activeCalls() async => const [];

  @override
  Future<void> dispose() async {}
}

/// A manager of the app's own with every command.
class _AppManagerWithCommands extends _AppManager {
  final calls = <String>[];

  Future<void> startOutgoingCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
  }) async => calls.add('startOutgoingCall $uuid $callCid $callerName');

  Future<void> muteCall(String uuid, {bool isMuted = true}) async =>
      calls.add('muteCall $uuid $isMuted');

  Future<void> holdCall(String uuid, {bool isOnHold = true}) async =>
      calls.add('holdCall $uuid $isOnHold');

  Future<void> endCall(String uuid) async => calls.add('endCall $uuid');

  Future<void> endCallByCid(String cid, {bool silent = false}) async =>
      calls.add('endCallByCid $cid $silent');

  Future<void> endAllCalls() async => calls.add('endAllCalls');

  Future<void> setCallConnected(String uuid) async =>
      calls.add('setCallConnected $uuid');

  Future<String?> getDevicePushTokenVoIP() async => 'app-token';
}

/// A manager of the app's own whose command answers without a future.
class _SyncAppManager extends _AppManager {
  String? getDevicePushTokenVoIP() => 'sync-token';
}

/// A manager of the app's own whose command fails inside.
class _FailingAppManager extends _AppManager {
  Future<void> endAllCalls() async {
    const dynamic native = null;
    // A failure inside the command itself.
    // ignore: avoid_dynamic_calls
    await native.endAll();
  }
}

Future<void> _callEveryCommand(PushNotificationManager manager) async {
  await manager.startOutgoingCall(
    uuid: 'u',
    callCid: 'default:c',
    callerName: 'Ada',
    hasVideo: false,
  );
  await manager.muteCall('u', isMuted: false);
  await manager.holdCall('u');
  await manager.endCall('u');
  await manager.endCallByCid('default:c', silent: true);
  await manager.endAllCalls();
  await manager.setCallConnected('u');
}

void main() {
  test('the commands reach the SDK manager', () async {
    final sdk = _MockSdkManager();
    when(
      () => sdk.startOutgoingCall(
        uuid: any(named: 'uuid'),
        callCid: any(named: 'callCid'),
        avatar: any(named: 'avatar'),
        handle: any(named: 'handle'),
        callerName: any(named: 'callerName'),
        hasVideo: any(named: 'hasVideo'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => sdk.muteCall(any(), isMuted: any(named: 'isMuted')),
    ).thenAnswer((_) async {});
    when(
      () => sdk.holdCall(any(), isOnHold: any(named: 'isOnHold')),
    ).thenAnswer((_) async {});
    when(() => sdk.endCall(any())).thenAnswer((_) async {});
    when(
      () => sdk.endCallByCid(any(), silent: any(named: 'silent')),
    ).thenAnswer((_) async {});
    when(sdk.endAllCalls).thenAnswer((_) async {});
    when(() => sdk.setCallConnected(any())).thenAnswer((_) async {});
    when(sdk.getDevicePushTokenVoIP).thenAnswer((_) async => 'token');
    final PushNotificationManager manager = sdk;

    await _callEveryCommand(manager);

    verify(
      () => sdk.startOutgoingCall(
        uuid: 'u',
        callCid: 'default:c',
        callerName: 'Ada',
        hasVideo: false,
      ),
    ).called(1);
    verify(() => sdk.muteCall('u', isMuted: false)).called(1);
    verify(() => sdk.holdCall('u')).called(1);
    verify(() => sdk.endCall('u')).called(1);
    verify(() => sdk.endCallByCid('default:c', silent: true)).called(1);
    verify(sdk.endAllCalls).called(1);
    verify(() => sdk.setCallConnected('u')).called(1);
    expect(await manager.getDevicePushTokenVoIP(), 'token');
  });

  test("an app's manager that has the commands gets them", () async {
    final app = _AppManagerWithCommands();
    final PushNotificationManager manager = app;

    await _callEveryCommand(manager);

    expect(app.calls, [
      'startOutgoingCall u default:c Ada',
      'muteCall u false',
      'holdCall u true',
      'endCall u',
      'endCallByCid default:c true',
      'endAllCalls',
      'setCallConnected u',
    ]);
    expect(await manager.getDevicePushTokenVoIP(), 'app-token');
  });

  test("an error inside an app's command reaches the caller", () async {
    final PushNotificationManager manager = _FailingAppManager();

    await expectLater(manager.endAllCalls(), throwsNoSuchMethodError);
  });

  test("an app's command may answer with a plain value", () async {
    final PushNotificationManager manager = _SyncAppManager();

    expect(await manager.getDevicePushTokenVoIP(), 'sync-token');
  });

  test("an app's manager without the commands gets nothing done and no "
      'token', () async {
    final PushNotificationManager manager = _AppManager();

    await _callEveryCommand(manager);

    expect(await manager.getDevicePushTokenVoIP(), isNull);
  });
}
