## Upcoming (major)

### ⚠️ Breaking

- `stream_video` no longer depends on Flutter; Flutter apps use `stream_video_flutter`, which now depends on the device plugins instead.
- `stream_video` reads the app lifecycle, screen size, battery, thermal state, device info and connectivity changes through `StreamVideoPlatform`, which `stream_video_flutter` registers; without it they are unknown.
- `stream_video` no longer depends on `stream_webrtc_flutter`; off the web, it needs the `WebRtcEngine` that `stream_video_flutter` registers, which a test sets as `WebRtcEngine.instance`.
- `androidWebRTCVersion`, `iosWebRTCVersion`, `macOsWebRTCVersion`, `linuxWebRTCVersion` and `windowsWebRTCVersion` moved to `stream_video_flutter`.
- `AudioRouteChangeReason` comes from `stream_webrtc_interface`; `stream_video` still exports it.
- `RtcMediaDevice.iOSExternalPorts` and `RtcMediaDevice.androidExternalAudioDeviceType` are removed; `RtcMediaDevice.isExternal` asks the WebRTC engine.
- The unused `InterruptionEvent`, `InterruptionBeginEvent` and `InterruptionEndEvent` are removed, and `NativeWebRtcEvent` is sealed.
- `Call.ensureNativeFactory`, `RtcLocalTrack` and `MediaDevices.getMedia` take and return the `PeerConnectionFactory` contract instead of `NativePeerConnectionFactory`.
- `EncryptionManager.create` throws `UnsupportedError` on web instead of returning a manager whose operations throw.
- `AudioProcessor` moved to `stream_webrtc_interface`, still exported here, and its methods throw instead of returning a `Result`.
- `AudioProcessor` is an `abstract base class`; extend it instead of implementing it.
- `VideoModerationConfig.applyBlur` and `Call.setModerationBlurEffectHandlers` are removed; pass the blur to `VideoModerationConfig.blur(filter:)`, such as `FullFrameBlurFilter` from `stream_video_filters`.
- `VideoModerationConfig` is a `final class`.
- The app-wide audio members of `RtcMediaDeviceNotifier` moved to `PlatformAudioController.instance`: `nativeWebRtcEventsStream`, `speechActivityStream`, `triggeriOSAudioRouteSelectionUI`, `isAudioPlayoutPauseSupported`, `isAudioPlayoutPaused`, `audioPlayoutPausedChanges`, `pauseAudioPlayout`, `resumeAudioPlayout`, `resumeWebAudioPlayback`, `regainAndroidAudioFocus` and `reinitializeAudioConfiguration`.
- `PlatformAudioController` is `@sealed`, so a test mock that implements it gets a `subtype_of_sealed_class` warning; add `// ignore: subtype_of_sealed_class` to it.
- `PlatformAudioController.nativePauseAudioPlayout` and `nativeResumeAudioPlayout` are removed; use `pauseAudioPlayout` and `resumeAudioPlayout`.
- `ScreenSharingStoppedEvent` carries a `trackId` instead of a `data` map, and `ScreenSharingStartedEvent` has no `data`.
- `CallState.participantCount` includes the anonymous participants before the call is joined too, as it already did once joined. `anonymousParticipantCount` says how many of them are anonymous.
- `RtcMediaDeviceNotifier.handleCallInterruptionCallbacks` is removed: each call reports interruptions of its audio on `CallState.isAudioInterrupted` and reacts as `CallPreferences.audioInterruptionReaction` says, with `AudioInterruptionReaction.muteMicrophone` for what the documented callbacks did. The SDK enables the WebRTC plugin's interruption events, so don't call `platformEvents.enableInterruptionEvents` yourself. On Android an interruption is now only a loss of audio focus, so `READ_PHONE_STATE` is not needed.
- `CallPreferences` has a new getter, `audioInterruptionReaction`. If your app implements `CallPreferences` directly, add it to your implementation.
- `PushNotificationManager` has a new method, `setCallAudioOutputDeviceByCid`. A class that `implements` it has to add it; one that `extends` it inherits a no-op.
- `PushNotificationManager` has a new getter, `systemManagedCallCids`. A class that `implements` it has to add it; one that `extends` it inherits one that reports no calls.
- `PushNotificationManager` has a new getter, `systemAudioOutputs`. A class that `implements` it has to add it; one that `extends` it inherits one that reports none.
- `PushNotificationManager` has four new methods that a call uses to tell the native call UI what happened: `onRingEnded` when its ring is over before the user answered it on this device, `onCallLeft` when a call this device joined or accepted is left, `onCallAccepted` when the user accepts it in the app, and `onCallAcceptFailed` when that accept fails. A class that `implements` it has to add them; one that `extends` it has to add `onRingEnded` and `onCallLeft`, and inherits an `onCallAccepted` and `onCallAcceptFailed` that do nothing.
- `RingingEvent` has a new subtype, `ActionCallDismissed`, so an exhaustive `switch` over ringing events needs a case for it. `disposeAfterResolvingRinging` no longer disposes on `ActionCallTimeout`, which iOS sends when CallKit's ring times out and Android now sends when a ring times out natively, so the client's own ring timeout can still reject the call.
- `PushNotificationManager` no longer declares `startOutgoingCall`, `muteCall`, `holdCall`, `endCall`, `endCallByCid`, `endAllCalls`, `setCallConnected` and `getDevicePushTokenVoIP`; call them on `StreamVideoPushNotificationManager`.
- `PushNotificationManager.showIncomingCall` takes a `ringTimeout`, so a custom implementation has to add it. `handleRingingFlowNotifications` passes the call's `autoRejectTimeout`.
- `ActionCallToggleGroup` is removed. It was never sent: CallKit is never offered a merge of calls, and refuses a merge it attempts anyway.
- Test mocks that implement `StreamVideo` get a `subtype_of_sealed_class` warning, because `StreamVideo` implements the `@sealed` `CallHost`; add `// ignore: subtype_of_sealed_class` to them.
- The deprecated `observeCoreCallKitEvents`, `observeCall*CallKitEvent` and `handleVoipPushNotification` methods are removed; use `observeCoreRingingEvents`, `observeCall*RingingEvent` and `handleRingingFlowNotifications` on `StreamVideo.ringing`.
- `StreamVideo.create` no longer sets up logging; call `StreamVideo.configureLogging` for such a client.
- `StreamVideoOptions.androidAudioConfiguration` is removed; pass `AudioConfigurationPolicy.custom` as `audioConfigurationPolicy` instead.
- The no-op `precacheGenericSdps` parameter of `StreamVideo.create` is removed.
- `StreamVideo`'s `failIfSingletonExists` is replaced by `onInstanceReplaced`, which is called with the client it replaces; that client is no longer disconnected.
- `StreamTranscriptionSettings.language` is nullable and defaults to null, for a call that never set a language, which the backend transcribes as English. It used to read as `auto`. Sending null sets the call back to no language.
- Joining a `Call` after it was left or ended fails with `CallLeftException`; a `Call` is single use.
- `Call.setAudioBitrateProfile` is async and fails when the microphone could not be captured again with the new profile.
- The lists emitted by `Call.closedCaptions` are unmodifiable; copy one before changing it.
- `Call`'s action methods (members, permissions, moderation, recording, transcription, captions, broadcasting, mute, pin, go-live, reactions, custom events, feedback) are now extension methods on `CallActions`; they can't be stubbed or overridden, and a `show Call` import must also show `CallActions`.
- The coordinator no longer delivers its own copy of each call event. `StreamVideo.events` now carries the same `StreamCall*Event` types that `Call.callEvents` does, instead of a `Coordinator*Event` that every `Call` then mapped again. Both hierarchies share the new `StreamVideoEvent` base. The old type names remain as deprecated aliases (see Deprecated). Reading an event, matching on its type, or listening with `events.on<…>()` still compiles, but constructing one does not: `StreamCall*Event` takes `callCid` positionally; `StreamCallCreatedEvent` and `StreamCallRingingEvent` take their fields directly rather than wrapped in `data`; `StreamCallAcceptedEvent` and `StreamCallRejectedEvent` have no `user` argument; and the events listed under Added now require the fields they gained.
- `Call.callEvents` carries only that call's events. It used to also deliver the coordinator events of every other call the user was involved in.
- `CoordinatorCallUserFeedbackSubmittedEvent.custom` (now `StreamCallUserFeedbackSubmittedEvent.custom`) is non-nullable. A feedback event without custom data carries an empty map rather than `null`.
- `Call.updateViewportVisibility`, `Call.updateSubscription` and `Call.removeSubscription` are internal; report to `Call.viewportVisibility` instead.
- `VisibilityChange` is removed.
- `RetryConfig.callRejoinTimeout` is removed. It was deprecated and had no readers. Use `CallPreferences.networkAvailabilityTimeout`, which is what actually bounds waiting for the network.
- Generated enum types are named for their values rather than the field they come from, and lose the `Enum` suffix: e.g. `AudioSettingsRequestDefaultDeviceEnum` is now `AudioDefaultDevice`, and the camera-facing, mode, language and codec enums are now `CameraFacing`, `FeatureActivationMode`, `TranscriptionLanguage` and `VideoCodec`. The `…Enum` names remain as deprecated aliases. `StreamAudioSettings.defaultDevice`, `StreamVideoSettings.cameraFacing`, `StreamNoiceCancellingSettings.mode` and `StreamIngressVideoLayer.codec` take the new types.
- Generated enum types have no `fromJson`/`toJson`; build one with its constructor, e.g. `TranscriptionLanguage('en')`.
- The generated `AutomodMode.aI` is renamed `AutomodMode.ai`.
- The generated `ConnectedEvent` and `ConnectionErrorEvent` are removed.
- The ingress source `fps` and audio `channels` are `int`s, so `StreamIngressSourceFps.toOpenDto()` and `IngressAudioChannels.toOpenDto()` return `int`; `IngressSourceRequestFpsEnum` and `IngressAudioEncodingOptionsRequestChannelsEnum` are deprecated aliases of `int`, so their constants are gone: pass the number, e.g. `30` rather than `IngressSourceRequestFpsEnum.n30`.
- Constructing a `CallSettingsResponse` needs `lifecycle`, and an `OwnUserResponse` needs `blockedUserIds`.
- `CallRecording.recordingType` and the recording events' `recordingType` are a `CallRecordingType` rather than a `String`; the `CallRecording*EventRecordingTypeEnum` aliases now point at it.
- `custom` map fields now allow null values (`Map<String, Object?>`). Code that assumed non-null values may need null handling.
- `Result`, `Success`, and `Failure` are now provided by `stream_core`. Several API changes follow:
  - `Result.fold()` now takes `{onSuccess:, onFailure:}` parameters instead of `{success:, failure:}`. Use the new `foldResult()` extension method to keep the previous `{success: (Success<T>), failure: (Failure)}` style.
  - `Result.error(String)` constructor has been removed. Use the top-level `failureWithError('...')` function instead.
  - `Result.failureWithCause(String, Object, [StackTrace?])` is no longer a named constructor — use the top-level `failureWithError(..., cause: ...)` function instead.
  - `Failure.error` is now typed as `Object` instead of `StreamVideoException`. Use the `.videoError` getter to obtain a typed `StreamVideoException`.
