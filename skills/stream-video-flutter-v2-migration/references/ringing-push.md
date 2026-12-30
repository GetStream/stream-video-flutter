# Ringing and push notifications

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

Follow [Push notifications and CallKit: migrating to v2](https://getstream.io/video/docs/flutter/v2/migration-guides/v1-to-v2-push-notifications/) for these changes.

> **If the guide can't be opened, stop the ringing part and report it.** This page says what changed, not how to migrate each platform. A half-migrated app rings forever or not at all, so leave the push code and the native files as they are, and tell the user not to release the app until this part is done.

In short:

- The ringing methods moved from `StreamVideo` to `StreamVideo.ringing`, with the same names: `StreamVideo.instance.ringing.observeCoreRingingEvents(...)`. The old ones are deprecated. One did not move: `disposeAfterResolvingRinging` is only on `StreamVideo`, deprecated. `StreamVideoPushHandler.handleBackgroundMessage` replaces the whole background set-up it belongs to.
- On Android the SDK can deliver Stream's ringing pushes itself, through `StreamVideoPushHandler.registerBackgroundHandler`. To keep `firebase_messaging`, call `StreamVideoPushHandler.handleBackgroundMessage` from your Firebase background handler.
- `endCall`, `endCallByCid`, `endAllCalls`, `muteCall`, `holdCall`, `startOutgoingCall`, `setCallConnected` and `getDevicePushTokenVoIP` moved off the `PushNotificationManager` interface. Existing calls compile, with a deprecation warning, only in files that import `stream_video_push_notification`. `setCallMutedByCid` and `activeCalls` stay on the interface. Call the ones that moved on `StreamVideoPushNotificationManager`, from `package:stream_video_push_notification/stream_video_push_notification.dart`:

  ```dart
  final manager =
      client.pushNotificationManager as StreamVideoPushNotificationManager?;
  await manager?.endCallByCid(cid);
  ```

- `RingingEvent` has a new subtype, `ActionCallDismissed`, which an exhaustive `switch` has to cover, and `ActionCallToggleGroup` is removed.
- `currentActiveCalls`, `removedStoredTokens` and `isAcceptedOnThisDevice` are removed. See the guide.
- On iOS, `StreamVideoPKDelegateManager` is renamed to `VoIPPushRegistryHandler`, and the audio session options of `IOSPushConfiguration` no longer have an effect.

**Behaviour changes**

- The native call screen is ended by the `Call` the SDK rings, so `StreamVideo.instance.ringing.observeCoreRingingEvents()` has to run wherever your app handles ringing. Without it, a ring the caller cancels keeps ringing until it times out.
- On iOS, `StreamVideoPushProvider.firebase` no longer registers an FCM token unless you pass a `tokenStreamProvider`.
- On iOS, with `registerApnDeviceToken` on, an `AppDelegate` that overrides `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` has to call `super`, and has to be a `FlutterAppDelegate`. Otherwise the APNs token is never registered.
- On iOS, `supportsDTMF` defaults to `false` (was `true`), so the CallKit screen has no keypad. Set it to `true` only if the app handles `ActionCallToggleDtmf`.
- On iOS, a `CXStartCallAction` from the app's own `CXCallController` is failed. Start outgoing calls with the plugin's `startOutgoingCall`, and call `setCallConnected` once each one connects.
- On iOS, the plugin no longer activates `AVAudioSession`. CallKit does, so do not activate it yourself during a CallKit call.
- On Android, `muteCall` does nothing. Use `call.setMicrophoneEnabled(enabled: false)`. `holdCall` does nothing unless the Telecom integration is on.
- On Android, `dismissRingingCallByCid` reports `ActionCallDismissed` with a `CallDismissReason` instead of `ActionCallEnded`. Code that listens only for `ActionCallEnded` stops running for it.
- On Android, two events are new. Accepting a call in the app reports `ActionCallDismissed` with `CallDismissReason.accepted`, which does not mean that the call ended. An unanswered ring reports `ActionCallTimeout` after the call's `autoRejectTimeout`. In 1.x its notification disappeared after 30 seconds, without an event.
- `disposeAfterResolvingRinging` disposes the client on `ActionCallDismissed`, and no longer on `ActionCallTimeout`.
- On Android, missed calls with the same call cid share one notification, which the latest one updates. In 1.x each ring left its own.
- On Android with neither a registered handler nor a Firebase background handler, the app rings only while it is open.
