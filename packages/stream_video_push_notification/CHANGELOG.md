## Upcoming (major)

### ⚠️ Breaking

- An app that uses this package without `stream_video_flutter` registers no platform services for `stream_video`, so the app lifecycle, battery, thermal state, device info and connectivity changes are unknown; depend on `stream_video_flutter` or register a `StreamVideoPlatform`.
- The package no longer depends on `firebase_core`, `firebase_messaging` or `stream_video_flutter`; an app that relied on it for them adds them to its own `pubspec.yaml`.
- [Android] An app that rings either registers `StreamVideoPushHandler.registerBackgroundHandler` at start-up or keeps `firebase_messaging` and its background message handler; with neither, it rings only while open. After an update that drops `firebase_messaging`, pushes ring in the background only once the updated app has run.
- `StreamVideoPushHandler.handleBackgroundMessage` takes the push's data instead of a `RemoteMessage`: pass `message.data`.
- `StreamVideoPushProvider.firebase` registers the FCM token on Android only; an iOS app that registers one passes its own `tokenStreamProvider`, for example one that yields `FirebaseMessaging.instance.getToken()` and then `onTokenRefresh`.
- A custom `StreamVideoPushNotificationPlatform` has to implement `getPushToken`, which the SDK reads the VoIP, APNs and FCM tokens from.
- A custom `StreamVideoPushNotificationPlatform` has to send the tokens the platform issues, the VoIP one included, on `onPushTokenUpdated` for the SDK to register them.
- [iOS] CocoaPods is no longer supported; enable Flutter's Swift Package Manager.
- The SDK ends a native ring on the backend's events only through the `Call` it rings: a native ring the SDK has no `Call` for, because the app does not observe the core ringing events or the call could not be fetched when the ring arrived, is no longer ended when the backend ends the call, the caller cancels or another device answers; it ends when its native ring times out. A participant count of zero ends only an incoming ring the user has not answered; it no longer ends an outgoing ring, or an incoming one accepted and not yet joined.
- [Android] `dismissRingingCall` reports its end of the ring as an `ActionCallDismissed` with the reason, where it used to report an `ActionCallEnded`. It no longer dismisses every call when no stored call has the cid. An unknown reason fails and dismisses nothing. `StreamVideoPushNotificationPlatform.dismissRingingCall` takes a `reason`, so a custom platform implementation has to add it. `IncomingCallBroadcastReceiver.getIntentEnded` no longer takes `keepSystemCall`, and `IncomingCallConstants.EXTRA_KEEP_SYSTEM_CALL` is removed. A timeout broadcast, such as one built with `getIntentTimeout`, ends only a call that is still stored and not accepted.
- [Android] `holdCall` no longer reports `ActionCallToggleHold` itself. The event comes once Telecom has held or resumed the call, the same as for a hold from the system, so a hold Telecom refuses is not reported. A hold Telecom does then ends the call, as below. While the Telecom integration is off, the default below Android 17, `holdCall` does nothing and nothing is reported.
- [Android] The plugin's consumer ProGuard rules keep only its own classes and the names of the Jackson classes it reaches. They used to keep all of Jackson and, across the whole app, every class's public no-argument constructor, Jackson-annotated members and runtime annotations (`-keepattributes *Annotation*`). An app that relied on that, such as for its own Jackson models or annotations read by reflection, has to add those rules itself.
- [Android] `muteCall` does nothing and no longer reports `ActionCallToggleMute`, which Telecom never produced and the SDK applied to the call's microphone. Telecom takes no mute request; `ActionCallToggleMute` comes only from Telecom, when the system UI mutes or unmutes a call the Telecom integration holds.
- `StreamVideoPushNotificationPlatform.activeCalls()` returns `Future<List<CallData>>`.
- `StreamVideoPushNotificationManager.removedStoredTokens` is removed.
- `StreamVideoPushNotificationManager.currentActiveCalls` is removed; read `StreamVideo.state.activeCalls`.
- `isAcceptedOnThisDevice` is no longer exported.
- [Android] Unused Kotlin API of the plugin is removed: `StreamVideoPushNotificationPlugin.showIncomingNotification`, `showMissCallNotification`, `startCall`, `endCall`, `endAllCalls` and `sendEventCustom`; `IncomingCallBroadcastReceiver.getIntentHeldByCell` and `getIntentUnHeldByCell`; `Utils.backToForeground`, `pxToDp` and `getScreenHeight`; `Data.isOnHold`, `audioRoute` and `isMuted`; and the `ACTION_CALL_AUDIO_STATE_CHANGE`, `ACTION_CALL_HELD`, `ACTION_CALL_UNHELD`, `EXTRA_CALL_APP_NAME` and `EXTRA_CALL_ONGOING_CALL_NOTIFICATION_CHANNEL_NAME` constants. The method channel no longer handles `showIncomingCallSilently`, which did nothing.
- [Android] The plugin's call model and the helpers that stored it are removed: the `Data` class and the top-level `addCall`, `removeCall`, `removeAllCalls`, `getDataActiveCalls`, `getDataActiveCallsForFlutter`, `putString` and `remove`. `putStrings` and `getString` are internal. Active calls stored by an earlier version are still read.
- [Android] `IncomingCallNotificationService.startServiceWithAction` and `IncomingCallBroadcastReceiver.getIntent` are removed.
- [Android] The notification classes are internal: `IncomingCallNotificationManager`, `IncomingCallSoundPlayerManager` (now `RingtonePlayer`), `ImageLoaderProvider` (now `CallImageLoader`), `SafeTarget` and `IncomingCallNotification`, along with `IncomingCallNotificationManager`'s constants (`NOTIFICATION_CHANNEL_ID_INCOMING`, `NOTIFICATION_CHANNEL_ID_MISSED`, `MISSED_GROUP_KEY`, `EXTRA_TIME_START_CALL`, `PERMISSION_NOTIFICATION_REQUEST_CODE`). The channel ids are unchanged. `StreamVideoPushNotificationPlugin.getIncomingCallNotificationManager` and `getIncomingCallSoundPlayerManager` are removed.
- [Android] `StreamVideoPushNotificationPlugin` is created per Flutter engine and only implements `FlutterPlugin` and `ActivityAware`; it is no longer a `MethodChannel.MethodCallHandler` or a `PluginRegistry.RequestPermissionsResultListener`. Its static `getInstance`, `hasInstance`, `sendEvent`, `sharePluginWithRegister` and `initSharedInstance`, its `onMethodCall` and `onRequestPermissionsResult`, the nested `EventCallbackHandler` and `Utils.reapCollection` are removed.
- [Android] `IncomingCallBroadcastReceiver.getIntentConnected` is removed. Report a call connected with `setCallConnected` from Dart.
- [iOS] The public `Call` class is removed. Nothing public returned it, but native code that named the type no longer compiles.
- [iOS] `StreamVideoCallkitManager` and `EventCallbackHandler` are no longer public. `StreamVideoPushNotificationPlugin.showIncomingCall`, `startOutgoingCall` and `activeCalls` remain the way to reach CallKit from native code. For the manager's other public members, use instead:
  - `showIncomingCall(_:fromPushKit:completion:)`: `StreamVideoPushNotificationPlugin.showIncomingCall(data:completion:)`.
  - `startCall` and `activeCalls`: the plugin's `startOutgoingCall` and `activeCalls`.
  - `getAcceptedCall()`: the plugin's `activeCalls()`, where the accepted call has `accepted: true`.
  - `endCall`, `endAllCalls`, `connectedCall`, `muteCall`, `holdCall` and `saveEndCall`: from Dart, `StreamVideoPushNotificationManager`'s `endCall` or `endCallByCid`, `endAllCalls`, `setCallConnected`, `muteCall` or `setCallMutedByCid`, `holdCall` and `reportCallEnded`. Natively, a `CXEndCallAction`, `CXSetMutedCallAction` or `CXSetHeldCallAction` through your own `CXCallController` reaches the plugin's provider as well.
  - `sendEventCustom`: none; use your app's own platform channel.
  - `initCallkitProvider`: none needed; the plugin sets up its provider when it registers.
