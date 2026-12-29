# Calls

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

### Moved and changed methods

- **`setAudioBitrateProfile` is async.** Await it. It fails when the microphone could not be captured again with the new profile.
- **The `connectOptions` setter is deprecated.** Use `setConnectOptions`, which reports whether the options were applied:

  ```dart
  final applied = call.setConnectOptions(
    call.connectOptions.copyWith(camera: TrackOption.disabled()),
  );
  ```

- **`reject` and `end` take a new optional `initiator`.** A class that implements `Call` has to add it.
- **`setModerationBlurEffectHandlers` is removed.** See Video filters.
- **`updateViewportVisibility`, `updateSubscription` and `removeSubscription` are internal.** The SDK's video renderer reports visibility for you. In a custom renderer, wrap the video in `ViewportVisibilityReporter`. `VisibilityChange` is removed.
- **35 methods moved from `Call` to an extension named `CallActions`:** the member, permission, moderation, recording, transcription, closed caption, broadcasting, mute and pin actions, plus `goLive`, `stopLive`, `queryMembers`, `sendReaction`, `sendCustomEvent`, `collectUserFeedback` and `hasPermission`. Calling them is unchanged. An import with `show Call` has to show `CallActions` too, and a mock can no longer stub them. See Testing.
- **`CallJoinedData` is no longer exported.**

### Lifecycle

- **Dispose calls you no longer need.** `call.dispose()` is new. It leaves the call if it is joined and closes its streams. A call the client tracks, because it was joined, rings or is watched, stays tracked until it is left or disposed, or the client is disposed. Disposing an incoming call does not decline it: call `reject()` first.
- **A call that was left cannot be joined again.** After `leave`, `end`, `reject`, `dispose`, a failed join or a call that ended, `join()` returns a `CallLeftException` at once. Joining a left call again did not work in 1.x either, but it failed late and with an untyped error. Create a new `Call` with `StreamVideo.instance.makeCall` for every join.

**Behaviour changes**

- **`leave()` reports `DisconnectReasonLeft`.** In 1.x a call you left disconnected with `DisconnectReasonCancelled` carrying your own user id. `DisconnectReasonCancelled` now only means that the caller cancelled the ring. A cancelled ring can also end the callee's call with a `DisconnectReasonRejected` whose reason is `CallRejectReason.creatorRejected()`, so handle both. Update checks on the reason, and pass an initiator from your own hang-up button:

  ```dart
  await call.leave(
    reason: const DisconnectReason.left(initiator: LeaveInitiator.user),
  );
  ```

- **`leave()` runs once.** A second `leave()`, or a `dispose()`, waits for the first one. Its `reason` is ignored.
- **`end()` asks the server first.** In 1.x `end()` left the call whatever the server answered. Now a refusal, such as a missing permission, returns the failure and keeps you in the call. If you show "End call" to users who may not be allowed to end it, fall back to `leave()`:

  ```dart
  final result = await call.end();
  if (result.isFailure) {
    await call.leave();
  }
  ```

  When the server cannot be reached or does not decide (offline, a timeout after 10 seconds, a 5xx or 429 answer), the call is still left, with `DisconnectReasonLeft`, and `end()` returns the failure.

- **An incoming call is not an active call until it is accepted.** It is no longer in `StreamVideo.instance.activeCalls`, and it no longer replaces the call the user is in. Read `StreamVideo.instance.state.incomingCall` to know that a call is ringing.
- **Leaving or disposing an outgoing call that still rings cancels the ring** for the callees. A separate `reject` before the leave is no longer needed.
- **A ring you have not answered is left once nobody is in its call**, with `DisconnectReasonLastParticipantLeft`.
- **`dropIfAloneInRingingFlow` waits 3 seconds** before it ends the call.
- **When a livestream ends, hosts stay connected.** On a call with backstage enabled, a user with the `join-backstage` capability stays in the call and `CallState.isBackstage` becomes true. Everyone else is disconnected with `DisconnectReasonEnded`.
- **Enabling the microphone fails** when the call has no audio publish option. 1.x kept an unpublished track open.
- **A caller polls for the ring's outcome** when no ring event arrives. Change its timing with `StreamVideoOptions.ringStatePolling`, or turn it off with `ringStatePolling: RingStatePollingSettings.disabled()`.
- **Errors thrown in your `Call.onPermissionRequest` handler are logged** instead of surfacing as unhandled errors.

### Disconnect reasons

`DisconnectReason` is a sealed class, so a `switch` over it has to cover every case, and your code cannot extend it.

The cases are `DisconnectReasonLeft`, `Ended`, `Rejected`, `Cancelled`, `Blocked`, `Replaced`, `LastParticipantLeft`, `NativeCallEnded`, `ReconnectionFailed`, `UnsupportedNetwork`, `Failure` and `SfuError`, each with the `DisconnectReason` prefix.

- New: `DisconnectReasonLeft` and `DisconnectReasonUnsupportedNetwork`.
- Removed: `DisconnectReasonTimeout` and `DisconnectReasonManuallyClosed`. The SDK never reported either.
- Renamed: `DisconnectReasonCallEnded` to `DisconnectReasonNativeCallEnded`, and `DisconnectReason.callEnded()` to `nativeCallEnded()`. `dart fix` handles both.
- `DisconnectReasonEnded` carries an `initiator` and a `message`. Check for it with `reason is DisconnectReasonEnded`, not `reason == DisconnectReason.ended()`.

