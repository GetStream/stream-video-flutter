# Using the WebRTC plugin directly

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

Skip this section if your code only imports the `stream_video` packages.

- Replace `package:dart_webrtc` with `package:stream_dart_webrtc` and `package:webrtc_interface` with `package:stream_webrtc_interface`, in imports, in `pubspec.yaml` and in `dependency_overrides`. The types of the old packages are not the types the SDK returns.
- Import the packages' main libraries. Their files under `src/` moved.
- `handleCallInterruptionCallbacks` and `AndroidInterruptionSource` are removed. With the SDK, use the call's own handling, described under Audio and devices, and do not call `platformEvents.enableInterruptionEvents` yourself.
- `eventStream`, with its untyped maps, is no longer exported. Use the typed streams on `platformEvents`, such as `onAudioRouteChanged`.
- `NativePeerConnectionFactory.create` takes a `PeerConnectionFactoryOptions` instead of a map.
- `Call.ensureNativeFactory`, `RtcLocalTrack` and `MediaDevices.getMedia` use the `PeerConnectionFactory` type instead of `NativePeerConnectionFactory`.


# Name clashes

`stream_video` now exports a fixed list of names from `stream_core`, and `stream_video_flutter` exports the design system's widgets and themes. A name of your own, or one from another package, can therefore clash with an SDK name and stop compiling as ambiguous. Known cases:

- `User`, `Result`, `Success`, `CurrentPlatform`, `PlatformType`, `PushProvider`, `RetryPolicy`, `Role`, `StreamUserAvatar` and `StreamTextTheme` are also exported by `stream_chat_flutter`.
- So are names of the generated API models, such as `Command`, `MessageResponse`, `DraftResponse`, `ListDevicesResponse`, `QueryPollsResponse` and `QueryUsersResponse`.
- A widget of your own named like a design system component, such as `StreamButton` or `StreamAvatar`.
- `StreamIcons` now means the design system's icon set.

Hide the names your file uses on one of the two imports, or import one of them with a prefix:

```dart
import 'package:stream_chat_flutter/stream_chat_flutter.dart' hide User;
import 'package:stream_video_flutter/stream_video_flutter.dart';
```

Two more names moved:

- `CurrentPlatform.name` is `CurrentPlatform.operatingSystem`.
- `androidWebRTCVersion`, `iosWebRTCVersion` and the other WebRTC version constants moved from `stream_video` to `stream_video_flutter`.