- `StateEmitter`, `MutableStateEmitter`, `SharedEmitter`, and `MutableSharedEmitter` are now provided by `stream_core`. Several behavioural and API changes follow:
  - `MutableStateEmitter` is **always seeded** — it requires an initial value and `.value` is always available. Use `.value` instead of `.valueOrNull` or `hasValue` checks.
  - Equal consecutive values are **conflated** — setting the same value twice emits only once. Previously every assignment produced an event regardless of equality.
  - `StateEmitter` and `SharedEmitter` now **implement `Stream` directly**. Use the emitter itself (e.g. `.listen()`, `.firstWhere()`) instead of `.asStream()` or `.valueStream`.
  - `MutableStateEmitterImpl<T>` is now a typedef for `StateEmitterImpl<T>` from `stream_core`. Existing call sites continue to compile, but the concrete type has changed.
  - `MutableSharedEmitterImpl<T>` is now a typedef for `MutableSharedEmitter<T>` from `stream_core`. Existing call sites continue to compile, but the concrete type has changed.
  - `SharedEmitter.firstWhere` no longer accepts a `timeLimit` parameter — use `waitFor` with an optional `timeLimit`, or call `.firstWhere(...).timeout(...)`.
- `CurrentPlatform` and `PlatformType` are now provided by `stream_core`:
  - `CurrentPlatform.name` has been removed — use `CurrentPlatform.operatingSystem` instead.
