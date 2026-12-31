import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/webrtc/rtc_manager.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;

import '../../fixtures/fake_webrtc_engine.dart';
import '../../fixtures/webrtc_capabilities.dart';
import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';
import 'fixtures/connection_harness.dart';
import 'fixtures/data.dart';

class _MockRtcManager extends Mock implements RtcManager {
  @override
  Future<void> dispose() async {}
}

class _MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

class _FakeMediaStreamTrack extends Fake implements rtc.MediaStreamTrack {
  @override
  bool enabled = true;
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  group('Call applies its connect options', () {
    late MockCallSession callSession;
    late MockPermissionsManager permissionManager;

    // The default mock never runs the callback that applies the connect
    // options, so the session has to hand it an rtc manager itself.
    void startInvokesRtcManagerCreated() {
      when(
        () => callSession.start(
          reconnectDetails: any(named: 'reconnectDetails'),
          onRtcManagerCreatedCallback: any(
            named: 'onRtcManagerCreatedCallback',
          ),
          isAnonymousUser: any(named: 'isAnonymousUser'),
          capabilities: any(named: 'capabilities'),
          unifiedSessionId: any(named: 'unifiedSessionId'),
          clientEventRetryCount: any(named: 'clientEventRetryCount'),
        ),
      ).thenAnswer((invocation) async {
        final onCreated =
            invocation.namedArguments[const Symbol(
                  'onRtcManagerCreatedCallback',
                )]
                as FutureOr<void> Function(RtcManager)?;

        await onCreated?.call(_MockRtcManager());

        return Result.success((
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        ));
      });
    }

    setUp(() {
      callSession = setupMockCallSession();
      permissionManager = MockPermissionsManager();

      for (final permission in CallPermission.values) {
        when(
          () => permissionManager.hasPermission(permission),
        ).thenReturn(true);
      }

      startInvokesRtcManagerCreated();
    });

    Future<Call> joinWith(
      CallConnectOptions connectOptions, {
      CallHost? streamVideo,
      RtcMediaDeviceNotifier? rtcMediaDeviceNotifier,
    }) async {
      final call = createTestCall(
        streamVideo: streamVideo,
        permissionManager: permissionManager,
        sessionFactory: setupMockSessionFactory(callSession: callSession),
        rtcMediaDeviceNotifier: rtcMediaDeviceNotifier,
      );
      // Cancels the stats sends the published tracks schedule.
      addTearDown(call.dispose);

      await call.join(connectOptions: connectOptions);
      // The connect options are applied unawaited, so let them settle.
      await pumpEventQueue();

      return call;
    }

    group('a device turned off while the options are applied', () {
      late Completer<void> cameraOpens;
      late MockRtcLocalTrack track;

      // Turning a device off fails until it was turned on, as without a track.
      void stubDevices() {
        cameraOpens = Completer<void>();
        track = MockRtcLocalTrack();
        when(() => track.mediaTrack).thenReturn(_FakeMediaStreamTrack());

        var cameraOpened = false;
        when(
          () => callSession.setCameraEnabled(
            any(),
            constraints: any(named: 'constraints'),
          ),
        ).thenAnswer((invocation) async {
          if (invocation.positionalArguments.first as bool) {
            await cameraOpens.future;
            cameraOpened = true;
          }
          return cameraOpened
              ? Result.success(track)
              : failureWithError('Track not found');
        });

        var microphoneOpened = false;
        when(
          () => callSession.setMicrophoneEnabled(
            any(),
            constraints: any(named: 'constraints'),
            stopTrackOnMute: any(named: 'stopTrackOnMute'),
          ),
        ).thenAnswer((invocation) async {
          if (invocation.positionalArguments.first as bool) {
            microphoneOpened = true;
          }
          return microphoneOpened
              ? Result.success(track)
              : failureWithError('Track not found');
        });
      }

      List<bool> microphoneCalls() => verify(
        () => callSession.setMicrophoneEnabled(
          captureAny(),
          constraints: any(named: 'constraints'),
          stopTrackOnMute: any(named: 'stopTrackOnMute'),
        ),
      ).captured.cast<bool>();

      setUp(stubDevices);

      test('keeps a microphone whose turn has not come closed', () async {
        final call = await joinWith(
          CallConnectOptions(
            camera: TrackOption.enabled(),
            microphone: TrackOption.enabled(),
          ),
        );

        final result = await call.setMicrophoneEnabled(enabled: false);
        expect(result.isSuccess, isTrue);
        expect(call.connectOptions.microphone.isDisabled, isTrue);

        cameraOpens.complete();
        await pumpEventQueue();

        expect(microphoneCalls(), [false]);
        expect(call.connectOptions.microphone.isDisabled, isTrue);
        expect(call.connectOptions.camera.isEnabled, isTrue);
      });

      test('opens a microphone that was turned on again', () async {
        final call = await joinWith(
          CallConnectOptions(
            camera: TrackOption.enabled(),
            microphone: TrackOption.enabled(),
          ),
        );

        await call.setMicrophoneEnabled(enabled: false);
        await call.setMicrophoneEnabled(enabled: true);
        cameraOpens.complete();
        await pumpEventQueue();

        // Opened once, by the apply.
        expect(microphoneCalls(), [false, true]);
        expect(call.connectOptions.microphone.isEnabled, isTrue);
      });

      test('turns off a camera that was still opening', () async {
        final call = await joinWith(
          CallConnectOptions(camera: TrackOption.enabled()),
        );

        final result = await call.setCameraEnabled(enabled: false);
        expect(result.isSuccess, isTrue);

        cameraOpens.complete();
        await pumpEventQueue();

        final calls = verify(
          () => callSession.setCameraEnabled(
            captureAny(),
            constraints: any(named: 'constraints'),
          ),
        ).captured;
        expect(calls, [true, false]);
        expect(call.connectOptions.camera.isDisabled, isTrue);
      });

      test('opens a camera turned on while the early mute runs', () async {
        final muting = Completer<void>();
        final calls = <bool>[];
        when(
          () => callSession.setCameraEnabled(
            any(),
            constraints: any(named: 'constraints'),
          ),
        ).thenAnswer((invocation) async {
          final enabled = invocation.positionalArguments.first as bool;
          calls.add(enabled);
          if (calls.length == 1) await cameraOpens.future;
          if (!enabled) await muting.future;
          return Result.success(track);
        });
        final call = await joinWith(
          CallConnectOptions(camera: TrackOption.enabled()),
        );

        await call.setCameraEnabled(enabled: false);
        cameraOpens.complete();
        await pumpEventQueue();
        expect(calls, [true, false]);

        final turnedOn = call.setCameraEnabled(enabled: true);
        muting.complete();
        expect((await turnedOn).isSuccess, isTrue);
        await pumpEventQueue();

        // The on reached the session, and nothing turned it off after.
        expect(calls, [true, false, true]);
      });

      test('shows a microphone turned on again as off when it cannot be '
          'opened', () async {
        final call = await joinWith(
          CallConnectOptions(
            camera: TrackOption.enabled(),
            microphone: TrackOption.enabled(),
          ),
        );
        when(
          () => callSession.setMicrophoneEnabled(
            any(),
            constraints: any(named: 'constraints'),
            stopTrackOnMute: any(named: 'stopTrackOnMute'),
          ),
        ).thenAnswer((_) async => failureWithError('permission denied'));

        await call.setMicrophoneEnabled(enabled: false);
        await call.setMicrophoneEnabled(enabled: true);
        cameraOpens.complete();
        await pumpEventQueue();

        expect(call.connectOptions.microphone.isDisabled, isTrue);
        expect(
          call.state.value.localParticipant?.isAudioEnabled ?? false,
          isFalse,
        );
      });

      test('leaves a track the app sets later on', () async {
        final call = await joinWith(
          CallConnectOptions(camera: TrackOption.enabled()),
        );
        await call.setCameraEnabled(enabled: false);
        cameraOpens.complete();
        await pumpEventQueue();
        clearInteractions(callSession);

        final later = MockRtcLocalTrack();
        when(() => later.trackType).thenReturn(SfuTrackType.video);
        when(() => later.mediaTrack).thenReturn(_FakeMediaStreamTrack());
        when(
          () => later.mediaConstraints,
        ).thenReturn(const CameraConstraints());
        when(
          () => callSession.setLocalTrack(later),
        ).thenAnswer((_) async => const Result.success(none));
        await call.setLocalTrack(later);

        expect(
          verify(
            () => callSession.setCameraEnabled(
              captureAny(),
              constraints: any(named: 'constraints'),
            ),
          ).captured,
          [true],
        );
        expect(call.connectOptions.camera.isEnabled, isTrue);
      });

      test('stops a track the app provided for it', () async {
        final provided = MockRtcLocalTrack();
        when(provided.stop).thenAnswer((_) async {});
        when(() => provided.trackType).thenReturn(SfuTrackType.audio);
        final call = await joinWith(
          CallConnectOptions(
            camera: TrackOption.enabled(),
            microphone: TrackOption.provided(provided),
          ),
        );

        await call.setMicrophoneEnabled(enabled: false);
        cameraOpens.complete();
        await pumpEventQueue();

        verify(provided.stop).called(1);
        verifyNever(() => callSession.setLocalTrack(provided));
      });

      test('still fails for a microphone that is off once the options are '
          'applied', () async {
        final call = await joinWith(
          CallConnectOptions(microphone: TrackOption.disabled()),
        );

        final result = await call.setMicrophoneEnabled(enabled: false);

        expect(result.isFailure, isTrue);
      });
    });

    // A refused apply leaves the device off. The intent has to come down with
    // it: a control that reads it while no track has been reported would
    // otherwise draw the device as live for the rest of the call, and refuse
    // to toggle, having no track to mute.
    test(
      'drops the microphone intent when the call refuses to send audio',
      () async {
        when(
          () => permissionManager.hasPermission(CallPermission.sendAudio),
        ).thenReturn(false);

        final call = await joinWith(
          CallConnectOptions(microphone: TrackOption.enabled()),
        );

        expect(call.connectOptions.microphone, isA<TrackDisabled>());
        expect(call.connectOptions.microphone.isDisabled, isTrue);
      },
    );

    test(
      'drops the camera intent when the call refuses to send video',
      () async {
        when(
          () => permissionManager.hasPermission(CallPermission.sendVideo),
        ).thenReturn(false);

        final call = await joinWith(
          CallConnectOptions(camera: TrackOption.enabled()),
        );

        expect(call.connectOptions.camera, isA<TrackDisabled>());
        expect(call.connectOptions.camera.isDisabled, isTrue);
      },
    );

    test('leaves the other device alone when only one is refused', () async {
      when(
        () => permissionManager.hasPermission(CallPermission.sendAudio),
      ).thenReturn(false);

      when(
        () => callSession.setCameraEnabled(
          any(),
          constraints: any(named: 'constraints'),
        ),
      ).thenAnswer((_) async => Result.success(MockRtcLocalTrack()));

      final call = await joinWith(
        CallConnectOptions(
          microphone: TrackOption.enabled(),
          camera: TrackOption.enabled(),
        ),
      );

      expect(call.connectOptions.microphone, isA<TrackDisabled>());
      expect(call.connectOptions.camera.isDisabled, isFalse);
    });

    test('keeps the intent when the apply succeeds', () async {
      when(
        () => callSession.setMicrophoneEnabled(
          any(),
          constraints: any(named: 'constraints'),
          stopTrackOnMute: any(named: 'stopTrackOnMute'),
        ),
      ).thenAnswer((_) async => Result.success(MockRtcLocalTrack()));

      final call = await joinWith(
        CallConnectOptions(microphone: TrackOption.enabled()),
      );

      expect(call.connectOptions.microphone.isDisabled, isFalse);
    });

    test('off iOS, picks the audio output after publishing', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      addTearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);
      overrideWebRtcCapabilities(platform: PlatformType.android);
      // The stats reporter reads the thermal state on Android.
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      for (final channel in ['thermal', 'thermal/events']) {
        messenger.setMockMethodCallHandler(
          MethodChannel(channel),
          (_) async => null,
        );
        addTearDown(
          () => messenger.setMockMethodCallHandler(
            MethodChannel(channel),
            null,
          ),
        );
      }

      when(
        () => callSession.setMicrophoneEnabled(
          any(),
          constraints: any(named: 'constraints'),
          stopTrackOnMute: any(named: 'stopTrackOnMute'),
        ),
      ).thenAnswer((_) async => Result.success(MockRtcLocalTrack()));
      when(
        () => callSession.setAudioOutputDevice(any()),
      ).thenAnswer((_) async => const Result.success(none));

      const speaker = RtcMediaDevice(
        id: 'speaker',
        label: 'Speaker',
        kind: RtcMediaDeviceKind.audioOutput,
      );
      await joinWith(
        CallConnectOptions(
          microphone: TrackOption.enabled(),
          audioOutputDevice: speaker,
        ),
      );

      verifyInOrder([
        () => callSession.setMicrophoneEnabled(
          true,
          constraints: any(named: 'constraints'),
          stopTrackOnMute: any(named: 'stopTrackOnMute'),
        ),
        () => callSession.setAudioOutputDevice(speaker),
      ]);
    });