**Behaviour changes**

- When the media server closes its connection for good, without ending the call first, the call disconnects with `DisconnectReasonFailure`. Code that only reacts to `DisconnectReasonEnded` does not run for it.
- The SDK's own widgets pass an initiator when they leave: `LeaveInitiator.user` from the leave button, `LeaveInitiator.app` when a call screen is disposed. You see them in `onCallDisconnected`.

### State and status

- `CallStatusReconnecting` has a new `phase` (`offline`, `waiting` or `joining`), and `CallStatus.isOffline` is new.
- `CallPermission.sendData` is new, so an exhaustive `switch` over `CallPermission` needs a case for it.
- The lists from `call.closedCaptions` are unmodifiable. Copy one before changing it.

**Behaviour changes**

- `CallStatusReconnecting.attempt` starts at 1 and counts every attempt. It started at 0. Remove any `attempt + 1`.
- `CallState.startedAt` no longer falls back to `liveStartedAt`, and `call.callDurationStream` emits nothing for a session that has not started. For "live for 12:34", use the new `call.liveDurationStream`.
- `CallState.participantCount` includes anonymous participants before the call is joined too. Do not add `anonymousParticipantCount` to it.
- With `closedCaptionsVisibilityDurationMs` at 0 or less, captions are shown until newer ones replace them. In 1.x they were not shown.

### Reconnection

`CallPreferences` has two new getters, `maxIceFailuresWithoutConnect` and `audioInterruptionReaction`. `DefaultCallPreferences` has them already. A class that implements `CallPreferences` has to add them.

**Behaviour changes**

- **A reconnect now gives up.** With the default `reconnectTimeout` of zero, 1.x retried for as long as the network was available. 2.0 stops after 10 attempts in one reconnect, 10 rejoins within 2 minutes or 20 rejoins within 30 minutes, and leaves the call with `DisconnectReasonReconnectionFailed`. These limits cannot be changed.
- **A network that blocks calls ends the call.** When the media connection was never established, the call is left with `DisconnectReasonUnsupportedNetwork` after `maxIceFailuresWithoutConnect` failed tries (2 by default). Show the user a message for it.
- **Camera, microphone and screen share are kept across a reconnect** instead of being opened again. Code that applied zoom or a filter again after every reconnect can stop doing so.

See [Network disruptions](https://getstream.io/video/docs/flutter/v2/ui-cookbook/network-disruption/) and [Call preferences](https://getstream.io/video/docs/flutter/v2/advanced/call-preferences/).

### Settings and generated models

- `NoiseCancellationSettingsMode` is a deprecated alias of `FeatureActivationMode`, with the same three values, and `dart fix` renames it. It is no longer an enum: `values`, `name` and `index` are gone, and a `switch` over it needs a `default`.
- `StreamTranscriptionSettings.language` is nullable and defaults to null. It was `auto`. Pass `TranscriptionSettingsLanguage.auto` to keep automatic detection.
- The generated API models changed. The enums are named for their values and lost the `Enum` suffix: `AudioSettingsRequestDefaultDeviceEnum` is `AudioDefaultDevice`, for example. The old names are deprecated aliases, but `.value`, `.values`, `fromJson` and `toJson` on them are gone, and a `switch` over one needs a `default`.
- `IngressSourceRequestFpsEnum` and `IngressAudioEncodingOptionsRequestChannelsEnum` are aliases of `int`: replace a constant such as `IngressSourceRequestFpsEnum.number30` with its number, `30`.
- The generated models are immutable. A field can no longer be assigned, and `fromJson` takes a `Map<String, dynamic>` and throws on invalid input instead of returning null.
- `SortParamRequest.type`, as passed to `StreamVideo.queryCalls(sorts:)`, is a `SortParamType` instead of a `String`.
- `CallRecording.recordingType` is a `CallRecordingType` instead of a `String`. It is not the `RecordingType` enum that `startRecording` takes.
- `VideoSettingsRequestCameraFacingEnum.external_` and `VideoSettingsResponseCameraFacingEnum.external_` are `CameraFacing.external`.
- The generated client, such as `ApiClient` and `ProductVideoApi`, is no longer exported.

### Participant sorting

`ifInvisibleBy` takes a priority instead of a comparator. A priority is a function that returns a number for one participant, higher first. Pass the priority of the same name: `ifInvisibleBy(dominantSpeaker)` becomes `ifInvisibleBy(dominantSpeakerPriority)`. The same goes for `speakingPriority`, `screenSharingPriority`, `publishingVideoPriority`, `publishingAudioPriority`, `byReactionTypePriority(type)`, `byParticipantSourcePriority(sources)`, `byVideoIngressSourcePriority()` and `byRolePriority(roles)`. Rewrite a comparator of your own as a priority. If you sort a list of participants yourself, use `sortParticipants(participants, sort: comparator)` instead of `List.sort`: with a plain sort, `ifInvisibleBy` now puts an off-screen speaker ahead of the participants on screen. The plain comparators, such as `pinned` and `dominantSpeaker`, keep their names. For the `sort:` parameter of the widgets, see Participants and layouts.