- [iOS] Only what an app calls from native code stays public: `CallData`, `VoIPPushRegistryHandler.shared` with `registerForPushNotifications()` and its `PKPushRegistryDelegate` methods, and the plugin's static `showIncomingCall`, `startOutgoingCall`, `activeCalls` and `setDevicePushTokenVoIP`. The native `StreamVideoPushConfiguration`, `StreamVideoIncomingCallConstants`, `initData`, and the plugin's `sharedInstance` and instance VoIP token methods are internal: the plugin sets them up itself, and Dart receives the events.
- [iOS] `VoIPPushRegistryHandler.initChannel(mainChannel:)` is removed; the plugin sets up its channel itself.
- [iOS] The plugin no longer brings in CryptoSwift; an app that imports it adds it to its own dependencies.
- [iOS] `VoIPPushRegistryHandler` no longer conforms to `UNUserNotificationCenterDelegate`, whose methods it never implemented. An app that set `UNUserNotificationCenter.current().delegate = VoIPPushRegistryHandler.shared` no longer compiles; remove that line, or set a delegate of its own.
- [Android] `IncomingCallBroadcastReceiver.silenceEvents` is removed. Silence ringing events from Dart with `StreamVideoPushNotificationPlatform.silenceEvents()` and `unsilenceEvents()`, as before.
- [iOS] A `CXStartCallAction` an app requests through its own `CXCallController` is failed. Start outgoing calls with `StreamVideoPushNotificationPlugin.startOutgoingCall(data:)`, which registers them with the plugin first.
- [Android] `StreamVideoPushNotificationPlatform.hideIncomingCall` is removed, along with the method channel's `hideIncomingCall`. End a ring with `StreamVideoPushNotificationPlatform.endCall`, or `StreamVideoPushNotificationManager.endCallByCid` or `dismissRingingCallByCid`.
- [Android] `IncomingCallActivity`, `IncomingCallBroadcastReceiver` and `IncomingCallNotificationService` are no longer exported, so only the app itself can start or broadcast to them; the app's own intents reach them as before. `IncomingCallActivity.getIntentEnded` is internal.
- The unused `BackgroundVoipCallHandler` typedef is removed.
- `StreamVideoPushHandler.resolutionGrace`, `ownsClientLifecycle` and `releaseForTesting()`, which were `@visibleForTesting`, are removed.
- [Android] `AppUtils` and `Utils` are internal, and `Utils.getGsonInstance()` is removed. `IncomingCallConstants` and `StreamVideoPushNotificationPlugin.EXTRA_CALL_CALL_DATA` stay public, for the extras of the intents the plugin sends.
- [Android] The unused string resources `text_calling`, `text_hang_up` and `explanation_for_special_use` are removed.

### ⚠️ Deprecated

- Calling `startOutgoingCall`, `muteCall`, `holdCall`, `endCall`, `endCallByCid`, `endAllCalls`, `setCallConnected` or `getDevicePushTokenVoIP` on `StreamVideo.pushNotificationManager` is deprecated; cast it to `StreamVideoPushNotificationManager` and call them there.
- `StreamVideoPushNotificationPlatform.getDevicePushTokenVoIP` is deprecated in favour of `getPushToken(PushTokenKind.voip)`, which `dart fix --apply` migrates to.
- [iOS] `StreamVideoPKDelegateManager` is renamed `VoIPPushRegistryHandler`. The old name still works as a deprecated alias with the same members, so an `AppDelegate` that calls `StreamVideoPKDelegateManager.shared.registerForPushNotifications()` compiles and rings unchanged, with a deprecation warning.
- `IOSPushConfiguration.audioSessionActive` and `IOSParams.audioSessionActive`, and on iOS `CallData.audioSessionActive`, have no effect: CallKit activates the audio session. `dart fix --apply` removes the Dart arguments.
- `supportsGrouping`, `supportsUngrouping` and `maximumCallsPerCallGroup` on `IOSPushConfiguration` and `IOSParams`, and on iOS on `CallData`, have no effect: CallKit is never offered a merge of calls. `dart fix --apply` removes them.
- `configureAudioSession`, `audioSessionMode`, `audioSessionPreferredSampleRate` and `audioSessionPreferredIOBufferDuration` on `IOSPushConfiguration` and `IOSParams`, and on iOS on `CallData`, have no effect: CallKit calls use the audio settings of `StreamVideoOptions.ringingAudioConfigurationPolicy`. `dart fix --apply` removes the Dart arguments.
- [iOS] `StreamVideoPushNotificationPlugin.showIncomingCall(data:fromPushKit:)` and `startOutgoingCall(data:fromPushKit:)`: `fromPushKit` is ignored. Use `showIncomingCall(data:)` and `startOutgoingCall(data:)`.

### 🔄 Changed