    group('mirrors the audio output to the push manager', () {
      const speaker = RtcMediaDevice(
        id: 'speaker',
        label: 'Speaker',
        kind: RtcMediaDeviceKind.audioOutput,
      );

      late _MockPushNotificationManager pushManager;
      late MockCallHost streamVideo;

      setUp(() {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
        overrideWebRtcCapabilities(platform: PlatformType.android);
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        for (final channel in ['thermal', 'thermal/events']) {
          messenger.setMockMethodCallHandler(
            MethodChannel(channel),
            (_) async => null,
          );
        }
        addTearDown(() {
          CurrentPlatform.debugCurrentPlatformOverride = null;
          for (final channel in ['thermal', 'thermal/events']) {
            messenger.setMockMethodCallHandler(MethodChannel(channel), null);
          }
        });

        pushManager = _MockPushNotificationManager();
        when(
          () => pushManager.setCallAudioOutputDeviceByCid(any(), any()),
        ).thenAnswer((_) async {});
        streamVideo = setupMockCallHost();
        when(() => streamVideo.pushNotificationManager).thenReturn(pushManager);
      });

      test('once the call uses it, by the call cid', () async {
        when(
          () => callSession.setAudioOutputDevice(any()),
        ).thenAnswer((_) async => const Result.success(none));

        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );

        verify(
          () => pushManager.setCallAudioOutputDeviceByCid(
            call.callCid.value,
            speaker,
          ),
        ).called(1);
      });

      test('not when the call could not use it', () async {
        when(
          () => callSession.setAudioOutputDevice(any()),
        ).thenAnswer((_) async => failureWithError('no such device'));

        await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );

        verifyNever(
          () => pushManager.setCallAudioOutputDeviceByCid(any(), any()),
        );
      });

