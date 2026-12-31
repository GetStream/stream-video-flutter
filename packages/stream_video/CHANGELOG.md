## Upcoming (major)

`stream_video` 2.0.0 is a pure-Dart package: it no longer depends on Flutter or on the WebRTC plugin, and reaches both through interfaces that `stream_video_flutter` registers. Users, tokens, `Result` and the state emitters come from `stream_core`, ringing and push were redesigned around `StreamVideo.ringing`, and a `Call` has stricter leave, end and reconnect rules. Run `dart fix --apply` first; it migrates most renames. The migration guide has the details.

### ⚠️ Breaking

- **Pure Dart.** `stream_video` no longer depends on Flutter or `stream_webrtc_flutter`. Flutter apps depend on `stream_video_flutter`, which registers the `WebRtcEngine` and `StreamVideoPlatform` this package needs. A test that creates calls has to set `WebRtcEngine.instance` itself.
- **Exports.** The regenerated API models add names that `stream_chat_flutter` also exports, such as `MessageResponse`, `Command` and `QueryUsersResponse`. Hide the ones that clash.
- **Users.** `User` comes from `stream_core`: `UserInfo` is no longer wrapped (`user.info` is gone, fields are flat), `extraData` is `custom`, `name` is non-null and falls back to the id, `User.regular` is removed, `User.guest` takes the id positionally, `User.anonymous` no longer takes a `userId`, and `UserType.authenticated` is `UserType.regular`.
- **Tokens.** `UserToken.jwt(...)` is `UserToken(...)` and always validates the `user_id` claim. `TokenProvider.from` is removed: pass `userToken`, `tokenLoader` and `onTokenUpdated` to `StreamVideo`. `onTokenUpdated` is no longer awaited, and for a static token it runs on first use and after every refresh.
- **Connection.** A coordinator connection whose token cannot be loaded, or whose token or API key the server refuses, is closed as an authentication failure instead of being retried forever. The error is on `CoordinatorDisconnectedEvent.apiError`.
- **Results.** `Result`, `Success` and `Failure` come from `stream_core`. `fold` takes `onSuccess`/`onFailure` (`foldResult` keeps the old shape), `Result.error` and `Result.errorWithCause` are replaced by `failureWithError`, `whenOrElse`, `whenOrNull`, `foldOrElse` and `foldOrNull` are removed, and `Failure.error` is an `Object` (use `.videoError`).
- **Errors.** `VideoError` is `StreamVideoException` and implements `Exception`, so `on Error catch` no longer matches it. A server failure's `cause` is a `StreamApiException`; read `apiStatusCode`, `apiErrorCode`, `isUnrecoverable`, `retryAfter` and `apiError` on the exception instead of matching on `cause`.
- **Emitters.** `StateEmitter` and `SharedEmitter` come from `stream_core`: they are streams themselves (no `asStream()` or `valueStream`), a state emitter is always seeded, and equal consecutive values are emitted once. `SharedEmitter.firstWhere` has no `timeLimit`; use `waitFor`.
- **Client.** `StreamVideo.create` no longer sets up logging (call `StreamVideo.configureLogging`). `failIfSingletonExists` is replaced by `onInstanceReplaced`, and the replaced client is no longer disconnected. `StreamVideoOptions.androidAudioConfiguration` is removed in favour of `AudioConfigurationPolicy.custom`, and `audioConfigurationPolicy` is non-nullable. The no-op `precacheGenericSdps` parameter of `StreamVideo.create` is removed.
- **`CoordinatorClient`.** A class that implements it has to add `getCallRingState`, `reportHlsStats` and the `enableHlsPlayback` and `unifiedSessionId` parameters of `joinCall`. `CallJoinedData` is no longer exported.
- **Events.** `StreamVideo.events` carries the same `StreamCall*Event` types as `Call.callEvents`; the `CoordinatorCall*Event` names are deprecated aliases. Reading and matching events still compiles, constructing one does not. `Call.callEvents` carries only that call's events, and no longer carries `StreamCallConnectedEvent` or `StreamCallDisconnectedEvent`, so a listener for them stops firing with only a deprecation warning; listen for `CoordinatorConnectedEvent` and `CoordinatorDisconnectedEvent` on `StreamVideo.events`.
- **Ringing API.** The deprecated `observeCoreCallKitEvents`, `observeCall*CallKitEvent` and `handleVoipPushNotification` are removed; use `observeCoreRingingEvents`, `observeCall*RingingEvent` and `handleRingingFlowNotifications` on `StreamVideo.ringing`. `ActionCallToggleGroup` is removed, and `RingingEvent` gains `ActionCallDismissed`, which an exhaustive `switch` has to handle. `disposeAfterResolvingRinging` disposes on `ActionCallDismissed` and no longer on `ActionCallTimeout`.
- **`PushNotificationManager`.** The interface is trimmed to what a call needs and gains callbacks and getters for the native call UI (`onRingEnded`, `onCallLeft`, `onCallAccepted`, `systemManagedCallCids` and related). `startOutgoingCall`, `endCall`, `endAllCalls` and the other commands are on `StreamVideoPushNotificationManager`. `registerDevice` and `unregisterDevice` return `Future<Result<None>>`. A custom implementation has to be updated.
- **Disconnecting.** `StreamVideo.disconnect()` also returns a failure when the push device could not be unregistered. The user is disconnected anyway; call it again to retry.
- **Single-use calls.** Joining a `Call` after it was left or ended fails with `CallLeftException`. Get a new `Call` to join again.
- **Leaving.** A call this side leaves disconnects with `DisconnectReasonLeft`, not `DisconnectReasonCancelled`, which now only means the caller cancelled the ring. `DisconnectReason` is sealed; `DisconnectReasonTimeout` and `DisconnectReasonManuallyClosed` are removed.
- **Ending.** `Call.end` ends the call on the server first, and when the server refuses, for example without the end-call permission, the call keeps running and the failure is returned. Call `Call.leave` where the old behaviour acted as a leave. Detect an ended call with `is DisconnectReasonEnded`, not `==`.
- **Reconnects.** A call that cannot recover now gives up instead of retrying forever: after repeated rejoins or failed attempts, or with `DisconnectReasonUnsupportedNetwork` when ICE never connects. An SFU connection the server closes for good disconnects with `DisconnectReasonFailure`. `CallStatusReconnecting.attempt` counts every attempt from 1.
- **Call actions.** `Call`'s action methods (members, permissions, moderation, recording, captions, reactions and others) are extension methods on `CallActions`. They cannot be stubbed or overridden, and a `show Call` import also has to show `CallActions`.
- **Call API.** `setAudioBitrateProfile` is async and can fail. `updateViewportVisibility`, `updateSubscription` and `removeSubscription` are internal (report to `Call.viewportVisibility`), `VisibilityChange` is removed, and `Call.reject` and `end` take a new optional `initiator` that a class implementing `Call` has to add.
- **Call state.** `CallState.startedAt` no longer falls back to `liveStartedAt`, `participantCount` includes anonymous participants before the join too, and `StreamTranscriptionSettings.language` is nullable. The lists from `Call.closedCaptions` are unmodifiable.
- **`CallPreferences`.** A class that implements it has to add `audioInterruptionReaction` and `maxIceFailuresWithoutConnect`. `RetryConfig.callRejoinTimeout` is removed; use `CallPreferences.networkAvailabilityTimeout`.
- **Audio.** The app-wide audio members of `RtcMediaDeviceNotifier` (playout pause and resume, the native event and speech activity streams, the iOS route picker, Android focus) moved to `PlatformAudioController.instance`, except `nativePauseAudioPlayout` and `nativeResumeAudioPlayout`, which are removed (use `pauseAudioPlayout` and `resumeAudioPlayout`). `InterruptionEvent`, `InterruptionBeginEvent` and `InterruptionEndEvent` are removed and `NativeWebRtcEvent` is sealed. `handleCallInterruptionCallbacks` is removed: use `CallState.isAudioInterrupted` and `CallPreferences.audioInterruptionReaction`.
- **Audio processing and moderation.** `AudioProcessor` comes from `stream_webrtc_interface`, is an `abstract base class` (extend it) and throws instead of returning a `Result`. `VideoModerationConfig.applyBlur` and `Call.setModerationBlurEffectHandlers` are replaced by `VideoModerationConfig.blur(filter:)`, and `VideoModerationConfig` is a `final class`.
- **Devices and tracks.** `RtcMediaDevice.iOSExternalPorts` and `androidExternalAudioDeviceType` are removed; use `isExternal`. `Call.ensureNativeFactory`, `RtcLocalTrack` and `MediaDevices.getMedia` use the `PeerConnectionFactory` contract. `ScreenSharingStoppedEvent` carries a `trackId` instead of a `data` map, `ScreenSharingStartedEvent` no longer has one, and `RtcLocalScreenShareTrackExt.compareScreenShareMode` is removed.
- **Generated models.** The OpenAPI models are regenerated: enum types are named for their values and lose the `Enum` suffix (the old names are deprecated aliases) and have no `fromJson`/`toJson`, some constructors need new arguments, and `custom` maps allow null values. The ingress `fps` and audio `channels` are `int`s: `IngressSourceRequestFpsEnum` and `IngressAudioEncodingOptionsRequestChannelsEnum` alias `int`, so their constants are gone; pass the number (`30`, not `IngressSourceRequestFpsEnum.number30`).
- **Sorting.** `ifInvisibleBy` takes a `ParticipantPriority` instead of a `Comparator`. Pass the priority of the same name, such as `ifInvisibleBy(dominantSpeakerPriority)`; `dart fix` cannot migrate it.
- **Platform.** `CurrentPlatform` and `PlatformType` come from `stream_core`; `CurrentPlatform.name` is `operatingSystem`. The native WebRTC version constants moved to `stream_video_flutter`.