- [Android] With a background handler registered, `handleBackgroundMessage` skips a ring or missed-call push the plugin already ran, and returns what that run answered.
- [Android] A ring for a call that is already ringing is not shown again.
- [iOS] With `registerApnDeviceToken` on, the plugin registers the app for remote notifications itself, and an `AppDelegate` that overrides `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` has to call `super`, so the plugin gets the APNs token.
- [iOS] The SDK registers the APNs token iOS issues to the running app, and each new one, and logs an APNs registration iOS refuses as an error.
- [iOS] An app that rings over PushKit without using Firebase no longer links the Firebase SDK.
- [Android] The plugin depends on Firebase Messaging at the app's FlutterFire BoM version, and brings in its manifest entries, as `firebase_messaging` did.
- [Android] The plugin reads the FCM token from the app's default `FirebaseApp`, so there is no token to register until it is initialised, from `google-services.json` or with `Firebase.initializeApp`.
- [Android] An FCM token Firebase issues while the app runs is registered at once when the plugin's own `FirebaseMessagingService` receives it; every connect reads the token again either way.
- [Android] Firebase hands new FCM tokens to the plugin's messaging service only in an app without `firebase_messaging` or a messaging service of its own.
- [Android] An FCM token Firebase fails to issue, as when the device is offline, is logged as an error and read again the next time the client connects.
- A push token whose registration failed is registered again the next time the client connects.
- `StreamVideoPushHandler.handleBackgroundMessage` registers the Dart plugins in its isolate.
- `stream_video` now tells this package when a call's ring is over, when a call is left and when the user accepts a call in the app. That covers, as before, the app leaving a call, a ring the backend ends, the caller cancels or another device answers, and a call accepted in the app. A ring that is over ends without being reported as declined, unless the user answered it on the native call screen; a call accepted in the app has its ring dismissed while the native side still shows it unanswered, and on Android stays with the Telecom stack. The ring is dismissed before the accept is sent, so another client in the same process, such as one built for an earlier push in the background, leaves it alone when it takes the accept for an answer from another device. If the accept then fails, the call it dismissed is ended without being reported, and rings on in the app only.
- [iOS] `dismissRingingCallByCid` ends the CallKit call silently: its end is no longer reported as `ActionCallDecline` or `ActionCallEnded`.
- [Android] A call accepted in the app now reaches `onRingingEvent` listeners as `ActionCallDismissed` with `CallDismissReason.accepted`. iOS reports nothing for it.
- [Android] A call whose ring `dismissRingingCallByCid` dismisses as accepted stays in `activeCalls`, accepted, until it ends, as a call accepted from the notification does, and `endCall` then ends its Telecom call. `dismissRingingCallByCid` leaves a call already accepted alone.
- A ringing push handled in the background releases its client once nobody is left in the call, which ends the ring.
- `endCallByCid(silent: true)` suppresses only the reports that the native calls of that cid ended (`ActionCallDecline`, `ActionCallEnded`, `ActionCallTimeout` and `ActionCallDismissed`), instead of every ringing event for 500 ms. An incoming ring, an accept or another call's end that arrives meanwhile is no longer dropped. A silent end also ends nothing when no native call of that cid is listed, rather than ending every call. Off iOS and Android, `endCallByCid` does nothing.
- [Android] `endCall`, `setCallConnected`, `endAllCalls` and `dismissRingingCallByCid` finish their work on the call before they return. After `endCall`, `endAllCalls` and `dismissRingingCallByCid`, `activeCalls` no longer lists the call.
- [Android] While the Telecom integration is on and Telecom holds a call the app is in, for example because the user answered a phone call or pressed hold on a watch or in a car, the SDK leaves the call, as the Android SDK does, with `DisconnectReason.left(initiator: LeaveInitiator.callkit, message: 'Call put on hold')`. Telecom does not resume such a call when the phone call ends, so it would otherwise stay silent. A hold asked for with `holdCall` ends the call the same way. An outgoing call is left while it still rings, which cancels the ring; an incoming call the user has not accepted cannot be held. While `allowMultipleActiveCalls` is on a hold does nothing, since Telecom also holds the call in progress when the user answers another of the app's calls; a call held for a phone call then stays joined, and held in Telecom. `ActionCallToggleHold` carries the call's cid on Android.
- [Android] `requestNotificationPermission` and `ensureFullScreenIntentPermission` show their UI from the activity of the Flutter engine that calls them, and do nothing from an engine without one. They used to use the activity of whichever engine attached last.
- [iOS] Only an outgoing call that has connected, through `setCallConnected`, keeps an incoming ring from timing out and makes ending that ring send `ActionCallEnded`. An app that calls `startOutgoingCall` itself and never `setCallConnected` now sees a ring during its call time out, or arrive as `ActionCallDecline` when the user declines it, as it would with no call.
- `StreamVideoPushHandler.handleBackgroundMessage` builds a client that sets up no media.
- `IOSPushConfiguration.supportsDTMF` is off by default. The SDK sends no DTMF tones, so CallKit's keypad did nothing. An app that sends the digits itself from `ActionCallToggleDtmf` turns it on.
- [iOS] `ActionCallToggleGroup` is no longer sent, and `stream_video` removes it.
- [iOS] `ActionCallAccept` and `ActionCallDecline` carry the call CallKit answered or ended, instead of the options last given to the plugin, which could belong to another call or be empty.
- [iOS] `endCall` ends only the call its id names: a call the plugin reported or started, by its id or the uuid CallKit knows it by, or an outgoing call CallKit has not started yet. Any other id, or none, is logged and ignored.
- [iOS] `setCallConnected` connects only the call its id names, a call the plugin reported or started. Any other id, or none, is logged and ignored.
- [iOS] `endCall` sends no event itself. `ActionCallEnded` or `ActionCallDecline` is sent once CallKit ends the call.
- [iOS] An end CallKit performs for a call the plugin does not track sends `ActionCallTimeout` or `ActionCallEnded` with only the id CallKit knows the call by.
- [iOS] A call whose ring timed out, or that the app reported ended with `reportCallEnded`, is forgotten, as one CallKit ended already was: `muteCall`, `holdCall`, `endCall` and `setCallConnected` for it do nothing, and `isMuted` answers `false`. CallKit's answer, mute and hold of it fail, so answering a ring just as it times out no longer sends `ActionCallAccept`; ending it sends `ActionCallTimeout` or `ActionCallEnded` with only the id CallKit knows it by.
- [iOS] CallKit calls use the audio settings of `StreamVideoOptions.ringingAudioConfigurationPolicy`, which falls back to `audioConfigurationPolicy`: the settings `stream_video` applies when the call joins, in place of the plugin's own fixed ones. A call answered from the CallKit screen gets them before Dart runs, after a VoIP push too. A policy that does not record, such as `AudioConfigurationPolicy.viewer`, is applied with recording allowed, which CallKit needs.
- [iOS] The plugin applies those settings only to a call answered from the CallKit screen before the app joins it. A call accepted in the app and an outgoing call keep the settings `stream_video` gave them.
- [iOS] Only the first activation of a call's audio session reports an outgoing call as connecting. Every activation sends `ActionCallToggleAudioSession`, including after the call connected.
- [iOS] The plugin tells `stream_webrtc_flutter` when CallKit activates or deactivates the audio session, and when no call is left, so WebRTC's audio engine runs only while the app owns the session. It calls `FlutterWebRTCPlugin.audioEngineControl`, which reaches every registration of the WebRTC plugin, one per Flutter engine. The plugin now links `stream_webrtc_flutter` natively and needs `stream_webrtc_flutter` 5.0.0.
- [Android] The full-screen incoming call activity follows the redesigned ringing screen: the app surface instead of the blue `#0955fa`, a 104dp avatar, 64dp accept and decline buttons centred 80dp apart above the bottom, and the design system's `#00A46E` and `#D90D10` in place of the Material green and red. An app that sets `IncomingCallNotificationParams` keeps whatever it set.
- [Android] `IncomingCallNotificationParams.fullScreenTextColor` no longer defaults to white. Left unset, the caller's name, the handle under it and the action labels each take the colour the design gives them rather than all four being painted the same. Setting it still paints all four.
- [Android] `IncomingCallNotificationParams.fullScreenBackgroundColor` no longer defaults to `#0955fa` on the Dart side. The default is the plugin's own resource, so it can be overridden by an app's `colors.xml` as well as through the params.
- [Android] A malformed colour in `IncomingCallNotificationParams` is logged rather than silently ignored. It still falls back to the default.

  The heads-up notification is unchanged. From API 34 it is drawn by the platform's `NotificationCompat.CallStyle`, whose buttons and labels are the system's — `textAccept` and `textDecline` do not reach it. iOS ringing is CallKit, which is system UI throughout and has nothing to restyle.