- `User`, `UserType`, `UserToken`, and `AuthType` are now provided by `stream_core`. Several API changes follow:
  - `User` constructor signature changed: the `info` field is gone. Pass fields directly — `User(id: 'x', name: 'X', custom: {...})` — instead of wrapping them in `UserInfo`.
  - `User.regular(userId:, extraData:, ...)` factory has been removed. Use the `User(id:, custom:, ...)` constructor directly.
  - `User.anonymous({String userId})` no longer accepts a custom `userId`. The id is always `'!anon'`. Use `User.anonymous()`.
  - `User.guest({required String userId, String? name, String? image})` signature changed to `User.guest(String userId, {String? name})` — `userId` is now a positional argument, `name` remains optional, and `image` is no longer settable via this constructor.
  - `user.info` (the `UserInfo` wrapper) has been removed. Properties (`id`, `name`, `image`, `role`, `teams`) are now flat on `User`.
  - `user.extraData` has been renamed to `user.custom`.
  - `user.name` return type changed from `String?` to `String`. It now falls back to `user.id` when no name was provided, so null checks on `user.name` are no longer needed.
  - `UserType.authenticated` has been renamed to `UserType.regular`.
  - `UserToken.jwt(String rawValue)` named factory has been replaced by the default `UserToken(String rawValue)` constructor. Replace `UserToken.jwt('...')` with `UserToken('...')`.
  - `UserToken` validation changed: the new constructor throws `ArgumentError` (always) instead of `assert` (debug-only) when the JWT is missing a `user_id` claim.
- `TokenManager` and `TokenProvider` are now provided by `stream_core`. Several API and behavioural changes follow:
  - `TokenProvider.from(token, loader)` has been removed, and `TokenProvider.static`/`TokenProvider.dynamic` no longer accept `onTokenUpdated` or an initial token — pass `userToken`, `tokenLoader`, and `onTokenUpdated` to `StreamVideo` instead, which builds the matching provider.
  - A static token whose `user_id` claim does not match the connected user's id is now rejected locally with an `ArgumentError` on first use, instead of being rejected later by the server.
  - `OnTokenUpdated` changed from `Future<void> Function(UserToken)` to `void Function(UserToken)` and is **no longer awaited**. Async callbacks still compile, but the SDK may start using a token before your callback has persisted it.
  - `onTokenUpdated` for a static token now fires on first token use and after every refresh, instead of once at client construction.
- A coordinator WebSocket connection whose token could not be loaded is now closed as an authentication failure instead of being retried indefinitely. A `tokenLoader` that throws on a reconnect therefore ends the connection — the error is reported on `CoordinatorDisconnectedEvent`/`CoordinatorDisconnected` — where before the socket kept retrying with nothing reported.
- `StreamVideoExceptionWithCause.cause` now carries the `StreamApiException` for a failure the server answered, where it previously carried the parsed `StreamApiError` payload. Code matching on `cause is StreamApiError` still compiles but no longer matches, so this change is silent. Read the verdict through the accessors on `StreamVideoException` instead: `apiStatusCode`, `apiErrorCode`, `isUnrecoverable`, `retryAfter`, and `apiError` for the payload itself. They answer from either shape.
- `StreamVideoExceptionWithCause.cause` is deprecated. Its runtime type is not part of this API - it is chosen by whatever mapped the failure — so matching on it compiles but can stop matching without warning, which is what happened to the change above. Read the failure through the accessors on `StreamVideoException` instead.
- `StreamVideoException` (formerly `VideoError`) now implements `Exception` rather than `Error`. An `on Error catch` clause no longer matches it — these are runtime conditions to handle, not programming bugs. Catch `Exception`, or `StreamVideoException` directly.
- `CallStatusReconnecting.attempt` now counts every attempt of a reconnect, fast and rejoin alike, starting at 1. It used to start at 0, stay there across fast attempts, and count only rejoins — reaching a different value twice within one rejoin.
- `DisconnectReason` is `sealed` and its subclasses are `final`, so a `switch` over it must cover every subclass and an app cannot add, extend or implement one. `DisconnectReason.timeout()` / `DisconnectReasonTimeout` and `DisconnectReasonManuallyClosed` are removed; the SDK never reported either.
- An SFU socket that the server closes for good, with no call-ended event before it, now disconnects the call with `DisconnectReasonFailure` rather than `DisconnectReasonEnded`: the connection failed, the call did not end. UI that reacts to `DisconnectReasonEnded` no longer runs for it. A call the backend ends still reports `DisconnectReasonEnded`, from the SFU's call-ended event that comes before the close.
- A call this side leaves now disconnects with the new `DisconnectReasonLeft` rather than `DisconnectReasonCancelled` carrying the current user's id. `DisconnectReasonCancelled` now means only that the caller cancelled the ring. A `leave()` without a reason, and a reject whose request failed, both disconnect with `DisconnectReasonLeft`.
- `DisconnectReasonEnded` now carries an `initiator` and a `message`, so detect an ended call with `is DisconnectReasonEnded` rather than `== DisconnectReason.ended()`. An end from elsewhere has `initiator` `LeaveInitiator.remoteEvent`; one this side made through `Call.end` carries that call's initiator and reason and is not equal to a bare `DisconnectReason.ended()`.
- `Call.end` ends the call on the server before leaving it, and a server that refuses the end now leaves the call running. It used to leave this side whatever the server said. A user without the end-call permission, or any other refusal, gets the failure back and stays in the call, so an app that showed "End call" to such users and relied on it acting as a leave has to call `Call.leave` instead. An end the server never decides on, because the device is offline, the request times out after 10 seconds, or the server fails (5xx) or rate limits it (429), still leaves this side, now as `DisconnectReasonLeft`, and returns the failure. An end that succeeds also fails the join stages still in flight, as a leave does, and a second `end()` while one is in flight waits for it rather than asking the server again.
- `Call.leave` callers in the SDK now pass a reason, and `Call.reject` and `Call.end` take a new optional `initiator`. A class that implements `Call` has to add the parameter, and a test that verifies `call.leave()` with no arguments against the SDK's widgets has to match `reason` too.
- Enabling the microphone fails, and releases it, when the call has no audio publish option.
- `RtcLocalScreenShareTrackExt.compareScreenShareMode` is removed.
- `CallState.startedAt` no longer falls back to `liveStartedAt`.
- `ifInvisibleBy` takes a `ParticipantPriority` — a priority for one participant, higher first — instead of a `Comparator`, so passing it a comparator no longer compiles. Pass the priority of the same name: `ifInvisibleBy(dominantSpeakerPriority)` where you passed `ifInvisibleBy(dominantSpeaker)`, and likewise `speakingPriority`, `screenSharingPriority`, `publishingVideoPriority`, `publishingAudioPriority`, `byReactionTypePriority(type)`, `byParticipantSourcePriority(sources)`, `byVideoIngressSourcePriority()` and `byRolePriority(roles)`. A comparator of your own has to be rewritten as a priority. There is no `dart fix` for it: the error is a wrong argument type, which `dart fix` does not act on.
- `CallJoinedData` is no longer exported.
- `CoordinatorClient.joinCall` has new `enableHlsPlayback` and `unifiedSessionId` parameters, which implementations must add.
- `CoordinatorClient` has a new method, `reportHlsStats`. A class that implements or extends it has to add it.
- `CoordinatorClient.ringCall` returns a `CoordinatorRingSent`, with the members rung and the ring's id, instead of the list of members; `acceptCall`, `rejectCall` and `joinCall` take an optional `ringId`. A class that implements `CoordinatorClient` has to follow. `Call.ring` still returns the members rung.
- `PushNotificationManager.showIncomingCall` takes a `ringId`, so a custom implementation has to add it. `handleRingingFlowNotifications` passes the `ring_id` of the ring push.
- `RingingFlowCoordinator.consumeIncomingCall` takes an optional `ringId`, so a class that implements it has to add it.