### ⚠️ Deprecated

- **Ringing.** The ringing methods on `StreamVideo` are deprecated; call them on `StreamVideo.ringing`. `disposeAfterResolvingRinging` is deprecated in favour of `StreamVideoPushHandler.handleBackgroundMessage` from `stream_video_push_notification`.
- **Errors.** `VideoError` and `VideoErrorWithCause` are aliases of `StreamVideoException` and `StreamVideoExceptionWithCause`; `dart fix --apply` renames them. `StreamVideoExceptionWithCause.cause` is deprecated.
- **Events.** `CoordinatorEvent`, `CoordinatorCallEvent` and every `CoordinatorCall*Event` are aliases of `StreamVideoEvent`, `StreamCallEvent` and `StreamCall*Event`; `dart fix --apply` renames them. `user` on the accepted and rejected events is `acceptedBy` and `rejectedBy`, and `data` on the created and ringing events is replaced by direct fields.
- **Disconnect reasons.** `DisconnectReason.callEnded()` is `nativeCallEnded()`, reported only when the system call UI ends the call; `dart fix --apply` renames it.
- **Settings enums.** `NoiseCancellationSettingsMode` is a deprecated alias of `FeatureActivationMode`, which is no longer an enum: `values`, `name` and `index` are gone and a `switch` needs a `default`. `dart fix --apply` renames it.
- **Transcription settings.** `TranscriptionSettingsLanguage.toStartTranscriptionDto()` and `toStartClosedCaptionsDto()` return the same value as `toOpenDto()`; use that.
- **`Call.connectOptions` setter.** Use `Call.setConnectOptions`, which reports whether the options were applied.

### ✅ Added

- `StreamVideo.ringing`, the ringing API in one place, and `StreamPushPayload` for recognising a Stream push before handing it over.
- `StreamVideo.runWithoutMedia`, a client for handling a push in the background, `StreamVideo.ready` and `StreamVideo.configureLogging`.
- Anonymous users can carry a token, for call-restricted access such as closed livestreams.
- `Call.setVideoFilter` and `Call.setAudioFilter` filter the camera and microphone before they are sent; `AudioProcessor.toFilter` runs an audio processor as one.
- End-to-end encryption on the web, in browsers with encoded transforms.
- HLS playback for livestream viewers, on Android, iOS, macOS and the web: with `Call.join(enableHlsPlayback: true)` and a `StreamVideoOptions.hlsPlayerFactory` from `stream_video_hls`, the backend can send a viewer to HLS. `CallState.playbackType`, `hlsPlaybackState` and `hlsPlaybackError` report it, and `Call.setHlsPlaybackPaused` and `retryHlsPlayback` control it. After a lost connection is restored, playback follows a call that ended, went back to backstage or restarted its broadcast in the meantime.
- `DisconnectReason.left`, `LeaveInitiator` and an `initiator` on `Call.end` and `Call.reject` say who made a call leave or end and why.
- `CallState.endedBy`: the user who ended the call, when known.
- `DisconnectReasonUnsupportedNetwork` and `CallPreferences.maxIceFailuresWithoutConnect`, for networks that cannot carry WebRTC.
- `CallState.isAudioInterrupted` and `AudioInterruptionReaction`: a call can mute the microphone while a phone call, alarm or another app interrupts its audio.
- `StreamVideoOptions.ringingAudioConfigurationPolicy` sets the audio policy of ringing calls, and `Call.audioConfigurationPolicy` reports the one in effect.
- `IncomingVideoQuality`, with `Call.incomingVideoQuality` and `setIncomingVideoQuality`.
- `Call.viewportVisibility` derives one visibility and subscription size per track from every place a participant is drawn.
- `sortParticipants`, `byPriority` and a `…Priority` for every sorting criterion: participants on screen keep their place, and one who is off screen takes the tile with the least claim to it.
- The caller of a ringing call polls the ring state when the accept or reject event does not arrive (`StreamVideoOptions.ringStatePolling`).
- `Call.dispose()`, `Call.currentUser`, `Call.liveDurationStream`, `Call.isAudioProcessorConfigured` and `CallState.isRingingWithVideo`.
- The connection states of `StreamVideo.state` (`StateConnected`, `StateFailed` and related), `LatencySettings`, `SdpPolicy` with `SdpMunging`, `SdpType` and `SdpLine`, and `CallParticipantPin` are exported.
- `RetryConfig.rpcTimeout`: coordinator requests time out, after 10 seconds by default.
- `StreamCallScreenShareFailedEvent`, `StreamCallStatsReportReadyEvent`, `CallPermission.sendData`, `AudioRouteChangedEvent.reason` and `ScreenShareConstraints.systemPickerSourceId`.

### 🔄 Changed

- `StreamVideo.dispose()` leaves and disposes its calls and disconnects the user, keeping the push device registered. `connect()` and `disconnect()` run one at a time in the order they are called, and `disconnect()` unregisters the push device even when the user never connected.
- Leaving or disposing an outgoing call you created while it still rings cancels the ring, and leaving any call tells the native call UI.
- An incoming ring becomes an active call only once accepted, so `StreamVideo.activeCalls` and what follows it, such as the Android ongoing-call service, start on accept.
- Ring outcomes are decided by one set of rules (`RingingSnapshot`) for events, pushes and ring-state checks. A callee whose accept reached the server stays in the call when the caller cancels, and a caller that is the only member rings until its timeout. A ring the user has not answered is left once nobody is left in its call, and is dismissed when the caller cancels even if another callee accepted.
- `Call.getOrCreate` and `Call.get` apply the call settings to `connectOptions` before they return.
- `ClientState.removeActiveCall` and `watchedCalls` track each `Call` instance, so two instances for the same call are independent.
- On a call with backstage, a user with the `join-backstage` capability stays in the call when the livestream ends.
- Failed requests honour `Retry-After`, are not retried when cancelled or answered with a 4xx, and report the method, host and path in `StreamVideoException.message`.
- With `closedCaptionsVisibilityDurationMs` at 0 or less, captions stay until newer ones replace them.
- Guest users are created once, with their `name`, `image` and `custom` data.
- WebRTC is reached through `stream_webrtc_interface` 1.0.0; Flutter apps get `stream_webrtc_flutter` 5.0.0 through `stream_video_flutter`.
- The minimum `dio` version is 5.10.0.

### 🐞 Fixed

- A push device that could not be unregistered is unregistered by the next `disconnect()`.
- The camera, microphone and screen share are no longer reopened when a call rejoins or moves to another SFU, and joining from the lobby keeps the tracks it opened.
- A reconnect no longer drops the video of participants whose tracks had not arrived, hangs when the network drops mid-attempt, or reorders participant tiles.
- A participant's video no longer shows a placeholder when its media arrived before the participant was known.
- The client reconnects after a network loss or a quick trip to the background, instead of the coordinator connection staying closed.
- A `connect()` that fails on the network, such as while offline, still returns the failure, but the client keeps trying until it connects or `disconnect()` is called.
- The microphone and camera can be turned off while the call is still connecting. It used to fail, and the device went live anyway.
- Other participants see the correct state of a muted or recaptured microphone or camera. On web, joining with the microphone on could leave it muted for everyone else.
- A ring accepted, declined or ended elsewhere now ends on this device too, including one handled in the background, and a socket drop while ringing no longer leaves the ring stale.
- Hanging up on the native call screen after answering, before the call is joined, rejects the call instead of joining it. Declining there rejects the call even when it can't be fetched, a failed accept no longer keeps the caller ringing, and a call answered there that is no longer ringing is ended without sending an accept.
- `CallState.endedAt` is always set after your own `Call.end` succeeds.
- `Call.accept()` succeeds when the server applied the accept but its response was lost.
- [iOS] A screen share broadcast started from Control Center is shared in the active call, and one that cannot be shared ends with an error.
- [iOS] The speaker or receiver the user chose is put back when the system moves audio on its own, such as after a CallKit hold.
- [Android] A headset that connects during a call takes over its audio, as on iOS, and the call goes back to its default output once the headset disconnects.
- [Web] Remote audio on Safari no longer goes silent when another participant joins, and stopping a screen share also stops its tab audio.
- The participant sort no longer reorders tiles that are visible on screen.
- `Call.setCameraTargetResolution` is kept across sessions, `Call.update` no longer clears custom data, and the incoming video settings can be set before joining.
- Leaving a call while it reconnects no longer leaves a new connection open.

## Upcoming (minor)

### 🐞 Fixed

- The coordinator WebSocket no longer reconnects forever when the server refuses a static token (for example an expired one). It now stays disconnected until the next `connect()`. To refresh expired tokens, use a token loader.
- `Call.callDurationStream` now emits the current duration as soon as it is listened to.
- The first coordinator connect now sends the full device and app info in the `X-Stream-Client` header.

## 1.8.0

### ✅ Added

