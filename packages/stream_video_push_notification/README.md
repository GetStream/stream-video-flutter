## Stream Video Push Notifications
Push notification support for Stream Video. Please see the official package `stream_video_flutter` for detailed information on how it can be used.

### Firebase

The package reads the device's push tokens natively and does not depend on the Firebase Flutter
plugins. On iOS, an app that rings over PushKit needs no Firebase at all.

On Android, Stream's pushes arrive through Firebase Cloud Messaging. The plugin reads the FCM token
from the default `FirebaseApp`, which `google-services.json` and the Google Services Gradle plugin
create (or `Firebase.initializeApp`, in an app that has `firebase_core`). The app does not need
`firebase_messaging`: register a background handler at start-up and the plugin delivers Stream's
pushes itself.

```dart
/// Builds the client for a push. It runs in a background engine that never
/// ran `main()`, so it sets up what the client needs, reads the stored
/// credentials and fetches a token. Returns null if nobody is logged in.
@pragma('vm:entry-point')
Future<StreamVideo?> createPushStreamVideo() async {
  // ...
}

/// Tears down what [createPushStreamVideo] set up, once the SDK is done with
/// the client.
@pragma('vm:entry-point')
Future<void> disposePushStreamVideo() async {
  // ...
}

// At start-up:
await StreamVideoPushHandler.registerBackgroundHandler(
  createPushStreamVideo,
  onDispose: disposePushStreamVideo,
);
```

Both functions have to be top-level or static and keep the `@pragma('vm:entry-point')`, or a
release build drops them. The registration is kept across launches and app updates until
`StreamVideoPushHandler.unregisterBackgroundHandler`; registering on every start-up keeps it
pointing at the current functions. `registerBackgroundHandler` does nothing on iOS. An app that
drops `firebase_messaging` in an update has no registration until the updated app first runs, so
pushes that arrive before the user opens it do not ring.

The plugin's `StreamPushReceiver` gets every Firebase message next to the app's own handling and
takes only the pushes that ring or end a ring, `call.ring` and `call.missed`. While the app is
running, also in the background or behind the lock screen, the push goes to the running client,
so one client answers the ring. When no client is running, the app's activity is gone, or the
running client does not answer within 8 seconds, it goes to a background Flutter engine of the
plugin's own, which runs `createPushStreamVideo`, checks the call still rings, and disposes the
client once the ring is over.

An app that keeps `firebase_messaging` for its own pushes registers the background handler as well
and can keep passing Stream's pushes to `StreamVideoPushHandler.handleBackgroundMessage`. A push
the plugin already ran is not run again, and one the plugin handed back, for example because
`createPushStreamVideo` threw, runs there instead.

An app that has its own `FirebaseMessagingService` and wants to route Stream's pushes itself can
remove the receiver from its manifest (with `xmlns:tools="http://schemas.android.com/tools"` on the
`<manifest>` element) and hand the messages to the plugin from its service:

```xml
<receiver
    android:name="io.getstream.video.flutter.stream_video_push_notification.messaging.StreamPushReceiver"
    tools:node="remove" />
```

```kotlin
import io.getstream.video.flutter.stream_video_push_notification.messaging.StreamPushMessageHandler

override fun onMessageReceived(remoteMessage: RemoteMessage) {
    if (StreamPushMessageHandler.handleMessage(this, remoteMessage)) return
    // The app's own pushes.
}
```

In an app without `firebase_messaging` or another `FirebaseMessagingService`, a new FCM token is
registered with Stream as soon as Firebase issues it. Otherwise, and for a token issued while the
app is not running, the SDK registers it the next time the client connects.

Without a registered handler, the app hands Stream's pushes to the SDK from `firebase_messaging`'s
background handler, as before, registered at start-up with
`FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler)`:

```dart
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await StreamVideoPushHandler.handleBackgroundMessage(
    message.data,
    createStreamVideo: createPushStreamVideo,
    onDispose: disposePushStreamVideo,
  );
}
```

### Android Telecom integration

