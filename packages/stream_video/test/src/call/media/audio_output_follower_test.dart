import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/src/call/media/audio_output_follower.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../../../fixtures/fake_webrtc_engine.dart';
import '../../../test_helpers.dart';
import '../fixtures/call_test_helpers.dart';

void main() {
  const speaker = RtcMediaDevice(
    id: 'speaker',
    label: 'speaker',
    groupId: 'speaker',
    kind: RtcMediaDeviceKind.audioOutput,
  );
  const bluetooth = RtcMediaDevice(
    id: 'bluetooth',
    label: 'Headset',
    groupId: 'bluetooth',
    kind: RtcMediaDeviceKind.audioOutput,
  );

  late CallStateNotifier stateManager;
  late BehaviorSubject<List<RtcMediaDevice>> devices;
  late List<RtcMediaDevice> switched;
  late Result<None> Function(RtcMediaDevice) switchResult;
  late Future<void> outputSet;
  late AndroidAudioOutputFollower follower;

  setUp(() {
    // Tells a Bluetooth headset from the built-in outputs.
    registerWebRtcEngine(FakeWebRtcEngine());
    stateManager = CallStateNotifier(createTestCallState())
      ..participantSetAudioOutputDevice(device: speaker);
    devices = BehaviorSubject();
    addTearDown(devices.close);
    final notifier = MockRtcMediaDeviceNotifier();
    when(() => notifier.onDeviceChange).thenAnswer((_) => devices.stream);

    switched = [];
    switchResult = (_) => const Result.success(none);
    outputSet = Future.value();
    follower = AndroidAudioOutputFollower(
      stateManager: stateManager,
      rtcMediaDeviceNotifier: () => notifier,
      setOutput:
          (device, {required routeSystem, required selectedByUser}) async {
            switched.add(device);
            final result = switchResult(device);
            if (result.isSuccess) {
              stateManager
                ..participantSetAudioOutputDevice(device: device)
                ..audioOutputSelectedByUser = selectedByUser;
            }
            return result;
          },
      nameOutput: (device) =>
          stateManager.participantSetAudioOutputDevice(device: device),
      defaultOutputOf: (outputs) =>
          outputs.where((it) => it.isExternal).firstOrNull ?? speaker,
      outputSet: () => outputSet,
      logger: taggedLogger(tag: 'test'),
    );
  });

  test('takes up a headset listed while a rejoin could not switch, once the '
      'next session starts it', () async {
    follower.start();
    // The rejoin's session cannot switch outputs yet.
    switchResult = (_) => failureWithError('Call not connected');
    devices.add([speaker, bluetooth]);
    await pumpEventQueue();
    expect(switched, [bluetooth]);

    switchResult = (_) => const Result.success(none);
    follower.start();
    await pumpEventQueue();

    expect(switched, [bluetooth, bluetooth]);
    expect(stateManager.callState.audioOutputDevice, bluetooth);
  });

  test('a start after the stop listens no more', () async {
    follower
      ..start()
      ..stop()
      ..start();

    devices.add([speaker, bluetooth]);
    await pumpEventQueue();

    expect(switched, isEmpty);
    expect(devices.hasListener, isFalse);
  });

  test('takes up a headset listed while a rejoin could not switch, also '
      'after the user picked an output', () async {
    stateManager.audioOutputSelectedByUser = true;
    follower.start();
    devices.add([speaker]);
    await pumpEventQueue();
    switchResult = (_) => failureWithError('Call not connected');
    devices.add([speaker, bluetooth]);
    await pumpEventQueue();

    switchResult = (_) => const Result.success(none);
    follower.start();
    await pumpEventQueue();

    expect(stateManager.callState.audioOutputDevice, bluetooth);
  });

  test('follows a list that arrives while an output is being set once it '
      'is set', () async {
    follower.start();
    devices.add([speaker]);
    await pumpEventQueue();

    // The user picks the speaker while a headset connects.
    final set = Completer<void>();
    outputSet = set.future;
    devices.add([speaker, bluetooth]);
    await pumpEventQueue();
    expect(switched, isEmpty);

    stateManager.audioOutputSelectedByUser = true;
    set.complete();
    await pumpEventQueue();

    expect(switched, [bluetooth]);
    expect(stateManager.callState.audioOutputDevice, bluetooth);
  });

  test('a list waiting for an output being set is not followed once '
      'stopped', () async {
    final set = Completer<void>();
    outputSet = set.future;
    follower.start();
    devices.add([speaker, bluetooth]);
    await pumpEventQueue();

    follower.stop();
    set.complete();
    await pumpEventQueue();

    expect(switched, isEmpty);
  });

  test('a Bluetooth headset the user picked is not listed while another '
      'one is', () async {
    const otherBluetooth = RtcMediaDevice(
      id: 'bluetooth',
      label: 'Other headset',
      groupId: 'bluetooth',
      kind: RtcMediaDeviceKind.audioOutput,
    );
    stateManager
      ..participantSetAudioOutputDevice(device: bluetooth)
      ..audioOutputSelectedByUser = true;
    follower.start();
    devices.add([speaker, otherBluetooth]);
    await pumpEventQueue();

    expect(switched, [otherBluetooth]);
  });
}