### ⚠️ Deprecated

- The ringing methods on `StreamVideo` are deprecated; call them on `StreamVideo.ringing`, which has the same method names.
- The `Call.connectOptions` setter is deprecated in favour of `Call.setConnectOptions`, which reports whether the options were applied; there is no `dart fix` for it, since a setter can't be rewritten into a method call.
- `CoordinatorEvent` is renamed to `StreamVideoEvent`, `CoordinatorCallEvent` to `StreamCallEvent`, and every `CoordinatorCall*Event` / `CoordinatorIngress*Event` to its matching `StreamCall*Event` (for example `CoordinatorCallEndedEvent` → `StreamCallEndedEvent`, and `CoordinatorCallClosedCaptionEvent` → `StreamCallClosedCaptionsEvent`). The old names remain as deprecated typedefs; `dart fix --apply` renames them wherever a type is named, but not the arguments of a constructor call — `callCid` is now positional, and the other constructor changes are listed under Breaking — so code that builds one of these events has to be updated by hand. The connection events — `CoordinatorConnectedEvent`, `CoordinatorDisconnectedEvent`, `CoordinatorReconnectedEvent` and `CoordinatorHealthCheckEvent` — keep their names.
- `StreamCallCreatedEvent.data` and `StreamCallRingingEvent.data` are deprecated; read `callCid`, `metadata` and `ringing` directly. There is no `dart fix` for them, since `event.data.callCid` can't be rewritten into `event.callCid`. `StreamCallAcceptedEvent.user` and `StreamCallRejectedEvent.user` are deprecated in favour of `acceptedBy` and `rejectedBy`, which `dart fix --apply` migrates.
- `StreamCallConnectedEvent`, `StreamCallDisconnectedEvent`, `CoordinatorUnknownEvent` and `CoordinatorUnsupportedEvent` are deprecated; none of them is ever delivered. Listen for `CoordinatorConnectedEvent` and `CoordinatorDisconnectedEvent` on `StreamVideo.events` instead.
- `StreamVideo.disposeAfterResolvingRinging` is deprecated in favour of `StreamVideoPushHandler.handleBackgroundMessage` from `stream_video_push_notification`. Use it to handle the whole background ringing lifecycle.
- `VideoError` is renamed to `StreamVideoException`, and `VideoErrorWithCause` to `StreamVideoExceptionWithCause`. The old names remain as deprecated typedefs, so existing code still compiles; `dart fix --apply` migrates it.
- `NoiseCancellationSettingsMode` and `NoiceCancellationSettingsMode` are deprecated aliases of `FeatureActivationMode`, which has the same three values; `dart fix --apply` renames them. `NoiseCancellationSettingsMode.autoOn` and a type annotation keep compiling. It is no longer an enum, though: `values`, `name`, `index` and `toOpenDto()` are gone, a `switch` over it needs a `default`, and `toString()` gives the API's `auto-on` rather than `autoOn`.
- `DisconnectReason.callEnded()` is renamed to `DisconnectReason.nativeCallEnded()`, and `DisconnectReasonCallEnded` to `DisconnectReasonNativeCallEnded`. Only the system call UI (CallKit, Android Telecom) ending the call reports it; a backend end reports `DisconnectReasonEnded`. Its `toString()` changes from `CallEnded` to `NativeCallEnded`. The old names remain deprecated, and `dart fix --apply` migrates them.
- `TranscriptionSettingsLanguage.toStartTranscriptionDto()` and `toStartClosedCaptionsDto()` are deprecated; they return the same value as `toOpenDto()`.

### ✅ Added

