# Video filters, noise cancellation, screen sharing and encryption

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

### Video filters

`StreamVideoEffectsManager` is removed, and so is the `package:stream_video_filters/video_effects_manager.dart` library: import `package:stream_video_filters/stream_video_filters.dart`. Set a filter on the call:

| 1.x                                                                   | 2.0                                                               |
| --------------------------------------------------------------------- | ----------------------------------------------------------------- |
| `StreamVideoEffectsManager(call)`                                     | No object is needed                                               |
| `manager.isSupported()`                                               | `StreamVideoFilters.isSupported()`                                |
| `manager.applyBackgroundBlurFilter(intensity)`                        | `call.setVideoFilter(BackgroundBlurFilter(intensity: intensity))` |
| `manager.applyBackgroundImageFilter(url)`                             | `call.setVideoFilter(VirtualBackgroundFilter(url))`               |
| `manager.applyFullFrameBlurFilter()`                                  | `call.setVideoFilter(FullFrameBlurFilter())`                      |
| `manager.applyCustomEffect(name, registerEffectProcessorCallback: f)` | `call.setVideoFilter(CustomVideoFilter(name, onRegister: f))`     |
| `manager.disableAllFilters()`                                         | `call.setVideoFilter(null)`                                       |
| `manager.appliedVideoEffects`                                         | `call.videoFilter`                                                |
| `manager.applyVideoEffects([a, b])`                                   | No equivalent: a call has one filter at a time                    |

- `setVideoFilter` returns a `Result` and keeps the previous filter when it fails. The 1.x methods returned nothing.
- `StreamVideoFilters` has static methods only: write `StreamVideoFilters.isSupported()`, without `()` after the class name. `StreamVideoFilters().isBackgroundEffectSupported()` of 1.x is replaced by it.
- `BlurIntensity` is a class, not an enum: `name` is `effectName`, there is no `index`, and a `switch` over it needs a `default`.
- For a filter in the lobby preview, use `StreamLobbyController.setVideoFilter` instead of the `track:` parameter.
- The moderation blur takes the filter to apply: `VideoModerationConfig.blur(filter: FullFrameBlurFilter(), duration: ...)`. The filter comes from `stream_video_filters` and is not `const`, so drop a `const` in front of the config or around it. `VideoModerationConfig.applyBlur` is removed.
- A custom native filter is registered as before. On Android, update its imports to `io.getstream.webrtc`.

**Behaviour changes**

- When the moderation blur cannot be applied, the camera is turned off. 1.x left the video as it was.
- On iOS below 15, applying a filter now fails instead of doing nothing. Show the filter options only when `StreamVideoFilters.isSupported()` is true.
- The filters now also run on macOS 12 and above, and on web. A web build gains about 10 MB of assets, which `StreamVideoFilters.webOptions` can serve from another location.
- While a filter is set, `RtcLocalTrack.mediaTrack` is the filtered video. Code that works on the camera itself reads `capturedTrack`.

See [Video filters](https://getstream.io/video/docs/flutter/v2/advanced/apply-video-filters/).

### Noise cancellation

`StreamVideoOptions(audioProcessor: NoiseCancellationAudioProcessor())` is unchanged. If you call the processor's methods yourself, they return plain values and throw instead of returning a `Result`. The class is `final`, so it cannot be mocked or extended.

### Screen sharing

- On iOS, link the broadcast extension through Swift Package Manager and rebuild it against 2.0. See Requirements and build.
- The desktop picker classes are replaced: `ScreenSelectorStateNotifier` by `DesktopScreenShareSourceController`, `TabbedScreenSelectWidget` and `ThumbnailGrid` by `StreamDesktopScreenShareSelector`, and `ScreenShareThumbnailWidget` by `StreamDesktopScreenShareThumbnail`. `showDefaultScreenSelectionDialog` is unchanged.

**Behaviour changes**

- With an iOS broadcast extension, `setScreenShareEnabled` returns when the system picker is shown, not when sharing has started. Watch `localParticipant.isScreenShareEnabled` to know when it is live. A broadcast that the call cannot share is ended, and reported as a `StreamCallScreenShareFailedEvent` on `call.callEvents`.
- A broadcast started from Control Center is shared in the active call, when the client has exactly one.

### End-to-end encryption

`EncryptionManager.create` throws an `UnsupportedError` where encryption is not available: on Windows, on Linux and in browsers without encoded transforms. In 1.x it threw on Windows and Linux too, but on web it returned a manager whose methods threw. Check `EncryptionManager.isSupported` first. Encryption now works on web in browsers that support encoded transforms. See [End-to-end encryption](https://getstream.io/video/docs/flutter/v2/guides/end-to-end-encryption/).
