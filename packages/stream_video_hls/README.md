# Stream Video HLS

HLS playback for [Stream Video](https://getstream.io/video/) livestream viewers.

When a viewer joins a livestream with HLS playback enabled, the backend may send them to an HLS
stream instead of connecting them to an SFU over WebRTC. This package plays that stream.

## Setup

Add the package next to `stream_video_flutter`:

```yaml
dependencies:
  stream_video_flutter: ^2.0.0
  stream_video_hls: ^2.0.0
```

On Android the package needs `minSdk` 23 or higher.

On iOS, add the `audio` background mode to `Info.plist` to keep the livestream's audio playing
while the app is in the background:

```xml
<key>UIBackgroundModes</key>
<array>
  <string>audio</string>
</array>
```

Register the player when you create the client:

```dart
StreamVideo(
  apiKey,
  user: user,
  options: StreamVideoOptions(
    hlsPlayerFactory: StreamHlsPlayerFactory(),
  ),
);
```

## Usage

### With `LivestreamPlayer`

Pass `hls` to `LivestreamPlayer`. It joins with HLS playback enabled, and shows the HLS video when
the backend sends the viewer to HLS, or the WebRTC video otherwise:

```dart
LivestreamPlayer(
  call: call,
  hls: LivestreamHlsOptions(
    videoBuilder: (context, properties) => StreamHlsVideoRenderer(
      call: properties.call,
      videoFit: properties.videoFit,
    ),
  ),
);
```

### In a custom UI

Join with HLS playback enabled:

```dart
await call.join(enableHlsPlayback: true);
```

`call.state.value.playbackType` tells whether the viewer got WebRTC or HLS. On HLS, show the
stream with `StreamHlsVideoRenderer(call: call)`; the call has no participants to render.

Without this package, or without `hls` or `enableHlsPlayback`, the call always joins over WebRTC.