- Added `StreamVideoPlatform`, `DeviceThermalStatus` and `PlatformEnvironment`, for the platform services `stream_video` cannot provide in plain Dart.
- End-to-end encryption works on web, in browsers with encoded transforms.
- `CallMetrics.subscriber.latency` holds the round-trip time of the connection this client subscribes on.
- Added `AudioProcessor.toFilter`, a microphone filter the call runs after the app's own.
- Added `Call.setVideoFilter` and `Call.setAudioFilter`, which filter the camera and microphone before they are sent, and keep the previous filter when a new one fails.
- Added `VideoModerationConfig.copyWith`, whose nullable fields take a function so they can be cleared.
- A moderation blur that cannot be applied turns the camera off.
- `AudioConfigurationPolicy.toFactoryOptions` returns the settings a peer connection factory is built with under the policy.
- Added `PushNotificationManager.systemManagedCallCids`, the calls whose audio focus the system manages, such as Android's Telecom; WebRTC leaves the focus of those calls alone.
- Added `PushNotificationManager.systemAudioOutputs`, the outputs the system routes calls to, such as Android's Telecom; a joined call follows them.
- `StreamVideoOptions.ringingAudioConfigurationPolicy`, the audio configuration policy of ringing calls, incoming and outgoing. It falls back to `audioConfigurationPolicy` when null, the default. A call's own policy, from `CallPreferences.audioConfigurationPolicy` or `Call.setAudioConfigurationPolicy`, still wins. With the push notification package on iOS, a call answered from the CallKit screen gets its audio settings from the start.
- `StreamVideoOptions.resolvedRingingAudioConfigurationPolicy`, the policy a ringing call without one of its own uses: `ringingAudioConfigurationPolicy`, else `audioConfigurationPolicy`.
- `Call.audioConfigurationPolicy`, the audio configuration policy in effect for the call.
- `PushNotificationManager.setCallAudioOutputDeviceByCid`, which `Call.setAudioOutputDevice` calls once WebRTC uses the device, so a push manager can route the system call's audio there too. The output passed to `join` goes there when the join applies it; a rejoin or an SFU migration after that does not send it again.
- `ActionCallDismissed` and `CallDismissReason`: the end of a call's ring that the SDK asked for, with why it ended (accepted in the app, cancelled by the caller, answered on another device, missed). Android only. `disposeAfterResolvingRinging` releases on it like on the other ring-ending events.
- `ActionCallToggleHold.callCid`, the cid of the held call, which the push package sends on Android.
- `CallState.isRingingWithVideo`: whether the ring the current user started asked the callees for video, the `video` argument of `Call.getOrCreate` or `Call.get` with `ringing: true`.
- `AudioRouteChangedEvent.reason`, an `AudioRouteChangeReason` that says why an iOS audio route changed: iOS's `AVAudioSessionRouteChangeReason`, or `unknown` when the WebRTC plugin does not report it.
- `CallData.fromJson`, which builds the call data of a ringing event or an active native call from the map the push plugins send.
- `VideoLifecycleState`, the type of `ClientState.appLifecycleState`, is exported.
- `StreamVideo.ready` completes once the client has started up: audio configured, environment collected and, with `autoConnect`, the connect attempted.
- `StreamVideo.configureLogging` sets up the SDK's logging without a singleton client.
- `StreamVideo.runWithoutMedia` builds a client that sets up no media, for handling a push in the background; its calls cannot be joined.
- `NetworkMonitorSettings.build()` returns the `InternetConnection` the settings describe.
- Added `DynascaleManager.incomingVideoSettingsStream`, which emits the incoming video settings as they change.
- Added `Call.isAudioProcessorConfigured`.
- Added `IncomingVideoQuality`, and `Call.incomingVideoQuality`, `incomingVideoQualityStream` and `setIncomingVideoQuality` to read and set it.
- `Call.dispose()` leaves the call if needed and closes its streams.
- `StreamCallRingingEvent.video`, `StreamCallBroadcastingStartedEvent.metadata`, and `recordingType` on `StreamCallRecordingStartedEvent`, `StreamCallRecordingStoppedEvent`, `StreamCallRecordingFailedEvent` and `StreamCallRecordingReadyEvent` — fields only the coordinator copy of these events used to carry.
- Added `StreamPushPayload`, the wire contract for the push payloads Stream sends: the keys it sets, the `sender` that marks a payload as ours, and predicates for recognising a ringing or missed call push. `handleRingingFlowNotifications` reads payloads through it, so anything that has to recognise a Stream push before handing it over — a background handler deciding whether to build a client, or tracking which call is still ringing — can match on exactly what the SDK matches on instead of restating the format.
- Added `ScreenShareConstraints.systemPickerSourceId`, the `sourceId` that makes macOS choose what to share with its system picker.
- Added `Call.viewportVisibility`, which derives one visibility and one subscription size per track from every viewport reporting through a `ViewportHandle` of its own.
- `CallReceivedData`, what `Call.get()` returns, is exported. Handling that result meant naming a type the package kept to itself.
- Anonymous users can now carry a token: pass `userToken` with a `UserType.anonymous` user to send call-restricted tokens (e.g. for closed livestreams). The token's `user_id` claim must be `!anon`; an invalid token fails fast at client construction.
- `StreamCallDisconnectedEvent`, `CoordinatorDisconnectedEvent`, and `CoordinatorDisconnected` now carry `apiError`, the error the server reported before closing the WebSocket. A refused token or a rejected API key arrives as an error frame rather than a close frame, so this is the only account of why such a connection was closed; `closeReason` falls back to the error's message when the closure itself carried none.
- `Call.currentUser` is the user the call is being watched or joined by.
- `sortParticipants` sorts a participant list the way the SDK's own layouts do: the criteria that hold whether or not a tile is being watched order everybody, while what a participant is owed for being off screen costs the screen a single tile — they trade places with the tile that has the least claim to one, and nothing else moves.
- `byPriority` builds a participant comparator from a `ParticipantPriority`, and every sorting criterion now ships one: `dominantSpeakerPriority`, `speakingPriority`, `screenSharingPriority`, `publishingVideoPriority`, `publishingAudioPriority`, `byReactionTypePriority`, `byParticipantSourcePriority`, `byVideoIngressSourcePriority` and `byRolePriority`. `0` is the priority of a participant already on screen: above it brings an off-screen participant into view, below it leaves them out.
- The caller of a ringing call now polls the ring state when `call.accepted` or `call.rejected` does not arrive. The WebSocket does not redeliver them, and a caller that missed one kept ringing until its timeout, then rejected a call the callee was already in. After 9 seconds without a ring event, the ring state is read every 5 seconds until the ring settles or times out. Tune it, or turn it off, with `StreamVideoOptions.ringStatePolling`.
- Added `RingingSnapshot`, which resolves a ringing flow for the caller as well as the callee. `CallMetadata.ringingStateFor` goes through it.
- Added `RtcMediaDeviceNotifier.isAudioOutputSelectionSupported`, whether `Call.setAudioOutputDevice` can route audio on this platform, so a speaker picker can be hidden where it cannot.
- Added `LeaveInitiator`, who or what made a call leave.
- `DisconnectReason.left({initiator, message})` says who made a call leave and why; pass it to `Call.leave`. `Call.reject` takes an `initiator` too. A `leave()` without a reason reports `LeaveInitiator.unknown`; `StreamLeaveCallButton` reports `user`.
- `Call.end` takes an `initiator`, and the call disconnects with a `DisconnectReasonEnded` that carries it and the `reason` given, so an end this side made can be told apart from one from elsewhere.
- Added `DisconnectReasonUnsupportedNetwork`, the reason a call disconnects with when the network cannot carry WebRTC, so an app can tell the user their network blocks calls rather than that the connection dropped.
- Added `CallPreferences.maxIceFailuresWithoutConnect`, how many reconnects for sessions in which ICE never connected end the call with `DisconnectReasonUnsupportedNetwork`. `DefaultCallPreferences` defaults it to 2. If your app implements `CallPreferences` directly, add the getter to your implementation.
- Added `RetryConfig.rpcTimeout`, how long a coordinator request may wait to connect and then for its response (10 seconds by default).
- Added `StreamCallStatsReportReadyEvent`, delivered when the stats report of a call session is ready. The `call.stats_report_ready` event used to be dropped as unknown.
- Added `CallPermission.sendData` for the `send-data` capability, which used to be read as `CallPermission.unknown` with a warning.
- Added `CallState.isAudioInterrupted`, whether the platform is interrupting the call's audio, such as for a phone call, an alarm or another app playing audio.
- Added `CallPreferences.audioInterruptionReaction` and `AudioInterruptionReaction`, what a call does while its audio is interrupted: nothing (the default), or turn the microphone off and back on when the interruption ends, unless the app changed it meanwhile.
- Added `StreamCallScreenShareFailedEvent` with a `ScreenShareFailureReason`, delivered on `Call.callEvents` when an iOS broadcast that started could not be shared.
- Added `Call.liveDurationStream`, how long the call has been live.
- Added HLS playback for livestream viewers: `Call.join(enableHlsPlayback: true)` with a `StreamVideoOptions.hlsPlayerFactory` lets the backend send the viewer to HLS, reported in `CallState.playbackType`, `hlsPlaybackState` and `hlsPlaybackError`.
- Added `Call.setHlsPlaybackPaused` to pause and resume HLS playback.
- Added `Call.retryHlsPlayback` to play the HLS stream again after its playback failed.
- HLS playback sends its playback stats to the backend.
- HLS playback works on the web.
- `CallState.ringId` holds the id of the call's latest ring, from the `call.ring` event, the ring push and the responses to `Call.ring` and `Call.getOrCreate(ringing: true)`. A newer `call.ring` event without an id clears it, so the call never names an older ring; the server then falls back to the user's newest pending ring. The call sends it on its accept, reject and join, so the server knows which ring they answer, and forgets it once the call is left. A call that knows of no ring sends a null ring id; its accept now has an empty JSON body. `CallData.ringId` reads it from a native call's `extra`.