On Android the ringing flow can additionally register calls with the platform's
[Telecom stack](https://developer.android.com/develop/connectivity/telecom) through Jetpack Telecom.
This does not replace the incoming call notification or the full-screen ringing UI — it layers
system awareness on top of them, which gives the call proper audio focus, a place in the system call
state, and lets it be answered or hung up from a paired watch, a car head unit or a Bluetooth
headset.

Whether it is on by default depends on the Android version:

| Android version | Default | Why |
| --- | --- | --- |
| 17 and above | **On** — opt out with `enabled: false` | For an app targeting API 37, the platform will not play a ringtone from a service started by a push unless the call is in the Telecom stack, so ringing does not work correctly without it |
| Below 17 | **Off** — opt in with `enabled: true` | Ringing works without it, so nothing about an existing integration changes |

The default follows the Android version of the **device**, not your `targetSdk`, so it is also on
for an app targeting a lower API that happens to run on Android 17. That is deliberately
conservative: if you target below API 37 the restriction does not apply to you, and opting out
leaves the ringing flow exactly as it was.

An explicit `enabled` always wins on both. Leave it unset to take the default for whatever version
the app is running on:

```dart
StreamVideoPushNotificationManager.create(
  iosPushProvider: const StreamVideoPushProvider.apn(name: 'apn-provider'),
  androidPushProvider: const StreamVideoPushProvider.firebase(name: 'firebase-provider'),
  pushConfiguration: const StreamVideoPushConfiguration(
    android: AndroidPushConfiguration(
      telecom: TelecomPushConfiguration(
        // Optional. Omit to follow the table above, `true` to force it on below Android 17,
        // `false` to opt out on Android 17 and above.
        enabled: true,
        // Optional. URI scheme for the call address reported to Telecom, defaults to the
        // application id. `myapp` produces an address of `myapp:<callCid>`.
        schema: 'myapp',
      ),
    ),
  ),
);
```

Requirements and behaviour:

- Android 8.0 (API 26) or newer. On older versions the integration is skipped.
- The `MANAGE_OWN_CALLS` permission, which the plugin already declares for you.
- `BLUETOOTH_CONNECT` is optional and only affects Bluetooth device names, see below.
- Below Android 17 only, devices without a telephony stack or a default dialer (some tablets and TV
  devices) are skipped. From Android 17 the API level is the only requirement, because skipping the
  integration there would take working ringing with it.

In every skipped case the ringing flow behaves exactly as it does with Telecom disabled, so enabling
the option is safe across a mixed device fleet.

Jetpack Telecom uses `BLUETOOTH_CONNECT` to read the names of connected Bluetooth devices when it
reports the available audio endpoints. The plugin declares it, but from Android 12 (API 31) it is a
runtime permission, so it only takes effect once your app requests it — the SDK does not prompt,
since when to ask is your app's decision.

Nothing about ringing depends on it. `CallsManager.addCall` requires only `MANAGE_OWN_CALLS`, and
Jetpack Telecom checks the Bluetooth grant before every use and falls back cleanly. Without it, only
the active Bluetooth device is surfaced and its name falls back to a generic default.

By default, outgoing calls are registered with Telecom only when you call `startOutgoingCall`. To
have the SDK register the ringing calls the current user starts, turn on `reportOutgoingCalls`,
as on iOS (below):

```dart
StreamVideoPushNotificationManager.create(
  // ...
  pushConfiguration: const StreamVideoPushConfiguration(
    android: AndroidPushConfiguration(reportOutgoingCalls: true),
  ),
);
```

The call is then in Telecom as long as it rings and until it ends, like an incoming one: it gets
the audio routes Telecom offers and Telecom's management of its audio focus, and a Telecom hold
leaves it, as described below. Leave it off if your app calls `startOutgoingCall` itself, or the
call is registered twice.

When Telecom puts a call on hold, for example because the user answered a phone call with
**Hold and answer** or pressed hold on a watch, the SDK leaves the call, as the native Android SDK
does: Telecom does not resume the call when the phone call ends, so it would stay silent. A hold
asked for with `holdCall` ends the call the same way. With `allowMultipleActiveCalls` on, the SDK
does not leave the call, since Telecom also holds the call in progress when the user answers
another of the app's calls.

Telecom owns the audio route of a call registered with it. `Call.setAudioOutputDevice` asks Telecom
for the matching endpoint (earpiece, speaker, wired headset or Bluetooth) as well as switching WebRTC
to the device, so the output picker works the same way with the integration on. The output passed
to `join` is asked for once; a rejoin or migration leaves Telecom's route as it is, since the
system may have moved it to a headset or a car.

### iOS outgoing calls

By default only incoming calls go through CallKit. To report the ringing calls the current user
starts as outgoing CallKit calls too, turn on `reportOutgoingCalls`:

```dart
StreamVideoPushNotificationManager.create(
  // ...
  pushConfiguration: const StreamVideoPushConfiguration(
    ios: IOSPushConfiguration(reportOutgoingCalls: true),
  ),
);
```

The caller then gets what a phone call gets: the green call indicator instead of the orange
microphone one, the proximity sensor turning the screen off at the ear, and the call on the lock
screen. The CallKit call is marked connected when the call connects and ends with it; ending it
from CallKit while it still rings cancels the ring.

Leave it off if your app already calls `startOutgoingCall` itself, or CallKit shows two calls.

### iOS call history

CallKit lists every call it displayed in the system Recents. Report how a call ended to control how
it is listed there — for example so an unanswered call shows up as a missed call rather than a
regular one:

```dart
await pushNotificationManager.reportCallEnded(
  uuid,
  reason: CallEndedReason.unanswered,
);
```

This is a no-op on Android.