- Added `Call.setAudioConfigurationPolicy` to set a call's audio policy before joining. Pass `null` to fall back to `StreamVideoOptions.audioConfigurationPolicy`. Stop lobby preview tracks before changing it.
- Added `CallPreferences.withAudioConfigurationPolicy`, which returns a copy with a different audio policy.

### 🔄 Changed

- `Call.setAudioBitrateProfile` now always allows switching back to `voiceStandard`, and setting the current profile no longer restarts the microphone.
- Leaving `musicHighQuality` restores noise cancellation only if it was on before. Joining with `musicHighQuality` no longer turns it on for `autoOn` call types.
- `AudioConfigurationPolicy` values now compare by value.
- `ActionCallToggleGroup.callUUIDToGroupWith` is now nullable (null when CallKit ungroups the call).
- `StreamVideo.connect()` now respects `StreamVideoOptions.includeUserDetailsForAutoConnect` when `includeUserDetails` isn't passed.

### 🐞 Fixed

- [iOS] Stereo playout now follows the call's audio policy (`HiFiAudioPolicy`, `ViewerAudioPolicy`) and no longer carries over from an earlier HiFi call.
- Fixed an audio bitrate profile set before joining being ignored, or lost after a reconnect.
- `StreamVideo.disconnect()` now leaves all active calls first, so they no longer keep publishing after disconnect.
- Accepting a call from the native ringing screen on a cold start no longer overwrites the user's name when `includeUserDetailsForAutoConnect` is `false`.

## 1.7.2

### ✅ Added

- Added `RtcMediaDeviceNotifier.isAudioPlayoutPaused`, `audioPlayoutPausedChanges` and `isAudioPlayoutPauseSupported`.
- [Web] `RtcMediaDeviceNotifier.pauseAudioPlayout()` and `resumeAudioPlayout()` now work on web.
- Added `AudioConfigurationPolicy.defaultsToSpeaker`, which is `true` for the viewer policy. `AudioConfigurationPolicy.custom` takes an optional `defaultsToSpeaker`, which otherwise follows the base policy.
- `CallState.participantCount` and `anonymousParticipantCount` are set from the call's session as soon as it is fetched, instead of staying 0 until the first count update. Once you join, the SFU's counts still take over.

### 🔄 Changed

- `stream_video` now requires `jose` 0.3.5+2 or newer.

### 🐞 Fixed

- `CallState.endedAt` is now set when the call ends while you are joined or watching it.
- [iOS] Livestream viewers on `AudioConfigurationPolicy.viewer()` now hear the stream through the loudspeaker instead of the earpiece, whatever the call type's audio settings say. Headphones and Bluetooth devices still take priority, and an output picked with `Call.setAudioOutputDevice` still applies.
- [iOS] `Call.resumeAudio` now restores the audio output the call was using, such as the loudspeaker, instead of falling back to the earpiece.
- Changing the audio output device now uses the call's audio policy instead of the client-wide one.

## 1.7.1

### ✅ Added

- Added `AndroidCallServiceKind` and `AudioConfigurationPolicy.androidCallServiceKind`, which pick the Android foreground service a call runs in.

## 1.7.0

### ✅ Added

- Added `Call.participantsStream`, which emits the participant list at an interval that grows with the participant count.
- Added `CallPreferences.participantsThrottleIntervalResolver` to override that interval, or set it to `null` to emit every change. `DefaultCallPreferences` provides a default. If your app implements `CallPreferences` directly, add the getter to your implementation.

### 🔄 Changed

- `Call.partialState` now compares maps, sets and nested collections by their contents.
- `CallState` keeps its `ownCapabilities`, `blockedUserIds`, `custom`, `capabilitiesByRole` and `callMembers` instances when a call update leaves their contents unchanged.
- Reduced the cost of call updates in calls with many members.
- Stopped sending the deprecated raw WebRTC stats and input device lists in SFU stats reports.
- [Android] Migrated the Android module to AGP's built-in Kotlin. The module no longer applies the Kotlin Gradle Plugin (KGP), whose application Android Gradle Plugin 9.0 removed. Apps on AGP 9 failed to build because of it.
- Increased minimum Flutter version to 3.44.0, which is required for the built-in Kotlin migration: from 3.44 Flutter applies the Kotlin Gradle Plugin to plugin modules that no longer declare it, keeping AGP 8 builds working.
- SFU participant events no longer emit a new call state when they leave every participant unchanged.
- Reduced the cost of participant state updates in large calls.
- `CallParticipantState.audioLevel` and `audioLevels` now hold at their last value while a participant is silent.
- `CallParticipantState.audioLevels` and `CallState.ringingMembers` now return unmodifiable lists, so call `.toList()` before sorting or otherwise mutating them.
- `CallState.localParticipant`, `otherParticipants` and `activeSpeakers` are now computed once per participant list instead of on every read, which keeps them cheap in calls with many participants.
- Simulcast layers are now announced to the SFU and bitrate-capped from the resolution the camera actually captures on iOS and Android, instead of the requested resolution. A camera that captures below the requested size, or at a different aspect ratio, no longer over-reports its layers or over-allocates their bitrate.
- `RtcMediaDeviceNotifier` now enumerates devices once per burst of device-change events, and calls made while an enumeration is running share its result instead of starting another one. The device list emitted by `RtcMediaDeviceNotifier.onDeviceChange` is now unmodifiable, so copy it with `.toList()` before sorting or otherwise mutating it.

### 🐞 Fixed

- Fixed `Call.partialState` streams staying subscribed to the call state after their last listener cancelled.
- Fixed server-pinned participants being reordered on every pins event.
- Fixed `CallParticipantState.copyWithUpdatedAudioLevels` mutating the audio level history of the previous state.
- Fixed `Call.join` being rejected with "a call with the same cid is in progress" when called again while a join was in progress. A repeated call now returns the result of the join already in flight.
- Fixed leaving a call trying to stop noise cancellation when no audio processor is configured.
- Fixed leaving a call calling `removeTrack` on the publisher for received tracks, which failed and logged `sender is null` on every leave.
- [iOS/Android] Fixed camera video layers being announced in landscape while the phone is held upright.
- Fixed fast reconnect failing for participants who are not publishing any tracks, such as livestream viewers.
- Fixed video layers being given a `maxBitrate` of 0 when the SFU's publish option carries no bitrate, and an empty publish option dimension being used as the bitrate target instead of the 1280x720 default.

## 1.6.0

### ✅ Added