### ✅ Added

- [Android] `StreamVideoPushNotificationManager.systemAudioOutputs` reports the output Telecom routes each call it holds to. `TelecomAudioEndpoint.fromWireName` and `toAudioOutput` map Telecom's endpoints back to Android audio outputs.
- [Android] The plugin can deliver Stream's pushes itself, so an app no longer needs `firebase_messaging` to ring. Register a background handler at start-up with `StreamVideoPushHandler.registerBackgroundHandler(createStreamVideo, onDispose:)`. Both functions have to be top-level or static, annotated with `@pragma('vm:entry-point')`; `unregisterBackgroundHandler` takes the registration back.
  - A `StreamPushReceiver` in the plugin's manifest receives every Firebase message through Play services' `c2dm RECEIVE` broadcast, which every receiver of the app gets, so it takes nothing away from the app's own Firebase handling or any other SDK's.
  - It routes the pushes that ring or end a ring, `call.ring` and `call.missed`; any other Stream push stays with the app. With the app in the foreground and unlocked, the push goes to the running client, as FlutterFire's `onMessage` would. Otherwise, or when no client is running, it goes to a background Flutter engine of the plugin's own, which runs the factory and the same ringing check as `handleBackgroundMessage`.
  - The app still needs `google-services.json` and the Google Services Gradle plugin, which create the default `FirebaseApp` the FCM token comes from.
  - An app with its own `FirebaseMessagingService` can remove the receiver with `tools:node="remove"` and call `StreamPushMessageHandler.handleMessage(context, remoteMessage)` from it.
  - Without a registered handler, Stream pushes are handled as before.
- `StreamVideoPushNotificationPlatform.getPushToken`, `onPushTokenUpdated` and `receivesPushTokenUpdates`, with `PushTokenKind` and `PushTokenUpdate`, read the device's VoIP, APNs and FCM tokens natively, and the ones the platform issues while the app runs.
- [Android] `AndroidPushConfiguration.reportOutgoingCalls` registers the ringing calls the current user starts with Telecom as outgoing calls, as `IOSPushConfiguration.reportOutgoingCalls` reports them to CallKit. They then get Telecom's audio routes and audio focus management like incoming calls, and a Telecom hold leaves them. Off by default; leave it off if the app calls `startOutgoingCall` itself.
- [Android] `StreamVideoPushNotificationManager.systemManagedCallCids` reports the calls the Telecom integration holds: those already held when the manager starts, such as a call answered while the app was not running, and every change after. The client uses it to leave the audio focus of those calls to Telecom.
- `StreamVideoPushNotificationPlatform.requestAudioEndpoint` and `TelecomAudioEndpoint`: on Android, asks Telecom to route the audio of a call it holds to the earpiece, the speaker, a wired headset or a Bluetooth headset, the one with the given `name` among several, and answers whether it did. Always `false` on iOS.
- `StreamVideoPushNotificationManager.dismissRingingCallByCid` takes a `CallDismissReason`. On Android, for a reason other than `accepted` the call is disconnected from Telecom, as remote for a cancel or an answer on another device and as missed for a missed call; `accepted`, the default, keeps the call registered as before.
- [iOS] `StreamVideoPushNotificationPlugin.showIncomingCall(data:completion:)` runs `completion` once CallKit accepted or refused the call, for an app with its own PushKit delegate that calls PushKit's completion from it.
- Added `StreamVideoPushHandler.handleBackgroundMessage`, which simplifies the ringing setup by running a Stream ringing push through its whole background lifecycle from your Firebase background handler: it builds the client through the factory you give it, observes the ringing events a background isolate can act on, and disposes the client — along with whatever that factory set up — once the user has answered, declined, or let the call time out, or the ring has ended without them, such as when the caller cancels it. It replaces the setup and teardown each integration had to write by hand.
- [iOS] Added `IOSPushConfiguration.reportOutgoingCalls`, off by default. When on, a ringing call the current user starts is reported to CallKit as an outgoing call, which gives the caller the green call indicator, the proximity sensor and the call on the lock screen. It is a video call in CallKit when the ring asked the callees for video. The CallKit call is marked connected when the call connects and ends with it; ending it from CallKit while it still rings cancels the ring. A ring that arrives while the outgoing call still rings times out and is declined as it would be with no call; once the outgoing call connects, it does not time out and ending it is reported as `ActionCallEnded`. If CallKit refuses to start the call, for example because another call of the app is up, the call goes on without CallKit and the refusal is logged. Leave it off if your app already calls `startOutgoingCall` itself.
- The native ringing UI keeps the `ring_id` of the ring push in the call's `extra`, as `ringId`, and reports it back with the call's events, so an accept or decline on it names the ring the user answered. On iOS the VoIP push handler reads it from the push itself.