### 🔄 Changed

- `handleRingingFlowNotifications` shows a missed call under the id of the native call the device already has for that call, such as the ring the missed call ends, so `PushNotificationManager.showMissedCall` gets the same id as that ring. A new id is made only when the device has no native call for it.
- The generated coordinator client follows the latest backend spec, with the HLS playback models and without the moderation API.
- `handleRingingFlowNotifications` handles a push delivered again while the first is being handled, or a missed call within 5 seconds, only once.
- WebRTC is reached through the `WebRtcEngine` contract of `stream_webrtc_interface`; the E2EE types are exported from there with the same names.
- On web, speaking while muted is detected by the WebRTC plugin, and `SoundState.audioLevel` is 1 while speaking and 0 otherwise.
- [Android] `PlatformAudioController.regainAndroidAudioFocus` acts only during a call whose audio focus WebRTC manages, and ends the interruption only when focus is granted.
- A leave for a failure or an SFU error tells the SFU the error's message, such as `failure: <message>` or `sfu error: <code>: <message>`, rather than the whole error with its stack trace.
- A failed coordinator request's `StreamVideoException.message` now names the method, host and path, and a request the server never answered ends in a short reason such as `request timed out` or `connection failed` instead of the previous text.
- Updated `stream_webrtc_flutter` to `^4.0.0`.
- `Call`'s factories take a `CallHost`, the part of the client a call uses; `StreamVideo` implements it, so passing a `StreamVideo` still works.
- `StreamVideo.dispose()` leaves and disposes the calls it tracks, and disconnects the user like `disconnect()` but keeps the push device registered.
- `StreamVideo.connect()` registers the push device whenever it is asked to, also while the user is connected.
- `StreamVideo.disconnect()` leaves the user disconnected even when unregistering the push device fails, or when the connection had dropped and was reconnecting.
- `StreamVideo.disconnect()` also unregisters the push device when the user never connected.
- Leaving or disposing an outgoing call you created while it still rings cancels the ring.
- Leaving a call tells the native call UI, the CallKit call on iOS or the notification and Telecom call on Android, unless another `Call` for the same call is joined or accepted it on this device: `PushNotificationManager.onRingEnded` for a ring this `Call` neither joined nor accepted, `onCallLeft` otherwise.
- A ring the current user has not answered is left once nobody is left in its call, such as when a caller who had joined hangs up.
- Accepting a call calls `PushNotificationManager.onCallAccepted` before the accept is sent, and `onCallAcceptFailed` if the accept fails.
- With `closedCaptionsVisibilityDurationMs` at 0 or less, closed captions are now shown and stay until newer ones replace them, instead of never being shown.
- A `call.rejected` event now settles a ring by the same rules as the push and ring-state checks (`RingingSnapshot`), so the paths can no longer disagree. These cases change:
  - A callee hangs up once every other member has rejected, even if the caller isn't a member of the call.
  - A callee whose acceptance already reached the server stays in the call when the caller cancels, instead of hanging up.
  - A caller that is the only member keeps ringing until its timeout, instead of hanging up on the first rejection.
  - A caller whose callee accepted keeps the call, even if that callee also shows up as having rejected.
- An incoming ring is now dismissed when the caller cancels, even if another callee has already accepted. `CallMetadata.ringingStateFor` and `StreamVideo.ringing.getCallRingingState` report it as rejected rather than ringing.
- `ClientState.removeActiveCall` removes only the `Call` it is given. Another `Call` instance for the same call stays active and watched. `ClientState.watchedCalls` likewise tracks each instance, so two `Call`s for the same call can both be in it. A `Call` watched through `get` or `getOrCreate` and then dropped without `leave()` or `dispose()` stays in it until the client is disposed; before, a screen that got the same call again each time it opened kept a single entry.
- On a call with backstage enabled, a user with the `join-backstage` capability stays in the call in backstage when the livestream ends; everyone else leaves.
- `Call.startAudioProcessing` and `Call.stopAudioProcessing` return once audio processing is toggled, without waiting for the SFU to be told.

