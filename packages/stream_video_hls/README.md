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

Keep `stream_video_hls` on the same version as `stream_video_flutter`: a release of `stream_video`
may add members to the player interface that only the matching `stream_video_hls` implements.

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

Join with HLS playback enabled:

```dart
await call.join(enableHlsPlayback: true);
```

`call.state.value.playbackType` tells whether the viewer got WebRTC or HLS. On HLS, show the
stream with `StreamHlsVideoRenderer(call: call)`; the call has no participants to render.

Without this package, or without `enableHlsPlayback`, the call always joins over WebRTC.