### 🐞 Fixed

- [Android] A missed-call push for a call that never rang through the plugin, such as a call that rang inside the app, only shows its notification. It no longer asks Telecom to end a call it never had.
- [iOS] A new or rotated PushKit VoIP token is registered with Stream as soon as PushKit issues it, rather than on the next launch, and a token PushKit issues before the plugin registers, as when the app delegate registers PushKit in `didFinishLaunching`, is no longer dropped.
- [Android] An output Telecom routes a call to by itself, from the system's output switcher or a headset that connects, reaches the call, which `stream_video` follows.
- [iOS] A VoIP push now calls PushKit's completion only once CallKit has accepted or refused the incoming call. It used to run right away, and iOS could suspend an app woken in the background before the call reached Dart or its ring timeout was scheduled.
- [iOS] When CallKit activates the audio session again, such as when a call comes off hold after a phone call, the ended interruption the plugin posts now reaches the WebRTC plugin, so the call learns its interruption ended. It was posted from the plugin's CallKit manager, which the WebRTC plugin does not listen to. It is now posted from the shared `AVAudioSession`, so other code that listens to that session's interruptions also gets it on each CallKit activation.
- [Android] WebRTC no longer requests audio focus for a call the Telecom integration holds; Telecom manages the call's focus.
- [iOS] A call answered from CallKit with `configureAudioSession: false` had no audio in either direction.
- [iOS] `setCallConnected` for a call answered from CallKit no longer asks CallKit to answer it again, which sent a second `ActionCallAccept`. A call accepted in the app is still answered in CallKit.
- [iOS] `endCall` or `setCallConnected` with an id that is neither a call the plugin knows nor a uuid no longer crashes the app, and neither does `endCall` after a VoIP push whose call id was not a uuid.
- [Android] While the Telecom integration holds a call, `Call.setAudioOutputDevice` also asks Telecom for the matching endpoint. Telecom owns the audio route of a call it holds, and from Android 17, where the integration is on by default, it kept its own route: picking the speaker left the audio on the earpiece. An endpoint Telecom does not offer yet is waited for up to two seconds, a newer pick replaces one still waiting, and an output Telecom has no endpoint for is left to WebRTC alone. Among several Bluetooth headsets, the one with the picked device's name is asked for. An outgoing call started with `startOutgoingCall` after joining gets the call's output once Telecom holds it. A rejoin or an SFU migration applies the output to WebRTC again but leaves Telecom's route alone, which may have moved to a car or a headset since.
- [Android] While the Telecom integration is on, a call that Telecom fails to answer on Android 14 and later is disconnected in Telecom. It used to be logged as a failed registration and was not disconnected.
- [Android] An incoming call shown from a ringing push rings natively for the call's `autoRejectTimeout`, after which the client rejects it, instead of a fixed 30 seconds. `StreamVideoPushNotificationManager.showIncomingCall` takes it as `ringTimeout`; on iOS it applies to a call shown through it, not to one CallKit shows from a VoIP push.
- [Android] An unanswered ring ends natively once its duration has passed: the notification, the ringtone and the stored call are cleared, Telecom disconnects the call as missed, and an `ActionCallTimeout` is reported. The notification used to disappear after the duration while the ringtone, the ringing service and the Telecom call stayed until Dart ended them. After the app was killed, an alarm clears the stored call and the notification instead; Doze can delay it.
- [Android] `showMissCallNotification` also ends the ring of the call with the same call cid that is still ringing: its notification and ringtone stop, it is forgotten, Telecom disconnects it as missed, and an `ActionCallDismissed` with `CallDismissReason.missed` is reported. It used to leave the ring going.
- An incoming ring keeps following the backend when another native call ends while it rings, such as the user's own outgoing call. It used to stop, so a ring the caller cancelled kept ringing until it timed out.
- [iOS] The plugin no longer activates the audio session itself when it shows, answers or starts a call. The session it activated kept CallKit from activating its own, so WebRTC could run on a session CallKit did not own. CallKit now activates it.
- [iOS] With `supportsHolding: true` (off by default), a call put on hold by another app's call, such as a cellular call answered with Hold & Accept, gets its audio back when that call ends. CallKit takes it off hold even when the other side hung up, and if CallKit then gives the call no working audio session, the plugin ends and starts the call again with CallKit under a new uuid. Dart keeps the call's id and is not told. Until the call is next held, an audio engine that cannot start on a later activation of it restarts it too; a call is restarted at most three times per hold. Recents lists the call once, with its length up to the first restart. A call CallKit refuses to start again after four attempts is ended with `ActionCallEnded`.
- [iOS] A call ended from the CallKit screen while the app is in the background or behind the lock screen reaches the backend straight away. The plugin keeps the app running for up to 10 seconds after CallKit ends a call, so Dart can leave the call or cancel its ring before iOS suspends the app. Until now the other side kept ringing until the app was opened again.
- [iOS] An outgoing call started with `startOutgoingCall` no longer affects the calls after it once it ended. An incoming ring shown later times out again, declining it sends `ActionCallDecline` instead of `ActionCallEnded`, and the next audio session activation no longer reports the ended call to CallKit as connecting.
- [iOS] While a VoIP push rings, `endCall` and `setCallConnected` for another call the plugin tracks, such as an outgoing call, act on that call. They used to act on the ringing call: connecting the outgoing call answered the ring, and ending it declined the ring and left the outgoing call on screen.
- [iOS] CallKit no longer offers to merge calls, and a merge it asks for is refused. A merge used to be accepted although the calls stayed apart, so CallKit showed a conference that did not exist.
- [iOS] A call reported with only some CallKit options, from a VoIP push before Dart first sent its configuration or from native code, no longer offers Hold & Accept or a keypad. A missing option takes the default the SDK sends from Dart: no holding, no DTMF, one call group.
- A mute from the CallKit screen applies to the call it was made on.
- [Android] A decline or accept from the incoming call notification or the full-screen screen in a process no Flutter engine has attached to, such as after the app was killed, now cancels the incoming notification and closes the full-screen screen. The decline still does not reach the backend there, since no Dart code runs to send it.
- [Android] Accepting or starting a call no longer starts a background service, which Android 8 and later refuse for an app in the background and which then skipped the rest of the accept.
- [Android] Two calls ringing at once each keep their own notification and caller avatar. When the first call's avatar loaded, its notification used to be replaced by the second call's, actions included, and the second call's avatar was posted under the first call's notification.
- [Android] Avatar, logo and background requests carry only their own call's headers. The first call's headers used to be added to every later request.
- [Android] `StreamVideoPushNotificationPlatform.isMuted` answers the mute state Telecom reports for the call instead of always `true`. It answers `false` when the Telecom integration does not hold the call, which includes every call while the integration is off (the default below Android 17), and `muteCall` does not change it.
- [iOS] Taking a call off hold no longer marks it unmuted, so muting or unmuting from the app afterwards reaches the CallKit screen.
- [iOS] Answering one of two ringing calls from CallKit no longer reports the other one as accepted in `activeCalls`.
- [iOS] A ring that was already ended, for example because the caller cancelled it, no longer times out later and reports a second, unanswered end.
- [iOS] Declining a waiting call during an answered one no longer forgets the answered call. Hanging it up afterwards is sent as `ActionCallEnded` instead of `ActionCallDecline`, and holding and resuming it no longer reports the audio session inactive or configures it again.
- [iOS] An answered call that ends without CallKit's end action, such as one the app reports ended, one whose end CallKit refuses, or a provider reset, no longer keeps a later ring from timing out, or declining it from being sent as `ActionCallDecline`.
- `registerDevice` right after `connect`, and `unregisterDevice` on web and desktop, no longer throw.
- A failing push token read is logged instead of reported as an uncaught error.
- `unregisterDevice` always stops registering refreshed tokens.
- `unregisterDevice` deletes the registered push token from the backend even when the current token cannot be read.
- A registration still in flight when `unregisterDevice` runs no longer stores its token.
- [Android] The full-screen incoming call screen shows one call and closes only when that call's ring ends. A ring arriving while it is up now replaces the call it shows, so accept and decline act on the new call; they used to act on the first one. Once that call's ring ends the screen closes, and a call still ringing from before keeps only its notification. Ending, declining or timing out another call, such as the user's own outgoing call, no longer closes it, and no other app can close it.
- [Android] The full-screen incoming call screen no longer times the ring out on its own; the ring's timeout closes it along with the notification, the ringtone and the Telecom call. A screen whose call's ring is already over when it comes up or comes back to the front closes, so it no longer stays up when the ring ended just before it opened. Recreating the screen, such as on a rotation, keeps the call it shows.
- [Android 17+] Removing the app from the recent apps while a call rings no longer stops the ringtone and removes the notification. The ring goes on until it is answered, declined, ends or times out.
- [Android 17+] The incoming call heads-up no longer blinks as a ring starts.
- [Android 17+] A ring accepted, declined or cancelled before its ringing service started no longer crashes the app as the service stops.
- [iOS] `String.getDecryptHandle()` no longer crashes on a handle whose JSON is not an object.