### 🐞 Fixed

- A participant's video no longer shows a placeholder when its media arrived before the participant and its track were known.
- [Android] A headset that connects during a call now takes over its audio, as on iOS, and the call goes back to its default output once the headset disconnects.
- [Android] Turning the camera off, or switching camera or device, with a background blur or image applied no longer logs a filter error.
- Joining a call that is already joined and leaving a call no longer log warnings, and closing the web screen share picker logs a warning instead of an error.
- A call is left only once, also when the app leaves it after it ended or was rejected.
- Call telemetry sent while a peer connection is still connecting is no longer rejected.
- A call that is leaving sends no more subscription changes to the SFU, and the viewport updates of a call that is leaving or of a participant who left are dropped without a warning.
- Noise cancellation is now reported to the SFU when joining, after a rejoin or migration, and before leaving.
- [Web] Stopping a screen share now also stops its captured tab audio, so the browser no longer reports the tab as still shared.
- A ring the user accepts or declines on another device, or whose call ends, now ends on this device too when nothing here watches the call yet, such as a ring handled in the background.
- [iOS] A screen share broadcast started outside the app, such as from Control Center, is now shared in the active call.
- [iOS] A screen share broadcast that the call cannot share now ends with an error instead of running on.
- [iOS] A rejoin shares a running screen share broadcast again instead of showing the broadcast picker.
- [Android] A joined call that Telecom holds follows the output Telecom routes it to, such as one the user picks in the system's output switcher or a Bluetooth headset that connects: `CallState.audioOutputDevice` and the connect options name it, and a rejoin or migration applies it to WebRTC instead of the output picked before.
- Clearing a moderation blur restores the camera filter the app had set.
- [iOS] When the user chose the speaker or the receiver and the system moves audio between the two on its own, such as after a CallKit hold, the chosen output is put back instead of being replaced by the system's choice. A route to any other device, such as Bluetooth or AirPlay, is followed, and so is the system's route when the chosen output cannot be put back.
- A muted microphone or camera is announced to the SFU as muted.
- A microphone or camera that is being captured again, such as when switching the microphone on web, is no longer announced to the SFU as muted while the new capture is acquired. On web, joining with the microphone on could leave it muted at the SFU for the whole call, so nobody heard the user while their own controls showed the microphone on.
- Joining a call retries sooner when the SFU connection closes before the join response.
- On iOS, a call that defaults to the loudspeaker now starts on it, instead of switching to it after the microphone is already recording.
- A fast reconnect no longer hangs when the network drops while it is reopening the SFU connection. The attempt fails after five seconds and the call rejoins, where before it stayed reconnecting until the operating system gave up on the connection.
- The client reconnects after a network loss again, instead of the coordinator connection staying stuck closing and refusing every reconnect.
- A ring the current user accepted or rejected on another device, or through another `Call` for the same call, now ends here without sending a reject, and a second `Call` for the same call that stops ringing no longer ends the one being joined.
- `Call.accept()` succeeds when the server applied the accept even though its response failed, such as on a timeout, instead of reverting it and then ending the call when the accept came back from the server.
- A participant who joins mid-call keeps their participant source, so the speaker, livestream and picture-in-picture layouts put an RTMP or SRT ingest that starts or reconnects during the call ahead of the host.
- Remote audio on Safari and other WebKit browsers no longer goes silent when another participant joins.
- Safari and other WebKit browsers always play remote audio on the system default output; `Call.checkIfAudioOutputChangeSupported` returns false there.
- A dropped SFU connection starts reconnecting within two seconds.
- Call stats keep being reported when a peer connection stops answering for its stats.
- Coordinator requests that get no response now time out, so a reconnect attempt whose join hangs ends and the next one starts. A timed-out request that changes something, such as a ring or a reaction, is not sent again.
- The outgoing call screen shows the camera preview every time the call settings turn the camera on, not only sometimes. `getOrCreate` and `get` now apply the call settings to `connectOptions` before they return.
- Cancelling an outgoing call while its camera preview is on no longer crashes the app on Android. A track handed over through `TrackOption.provided` that the call never adopted is now stopped before the call's peer connection factory is disposed.
- Connecting while the coordinator socket is dropped reconnects that socket instead of opening a second one.
- Going to the background and straight back no longer leaves the coordinator connection closed, or the camera and microphone off.
- A camera or microphone that fails to turn back on when the app returns from the background is tried again on the next return instead of staying off.
- A ring that ends before it is answered, such as one the caller cancels, no longer logs a timeout error once the ring's timeout runs out.
- `StreamVideo.connect()` and `disconnect()` run one at a time in the order they are called, so a disconnect during a connect no longer leaves the user connected.
- `Call.setCameraTargetResolution` during a call is now kept for later sessions.
- `Call.update` no longer sends empty custom data when none is given, so updating a setting leaves the call's custom data alone.
- Fixed `Call.setPreferredIncomingVideoResolution` and `setIncomingVideoEnabled` throwing before the call is joined; the setting now applies on join.
- `CallSettings` equality now compares every section.
- A peer connection no longer restarts ICE or asks for a reconnect when its connection drops while the call is being left.
- Outcomes that are expected on normal paths, such as a join or reconnect that stops because the call was left, or a connect while already connected, are logged at debug level instead of as warnings. Native WebRTC events are logged with their contents and no longer all labelled as a screen share stop.
- A failed `Call.join` now returns the error it failed with, retries a retryable coordinator failure, and reports one telemetry abort.
- A call ended remotely now sends the SFU leave message, like a local leave.
- A reconnect asked for while a call is joining or reconnecting is no longer dropped.
- A failed peer connection now rejoins the call instead of retrying a fast reconnect.
- A call that reconnects after being offline past the fast-reconnect deadline now rejoins instead of trying a fast reconnect.
- Closed captions are now cleared when leaving a call.
- A failed microphone or camera mute during video moderation is now logged.
- Errors thrown while handling a call's coordinator and SFU events, including from `onPermissionRequest`, are now logged instead of surfacing as unhandled errors.
- Joining with the camera or microphone track from the lobby no longer stops it and acquires it again. The camera no longer restarts when the call connects.
- A desktop screen share no longer sends `mandatory: {frameRate: null}` to the platform when no `maxFrameRate` is set.
- A reconnect no longer drops the video of participants whose tracks have not been received yet. Track subscriptions now survive the join response, so a subscription update sent while the media is still arriving keeps every participant subscribed.
- A participant drawn in two places at once is now visible while either shows them, and subscribed at the size of the larger.
- The camera, microphone and screen share are no longer reopened when the call moves to a new SFU or rejoins.
- SFU sessions left behind by a failed join or reconnect attempt, or by a migration, are now released.
- A stopped screen share no longer comes back after the call moves to a new SFU or reconnects. Stopping it now takes the track off its sender, so it is no longer reported as published.
- On web, a remote participant no longer goes silent after the call moves to a new SFU. Releasing the previous session removed the audio element the new session was already playing through.
- A participant moving between layouts no longer flashes a placeholder. A track the last viewport lets go of is held for `ViewportVisibilityRegistry.releaseGrace` before it is reported hidden, so the viewport taking over keeps the subscription.
- Every track on screen is reported again to the new session after a reconnect.
- Participant tiles keep their order after a reconnect. A join response keeps each participant's viewport visibility, pin and reaction.
- Guest creation no longer waits for a coordinator connection id. The call is unauthenticated and watches nothing, so an id could only add latency.
- A request that could not be signed now reports a credentials failure rather than a network one.
- A 4xx the server answered without a Stream error payload — an edge, proxy or WAF answering on its own — is no longer retried as if it were a timeout. The status is read off the failure itself, so a permission denial fails on the first attempt instead of spending the whole retry budget.
- A request whose token expired is now replaced once by the HTTP client and retried there. A refused token signature or an unknown API key fails immediately instead of spending the retry budget on a configuration problem no fresh token fixes.
- A cancelled request is no longer retried.
- A request now honours the server's `Retry-After` when one is sent, instead of retrying on the computed backoff alone — which against a rate limit retried too early.
- A call that is still ringing is now reloaded from the coordinator when the socket connects. Accept, reject and end for a ring arrive as coordinator events, so a socket drop while ringing left the local copy stale — an outgoing ring the callee had already answered still looked unanswered, and the caller never joined.
- An SFU connection that closed in a way that will not change — a server verdict, refused credentials — no longer spends the call's whole reconnect budget. Reconnection is decided by the disconnection source rather than the WebSocket close code, which a server can set to a normal value even when something went wrong.
- A camera, microphone or screen share the call refuses at join is now recorded as disabled in `connectOptions`.
- Guest users are now created with their `name`, `image`, and `custom` data — previously only the id was sent.
- An expired guest token no longer re-creates the guest, which minted a new server-side identity mid-session. The guest is created once, by whichever caller needs a token first — a coordinator API call, `connect()`, or the client's own eager fetch — and everyone arriving while that is in flight waits for it. After it, the client holds the server-assigned identity with a static token, so refresh guards treat guests like static tokens and a rejected guest token fails terminally instead of triggering refreshes that could only return the same token.
- Fixed a potential permanent hang when guest creation received a 401: the guest-creation call authenticates with its own anonymous token, so it no longer attempts a user-token refresh — which re-entered the token loading already in progress.
- A coordinator WebSocket error frame that says nothing about the credentials — a rate limit, or an error about a single request — no longer closes an otherwise healthy connection. Only an expired or rejected token, or a rejected API key, closes the socket now; the rest are logged.
- Fixed the participant sort reordering tiles that are visible on screen. One participant whose tile was not visible was enough to move the dominant speaker to the first tile.
- A viewport visibility is now recorded whether or not the session accepts it. A dropped report left a participant recorded as something they were not for the rest of the call, since a viewport only ever reports what changed.
- On iOS devices without multitasking camera access, the camera track is now muted while the app is in the background, so other participants see camera-off instead of a frozen frame.
- A call that keeps rejoining or keeps failing to reconnect now leaves after 10 rejoins within 120 seconds, 20 rejoins within 30 minutes, or 10 failed reconnect attempts, instead of retrying forever.
- A call on a network where ICE never connects, such as one that blocks UDP and TURN, now leaves with `DisconnectReasonUnsupportedNetwork` after one rejoin, instead of rejoining for up to 30 minutes. It leaves on the second reconnect, by default, for a session in which neither peer connection connected ICE: a peer connection failed, ICE stayed disconnected, ICE gathering found no local candidates within two seconds, or the SFU reported a media transport failure. ICE connecting on any peer connection starts the count again, and a reconnect that finds the device offline is not counted. A peer connection whose ICE fails before it ever connected now rejoins straight away, rather than first restarting ICE.
- Remote audio and video recover more reliably after a reconnect: an answer to a re-sent subscriber offer can no longer be applied to a newer one.
- Changing the default audio constraints no longer mutes and unmutes the microphone.
- On iOS, a broadcast screen share cancelled before it starts no longer keeps its track running.
- On iOS, a later start of a broadcast screen share no longer publishes its track again.
- A join or fast reconnect fails when the device makes no generic SDP offer, instead of joining with an empty one.
- An incoming ring is marked active only once accepted, so joining it while it rings, as `StreamCallContainer` does when it opens, no longer replaces the active call or cancels your outgoing ring. Until then it is not in `StreamVideo.activeCalls`, so anything keyed off them, such as the Android ongoing-call service, starts on accept.
- Declining a ring in the app no longer rejects it a second time when the native call screen reports its end as a decline.
- A ringing call with `CallPreferences.dropIfAloneInRingingFlow` on no longer ends when the other participant rejoins or migrates.
- An incoming call reports the microphone and camera its call settings turn on in `connectOptions` before it is joined. They used to read as off until the join, which then turned them on. Changing only the microphone through `setConnectOptions` before the join no longer turns the camera off and switches it to the front camera when the call settings turn it on and face it back.
- `CallState` clears `startedAt`, `liveStartedAt`, `liveEndedAt` and `timerEndsAt` when the server no longer sets them, so `liveEndedAt` clears when a livestream goes live again.
- Closing a call's subscriber no longer logs `#onTrackEnded` for every remote track it received during the call, including those of participants who had already left.
- A remote video received again under the same track, such as a screen share after its publisher moved to another SFU, now shows the new video instead of freezing on the ended one.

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