      test('without letting a failure reach the caller', () async {
        when(
          () => callSession.setAudioOutputDevice(any()),
        ).thenAnswer((_) async => const Result.success(none));
        when(
          () => pushManager.setCallAudioOutputDeviceByCid(any(), any()),
        ).thenThrow(StateError('Telecom is gone'));

        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );
        final result = await call.setAudioOutputDevice(speaker);

        expect(result.isSuccess, isTrue);
      });
    });

    group('follows the output the system routes the call to', () {
      const speaker = RtcMediaDevice(
        id: 'speaker',
        label: 'Speaker',
        kind: RtcMediaDeviceKind.audioOutput,
      );
      const bluetooth = RtcMediaDevice(
        id: 'bluetooth',
        label: 'Headset',
        groupId: 'bluetooth',
        kind: RtcMediaDeviceKind.audioOutput,
      );

      late _MockPushNotificationManager pushManager;
      late MockCallHost streamVideo;

      setUp(() {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
        overrideWebRtcCapabilities(platform: PlatformType.android);
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        for (final channel in ['thermal', 'thermal/events']) {
          messenger.setMockMethodCallHandler(
            MethodChannel(channel),
            (_) async => null,
          );
        }
        addTearDown(() {
          CurrentPlatform.debugCurrentPlatformOverride = null;
          for (final channel in ['thermal', 'thermal/events']) {
            messenger.setMockMethodCallHandler(MethodChannel(channel), null);
          }
        });

        pushManager = _MockPushNotificationManager();
        when(
          () => pushManager.setCallAudioOutputDeviceByCid(any(), any()),
        ).thenAnswer((_) async {});
        streamVideo = setupMockCallHost();
        when(() => streamVideo.pushNotificationManager).thenReturn(pushManager);
        when(
          () => callSession.setAudioOutputDevice(any()),
        ).thenAnswer((_) async => const Result.success(none));
      });

      test('once joined, in WebRTC, the call state and the connect options, '
          'without routing the system again', () async {
        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );

        await call.followSystemAudioOutput(bluetooth);

        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);
        expect(call.state.value.audioOutputDevice, bluetooth);
        expect(call.connectOptions.audioOutputDevice, bluetooth);
        verifyNever(
          () => pushManager.setCallAudioOutputDeviceByCid(any(), bluetooth),
        );
      });

      test('not while the join has yet to apply its own output', () async {
        // The join applies its options unawaited; the audio input, applied
        // just before the output, holds them up.
        const microphone = RtcMediaDevice(
          id: 'microphone',
          label: 'Microphone',
          kind: RtcMediaDeviceKind.audioInput,
        );
        final input = Completer<Result<None>>();
        when(
          () => callSession.setAudioInputDevice(any()),
        ).thenAnswer((_) => input.future);
        final call = await joinWith(
          const CallConnectOptions(
            audioInputDevice: microphone,
            audioOutputDevice: speaker,
          ),
          streamVideo: streamVideo,
        );

        // Telecom's default route, before the join asked for its own.
        await call.followSystemAudioOutput(bluetooth);
        input.complete(const Result.success(none));
        await pumpEventQueue();

        verifyNever(() => callSession.setAudioOutputDevice(bluetooth));
        verify(() => callSession.setAudioOutputDevice(speaker)).called(1);
        expect(call.state.value.audioOutputDevice, speaker);
      });

      test('a move from one Bluetooth headset to another', () async {
        const otherHeadset = RtcMediaDevice(
          id: 'bluetooth',
          label: 'Other headset',
          groupId: 'bluetooth',
          kind: RtcMediaDeviceKind.audioOutput,
        );
        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );
        await call.followSystemAudioOutput(bluetooth);

        await call.followSystemAudioOutput(otherHeadset);

        expect(call.state.value.audioOutputDevice?.label, 'Other headset');
        expect(call.connectOptions.audioOutputDevice?.label, 'Other headset');
      });

      test('not again for the output it already follows', () async {
        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );
        await call.followSystemAudioOutput(bluetooth);

        await call.followSystemAudioOutput(bluetooth);

        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);
      });

      test('names the output WebRTC cannot switch to yet, and tries WebRTC '
          'again on its next report', () async {
        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );
        when(
          () => callSession.setAudioOutputDevice(bluetooth),
        ).thenAnswer((_) async => failureWithError('not listed yet'));

        await call.followSystemAudioOutput(bluetooth);

        expect(call.state.value.audioOutputDevice, bluetooth);
        expect(call.connectOptions.audioOutputDevice, bluetooth);

        when(
          () => callSession.setAudioOutputDevice(bluetooth),
        ).thenAnswer((_) async => const Result.success(none));
        await call.followSystemAudioOutput(bluetooth);
        await call.followSystemAudioOutput(bluetooth);

        // The failed switch, its retry, and nothing once WebRTC is on it.
        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(2);
      });

      test('tries WebRTC again once it lists the output it could not switch '
          'to', () async {
        final devices = StreamController<List<RtcMediaDevice>>.broadcast();
        addTearDown(devices.close);
        final notifier = setupMockRtcMediaDeviceNotifier();
        when(() => notifier.onDeviceChange).thenAnswer((_) => devices.stream);
        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
          rtcMediaDeviceNotifier: notifier,
        );
        when(
          () => callSession.setAudioOutputDevice(bluetooth),
        ).thenAnswer((_) async => failureWithError('not listed yet'));
        await call.followSystemAudioOutput(bluetooth);

        // A list without the headset changes nothing.
        devices.add([speaker]);
        await pumpEventQueue();
        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);

        when(
          () => callSession.setAudioOutputDevice(bluetooth),
        ).thenAnswer((_) async => const Result.success(none));
        devices.add([speaker, bluetooth]);
        await pumpEventQueue();
        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);

        // Once WebRTC is on it, a later list does not switch again.
        devices.add([speaker, bluetooth]);
        await pumpEventQueue();
        verifyNever(() => callSession.setAudioOutputDevice(bluetooth));
        expect(call.state.value.audioOutputDevice, bluetooth);
      });

      test('the last of the reports that arrive while one is followed, '
          'after it', () async {
        const wiredHeadset = RtcMediaDevice(
          id: 'wired-headset',
          label: 'wired-headset',
          groupId: 'wired-headset',
          kind: RtcMediaDeviceKind.audioOutput,
        );
        const earpiece = RtcMediaDevice(
          id: 'earpiece',
          label: 'earpiece',
          groupId: 'earpiece',
          kind: RtcMediaDeviceKind.audioOutput,
        );
        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );
        final firstSwitch = Completer<Result<None>>();
        when(
          () => callSession.setAudioOutputDevice(bluetooth),
        ).thenAnswer((_) => firstSwitch.future);

        final first = call.followSystemAudioOutput(bluetooth);
        await pumpEventQueue();
        unawaited(call.followSystemAudioOutput(earpiece));
        final last = call.followSystemAudioOutput(wiredHeadset);
        await pumpEventQueue();

        verifyNever(() => callSession.setAudioOutputDevice(wiredHeadset));

        firstSwitch.complete(failureWithError('not listed yet'));
        await first;
        await last;

        verifyNever(() => callSession.setAudioOutputDevice(earpiece));
        verify(() => callSession.setAudioOutputDevice(wiredHeadset)).called(1);
        expect(call.state.value.audioOutputDevice, wiredHeadset);
        expect(call.connectOptions.audioOutputDevice, wiredHeadset);
      });

      test('not off Android', () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
        overrideWebRtcCapabilities(platform: PlatformType.ios);
        final call = await joinWith(
          const CallConnectOptions(audioOutputDevice: speaker),
          streamVideo: streamVideo,
        );
        clearInteractions(callSession);

        await call.followSystemAudioOutput(bluetooth);

        verifyNever(() => callSession.setAudioOutputDevice(any()));

        expect(call.state.value.audioOutputDevice, speaker);
      });
    });

    group('picks its default output again as Android lists outputs', () {
      const speaker = RtcMediaDevice(
        id: 'speaker',
        label: 'speaker',
        groupId: 'speaker',
        kind: RtcMediaDeviceKind.audioOutput,
      );
      const earpiece = RtcMediaDevice(
        id: 'earpiece',
        label: 'earpiece',
        groupId: 'earpiece',
        kind: RtcMediaDeviceKind.audioOutput,
      );
      const bluetooth = RtcMediaDevice(
        id: 'bluetooth',
        label: 'Headset',
        groupId: 'bluetooth',
        kind: RtcMediaDeviceKind.audioOutput,
      );

      late StreamController<List<RtcMediaDevice>> devices;
      late MockRtcMediaDeviceNotifier notifier;

      setUp(() {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
        overrideWebRtcCapabilities(platform: PlatformType.android);
        // Tells a Bluetooth headset from the built-in outputs.
        registerWebRtcEngine(FakeWebRtcEngine());
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        for (final channel in ['thermal', 'thermal/events']) {
          messenger.setMockMethodCallHandler(
            MethodChannel(channel),
            (_) async => null,
          );
        }
        addTearDown(() {
          CurrentPlatform.debugCurrentPlatformOverride = null;
          for (final channel in ['thermal', 'thermal/events']) {
            messenger.setMockMethodCallHandler(MethodChannel(channel), null);
          }
        });

        devices = StreamController<List<RtcMediaDevice>>.broadcast();
        addTearDown(devices.close);
        notifier = setupMockRtcMediaDeviceNotifier();
        when(() => notifier.onDeviceChange).thenAnswer((_) => devices.stream);
        when(() => notifier.enumerateDevicesFor(any())).thenAnswer(
          (_) async => const Result.success([speaker, earpiece]),
        );
        when(
          () => callSession.setAudioOutputDevice(any()),
        ).thenAnswer((_) async => const Result.success(none));
      });

      Future<Call> join([
        CallConnectOptions connectOptions = const CallConnectOptions(),
      ]) => joinWith(connectOptions, rtcMediaDeviceNotifier: notifier);

      Future<void> list(List<RtcMediaDevice> outputs) async {
        devices.add(outputs);
        await pumpEventQueue();
      }

      test('a headset that connects takes over the speaker the settings '
          'ask for', () async {
        final call = await join();
        verify(() => callSession.setAudioOutputDevice(speaker)).called(1);

        await list([speaker, earpiece, bluetooth]);

        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);
        expect(call.state.value.audioOutputDevice, bluetooth);
        expect(call.connectOptions.audioOutputDevice, bluetooth);
      });

      test('the speaker comes back once the headset disconnects', () async {
        final call = await join();
        await list([speaker, earpiece, bluetooth]);
        clearInteractions(callSession);

        await list([speaker, earpiece]);

        verify(() => callSession.setAudioOutputDevice(speaker)).called(1);
        expect(call.state.value.audioOutputDevice, speaker);
      });

      test('a list with the output in use changes nothing', () async {
        await join();
        clearInteractions(callSession);

        await list([speaker, earpiece]);

        verifyNever(() => callSession.setAudioOutputDevice(any()));
      });

      test('a headset that connects takes over an output the user picked, '
          'as on iOS', () async {
        final call = await join();
        // What the notifier replays to the new listener.
        await list([speaker, earpiece]);
        await call.setAudioOutputDevice(earpiece);
        clearInteractions(callSession);

        await list([speaker, earpiece, bluetooth]);

        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);
        expect(call.state.value.audioOutputDevice, bluetooth);
      });

      test(
        'an output the user picked stays while no headset connects',
        () async {
          final call = await join();
          await list([speaker, earpiece, bluetooth]);
          await call.setAudioOutputDevice(speaker);
          clearInteractions(callSession);

          // Another change that lists the same headset.
          await list([speaker, earpiece, bluetooth]);

          verifyNever(() => callSession.setAudioOutputDevice(any()));
          expect(call.state.value.audioOutputDevice, speaker);
        },
      );

      test('a headset the user picked that disconnects hands back to the '
          'default, and takes over again as it reconnects', () async {
        final call = await join();
        await list([speaker, earpiece, bluetooth]);
        await call.setAudioOutputDevice(bluetooth);
        clearInteractions(callSession);

        await list([speaker, earpiece]);
        verify(() => callSession.setAudioOutputDevice(speaker)).called(1);
        expect(call.state.value.audioOutputDevice, speaker);

        await list([speaker, earpiece, bluetooth]);
        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);
      });

      test(
        'the speaker the app joined with stays over a headset that was '
        'there already, though the settings ask for the speaker too',
        () async {
          final call = await join(
            const CallConnectOptions(audioOutputDevice: speaker),
          );
          clearInteractions(callSession);

          await list([speaker, earpiece, bluetooth]);

          verifyNever(() => callSession.setAudioOutputDevice(any()));
          expect(call.state.value.audioOutputDevice, speaker);
        },
      );

      test(
        'an output the app joined with stays until a headset connects',
        () async {
          final call = await join(
            const CallConnectOptions(audioOutputDevice: earpiece),
          );
          await list([speaker, earpiece]);
          verifyNever(() => callSession.setAudioOutputDevice(speaker));

          await list([speaker, earpiece, bluetooth]);

          verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);
          expect(call.state.value.audioOutputDevice, bluetooth);
        },
      );

      // A ringing screen writes the options back with one field changed, and
      // the call's default output along with them, here while the join has
      // yet to start its session.
      Future<Call> joinRinging(
        CallConnectOptions Function(CallConnectOptions options) update,
      ) async {
        final started = Completer<void>();
        when(
          () => callSession.start(
            reconnectDetails: any(named: 'reconnectDetails'),
            onRtcManagerCreatedCallback: any(
              named: 'onRtcManagerCreatedCallback',
            ),
            isAnonymousUser: any(named: 'isAnonymousUser'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
            clientEventRetryCount: any(named: 'clientEventRetryCount'),
          ),
        ).thenAnswer((invocation) async {
          await started.future;
          final onCreated =
              invocation.namedArguments[const Symbol(
                    'onRtcManagerCreatedCallback',
                  )]
                  as FutureOr<void> Function(RtcManager)?;
          await onCreated?.call(_MockRtcManager());
          return Result.success((
            callState: createTestSfuCallState(),
            fastReconnectDeadline: Duration.zero,
          ));
        });
        final call = createTestCall(
          permissionManager: permissionManager,
          sessionFactory: setupMockSessionFactory(callSession: callSession),
          rtcMediaDeviceNotifier: notifier,
        );
        addTearDown(call.dispose);

        final joining = call.join(connectOptions: const CallConnectOptions());
        await pumpEventQueue();
        expect(call.connectOptions.audioOutputDevice, speaker);
        expect(
          call.setConnectOptions(update(call.connectOptions)).isSuccess,
          isTrue,
        );
        started.complete();
        expect((await joining).isSuccess, isTrue);
        await pumpEventQueue();
        return call;
      }

      test('a headset connected while ringing takes over the default output '
          'the ringing screen wrote back', () async {
        final call = await joinRinging(
          (options) =>
              options.copyWith(cameraFacingMode: FacingMode.environment),
        );
        clearInteractions(callSession);

        await list([speaker, earpiece, bluetooth]);

        verify(() => callSession.setAudioOutputDevice(bluetooth)).called(1);
        expect(call.state.value.audioOutputDevice, bluetooth);
      });

      test('an output the app set while ringing stays over a headset that '
          'connected meanwhile', () async {
        final call = await joinRinging(
          (options) => options.copyWith(audioOutputDevice: earpiece),
        );
        clearInteractions(callSession);

        await list([speaker, earpiece, bluetooth]);

        verifyNever(() => callSession.setAudioOutputDevice(any()));
        expect(call.state.value.audioOutputDevice, earpiece);
      });

      test('not for a call the system routes', () async {
        final call = await join();
        await call.followSystemAudioOutput(speaker);
        clearInteractions(callSession);

        await list([speaker, earpiece, bluetooth]);

        verifyNever(() => callSession.setAudioOutputDevice(any()));
      });

      test(
        'not once the call left while the join applied its devices',
        () async {
          const microphone = RtcMediaDevice(
            id: 'microphone',
            label: 'Microphone',
            kind: RtcMediaDeviceKind.audioInput,
          );
          final input = Completer<Result<None>>();
          when(
            () => callSession.setAudioInputDevice(any()),
          ).thenAnswer((_) => input.future);
          final call = await join(
            const CallConnectOptions(audioInputDevice: microphone),
          );

          await call.leave();
          input.complete(const Result.success(none));
          await pumpEventQueue();
          clearInteractions(callSession);

          await list([speaker, earpiece, bluetooth]);

          verifyNever(() => callSession.setAudioOutputDevice(any()));
          expect(devices.hasListener, isFalse);
        },
      );

      test('not once the call left', () async {
        final call = await join();
        await call.leave();
        clearInteractions(callSession);

        await list([speaker, earpiece, bluetooth]);

        verifyNever(() => callSession.setAudioOutputDevice(any()));
      });
    });
  });

  group('a rejoin with an audio output', () {
    const speaker = RtcMediaDevice(
      id: 'speaker',
      label: 'Speaker',
      kind: RtcMediaDeviceKind.audioOutput,
    );

    late ConnectionHarness harness;
    late _MockPushNotificationManager pushManager;

    setUp(() {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      overrideWebRtcCapabilities(platform: PlatformType.android);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      for (final channel in ['thermal', 'thermal/events']) {
        messenger.setMockMethodCallHandler(
          MethodChannel(channel),
          (_) async => null,
        );
      }
      addTearDown(() {
        CurrentPlatform.debugCurrentPlatformOverride = null;
        for (final channel in ['thermal', 'thermal/events']) {
          messenger.setMockMethodCallHandler(MethodChannel(channel), null);
        }
      });

      harness = _harnessWithCamera(3);
      for (final session in harness.sessions) {
        when(
          () => session.setAudioOutputDevice(any()),
        ).thenAnswer((_) async => const Result.success(none));
      }
      pushManager = _MockPushNotificationManager();
      when(
        () => pushManager.setCallAudioOutputDeviceByCid(any(), any()),
      ).thenAnswer((_) async {});
      when(
        () => harness.streamVideo.pushNotificationManager,
      ).thenReturn(pushManager);
    });

    tearDown(() => harness.dispose());

    test(
      'applies it to WebRTC again but leaves the system route alone',
      () async {
        final [_, second, _] = harness.sessions;
        final call = harness.buildCall();
        await call.join(
          connectOptions: const CallConnectOptions(audioOutputDevice: speaker),
        );
        await pumpEventQueue();

        harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
        await waitUntil(() => harness.reconnectionCallbacks.length == 2);
        await waitUntil(() => call.state.value.status is CallStatusConnected);
        await pumpEventQueue();

        verify(() => second.setAudioOutputDevice(speaker)).called(1);
        verify(
          () => pushManager.setCallAudioOutputDeviceByCid(any(), speaker),
        ).called(1);
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'applies the output the system routed the call to since',
      () async {
        const bluetooth = RtcMediaDevice(
          id: 'bluetooth',
          label: 'Headset',
          groupId: 'bluetooth',
          kind: RtcMediaDeviceKind.audioOutput,
        );
        final [_, second, _] = harness.sessions;
        final call = harness.buildCall();
        await call.join(
          connectOptions: const CallConnectOptions(audioOutputDevice: speaker),
        );
        await pumpEventQueue();
        await call.followSystemAudioOutput(bluetooth);

        harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
        await waitUntil(() => harness.reconnectionCallbacks.length == 2);
        await waitUntil(() => call.state.value.status is CallStatusConnected);
        await pumpEventQueue();

        verify(() => second.setAudioOutputDevice(bluetooth)).called(1);
        verifyNever(
          () => pushManager.setCallAudioOutputDeviceByCid(any(), bluetooth),
        );
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );
  });

  group('setCameraTargetResolution', () {
    const resolution = StreamTargetResolution(
      width: 640,
      height: 360,
      bitrate: 500000,
    );

    late ConnectionHarness harness;

    setUp(() => harness = _harnessWithCamera(3));

    tearDown(() => harness.dispose());

    test(
      'a resolution set during the call is used by the camera a rejoin opens',
      () async {
        final [_, second, _] = harness.sessions;
        final call = harness.buildCall();
        await call.join();
        await pumpEventQueue();

        await call.setCameraTargetResolution(resolution);
        await call.setCameraEnabled(enabled: true);
        expect(call.connectOptions.targetResolution, resolution);

        harness.requestReconnect(0, SfuReconnectionStrategy.rejoin);
        await waitUntil(() => harness.reconnectionCallbacks.length == 2);
        await waitUntil(() => call.state.value.status is CallStatusConnected);
        await pumpEventQueue();

        final constraints =
            verify(
                  () => second.setCameraEnabled(
                    true,
                    constraints: captureAny(named: 'constraints'),
                  ),
                ).captured.single
                as CameraConstraints;
        expect(constraints.params, resolution.toVideoParams());
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'a resolution set between failed join attempts is used by the attempt '
      'that joins again',
      () async {
        final [first, second, third] = harness.sessions;
        // The call settings name a resolution of their own, which a join
        // applies again.
        final joined = SampleCallData.coordinatorJoinedSuccess;
        harness.stubJoinCall(
          () async => Result.success(
            CoordinatorJoined(
              wasCreated: joined.wasCreated,
              members: joined.members,
              users: joined.users,
              duration: joined.duration,
              statsOptions: joined.statsOptions,
              ownCapabilities: joined.ownCapabilities,
              transport: joined.transport,
              metadata: CallMetadata(
                cid: joined.metadata.cid,
                details: joined.metadata.details,
                session: joined.metadata.session,
                users: joined.metadata.users,
                members: joined.metadata.members,
                settings: const CallSettings(
                  video: StreamVideoSettings(
                    targetResolution: StreamTargetResolution(
                      width: 1280,
                      height: 720,
                      bitrate: 1500000,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        late final Call call;
        // Two failures on one SFU make the next attempt join the coordinator
        // again, to be sent elsewhere.
        harness
          ..stubSessionStart(first, () async {
            await call.setCameraTargetResolution(resolution);
            return const Result.failure(
              StreamVideoException(message: 'sfu unreachable'),
            );
          })
          ..stubSessionStart(
            second,
            () async => const Result.failure(
              StreamVideoException(message: 'sfu unreachable'),
            ),
          );
        call = harness.buildCall();

        final result = await call.join(
          connectOptions: CallConnectOptions(camera: TrackOption.enabled()),
        );
        await pumpEventQueue();

        expect(result.isSuccess, isTrue);
        final constraints =
            verify(
                  () => third.setCameraEnabled(
                    true,
                    constraints: captureAny(named: 'constraints'),
                  ),
                ).captured.single
                as CameraConstraints;
        expect(constraints.params, resolution.toVideoParams());
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test('carries a resolution set before the join through it', () async {
      final call = harness.buildCall();

      await call.setCameraTargetResolution(resolution);
      await call.join();

      expect(call.connectOptions.targetResolution, resolution);
    });
  });

  group('setConnectOptions', () {
    late ConnectionHarness harness;

    setUp(() {
      harness = _harnessWithCamera(1);
      when(
        () => harness.coordinatorClient.rejectCall(
          cid: any(named: 'cid'),
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) async => const Result.success(none));
    });

    tearDown(() => harness.dispose());

    VerificationResult verifyCameraOpened() => verify(
      () => harness.session.setCameraEnabled(
        true,
        constraints: any(named: 'constraints'),
      ),
    );

    test('wins over the options passed to join', () async {
      final call = harness.buildCall();

      final result = call.setConnectOptions(
        CallConnectOptions(camera: TrackOption.enabled()),
      );
      await call.join(
        connectOptions: CallConnectOptions(camera: TrackOption.disabled()),
      );
      await pumpEventQueue();

      expect(result.isSuccess, isTrue);
      verifyCameraOpened().called(1);
    });

    test('applies a change made while an outgoing call rings', () async {
      final call = harness.buildCall(status: CallStatus.outgoing());

      final joining = call.join();
      await pumpEventQueue();
      final result = call.setConnectOptions(
        call.connectOptions.copyWith(camera: TrackOption.disabled()),
      );
      harness.stateManager.state = harness.stateManager.callState.copyWith(
        status: CallStatus.outgoing(acceptedByCallee: true),
      );

      expect(result.isSuccess, isTrue);
      expect((await joining).isSuccess, isTrue);
      await pumpEventQueue();
      // The call settings open the camera by default; the change made while
      // ringing turned it off.
      verifyNever(
        () => harness.session.setCameraEnabled(
          true,
          constraints: any(named: 'constraints'),
        ),
      );
    });

    // The outgoing screen previews the camera on the call's own factory and
    // hands the track over while ringing. Cancelled before pickup, no session
    // adopts it, and a renderer still bound to it crashed natively once the
    // factory was freed under it.
    test(
      'stops a track handed over while ringing before disposing its factory',
      () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
        addTearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);
        overrideWebRtcCapabilities(platform: PlatformType.android);

        final events = <String>[];
        const channel = MethodChannel('FlutterWebRTC.Method');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'createPeerConnectionFactory':
              return {'factoryId': 'factory-1'};
            case 'disposePeerConnectionFactory':
              events.add('factory disposed');
          }
          return null;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

        final call = harness.buildCall(status: CallStatus.outgoing());
        final nativeFactory = await call.ensureNativeFactory();

        final preview = MockRtcLocalTrack();
        when(() => preview.trackId).thenReturn('local:video');
        when(() => preview.nativeFactory).thenReturn(nativeFactory);
        when(preview.stop).thenAnswer((_) async => events.add('track stopped'));
        expect(
          call
              .setConnectOptions(
                call.connectOptions.copyWith(
                  camera: TrackOption.provided(preview),
                ),
              )
              .isSuccess,
          isTrue,
        );

        final joining = call.join();
        await pumpEventQueue();
        await call.leave();
        await joining;
        await pumpEventQueue();

        expect(events, ['track stopped', 'factory disposed']);
      },
    );

    test(
      'fails once the join applied its options, and changes nothing',
      () async {
        final call = harness.buildCall();
        await call.join();
        await pumpEventQueue();
        final before = call.connectOptions;
        clearInteractions(harness.session);

        final result = call.setConnectOptions(
          before.copyWith(camera: TrackOption.enabled()),
        );

        expect(result.isFailure, isTrue);
        expect(call.connectOptions, before);
        verifyNever(
          () => harness.session.setCameraEnabled(
            any(),
            constraints: any(named: 'constraints'),
          ),
        );
      },
    );

    test(
      'applies a change made while the session is still connecting',
      () async {
        late final Call call;
        Result<None>? result;
        when(
          () => harness.session.start(
            reconnectDetails: any(named: 'reconnectDetails'),
            onRtcManagerCreatedCallback: any(
              named: 'onRtcManagerCreatedCallback',
            ),
            isAnonymousUser: any(named: 'isAnonymousUser'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
            clientEventRetryCount: any(named: 'clientEventRetryCount'),
          ),
        ).thenAnswer((invocation) async {
          // The join applied the call settings; the session has not applied
          // the options yet.
          result = call.setConnectOptions(
            call.connectOptions.copyWith(camera: TrackOption.disabled()),
          );
          final onCreated =
              invocation.namedArguments[#onRtcManagerCreatedCallback]
                  as FutureOr<void> Function(RtcManager)?;
          await onCreated?.call(_MockRtcManager());
          return Result.success((
            callState: createTestSfuCallState(),
            fastReconnectDeadline: Duration.zero,
          ));
        });
        call = harness.buildCall();

        await call.join();
        await pumpEventQueue();

        expect(result?.isSuccess, isTrue);
        // The call settings open the camera by default.
        verifyNever(
          () => harness.session.setCameraEnabled(
            true,
            constraints: any(named: 'constraints'),
          ),
        );
      },
    );

    test('applies a change made while a retry is connecting', () async {
      final h = _harnessWithCamera(2);
      addTearDown(h.dispose);
      final [first, second] = h.sessions;
      late final Call call;
      Result<None>? result;

      void stubStart(
        MockCallSession session,
        Result<SessionStartResult> Function() answer, {
        void Function()? beforeApplying,
      }) {
        when(
          () => session.start(
            reconnectDetails: any(named: 'reconnectDetails'),
            onRtcManagerCreatedCallback: any(
              named: 'onRtcManagerCreatedCallback',
            ),
            isAnonymousUser: any(named: 'isAnonymousUser'),
            capabilities: any(named: 'capabilities'),
            unifiedSessionId: any(named: 'unifiedSessionId'),
            clientEventRetryCount: any(named: 'clientEventRetryCount'),
          ),
        ).thenAnswer((invocation) async {
          beforeApplying?.call();
          final onCreated =
              invocation.namedArguments[#onRtcManagerCreatedCallback]
                  as FutureOr<void> Function(RtcManager)?;
          await onCreated?.call(_MockRtcManager());
          return answer();
        });
      }

      // The first session applies the options, then fails to start.
      stubStart(
        first,
        () => const Result.failure(
          StreamVideoException(message: 'sfu unreachable'),
        ),
      );
      stubStart(
        second,
        () => Result.success((
          callState: createTestSfuCallState(),
          fastReconnectDeadline: Duration.zero,
        )),
        beforeApplying: () => result = call.setConnectOptions(
          call.connectOptions.copyWith(camera: TrackOption.disabled()),
        ),
      );
      call = h.buildCall();

      expect((await call.join()).isSuccess, isTrue);
      await pumpEventQueue();

      expect(result?.isSuccess, isTrue);
      // The call settings open the camera by default.
      verifyNever(
        () => second.setCameraEnabled(
          true,
          constraints: any(named: 'constraints'),
        ),
      );
    }, timeout: const Timeout(Duration(seconds: 30)));

    group('across join attempts that apply the call settings again', () {
      late ConnectionHarness h;

      setUp(() {
        h = _harnessWithCamera(3);
      });

      tearDown(() => h.dispose());

      /// Fails the first two sessions, so the third attempt joins the
      /// coordinator again. [beforeFailing] runs as the first one starts.
      void failTwice({void Function()? beforeFailing}) {
        final [first, second, _] = h.sessions;
        h
          ..stubSessionStart(first, () async {
            beforeFailing?.call();
            return const Result.failure(
              StreamVideoException(message: 'sfu unreachable'),
            );
          })
          ..stubSessionStart(
            second,
            () async => const Result.failure(
              StreamVideoException(message: 'sfu unreachable'),
            ),
          );
      }

      void verifyThirdKeptCameraOff() => verifyNever(
        () => h.sessions[2].setCameraEnabled(
          true,
          constraints: any(named: 'constraints'),
        ),
      );

      test('keeps a change made between them', () async {
        late final Call call;
        Result<None>? result;
        failTwice(
          beforeFailing: () => result = call.setConnectOptions(
            call.connectOptions.copyWith(
              camera: TrackOption.disabled(),
              microphone: TrackOption.disabled(),
            ),
          ),
        );
        call = h.buildCall();

        expect((await call.join()).isSuccess, isTrue);
        await pumpEventQueue();

        expect(result?.isSuccess, isTrue);
        // The call settings turn both on by default.
        verifyThirdKeptCameraOff();
        expect(call.connectOptions.camera.isDisabled, isTrue);
        expect(call.connectOptions.microphone.isDisabled, isTrue);
      }, timeout: const Timeout(Duration(seconds: 30)));

      test('keeps the devices turned off between them', () async {
        late final Call call;
        final results = <Future<Result<None>>>[];
        failTwice(
          beforeFailing: () => results.addAll([
            call.setCameraEnabled(enabled: false),
            call.setMicrophoneEnabled(enabled: false),
          ]),
        );
        // Only the first session is asked, and it has no track.
        when(
          () => h.sessions.first.setMicrophoneEnabled(
            false,
            constraints: any(named: 'constraints'),
            stopTrackOnMute: any(named: 'stopTrackOnMute'),
          ),
        ).thenAnswer((_) async => failureWithError('Call not connected'));
        call = h.buildCall();

        expect((await call.join()).isSuccess, isTrue);
        await pumpEventQueue();

        for (final result in await Future.wait(results)) {
          expect(result.isSuccess, isTrue);
        }
        verifyThirdKeptCameraOff();
        expect(call.connectOptions.camera.isDisabled, isTrue);
        expect(call.connectOptions.microphone.isDisabled, isTrue);
      }, timeout: const Timeout(Duration(seconds: 30)));

      test('lets connect options set between them turn a device back '
          'on', () async {
        late final Call call;
        Result<None>? result;
        failTwice(
          beforeFailing: () {
            unawaited(call.setCameraEnabled(enabled: false));
            result = call.setConnectOptions(
              call.connectOptions.copyWith(camera: TrackOption.enabled()),
            );
          },
        );
        call = h.buildCall();

        expect((await call.join()).isSuccess, isTrue);
        await pumpEventQueue();

        expect(result?.isSuccess, isTrue);
        verify(
          () => h.sessions[2].setCameraEnabled(
            true,
            constraints: any(named: 'constraints'),
          ),
        ).called(1);
      }, timeout: const Timeout(Duration(seconds: 30)));

      test('opens a device turned off and on again between them', () async {
        late final Call call;
        failTwice(
          beforeFailing: () {
            unawaited(call.setCameraEnabled(enabled: false));
            unawaited(call.setCameraEnabled(enabled: true));
          },
        );
        call = h.buildCall();

        expect((await call.join()).isSuccess, isTrue);
        await pumpEventQueue();

        verify(
          () => h.sessions[2].setCameraEnabled(
            true,
            constraints: any(named: 'constraints'),
          ),
        ).called(1);
      }, timeout: const Timeout(Duration(seconds: 30)));

      test('keeps a change made before the first of them', () async {
        failTwice();
        final call = h.buildCall();

        expect(
          call
              .setConnectOptions(
                CallConnectOptions(camera: TrackOption.disabled()),
              )
              .isSuccess,
          isTrue,
        );
        expect((await call.join()).isSuccess, isTrue);
        await pumpEventQueue();

        verifyThirdKeptCameraOff();
        expect(call.connectOptions.camera.isDisabled, isTrue);
      }, timeout: const Timeout(Duration(seconds: 30)));
    });

    group('the deprecated setter', () {
      test('applies a write before the join', () async {
        final call = harness.buildCall();

        // ignore: deprecated_member_use_from_same_package
        call.connectOptions = CallConnectOptions(camera: TrackOption.enabled());
        await call.join(
          connectOptions: CallConnectOptions(camera: TrackOption.disabled()),
        );
        await pumpEventQueue();

        verifyCameraOpened().called(1);
      });

      test('changes nothing once the join applied its options', () async {
        final call = harness.buildCall();
        await call.join();
        await pumpEventQueue();
        final before = call.connectOptions;

        // ignore: deprecated_member_use_from_same_package
        call.connectOptions = before.copyWith(camera: TrackOption.disabled());

        expect(call.connectOptions, before);
      });
    });
  });
}

/// A harness of [sessionCount] sessions that start, apply the connect
/// options, and open a camera on request.
ConnectionHarness _harnessWithCamera(int sessionCount) {
  final harness = ConnectionHarness(sessionCount: sessionCount);
  for (final permission in CallPermission.values) {
    when(
      () => harness.permissionsManager.hasPermission(permission),
    ).thenReturn(true);
  }
  for (final session in harness.sessions) {
    final published = MockRtcLocalTrack();
    when(() => published.mediaTrack).thenReturn(_FakeMediaStreamTrack());
    when(
      () => session.setCameraEnabled(
        any(),
        constraints: any(named: 'constraints'),
      ),
    ).thenAnswer((_) async => Result.success(published));
    when(
      () => session.start(
        reconnectDetails: any(named: 'reconnectDetails'),
        onRtcManagerCreatedCallback: any(
          named: 'onRtcManagerCreatedCallback',
        ),
        isAnonymousUser: any(named: 'isAnonymousUser'),
        capabilities: any(named: 'capabilities'),
        unifiedSessionId: any(named: 'unifiedSessionId'),
        clientEventRetryCount: any(named: 'clientEventRetryCount'),
      ),
    ).thenAnswer((invocation) async {
      final onCreated =
          invocation.namedArguments[#onRtcManagerCreatedCallback]
              as FutureOr<void> Function(RtcManager)?;
      await onCreated?.call(_MockRtcManager());
      return Result.success((
        callState: createTestSfuCallState(),
        fastReconnectDeadline: Duration.zero,
      ));
    });
  }
  return harness;
}