## 1.8.0

### 🐞 Fixed

- Unrecognized ringing events are now ignored.
- [Android] Fixed a `NoSuchMethodError` crash on Android 5 and 6 (API 21–23).
- [iOS] `setCallConnected` and `endCall` now respect `configureAudioSession: false`, and `setCallConnected` no longer answers outgoing calls.
- [iOS] Fixed an outgoing call losing its options and `ActionCallStart` data when another call changed state while it was starting.
- [iOS] CallKit mute, hold, group and DTMF events now report the call's uuid unchanged instead of uppercased.
- [iOS] Fixed a held or resumed call toggling between held and active.
- [iOS] Fixed an error when decoding `ActionCallToggleGroup` after ungrouping a CallKit call.

## 1.7.2

### 🐞 Fixed

- [Android] Incoming calls keep their notification and ringtone after one of the app's Flutter engines detaches.

## 1.7.1

### 🐞 Fixed

- Fixed `unregisterDevice()` incorrectly trying to delete an APN device token when `registerApnDeviceToken` is `false`.

### 🔄 Changed

- [Android] Removed the unused `DISABLE_KEYGUARD` and `ACCESS_NOTIFICATION_POLICY` permissions.

## 1.7.0

### 🔄 Changed

- [Android] Migrated the Android module to AGP's built-in Kotlin. The module no longer applies the Kotlin Gradle Plugin (KGP), whose application Android Gradle Plugin 9.0 removed — apps on AGP 9 failed to build because of it.
- Increased minimum Flutter version to 3.44.0, which is required for the built-in Kotlin migration: from 3.44 Flutter applies the Kotlin Gradle Plugin to plugin modules that no longer declare it, keeping AGP 8 builds working.

## 1.6.0

### ✅ Added

- [iOS] Added `ActionCallIncomingFailed` and `IncomingCallFailureReason` to notify when the system blocks showing an incoming call (e.g. due to Do Not Disturb or block list). Listen via `onRingingEvent<ActionCallIncomingFailed>`.
- [Android] Added a Telecom integration for the ringing flow, which registers ringing calls with the platform's [Telecom stack](https://developer.android.com/develop/connectivity/telecom). This gives the call proper audio focus and a place in the system call state, and lets it be answered or hung up from a paired watch, a car head unit or a Bluetooth headset. The incoming call notification and full-screen ringing UI are unchanged. It is on by default on Android 17 and above, where ringing from a push no longer works reliably without it, and off below that, so existing integrations are unaffected. Configure it with `AndroidPushConfiguration(telecom: TelecomPushConfiguration(...))`.

### 🐞 Fixed

- Fixed an issue where `consumeIncomingCall` could create multiple `Call` instances for the same ringing flow, causing state conflicts and UI issues.
- [iOS] Fixed calls answered on the CallKit screen during a cold start or terminated state not being properly joined, or being incorrectly ended on the device. The SDK now reliably detects and joins answered calls in these scenarios.
- [iOS] Fixed the CallKit provider configuration being lost when a VoIP push woke the app before any Dart code had run, which dropped the configured ringtone, icon and Recents behaviour on a cold start.
- [Android] Fixed the incoming call ringtone being silently muted on Android 17. The ringtone is now played from a `phoneCall` foreground service, which Android 17's background audio hardening requires for audio played while no activity is visible.

### 🔄 Changed

