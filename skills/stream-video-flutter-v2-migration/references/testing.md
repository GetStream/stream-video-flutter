# Testing

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

- **Register a WebRTC engine.** In an app, the `stream_video_flutter` plugin registers the WebRTC engine before `main` runs. `flutter test` does not do that, so `call.join()`, `RtcMediaDeviceNotifier.instance`, `PlatformAudioController.instance` and the widgets that use them throw a `StateError` that starts with `No WebRtcEngine is registered`. Register one before each test:

  ```dart
  setUp(() => WebRtcEngine.instance = NativeWebRtcEngine());
  tearDown(WebRtcEngine.debugUnregister);
  ```

- **Tokens have to be JWTs.** A `userToken` that is not a JWT with a `user_id` claim makes the client's constructor throw. Build one for the test with a made-up user and signature. Never paste a real token into a test.
- **`CallActions` methods cannot be stubbed.** `when(() => call.hasPermission(...))` on a mock runs the real extension method and throws. Put the call behind an interface of your own, stub `call.state` for code that reads the state, or use a real call from `StreamVideo.forTesting(coordinatorClient: ...)`.
- **SDK widgets pass a reason to `leave`.** `verify(() => call.leave())` no longer matches. Match the `reason` too.
- **Mocks of sealed interfaces need an ignore.** A mock that implements `StreamVideo`, `RingingFlowCoordinator` or `PlatformAudioController` gets a `subtype_of_sealed_class` warning; add `// ignore: subtype_of_sealed_class`. This is the only `// ignore` the migration needs. A mock of `StreamVideo` also has to override `dispose`. `DisconnectReason` and `NoiseCancellationAudioProcessor` cannot be mocked or extended.
- **Mocks need new stubs.** The SDK reads more members than before. For a mocked `Call` under SDK widgets, stub `call.viewportVisibility` with `ViewportVisibilityRegistry(onAggregate: (_) async => true)`. For a mocked `PushNotificationManager` on a real client, stub `onRingEnded`, `onCallLeft` and `onCallAccepted`.
- **Test hooks were renamed or removed.** `CurrentPlatform.debugPlatformOverride` is `CurrentPlatform.debugCurrentPlatformOverride`. `nativePauseAudioPlayout` and `nativeResumeAudioPlayout` on `RtcMediaDeviceNotifier` are removed: set `PlatformAudioController.instance` to a fake instead.
- **Hand-written fakes need the new members.** A class that extends `Mock` or `Fake` needs no change, unless it overrides a member whose signature changed, such as `registerDevice` and `unregisterDevice` of `PushNotificationManager`, which have to return `Future<Result<None>>`. The table has the others. One that implements an interface by hand has to add the members in the table below.

| Interface | New or changed in 2.0 |
| --- | --- |
| `PushNotificationManager` | `registerDevice` and `unregisterDevice` return `Future<Result<None>>`; `onRingEnded` and `onCallLeft`; a `ringTimeout` on `showIncomingCall`; and, with `implements`, `onCallAccepted`, `onCallAcceptFailed`, `setCallAudioOutputDeviceByCid`, `systemManagedCallCids` and `systemAudioOutputs` |
| `CallPreferences` | `maxIceFailuresWithoutConnect` and `audioInterruptionReaction` |
| `ClientState` | `removeWatchedCall`, `markCallAcceptedOnThisDevice`, `clearCallAcceptedOnThisDevice`, `callAcceptedOnThisDevice` and `releaseRingingCall`; `appLifecycleState` is a `StateEmitter<VideoLifecycleState?>` |
| `CoordinatorClient` | `getCallRingState` and `reportHlsStats`; `enableHlsPlayback` and `unifiedSessionId` on `joinCall`; `custom` on `updateCall` is nullable; `ringCall` returns `Future<Result<List<String>>>`; `events` is a `SharedEmitter<StreamVideoEvent>` |
