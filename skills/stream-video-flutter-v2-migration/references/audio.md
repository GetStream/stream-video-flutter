# Audio and devices

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

**Audio members moved to `PlatformAudioController`.** These members of `RtcMediaDeviceNotifier.instance` are now on `PlatformAudioController.instance`, with the same names and parameters: `nativeWebRtcEventsStream`, `speechActivityStream`, `triggeriOSAudioRouteSelectionUI`, `isAudioPlayoutPauseSupported`, `isAudioPlayoutPaused`, `audioPlayoutPausedChanges`, `pauseAudioPlayout`, `resumeAudioPlayout`, `resumeWebAudioPlayback`, `regainAndroidAudioFocus` and `reinitializeAudioConfiguration`. There is no `dart fix` for this: replace `RtcMediaDeviceNotifier.instance.pauseAudioPlayout()` with `PlatformAudioController.instance.pauseAudioPlayout()`, and so on. `RtcMediaDeviceNotifier` keeps the device lists and `onDeviceChange`.

**`handleCallInterruptionCallbacks` is removed.** Each call now handles interruptions of its audio itself, such as a phone call or another app taking the audio. Delete the call and your own mute logic. To have the microphone muted during an interruption and restored after it, as the documented 1.x callbacks did, set the reaction:

```dart
StreamVideoOptions(
  defaultCallPreferences: DefaultCallPreferences(
    audioInterruptionReaction: AudioInterruptionReaction.muteMicrophone,
  ),
);
```

For anything else, read `call.state.value.isAudioInterrupted`. On Android an interruption is now only a loss of audio focus, so `READ_PHONE_STATE` is not needed for it. See [Handling system audio interruptions](https://getstream.io/video/docs/flutter/v2/advanced/handling-system-audio-interruptions/).

Smaller changes:

- `RtcMediaDevice.iOSExternalPorts` and `androidExternalAudioDeviceType` are removed. Use `device.isExternal`.
- `ScreenSharingStoppedEvent.data` is replaced by `trackId`: `event.data?['trackId']` becomes `event.trackId`. `ScreenSharingStartedEvent.data` is removed. `InterruptionBeginEvent` and `InterruptionEndEvent` are removed. They were never sent.
- A custom `AudioProcessor` has to extend the class instead of implementing it, be declared `final`, `base` or `sealed`, and return plain values and throw instead of returning a `Result`.

**Behaviour changes**

- Nothing mutes the microphone during an audio interruption unless you set `audioInterruptionReaction`. The default is `none`.
- On Android, a call held by the Telecom integration of the push package reports no interruptions, so `audioInterruptionReaction` does nothing for it. The push guide covers how a held call behaves.
- On Android, `regainAndroidAudioFocus` acts only during a call.
- On Android, a call shown in the system call UI follows the audio output the system routes it to, so `CallState.audioOutputDevice` changes when the user picks an output there.
- On web, `setAudioOutputDevice` fails in Safari and other WebKit browsers. Hide your output picker when `RtcMediaDeviceNotifier.isAudioOutputSelectionSupported` is false.
- On iOS devices without multitasking camera access, the camera is muted while the app is in the background, also with `muteVideoWhenInBackground: false`.
- A ringing call can use its own audio policy, `StreamVideoOptions.ringingAudioConfigurationPolicy`. It replaces the CallKit audio session options of the push package.