- [Android] The plugin now compiles against Java 17, matching the other Stream Video Flutter packages, and adds `androidx.core:core-telecom` and `org.jetbrains.kotlinx:kotlinx-coroutines-android` as dependencies.
- [Android] The plugin now explicitly declares `BLUETOOTH_CONNECT` permission for clarity. It's optional and only needed for Bluetooth features on API 31+. Only the active Bluetooth device will appear if not granted.

## 1.5.0

- Updated `stream_video` dependency to [`1.5.0`](https://pub.dev/packages/stream_video/changelog).

## 1.4.3

### 🐞 Fixed

- Fixed the incoming call UI (CallKit on iOS) ringing for a call whose ringing flow was already resolved before the push was delivered.

## 1.4.2

- Increased minimum Flutter version to 3.38.1.

## 1.4.1

### 🐞 Fixed

- [Android] Fixed a crash in `TransparentActivity` when the activity is recreated with a null intent action (e.g. after process death or restore from recents) ([#1256](https://github.com/GetStream/stream-video-flutter/pull/1256)).

## 1.4.0

- Sync version with `stream_video_flutter` 1.4.0

## 1.3.3

- Sync version with `stream_video_flutter` 1.3.3

## 1.3.2

- Sync version with `stream_video_flutter` 1.3.2

## 1.3.1

### 🐞 Fixed

- [iOS] Fixed race condition where push notification events could be lost if the Flutter EventChannel listener wasn't registered yet.

## 1.3.0

- Sync version with `stream_video_flutter` 1.3.0

## 1.2.4

- Sync version with `stream_video_flutter` 1.2.4

## 1.2.3

### ✅ Added

- Added `includesCallsInRecents` to iOS push configuration to control whether CallKit calls appear in Recents.

### 🐞 Fixed

- [iOS] Fixed CallKit event suppression to avoid repeated mute toggle loops.
- [Android] Fixed issues when accepting incoming calls from detached state (app exited via back button).
- [Android] Fixed incoming call notifications not showing when the app is in a detached state (e.g., after pressing the back button).

## 1.2.2

- Sync version with `stream_video_flutter` 1.2.2

## 1.2.1

🐞 Fixed

- [iOS/macOS] Fixed crash when VoIP push is received before Flutter fully initializes from the terminated state.

## 1.2.0

- Sync version with `stream_video_flutter` 1.2.0

## 1.1.0

- Sync version with `stream_video_flutter` 1.1.0

## 1.0.2

🐞 Fixed

- Fixed incoming call timeout handling.
  - Use `streamVideo.observeCoreRingingEventsForBackground()` instead of `streamVideo.observeCallDeclinedRingingEvent()` in `firebaseMessagingBackgroundHandler` to support all necessary events.

## 1.0.1

- Sync version with `stream_video_flutter` 1.0.1

## 1.0.0

### 🚧 Breaking changes

#### CallKit/Ringing

This release removes the dependency on `flutter_callkit_incoming`, resulting in several breaking changes to CallKit and ringing functionality:

- **CallKit/ringing configuration:** The initialization process is updated. Replace the `pushParams` parameter in `StreamVideoPushNotificationManager` with the new `pushConfiguration` field (`StreamVideoPushConfiguration`).
- **Parameter renaming:** The `nameCaller` parameter has been standardized and renamed to `callerName` across all relevant locations.
- **Removed properties:**
  - The deprecated `callerCustomizationCallback` and `backgroundVoipCallHandler` have been fully removed from `StreamVideoPushNotificationManager`.
  - The previously used `appName` field in `pushParams` has been removed as it was deprecated. On iOS, the app’s product name from build settings is now used instead.
- **API renames and type changes**
  - `onCallKitEvent` is now `onRingingEvent`
  - `observeCoreCallKitEvents` is now `observeCoreRingingEvents`
  - `observeCallAcceptCallKitEvent` is now `observeCallAcceptRingingEvent`
  - `observeCallDeclinedCallKitEvent` is now `observeCallDeclinedRingingEvent`
  - `observeCallEndedCallKitEvent` is now `observeCallEndedRingingEvent`
  - The `CallKitEvent` type is now `RingingEvent`

---

### 🍏 **Swift Package Manager (SPM)**

- Added Swift Package Manager (SPM) support for iOS.
  > [!IMPORTANT]  
  > Flutter's iOS SPM is experimental and disabled by default. You can enable it via `flutter config --enable-swift-package-manager`. Flutter will fall back to CocoaPods for plugins that don't support SPM. See the [Flutter SPM docs](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

## 0.11.2

- Sync version with `stream_video_flutter` 0.11.2

## 0.11.1

- Sync version with `stream_video_flutter` 0.11.1

## 0.11.0

🚧 Build breaking changes

> **Important:** This release includes breaking changes for Android development.
>
> **Android Requirements:**
>
> - Minimum compileSDK 36
> - Android Gradle Plugin >=8.12.1
> - Gradle wrapper >=8.13
> - Kotlin 2.2.0

- Updated minimum Flutter version to 3.32.0
- Updated minimum supported Dart SDK version to 3.8.0

## 0.10.4

- Sync version with `stream_video_flutter` 0.10.4

## 0.10.3

- Sync version with `stream_video_flutter` 0.10.3

## 0.10.2

🔄 Dependency updates

- Updated `flutter_callkit_incoming` dependency to version 2.5.7. That version contains Android 14 compatibility fixes for ringing notifications and lock screen handling.

## 0.10.1

✅ Added

- Added support for customization of display name for ringing notifications by providing `display_name` custom data to the call. See the [documentation](https://getstream.io/video/docs/flutter/advanced/incoming-calls/customization/#display-name-customization) for details.

## 0.10.0

- Sync version with `stream_video_flutter` 0.10.0

## 0.9.6

- Sync version with `stream_video_flutter` 0.9.6

## 0.9.5

- Sync version with `stream_video_flutter` 0.9.5

## 0.9.4

- Sync version with `stream_video_flutter` 0.9.4

## 0.9.3

- Sync version with `stream_video_flutter` 0.9.3

## 0.9.2

- Sync version with `stream_video_flutter` 0.9.2

## 0.9.1

- Sync version with `stream_video_flutter` 0.9.1

## 0.9.0

🐞 Fixed

- (iOS) Synchronized CallKit microphone mute state with the actual call mute state.

## 0.8.4

- Sync version with `stream_video_flutter` 0.8.4

## 0.8.3

- Sync version with `stream_video_flutter` 0.8.3

## 0.8.2

- Sync version with `stream_video_flutter` 0.8.2

## 0.8.1

- Sync version with `stream_video_flutter` 0.8.1

## 0.8.0

- Updated minimum Flutter version to 3.27.4
  - Note: If you updated Flutter version and are using `flutterfire_cli` for push notifications you might need to reactivate it by running: `dart pub global activate flutterfire_cli`.

🐞 Fixed

- **(Windows/Linux)** Fixes compilation issues caused by `stream_webrtc_flutter` package.

## 0.7.2

🐞 Fixed

- Resolved an issue where accepting a second call while already on a call would not open the call screen correctly.
- **(iOS)** Resolved an issue where CallKit calls sometimes were not terminated when the Stream call ended.
- **(iOS)** Fixed a missing app icon on the CallKit screen when the app was in a terminated state.

## 0.7.1

- Sync version with `stream_video_flutter` 0.7.1

## 0.7.0

🚧 Breaking changes

- The package is now compatible with Gradle 8. The minimum required Java version is now 17.
- Updated the `flutter_callkit_incoming` package to version 2.5.0, which also requires Java 17.

🐞 Fixed

- Fixes rejecting ringing call when CallEnd, instead of CallDecline, event is triggered by CallKit during ringing.

## 0.6.1

- Updated minimum Flutter version to 3.24.5

✅ Added

- Added the `StreamVideoPushNotificationManager.ensureFullScreenIntentPermission()` method. This resolves an issue on some Android 14 devices where full-screen notifications would not appear due to missing permissions.
  You can now invoke this method to show a settings screen, allowing users to enable the required permission if it's not already enabled.

🐞 Fixed

- Resolved an issue where CallKit calls would not connect when accepted while the screen was locked.

## 0.6.0

🔄 Dependency updates

- Updated firebase dependencies to fix Xcode 16 build issues

## 0.5.5

- Sync version with `stream_video_flutter` 0.5.5

## 0.5.4

- Dependency updates
  - **Flutter SDK** constraint updated to >=3.22.0 (**Dart SDK** to >=3.4.0 <4.0.0)
  - **json_annotation** updated from ^4.8.0 to ^4.9.0
  - **firebase_core updated** from ^2.15.1 to ^3.4.0
  - **firebase_messaging** updated from ^14.5.0 to ^15.1.1

## 0.5.3

- Sync version with `stream_video_flutter` 0.5.3

## 0.5.2

🐞 Fixed

- Fixed CallKit integration on iOS when app is in a terminated state. It now correctly openes the app when the call is accepted.

## 0.5.1

- Sync version with `stream_video_flutter` 0.5.1

## 0.5.0

🐞 Fixed

- Fixed an issue where the microphone was being muted when the app was running in the background on Android versions greater than 14.

## 0.4.4

- Sync version with `stream_video_flutter` 0.4.4

## 0.4.3

✅ Added

- CallKit now displays appropriate video and audio call labels.

## 0.4.2

- Sync version with `stream_video_flutter` 0.4.2

## 0.4.1

- Sync version with `stream_video_flutter` 0.4.1

## 0.4.0

🚧 Breaking changes

- Updated minimum supported dart SDK version to `3.3.0` (which requires min Flutter SDK `3.19.0`)

## 0.3.9

- Sync version with `stream_video_flutter` 0.3.9

## 0.3.8

- Sync version with `stream_video_flutter` 0.3.8

## 0.3.7

- Updated minimum supported SDK version to Flutter 3.16

## 0.3.6

- Sync version with `stream_video_flutter` 0.3.6

## 0.3.5

- Sync version with `stream_video_flutter` 0.3.5

## 0.3.4

- Sync version with `stream_video_flutter` 0.3.4

## 0.3.3

- Added `StreamCallType` class that replaces depricated String `type` parameter

## 0.3.2

🐞 Fixed

- Various fixes to call ringing and push notifications.

* Fixes call ringing cancellation when app is terminated on iOS (requires additional setup - check Step 6 of the [APNS integration](https://getstream.io/video/docs/flutter/advanced/ringing_and_callkit/#integrating-apns-for-ios)) in our documentation.
* Fixes late push notification handling on Android, where already ended call was ringing if the device was offline and the push was delivered with a delay.
* Fixes call ringing cancellation when caller timed out while calling

- Fixed action tap callback on Android call notification.

## 0.3.1

- Important: Fixes crash for CallKit on iOS.

## 0.3.0

✅ Added

- `callerCustomizationCallback` to `StreamVideoPushNotificationManager` that allow dynamic customization of CallKit call screen.

Example usage:

```dart
pushNotificationManagerProvider: StreamVideoPushNotificationManager.create(
    ...
    callerCustomizationCallback: ({required callCid, callerHandle, callerName}) =>
          CallerCustomizationResponse(name: "Customized $callerName"),
    ),
```

🐞 Fixed

- Fixed ringing call cancellation issues.

🚧 Breaking changes

- Removed the `incomingCallerNameOverride` and `incomingCallerHandlerOverride` from `StreamVideoPushParams` in favor of the new `callerCustomizationCallback` in `StreamVideoPushNotificationManager`.

## 0.2.0

✅ Added

- `incomingCallerNameOverride` and `incomingCallerHandlerOverride` to `StreamVideoPushParams` to allow customization of CallKit call screen
- `participantsAvatarBuilder` and `participantsDisplayNameBuilder` to `StreamOutgoingCallContent` and `StreamIncomingCallContent` to allow customiztion of Incoming and Outgoing call screens

Example usage:

```dart
StreamCallContainer(
   ...
   outgoingCallBuilder: (context, call, callState) =>
           StreamOutgoingCallContent(
               call: call,
               callState: callState,
               participantsDisplayNameBuilder:
                   (context, call, callState, participants) => your widget here,
           ),
)
```

🐞 Fixed

- App icon in CallKit screen is now visible in dedicated button when correctly configured.

## 0.1.1

- Aligned version with other Stream Video packages

## 0.1.0

- Added helper class for iOS native push initialization
- Fixes for iOS CallKit implementation
- Fixes for Android ringing implementation
- Added event listeners for call state changes

## 0.0.4

- Updated minimum supported `SDK` version to Flutter 3.10/Dart 3.0
- Updated `stream_video` dependency to [`0.0.3`](https://pub.dev/packages/stream_video/changelog).

## 0.0.3

- Adds ability to update provider names for Firebase and APNS

## 0.0.2

- Updates for backend

## 0.0.1

- Initial beta release of Stream Video 🚀