- Added support for end-to-end encryption. Calls can now be encrypted by configuring an `EncryptionManager` with `Call.setE2EEManager` prior to joining, or by specifying encryption at call creation using `StreamEncryptionSettings`. Supported on Android, iOS, and macOS. For implementation details and examples, refer to the [encryption guide](https://getstream.io/video/docs/flutter/guides/e2ee-encryption/).
- Added `CallPreferences.encryptionKeyResolver`, which supplies the key for calls your app does not join itself, such as those answered from a ringing notification. See the [documentation](https://getstream.io/video/docs/flutter/guides/e2ee-encryption/#ringing-calls) for details.
- [iOS] Added `ActionCallIncomingFailed` and `IncomingCallFailureReason` to notify when the system blocks showing an incoming call (e.g. due to Do Not Disturb or block list). Listen via `onRingingEvent<ActionCallIncomingFailed>`.
- [Android] Added a Telecom integration for the ringing flow, which registers ringing calls with the platform's [Telecom stack](https://developer.android.com/develop/connectivity/telecom). This gives the call proper audio focus and a place in the system call state, and lets it be answered or hung up from a paired watch, a car head unit or a Bluetooth headset. The incoming call notification and full-screen ringing UI are unchanged. It is on by default on Android 17 and above, where ringing from a push no longer works reliably without it, and off below that, so existing integrations are unaffected. Configure it with `AndroidPushConfiguration(telecom: TelecomPushConfiguration(...))`.

### 🔄 Changed

- Raised the minimum `dart_webrtc` to `1.8.2`, required for WebAssembly builds.

### 🐞 Fixed

- Fixed an issue where `consumeIncomingCall` could create multiple `Call` instances for the same ringing flow, causing state conflicts and UI issues.
- [iOS] Fixed calls answered on the CallKit screen during a cold start or terminated state not being properly joined, or being incorrectly ended on the device. The SDK now reliably detects and joins answered calls in these scenarios.
- Fixed the call reconnect loop retrying without a delay or an escalation when an unexpected error was thrown before the reconnect strategy ran.

## 1.5.0

### ✅ Added

- [Web] Added `CallState.isWebAudioPlaybackBlocked`, which reports whether the browser's autoplay policy is blocking playback of remote audio. Observe it through `call.state` to show a "tap to enable sound" affordance the moment playback is blocked. Always `false` on every other platform.
- [Web] Added `RtcMediaDeviceNotifier.resumeWebAudioPlayback()`, which retries playback of the blocked remote audio elements. Call it from within a user gesture (e.g. a button tap) so the browser allows playback. A no-op on every other platform. Unrelated to the existing `resumeAudioPlayout()`, which unmutes playout paused via `pauseAudioPlayout()`.
- Speaking-while-muted detection (`SpeakingWhileMutedRecognition`) now works on iOS, macOS and web (previously Android-only). On iOS/macOS it requires muting with `stopTrackOnMute: false`. Check the [cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/speaking-while-muted/) for details and per-platform requirements.
- Added an optional `stopTrackOnMute` parameter to `Call.setMicrophoneEnabled`. The default (`true`, unchanged) stops and releases the audio track on mute; `false` keeps the track alive and sends silence instead. See the [documentation](https://getstream.io/video/docs/flutter/guides/camera-and-microphone/microphone-and-audio/) for the trade-offs.

### 🔄 Changed

- [Web] `RtcRemoteTrack.setSinkId` is now asynchronous (`Future<RtcRemoteTrack>` instead of `RtcRemoteTrack`) and throws when the browser cannot route the track to the requested device.
- [Web] `RtcRemoteTrack.stop` takes an optional `disposeWebAudioPlayer` flag (defaults to `true`, no effect on native). Pass `false` when the track may resume on the same transceiver, to keep its `<audio>` element and the selected output device.

### 🐞 Fixed

- [Web] Fixed remote audio staying silent for the rest of the call after the browser's autoplay policy blocked playback, or after an audio element paused on its own (for example when a Bluetooth headset switches profile as the microphone is unmuted). Playback is now started explicitly, watched, and retried with a backoff, instead of relying on the element's `autoplay` attribute and failing with no indication.
- [Web] Fixed the selected audio output device being lost when a remote participant unmuted.
- [Web] Fixed `Call.setAudioOutputDevice` reporting success when the browser rejected the device or did not support output selection at all.
- [Web] Fixed `Call.setAudioOutputDevice` leaving playback split across two output devices when one remote track rejected the switch. The switch is now attempted for every remote audio track, the tracks that accept it are updated, and the selection is only rejected when every track rejected the device.
- Fixed `RtcRemoteTrack.copyWith` dropping the `transceiver`, so a remote track lost it as soon as a copy was made — which on web happens every time an audio output device is applied to the track.
- [Web] Fixed the microphone not being published when Opus RED was enabled for the call, leaving the participant inaudible to everyone while their microphone still appeared active. Opus DTX and RED are no longer munged into the SDP. Both are negotiated by signalling them to the SFU with the published tracks.
- Fixed `Call.setAudioBitrateProfile` unmuting already-muted participants. Muted tracks now stay muted and update constraints on next unmute.
- Fixed `Call.suspendAudio()` resume unintentionally unmuting users who muted while audio was suspended. Resume now preserves mute state.

## 1.4.3

### 🐞 Fixed

- Fixed duplicate publisher tracks: concurrent enable/publish calls of the same type (e.g. a double camera enable racing the join flow) could create two senders for the same track type, which the SFU rejects with a forced rejoin loop. A publish now claims its `(trackType, publishOptionId)` before creating the sender, so a concurrent one reuses that sender instead of adding a second, and a repeated enable joins the media acquisition already in flight rather than opening the camera twice.
- Fixed the incoming call UI (CallKit on iOS) ringing for a call whose ringing flow was already resolved before the push was delivered.
- Fixed the publisher announcing a stale track `mid` after a renegotiation or publish retry. It's now resolved from the current peer-connection state so the SFU can reliably match the track to its media.
- Serialized remote-description and ICE-candidate handling so a candidate arriving mid-negotiation can no longer be dropped.
- Fixed an issue where republishing could reuse a cached publisher transceiver without renegotiating.
- Fixed a `FormatException` when sending requests if the application name (or other device/app info) contains non-ASCII characters. Values included in the `X-Stream-Client` header are now sanitized to valid header characters.

## 1.4.2

### ✅ Added

- [iOS] `Call.state.audioOutputDevice` now stays in sync with the active native audio route when the output changes outside of `Call.setAudioOutputDevice` (e.g. via the native route-selection UI, or when the system re-routes on device connect/disconnect).
- Added client-side call join telemetry (`ClientEventReporter`).

### 🔄 Changed

- Increased minimum Flutter version to 3.38.1.

### 🐞 Fixed

- Reconnection now keeps trying a fast reconnect for the full fast-reconnect deadline before escalating to a full rejoin.
  - A failed ICE restart now triggers a fast reconnect and lets the reconnect loop decide when to escalate, rather than jumping straight to a rejoin.
  - A `failed` peer-connection state now enters the reconnect loop with the fast strategy instead of forcing an immediate rejoin.
  - A transient ICE `disconnected` state is no longer treated as unhealthy, only a permanently `closed` peer connection forces an immediate rejoin.
- Fixed connection quality indicator blanking after reconnect.
- Fixed SFU stats not being flushed on call end.

## 1.4.1

### 🐞 Fixed

- Fixed an issue where ringing a member during an ongoing call could prematurely end the call if they declined.
- Fixed an issue where a failed call accept attempt left the CallKit call active on iOS.
- Improved reconnect flow reliability: fixed several issues that could cause reconnection to stall or silently fail, including delayed disconnect detection on broken connections and reconnect strategy hints being dropped while a reconnect was already in progress.
- Fixed fast reconnect escalating to rejoin after every single failure regardless of attempt count or connection health. Escalation now follows the same backoff and strategy-promotion logic used by all other reconnect modes.
- Fixed `X-Stream-Client` header and SFU `ClientDetails` being sent with stale or incomplete device/app info.
- Fixed incoming calls being locally rejected after accept when the coordinator WebSocket event arrived before the HTTP response ([#1254](https://github.com/GetStream/stream-video-flutter/issues/1254)).
- Fixed an Android crash when the push notification `TransparentActivity` is recreated with a null intent action (e.g. after process death or restore from recents) ([#1256](https://github.com/GetStream/stream-video-flutter/pull/1256)).

## 1.4.0

Each call now owns an isolated native `PeerConnectionFactory`. This fixes cross-call audio interference, sibling-call microphone capture loss, and noise cancellation failing to engage during lobby preview.

### ✅ Added

- Added `Call.ensureNativeFactory()`, which returns the per-call native `NativePeerConnectionFactory`. Use it to pin pre-join media (e.g. lobby-preview tracks created via `RtcLocalTrack.camera(nativeFactory: …)`) to the same factory the call uses after joining.
- Added a per-call `audioConfigurationPolicy` override on `DefaultCallPreferences`. It falls back to `StreamVideoOptions.audioConfigurationPolicy` when null.
- The publisher now respects the SFU `degradationPreference` for video quality, falling back to `maintain-framerate` when it is unspecified.

### 🐞 Fixed

- Fixed connection flickering that caused the rejoin flow to fail in some cases.
- Added safety nets and recovery for cases where the publisher connection fails to establish after a reconnection (e.g. the SFU answer is lost or ICE stays in the `new` state).
- Fixed sibling-call audio capture being silently broken when another concurrently active call ended (e.g. a 1:1 ringing call ending alongside a running livestream, or a previous ringing call ending before a new one was accepted).
- Fixed a sibling call's audio breaking when a ringing 1:1 call ended via `dropIfAloneInRingingFlow` (the remote party hung up first). `Call.end()` and `Call.leave()` now share a single `_disconnect` cleanup path.
- Made the audio processor teardown in `Call._clear` multi-call aware. The audio processor is owned by `StreamVideo` rather than by an individual `Call`, so disabling it during one call's teardown silently dropped noise cancellation on any other still-active call. `_clear` now stops the global processor only when no other active call is configured to use `NoiseCancellationSettingsMode.autoOn`.
- Fixed noise cancellation breaking on iOS after the rejoin reconnection flow.
- Fixed a potential iOS crash on call end when disabling noise cancellation.
- [WASM] Fixed integer stats fields failing to parse, where JS numbers arrive as `double`.

### 🔄 Changed

- [iOS/Android] Each call now also owns an isolated native `AudioDeviceModule`. Previously, all calls shared the global ambient factory. This per-call isolation is what enables clean multi-call audio. Integrators building tracks directly should pass `nativeFactory: await call.ensureNativeFactory()` to the `RtcLocalTrack.*` constructors.

## 1.3.3

### 🐞 Fixed

- Fixed `TranscriptionSettingsResponse.fromJson` crashing with a null check error when the backend returns an empty string for the `language` field.

### 🔄 Changed

- Improved disconnect/reject reason propagation.

### ✅ Added

- Support server-side pinning on participant join. When the SFU sends `isPinned: true` on a `ParticipantJoined` event, the participant is now automatically pinned.
- Added `hintHighScaleLivestreamPublisher` parameter to `Call.join()` to allow marking the participant as publishing to a large audience.

## 1.3.2

### 🐞 Fixed

- Fixed `consumeAndAcceptActiveCall` auto-accepting incoming calls on Android when the user opens the app without pressing the Accept button on the notification. The method now only consumes calls that the user explicitly accepted.
- Fixed coordinator REST API calls failing permanently when the JWT token expires.

### 🔄 Changed

- Regenerated OpenAPI models to match the latest backend schema.
- Fixed broadcasting status updates not being wired through to call state.
- Updated conditional imports to support WASM.

### ⚠️ Deprecated

- `StreamHlsSettings.qualityTracks` (`List<String>`) is deprecated — use `StreamHlsSettings.qualities` (`List<StreamVideoQuality>`) instead.

## 1.3.1

### 🐞 Fixed

- Reverted iOS audio session release on call leave ([#1155](https://github.com/GetStream/stream-video-flutter/pull/1155)) due to reports of broken audio playout on some iOS sessions.
- Improved SFU join, recovery and migration logic to reduce failed joins with reconnect loops when joining full or shutting-down SFU
- Fixed race condition in `Call.join` when another connect is already in progress, with proper timeout handling.
- Fixed `consumeAndAcceptActiveCall` to ensure the coordinator WS is connected before consuming incoming calls during cold start.

## 1.3.0

### 🐞 Fixed

- Added handling for SFU `iceRestart` event — the client now correctly performs ICE restart and renegotiation when instructed by the SFU, improving fast reconnect reliability.
- Added PeerConnection SDP rollback on failed remote answer to prevent the publisher from getting stuck in an inconsistent signaling state.
- When `dropIfAloneInRingingFlow` is set to true in `CallPreferences` the call will now end when the last participant leaves the call.

### ✅ Added

- Added video moderation support by providing `VideoModerationConfig` in `CallPreferences`. Check [cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/call-moderation/) for more details.
- Added HiFi audio mode for high-fidelity scenarios such as live music, podcasts, and professional streaming. Use `SfuAudioBitrateProfile` to select an audio quality profile before joining a call:
  - `SfuAudioBitrateProfile.voiceStandard` – Standard voice (64 kbps, default)
  - `SfuAudioBitrateProfile.voiceHighQuality` – High-quality voice (128 kbps)
  - `SfuAudioBitrateProfile.musicHighQuality` – HiFi music mode (128 kbps, audio processing disabled)
- Added stereo playout (iOS and Android) and capture (Android only) support with new `audioConfigurationPolicy` in `StreamVideoOptions`. Includes predefined policies:
  - `AudioConfigurationPolicy.broadcaster()` – Mono playout with voice processing enabled (default)
  - `AudioConfigurationPolicy.viewer()` – Stereo playout with voice processing disabled, ideal for passive listeners
  - `AudioConfigurationPolicy.hiFi()` – Stereo capture and playout with voice processing disabled, ideal for hosts streaming high-fidelity audio
  - `AudioConfigurationPolicy.custom()` – Full control over platform-specific audio settings with optional `basePolicy` fallback
- Added `RtcMediaDeviceNotifier.reinitializeAudioConfiguration()` to switch audio configuration policy at runtime (must be called before starting a call).

See the [documentation](https://getstream.io/video/docs/flutter/guides/camera-and-microphone/high-fidelity-audio/) for details.

### ⚠️ Deprecated

- Deprecated `androidAudioConfiguration` in `StreamVideoOptions`. Use `audioConfigurationPolicy` instead.

## 1.2.4

### 🐞 Fixed

- [Web] Fixed an issue with call being stuck during Connecting state.

## 1.2.3

### ⚡ Performance

- Improved `call.leave()` performance

### 🐞 Fixed

- Fixed race condition where remote tracks could arrive before participant join events, causing track state to be lost.
- Improved reconnection reliability:
  - Added exponential backoff with jitter to fast reconnect attempts.
  - Fixed fast reconnect deadline check to correctly trigger fallback to rejoin.
  - Fixed network availability verification during subsequent fast reconnect attempts.
  - Added `reconnectReason` to reconnect details for sfu logs.
  - Fixed race condition where automatic ICE restart could interfere with fast reconnect, causing subscriber video to not recover.
- Fixed iOS audio session not being released when leaving a call, which prevented other audio packages from using the microphone.

## 1.2.2

- Sync version with `stream_video_flutter` 1.2.2

## 1.2.1

- Sync version with `stream_video_flutter` 1.2.1

## 1.2.0

- Sync version with `stream_video_flutter` 1.2.0

## 1.1.0

### ⚡ Performance

- Improved `call.join()` performance - reduced join time by optimizing WebRTC setup and deferring non-critical operations.
- Improved SFU allocation reliability.

## 1.0.2

🐞 Fixed

- Fixed incoming call timeout handling.
  - Use `streamVideo.observeCoreRingingEventsForBackground()` instead of `streamVideo.observeCallDeclinedRingingEvent()` in `firebaseMessagingBackgroundHandler` to support all necessary events.

- Improved SFU stats implementation.

## 1.0.1

### ✅ Added

- Added support for changing the camera target resolution during an ongoing call using the `call.setCameraTargetResolution()` method.

## 1.0.0

### 🚧 Breaking changes

#### CallKit/Ringing

In this release, we removed the dependency on `flutter_callkit_incoming`, which introduces breaking changes in the CallKit and ringing functionality:

- **API renames and type changes**
  - `onCallKitEvent` is now `onRingingEvent`
  - `observeCoreCallKitEvents` is now `observeCoreRingingEvents`
  - `observeCallAcceptCallKitEvent` is now `observeCallAcceptRingingEvent`
  - `observeCallDeclinedCallKitEvent` is now `observeCallDeclinedRingingEvent`
  - `observeCallEndedCallKitEvent` is now `observeCallEndedRingingEvent`
  - The `CallKitEvent` type is now `RingingEvent`

#### Deprecated members

- Removed deprecated APIs and parameters. Migrate as follows:
  - `StreamVideo.muteVideoWhenInBackground` → `StreamVideo.options.muteVideoWhenInBackground`
  - `StreamVideo.muteAudioWhenInBackground` → `StreamVideo.options.muteAudioWhenInBackground`
  - Default `StreamCallType()` constructor → `StreamCallType.defaultType()`
  - `Call.setParticipantPinned()` → `Call.setParticipantPinnedLocally()` (local-only pin)
  - Removed deprecated `startRtmpBroadcasts` parameter from `Call.goLive()`
  - Removed `localParticipant` parameter from `AddReactionOption` constructor
  - Removed multiple deprecated builder callbacks in favor of [callbacks that don't provide the state object](https://github.com/GetStream/stream-video-flutter/pull/983); corresponding state object parameters in affected widgets have been removed.
  - Deprecated `androidAudioAttributesUsageType` and `androidAudioAttributesContentType` parameters in `RtcMediaDeviceNotifier.handleCallInterruptionCallbacks()`

---

### ✅ Added

- Added `Call.ring()` to ring specific members of an existing call. Example: `call.ring(userIds: ['<userId>'], video: true)`. Sends a ringing/VoIP push to the users’ devices. Users must already be members - use `call.addMembers()` first if needed.
- Added `RtcMediaDeviceNotifier.pauseAudioPlayout()` / `RtcMediaDeviceNotifier.resumeAudioPlayout()` to mute and restore remote playback with platform-specific handling for iOS/macOS and Android.
- [Android] Enhanced interruption handling via `RtcMediaDeviceNotifier.handleCallInterruptionCallbacks()`.
- [Android] Added `RtcMediaDeviceNotifier.regainAndroidAudioFocus()` to request audio focus when it was lost without automatic regain.

### 🐞 Fixed

- Resolved an issue that could cause the StreamVideo instance to be disposed prematurely before ringing events were fully processed when handling ringing notifications in the terminated state.

## 0.11.2

🐞 Fixed

- [Web] Fixed setting input audio/video device passed by `CallConnectOptions` as well as switching those devices during the call.
- [Web] Fixed changing the output audio device during the call.
- [Android/iOS] Fixed an issue where screen sharing was not stopped correctly when canceled via the system UI on Android or iOS.
- [iOS] Improved broadcast extension handling — the app now waits for the broadcast picker selection before actually starting screen sharing.
- Resolved an issue where the camera wouldn’t flip correctly if the back camera was selected initially.
- Fixed an issue where `callMembers` collection wasn't reflecting the actual members list after starting the call session.

✅ Added

- [Web] Added `checkIfAudioOutputChangeSupported()` to the `Call` class to check whether the browser supports changing the audio output device.

## 0.11.1

🔄 Changed

- The `byParticipantSource` participant sorting now accepts a list of sources. The default sorting for `speaker` and `livestream` presets now include other ingress sources.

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

🚧 Breaking changes

- **`Call.stats` payload structure changed**
  - **Before:** `({ CallStats publisherStats, CallStats subscriberStats })`
  - **Now:** `({ PeerConnectionStatsBundle publisherStatsBundle, PeerConnectionStatsBundle subscriberStatsBundle })`
  - The record field names and element types have changed to provide more detailed WebRTC statistics

- **Stats-related fields removed from `CallState`**
  - Removed: `publisherStats`, `subscriberStats`, `latencyHistory`
    - For periodic WebRTC stats: Use `call.stats` stream
    - For latest aggregated metrics: Use `call.statsReporter?.currentMetrics`

- **Dependency updates**
  - Updated most dependencies to their latest versions to ensure compatibility and security

✅ Added

- New `call.statsReporter` property provides access to `currentMetrics`
- Battery level tracking now available via `call.statsReporter?.currentMetrics`
- Device thermal status monitoring for better call quality optimization

🔄 Changed

- `Call.stats` record field names and types updated as noted in breaking changes section

🐞 Fixed

- Fixed leave call operation failures when parsing custom data encounters issues
- [Android] Fixed custom Android audio configuration application for participants joining calls
- [Android] Fixed video rendering issue where background textures were incorrectly blended with video content on devices using Impeller rendering engine

## 0.10.4

✅ Added

- Extended `CallParticipantState` with `participantSource`. This indicates the participant's source channel (e.g., WebRTC, RTMP, WHIP) and can be used in filtering and sorting criteria.
- Livestream sorting preset now prioritises RTMP sources in layout sorting.
- Automatic SFU-driven pausing of inbound video to save bandwidth and prevent visual artifacts:
  - New `SfuClientCapability.subscriberVideoPause` (on by default). Control via `Call.enableClientCapabilities()` / `Call.disableClientCapabilities()`.
  - New `SfuInboundStateNotificationEvent` notifies when inbound tracks are paused or resumed.
  - `CallParticipantState.pausedTracks` and `CallParticipantState.isTrackPaused()` let you check which tracks are currently paused.
- Added capability to remove a participant from a call via `call.kickUser()`. Requires the `kick-user` permission.

🐞 Fixed

- Multitasking camera on iOS is now enabled only once and kept enabled. This fixes potential errors when quickly toggling camera.

## 0.10.3

🐞 Fixed

- Handled SFU stats reporting failures gracefully

✅ Added

- Added option to configure android audio configuration when initializing `StreamVideo` instance by providing `androidAudioConfiguration` to `StreamVideoOptions`.

## 0.10.2

✅ Added

- Introduced the `reconnectTimeout` option in `CallPreferences`, allowing you to set the maximum duration the SDK will attempt to reconnect to a call before giving up.
- `SpeakingWhileMutedRecognition` to notify users when there is audio input, but microphone is muted.
- Added tracking for failed SFU join attempts. If a client fails to connect to the same SFU twice, it will now request a new SFU from the Coordinator. Also added max join retries counter (default to 3) to improve call connection reliability - it can be configured by providing `maxJoinRetries` parameter in `join()` method.

🔄 Changed

- Deprecated `callRejoinTimeout` in `RetryConfig`, instead added `networkAvailabilityTimeout` to `CallPreferences` to control how long the SDK waits for network connectivity to be restored during reconnection attempts before timing out.

🐞 Fixed

- Sorting of participants after screen sharing stopped.
- Fixed `DtlsSrtpKeyAgreement` audio constraint parameter mapping

🔄 Dependency updates

- Updated `flutter_callkit_incoming` dependency to the latests (2.5.5) version. That version contains Android 14 compatibility fixes for ringing notifications and lock screen handling.

## 0.10.1

✅ Added

- Added support for customization of display name for ringing notifications by providing `display_name` custom data to the call. See the [documentation](https://getstream.io/video/docs/flutter/advanced/incoming-calls/customization/#display-name-customization) for details.

🐞 Fixed

- Fixed an issue where the last reaction was removed too fast when a user sends multiple reactions quickly after each other.
- Fixed an issue where toggling camera enabled quickly could cause AVCaptureMultiCamSession to crash.
- Fixed an issue where the default camera selection would occasionally be incorrect even when properly configured.
- Fixed an issue where changing the audio input device while muted from the start of a call would not apply the new device when unmuting. The selected device will now be correctly set upon unmuting.
- Fixed an issue where coordinator events were not listened to after a fast reconnect in a Call.
- Fixes an issue with `muteUsers` method when called for all tracks.

## 0.10.0

✅ Added

- Added `setMirrorVideo` method to `Call` class to control video mirroring for participants.
- Added `call.partialState` for more specific and efficient state updates.

- Added `maxParticipantsExcludeOwner` and `maxParticipantsExcludeRoles` to Call limits settings, providing finer control over participant limits by allowing exclusion of call owners and specific roles from the maximum count.

🐞 Fixed

- Improved SFU error handling in Call flow and disconnect reason handling. The disconnected call state now accurately reflects the original cause of disconnection.
- Fixed an issue where rejecting a ringing call on one device would incorrectly end the call for all already connected participants.
- Enhanced fast reconnect mechanism with improved PeerConnection issue detection and recovery. The system now attempts multiple fast reconnects before falling back to a full call rejoin.
- Fixed simulcast video quality by correcting resolution calculations and layer selection for optimal video track display.
- Fixed an edge case where a call with the same CID as an incoming call is also an outgoing call to ensure the same Call instance is used.

## 0.9.6

✅ Added

- Added `handleCallInterruptionCallbacks` method to `RtcMediaDeviceNotifier` that provides an option to handle system audio interruption like incoming calls, or other media playing. See the [documentation](https://getstream.io/video/docs/flutter/advanced/handling-system-audio-interruptions/) for details.

🐞 Fixed

- Fixed the handling of user blocking event to disconnect the blocked user with a proper reason.

## 0.9.5

✅ Added

- Introduced `allowMultipleActiveCalls` option in `StreamVideoOptions` enabling support for concurrent active calls. See the [documentation](https://getstream.io/video/docs/flutter/advanced/multiple-simultaneous-calls-support/) for details.

🐞 Fixed

- Enhanced permission update handling to only process events targeting the current user.
- Improved audio output device selection to prioritize external audio devices during call connection.

## 0.9.4

- Sync version with `stream_video_flutter` 0.9.4

## 0.9.3

✅ Added

- Introduced `callDurationStream` to the `Call` class. A `Stream<Duration>` that emits the current call duration.
- Added `createdByUser` property to the `CallState` for better tracking of the initiating user.

🐞 Fixed

- Resolved an issue where participants’ tracks would briefly disappear ("blink") or change location when many participants are in the call.
- Fixed a bug where subsequent screen sharing sessions did not end properly when terminated via the browser UI.

## 0.9.2

🐞 Fixed

- Fixed issue with the user feedback collection endpoint.

✅ Added

- Added `ring`, `audio`, `video`, `screenshare`, `session` and `frameRecordings` settings to `Call.getOrCreate()` method.
- Added `members` list parameter to `Call.getOrCreate()` method to allow assigning roles when creating a call.
- Added `session` and `frameRecordings` settings to `Call.update()` method.

## 0.9.1

✅ Added

- Introduced camera focus and zoom control features:
  - New `Call.setZoom()` method to adjust the camera’s zoom level.
  - New `Call.focus()` method for setting focus and exposure points on the camera.

🐞 Fixed

- [Android] Fixes the device orientation detection when screen-sharing on some Android devices.
- Addressed minor bugs and improved performance.

## 0.9.0

✅ Added

- Introducing noise cancellation support to enhance call audio quality. Implement this feature easily by following our [documentation](https://getstream.io/video/docs/flutter/guides/noise-cancellation/).
- Added `networkMonitorSettings` to `StreamVideoOptions` for configuring network monitoring, including customization of test URLs for connection checks.

🚧 (Breaking Changes)

- Improved `setScreenShareEnabled` method in `CallSession` class to return the screen sharing track.
- Relocated `callPreferences` property from `CallStateNotifier` to `CallState` for better state management.
- Increased minimum platform requirements
  - **Android:** Minimum SDK 21 (Android 5.0 Lollipop)
  - **iOS:** iOS 14.0 or higher

🐞 Fixed

- Enhanced fast reconnect flow for more reliable connection recovery during network interruptions.
- Resolved an issue where video tracks weren't properly subscribed when participants joined calls.
- Fixed multi-device support to properly handle when the same user joins from multiple devices.
- Corrected screen sharing source switching when changing between multiple sources.
- Fixed a bug where `CallPreferences` could be ignored when accepting a ringing call.
- (Android) Resolved compatibility issues with `battery_plus` plugin on older Android devices.
- (Web) Fixed screen sharing termination when using browser UI controls to stop sharing.

## 0.8.4

🔄 Changed

- Updated the `device_info_plus` dependency to support a wider range of versions and resolve potential conflicts.
- Deprecated the `setParticipantPinned()` method in the `Call` class — use `setParticipantPinnedLocally()` instead.
- Replaced the `isPinned` parameter in `CallParticipantState` with a `pin` object, which now differentiates between local and remote pinning.

✅ Added

- Introduced a `membersLimit` parameter in the `getOrCreate()` and `join()` methods of the `Call` class to limit the number of members included in the response.
- Added `setParticipantPinnedForEveryone()`, allowing users with the required permissions to pin participants for all. The `setParticipantPinned()` method has been replaced with `setParticipantPinnedLocally()`, which, as before, only pins participants locally.

🔄 Changed

- Update stream_webrtc_flutter and device_info_plus dependencies

## 0.8.3

✅ Added

- Introduced `CallParticipantState.audioLevels`, which stores the last 10 audio levels of a participant.
- Added `CallState.activeSpeakers` to retrieve a list of currently active speakers.
- Enhanced `observeCoreCallKitEvents()` in `StreamVideo` with a new `CallPreferences? preferences` parameter, allowing for configuration of the accepted call.
- Implemented localization support for the SDK's UI components. See the [documentation](https://getstream.io/video/docs/flutter/localization/) for details.
- Added the ability to customize the screen share selector on desktop devices. See the [updated documentation](https://getstream.io/video/docs/flutter/advanced/screen_sharing/) for details.

🐞 Fixed

- Resolved various issues related to screen sharing on desktop devices.

## 0.8.2

✅ Added

- Added `CallPreferences? preferences` parameter to `consumeIncomingCall()` method in `StreamVideo` to make it possible to configure the consumed call.

🐞 Fixed

- Fixed remote participant roles array being empty after joining the call.
- Fixed and issue with `thermal` package throwing exception on Android 9 and lower.

## 0.8.1

✅ Added

- Introduced the `onCallDisconnected` callback in `StreamCallContainer`, enabling customization of the default behavior, which invokes `Navigator.pop` upon call disconnection.
- Made `registerDevice()` and `unregisterDevice()` methods publicly available in `PushNotificationManager`.

## 0.8.0

- Updated minimum Flutter version to 3.27.4

✅ Added

- Introduced `disposeAfterResolvingRinging()` and `consumeAndAcceptActiveCall()` methods in `StreamVideo` to simplify the ringing flow implementation.
  - Refer to the updated [Incoming Call Documentation](https://getstream.io/video/docs/flutter/advanced/incoming-calls/overview/) or the [Ringing Tutorial](https://getstream.io/video/sdk/flutter/tutorial/ringing/) for more details.

🔄 Changed

- Deprecated the `backgroundVoipCallHandler` parameter in `StreamVideoPushNotificationManager`, as it is no longer required for iOS ringing to function in a terminated state.

🐞 Fixed

- **(Windows/Linux)** Fixes compilation issues caused by `stream_webrtc_flutter` package.

## 0.7.2

🐞 Fixed

- Resolved an issue where accepting a second call while already on a call would not open the call screen correctly.
- **(Web)** Fixed web compilation issues.
- **(Web)** Addressed an issue where `battery_plus` and `thermal` packages were erroneously called on web.
- **(iOS)** Fixed an issue where Picture-in-Picture mode was not ended when the call ended.
- **(iOS)** Resolved an issue where CallKit calls sometimes were not terminated when the Stream call ended.
- **(iOS)** Fixed a missing app icon on the CallKit screen when the app was in a terminated state.

🔄 Changed

- Deprecated the `handleVoipPushNotification()` method in the `StreamVideo` class. Use `handleRingingFlowNotifications()` instead.

## 0.7.1

🐞 Fixed

- Resolved an issue where media tracks were not being disabled or enabled correctly.
- Fixed a problem causing anonymous users to fail when connecting and joining calls.

## 0.7.0

🚧 Breaking changes

- The package is now compatible with Gradle 8. The minimum required Java version is now 17.
- The `resolution` parameter of `Call.setPreferredIncomingVideoResolution()` method changed type from `VideoResolution` to `VideoDimension`.
- The `Call.onPermissionRequest` callback changed the event type passed as an argument from `CoordinatorCallPermissionRequestEvent` to `StreamCallPermissionRequestEvent`

✅ Added

- Added support for Closed Captions:
  - Listen to the `Call.closedCaptions` stream to overlay captions during your call.
  - Use `CallPreferences` to configure:
    - `closedCaptionsVisibilityDurationMs` for controlling how long captions are displayed.
    - `closedCaptionsVisibleCaptions` for managing the number of captions in the display queue.
  - Learn More:
    - Check the [guide](https://getstream.io/video/docs/flutter/closed-captions/) for integration steps.
    - Explore the [cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/closed-captions/) for UI tips.
- Dynamic codec negotiation during calls.

## 0.6.1

- Updated minimum Flutter version to 3.24.5

✅ Added

- Added the 'call.collectUserFeedback()' method which allows users to send call quality rating. These ratings are visible on the Dashboard and are aggregated in call stats for easy tracking. For a sample implementation, please refer to the [cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/call-quality-rating/).
- Added device thermal status reporting to better optimize call quality.

🐞 Fixed

- Fixes rejecting ringing call when CallEnd, instead of CallDecline, event is triggered by CallKit during ringing.

## 0.6.0

This release introduces a major rework of the join/reconnect flow in the Call class to support Reconnect V2, enhancing reconnection handling across various scenarios. Most updates are within the internals of the Call class, though some changes are outward-facing, including a few breaking changes.

🔄 Changed

- `Call.reject()` method will now always call `Call.leave()` method internally.

🚧 Breaking changes

- Removed the deprecated `Call.joinLobby()` method.
- The `maxDuration` and `maxParticipants` parameters of `Call.getOrCreate()` are now combined into the `StreamLimitsSettings? limits` parameter.

🔄 Dependency updates

- Updated Firebase dependencies to resolve Xcode 16 build issues.

✅ Added

- Added the `registerPushDevice` optional parameter (default is `true`) to the `StreamVideo.connect()` method,allowing the prevention of automatic push token registration.
- Added `participantCount` and `anonymousParticipantCount` to `CallState` reflecting the current number of participants in the call.
- Introduced the `watch` parameter to `Call.get()` and `Call.getOrCreate()` methods (default is `true`). When set to `true`, this enables the `Call` to listen for coordinator events and update its state accordingly, even before the call is joined (`Call.join()`).
- Added support for `targetResolution` setting set on the Dashboard to determine the max resolution the video stream.
- Introduced new API methods to give greater control over incoming video quality. `Call.setPreferredIncomingVideoResolution()` allows you to manually set a preferred video resolution, while `Call.setIncomingVideoEnabled()` enables or disables incoming video. For more details, refer to the [documentation](https://getstream.io/video/docs/flutter/manual-video-quality-selection/).

🐞 Fixed

- Automatic push token registration by `StreamVideo` now stores registered token in `SharedPreferences`, performing an API call only when the token changes.
- Fixed premature ringing termination issues.
- Resolved issues where ringing would not end when the caller terminates the call in an app-terminated state.
- Fixed issue with call not ending in some cases when only one participant is left and `dropIfAloneInRingingFlow` is set to `true`.

## 0.5.5

🐞 Fixed

- Migrated from `internet_connection_checker` to `internet_connection_checker_plus` due to [license issues](https://github.com/github/dmca/blob/master/2024/09/2024-09-04-internet-connection-checker-plus.md)

## 0.5.4

🐞 Fixed

- Fixed an issue where active call foreground service was recreated after being stopped when ringing call was declined and in-app incoming screen was displayed.

🚧 Breaking changes

- The regular push notification handling has been removed from iOS, providing more control over the implementation. VoIP push notifications will continue to be handled as before. For more details, refer to the [documentation](https://getstream.io/video/docs/flutter/push-notifications/).

- Dependency updates
  - Flutter SDK constraint updated to >=3.22.0 (Dart SDK to >=3.4.0 <4.0.0)
  - `internet_connection_checker` updated from ^1.0.0+1 to ^2.0.0
  - `rxdart` updated from ^0.27.7 to ^0.28.0
  - `web` updated from ^0.5.1 to ^1.0.0
  - `web_socket_channel` updated from ^2.4.0 to ^3.0.1

## 0.5.3

🐞 Fixed

- Improved video quality for a smoother experience.
- Resolved an issue where the participant's state showed an empty roles list.
- Fixed a bug that caused the CallKit ringing notification to continue after a call was accepted.

## 0.5.2

🔄 Changed

- `SortParam` changed to `SortParamRequest` in `queryMembers()` method inside `Call` and `StreamVideo` class

## 0.5.1

✅ Added

- Added `backstage` parameter to `call.getOtCreate()` method with backstage settings. For more information, refer to the [documentation](https://getstream.io/video/docs/flutter/joining-and-creating-calls/#backstage-setup)
  - Ability to join call in advance with `joinAheadTimeSeconds` parameter (part of `StreamBackstageSettings`)
- Added `startsAt` parameter to `call.getOtCreate()` method
- Added `maxDuration` and `maxParticipants` parameters to `call.getOtCreate()` method
- Added `video` parameter to `call.getOtCreate()`, `call.getCall()` and `call.join()` methods. This parameter is used to distinguish between audio-only and video calls for ringing purposes.
  - ❗Important❗ the `video` parameter is `false` by default. If you want your call to be treated as a video call while ringing set it to `true`.

🐞 Fixed

- Fixed reaction dismissal: Sent and received reactions are now correctly dismissed after a 5-second timeout (configurable in `CallPreferences`).
- Fixed the cancel button behavior in the screen-sharing notification on Android. It will now correctly stop the screen-sharing process.
- Fixed the issue with the cancel button in the call-in-progress notification was not stopping the call.
- Fixed the connection quality updates for other call participants.
- Fixed an issue where declining a ringing call when the app was in a terminated state did not stop the ringing on the caller's end.

## 0.5.0

✅ Added

- Picture in Picture (PiP) is now also supported on iOS. For more information, refer to the [documentation](https://getstream.io/video/docs/flutter/advanced/picture_in_picture/)

🐞 Fixed

- Fixed an issue where the microphone was being muted when the app was running in the background on Android versions greater than 14.

🚧 Breaking changes

- The implementation of `BroadcastSampleHandler`, used for `broadcast` screen-sharing mode on iOS is now moved from `stream_video_flutter` package to a separate [stream_video_screen_sharing](https://pub.dev/packages/stream_video_screen_sharing) package.
  Migration steps:

* Add `stream_video_screen_sharing` dependency to your `pubspec.yaml` file
* Replace the import in `SampleHandler.swift` file from `stream_video_flutter` to `stream_video_screen_sharing`
* Replace the dependancy added to the extension target in `Podfile` file from `stream_video_flutter` to `stream_video_screen_sharing`

For complete screen-sharing guide please refer to the [documentaiton](https://getstream.io/video/docs/flutter/advanced/screen_sharing/)

- Previously deprecated `String` `type` parameters in `makeCall()` and `getCallRingingState()` methods are now removed. Use `StreamCallType` `callType` parameter now.
- Previously deprecated `events` and `coordinatorEvents` streams are now removed from `Call` class. Use `callEvents` instead.

## 0.4.4

✅ Added

- Added `watch` parameter to `StreamVideo.queryCalls()` method, allowing you to subscribe to queried call events. For more information, refer to the [documentation](https://getstream.io/video/docs/flutter/querying-calls/).
- Introduced `listRecordings()` to `StreamVideo` object, enabling you to query call recordings using a provided call CID.

🔄 Changed

- The default constructor for `StreamCallType` is now deprecated. Instead, use the `StreamCallType.defaultType()` factory constuctor.

🐞 Fixed

- Improved the quality of screen sharing. It now correctly respects the parameters set in `ScreenSharingConstraints` to adjust the quality.

## 0.4.3

🐞 Fixed

- Fixed reconnection flow.
- Fixed compilation errors on web.
- Fixed screen-sharing not working on some versions of Android.
- Fixed accepting incoming call during another call (or outgoing call).
- Fixed CallKit incoming push label and Android accept call button icons for audio-only calls.

✅ Added

- Added support for missed calls. Push notifications and `CallMissedEvent` event will be sent now when the user misses the call.
- Added support for call transcription [check transcription cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/transcriptions/)
  - Added `startTranscription()`, `stopTranscription()` and `listTranscriptions()` methods to `Call` class.
- Added option to take a screenshot during the call [check screenshot documentation](https://getstream.io/video/docs/flutter/screenshots/)
  - Added `takeScreenshot()` method to `Call` class.
- Added `recordingExternalStorage` optional param to `call.startRecording()` method.
- Added `requestScreenSharePermission()` method to `Call` class that ensures correct permissions are given for screen-sharing on Android.

🔄 Changed

- Changed `role` member to `roles`, to reflect the possibility of the user having multiple roles, in `CallParticipantState` and `CallMember`.
- Changed `SortParamRequest` to `SortParam`.

🔄 Changed some of the signatures

- `listRecordings()` method in PermissionsManager doesn't require `sessionId` param now.
- `setParticipantPinned()` method in `Call` and `CallSession` now requires `sessionId`, `userId`, and `pinned` params instead of `SetParticipantPinned` action.
- `updateViewportVisibility()` method in `CallSession` now requires `visibilityChange` param instead of `UpdateViewportVisibility` action.
- `setSubscriptions()` and `updateSubscription()` methods in `CallSession` now require a list of `subscriptionChanges` param instead of a list of `SetSubscription` actions.
- Added optional `reason` param to `reject()` method in `Call` class.

Removed

- Removed `updateSubscriptions` method from `Call`.

## 0.4.2

✅ Added

- Added `ClientDetails` to SFU's `join` request.

🐞 Fixed

- Tweaked SFU events handling to ensure there is no gap in handling them.
- Fixed camera and microphone toggling on incoming/outgoing screen.
- Fixed screen sharing not working when camera track was enabled.
- Fixed issues with video freezing sometimes.

## 0.4.1

🚧 Build breaking changes

- Bumped `connectivity_plus` dependency to `6.0.3`

> Note, that this changes the plugin requirements:
>
> - compileSDK 34 for Android part
> - Java 17 for Android part
> - Gradle 8.4 for Android part

🐞 Fixed

- Added foreground service type to service declaration in AndroidManifest

## 0.4.0

🚧 Breaking changes

- Updated minimum supported dart SDK version to `3.3.0` (which requires min Flutter SDK `3.19.0`)

- Updated `flutter_webrtc` to 0.10.4

🐞 Fixed

- Fixed an issue where subscriber offer events might be missed causing missing video/audio tracks for call participants.
- Fixed speakerphone/earpiece switching on iOS.
- User is now diconnected immedietaly when leaving the call.

## 0.3.9

- Reverted `flutter_webrtc` dependency version back to `0.9.47` to fix the compilation issues for web in Flutter 3.19.

## 0.3.8

🐞 Fixed

- Fixed application of initial call configuration (via `CallConnectOptions`) and default settings from Stream Dashboard
- Default camera facing is now applied from Dashboard settings (was ignored previously)

✅ Added

- `audioOutputDevice`, `audioInputDevice` and `cameraFacingMode` added to `CallConnectOptions`
- Optional `connectOptions` parameter added to `call.join()` method as a preferred way of setting initial call configuration - check out our [documentation](https://getstream.io/video/docs/flutter/initial-call-configuration/) for more info

## 0.3.7

- Updated minimum supported SDK version to Flutter 3.16

✅ Added

- Added `mirrorMode` parameter to `CameraConstraints`, which determines whether the camera for the given track should be mirrored or not. When set as `defaultMode` the mirroring is set as true, when `facingMode` is set to `user` and false when facingMode is set to `environment`.

🐞 Fixed

- Fixed an issue that might break screen sharing functionality.
- Fixed an issue that caused output audio device not being set correctly.
- Fixed an issue that still caused constant notification sound being triggered during the call on Android.
- Fixed an issue that blocked volume adjustment during the call on Android.

## 0.3.6

✅ Added

- Added `callEvents` stream to `Call` that replaces `events` and `coordinatorEvents` streams (both are now deprecated).
- Added `callBackgroundBuilder` to `StreamOutgoingCallContent`.

🚧 Breaking changes

- Removed the `callCid` parameter requirement from `sendCustomEvent` method in `Call` class.

🐞 Fixed

- Fixed an issue that caused an empty `Call` participants list in `CallState` during ringing.
- Fixed an issue that caused constant notification sound being triggered during the call on Android.
- Disabled camera mirroring when using back camera and when screensharing.

## 0.3.5

✅ Added

- Added `keepConnectionsAliveWhenInBackground` to `StreamVideoOptions` to allow keeping websocket connections and event subscribtions open when app is in the background (false by default).
- Added support for Picture in Picture feature to Android - check out our [documentation](https://getstream.io/video/docs/flutter/advanced/picture_in_picture/) for more info
- Added usage statictics reporting

🐞 Fixed

- Fixed handling of default audio output device setting from Stream dashboard
- Fixed handling of default camera/microphone state setting from Stream dashboard
- Fixed an issue where call could sometimes loose participants state

## 0.3.4

- Sync version with `stream_video_flutter` 0.3.4

## 0.3.3

- Added `StreamCallType` class that replaces depricated String `type` parameter
- Exapanded `CallStats` class with more structured WebRTC statistics as `stats` field
- Changed `raw` statistics in `CallStats` to be of a Map<Stirng, dynamic> type
- Added `publisherStats`, `subsciberStats` and `latencyHistory` to the `CallState` that hold some of the processed statistcs

Bug fixes

- Fixes incoming call behavior when both CallKit and Stream incoming screen component is used
- Fixes the issue on Android that caused missed call notification when ringing with reused call id

## 0.3.2

🐞 Fixed

- Various fixes to call ringing and push notifications.

* Fixes call ringing cancellation when app is terminated on iOS (requires additional setup - check Step 6 of the [APNS integration](https://getstream.io/video/docs/flutter/advanced/ringing_and_callkit/#integrating-apns-for-ios)) in our documentation.
* Fixes late push notification handling on Android, where already ended call was ringing if the device was offline and the push was delivered with a delay.
* Fixes call ringing cancellation when caller timed out while calling

- Fixed action tap callback on Android call notification.
- Fixes possible crashes for Android SDKs versions <26.
- Fixed screen sharing on iOS when screen sharing mode was switched between `in-app` and `broadcast`.
- Changed the version range of `intl` package to >=0.18.1 <=0.19.0 because it was causing isses with other packages.

✅ Added

- Added `custom` field to `CallParticipantState` with custom user data.
- Added `CallType` to statically track the type of call (audio, video, screen share).

## 0.3.1

- Important: Fixes crash for CallKit on iOS.
- Added support for SFU migration to improve video resilience.
- Fixes for streaming flags in `CallState` (backstage, broadcasting, recording).

## 0.3.0

🚧 Breaking changes

- Removed the `incomingCallerNameOverride` and `incomingCallerHandlerOverride` from `StreamVideoPushParams` in favor of the new `callerCustomizationCallback` in `StreamVideoPushNotificationManager`.

✅ Added

- `callerCustomizationCallback` to `StreamVideoPushNotificationManager` that allow dynamic customization of CallKit call screen

Example usage:

```dart
pushNotificationManagerProvider: StreamVideoPushNotificationManager.create(
    ...
    callerCustomizationCallback: ({required callCid, callerHandle, callerName}) =>
          CallerCustomizationResponse(name: "Customized $callerName"),
    ),
```

- Added a `includeUserDetails` field to determine if user details should be passed to backend when connecting user.
- Exposed call coordinator events through the `coordinatorEvents` stream in the `Call` class.
- Added `team`, `notify`, and `custom` properties to `getOrCreate()` for `Call`.

🐞 Fixed

- Added Apple audio configuration to make audio work in silent mode.
- Fixes `queryCalls` response mapping.

🔄 Changed

## 0.2.0

✅ Added

- `removeMembers` and `updateCallMembers` to `Call`

🔄 Changed

Breaking changes 🚧

- renamed `inviteUsers` to `addMembers` in `Call`
- renamed parameter name in `getOrCreateCall` from `participantIds` to `memberIds`

## 0.1.1

- Fixed call join bug
- Fixed CallKit call not ending bug
- Anonymous users can no longer connect to WS
- Users can no longer join a call twice

## 0.1.0

- Aligned SDK initialization with other SDKs
- Fixed callkit and push implementation for SDK
- Added parsing for CallPermissions
- Fix duplicate participants in call
- General bug fixes and improvements

## 0.0.3

- Updated minimum supported `SDK` version to Flutter 3.10/Dart 3.0

## 0.0.2

- Updates for backend
- Support for reactions

## 0.0.1+1

- Fixed README

## 0.0.1

- Initial beta release of Stream Video 🚀
