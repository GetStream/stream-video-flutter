# Stream Video HLS

HLS playback for [Stream Video](https://getstream.io/video/) livestream viewers.

When a viewer joins a livestream with HLS playback enabled, the backend may send them to an HLS
stream instead of connecting them to an SFU over WebRTC. This package plays that stream.

## Supported platforms

| Platform | Player | Minimum |
| -- | -- | -- |
| Android | ExoPlayer (Media3) | API 23 (Android 6.0) |
| iOS | AVPlayer | iOS 14 |
| macOS | AVPlayer | macOS 10.15 |
| Web | hls.js, or the browser's own HLS support | Media Source Extensions or native HLS |

On Windows and Linux, and in a browser that can play neither, the call joins over WebRTC.

## Setup

Add the package next to `stream_video_flutter`:

```yaml
dependencies:
  stream_video_flutter: ^2.0.0
  stream_video_hls: ^2.0.0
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

### Android

Set `minSdk` to 23 or higher.

### iOS

Add the `audio` background mode to `Info.plist` to keep the livestream's audio playing while the
app is in the background:

```xml
<key>UIBackgroundModes</key>
<array>
  <string>audio</string>
</array>
```

### macOS

A sandboxed app needs the `com.apple.security.network.client` entitlement, in both
`DebugProfile.entitlements` and `Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

### Web

The package ships hls.js as a web asset and loads it when the first HLS stream starts. Call
`StreamHlsPlayerFactory.preload()` early, such as when the app opens a livestream screen, to load
it ahead of playback.

Browsers may block a stream from playing until the user interacts with the page. `LivestreamPlayer`
then shows a "Tap to play" button; a custom UI is described below.

## Usage

### With `LivestreamPlayer`

Pass `hls` to `LivestreamPlayer`. It joins with HLS playback enabled, and shows the HLS video when
the backend sends the viewer to HLS, or the WebRTC video otherwise:

```dart
LivestreamPlayer(
  call: call,
  hls: const LivestreamHlsOptions(
    videoBuilder: StreamHlsVideoRenderer.builder,
  ),
);
```

On HLS, tapping the video pauses it, and tapping again resumes at the live edge.

### In a custom UI

Join with HLS playback enabled:

```dart
await call.join(enableHlsPlayback: true);
```

`CallState.playbackType` tells whether the viewer got WebRTC or HLS. On HLS the call has no
participants to render; show the stream with `StreamHlsVideoRenderer(call: call)`. The player starts
when a renderer first shows it.

While on HLS, `CallState` also reports:

- `hlsPlaybackState`: loading, playing, buffering, seeking, paused or ended; null before the player
  starts and after it failed.
- `hlsPlaybackError`: why playback stopped, with a `reason` (network, source, decoder or other) and
  a `code`. The call stays joined; leaving is up to the app.

`call.setHlsPlaybackPaused(true)` pauses the stream, and `call.setHlsPlaybackPaused(false)` resumes
it at the live edge.

On the web, show a tap target while `isWebAudioPlaybackBlocked` is true, and resume playback from
its tap:

```dart
onPressed: () => PlatformAudioController.instance.resumeWebAudioPlayback(),
```

Without this package, or without `hls` or `enableHlsPlayback`, the call always joins over WebRTC.

## Picture in picture

Turn it on with the `LivestreamPlayer`'s picture-in-picture configuration:

```dart
LivestreamPlayer(
  call: call,
  hls: const LivestreamHlsOptions(
    videoBuilder: StreamHlsVideoRenderer.builder,
  ),
  pictureInPictureConfiguration: const PictureInPictureConfiguration(
    enablePictureInPicture: true,
  ),
);
```

- **Android:** the livestream UI shows the HLS video in its picture-in-picture window. The activity
  needs `android:supportsPictureInPicture="true"`, as for WebRTC calls.
- **iOS:** the video moves to a system picture-in-picture window when the app goes to the
  background. It needs the `audio` background mode. In a custom UI, pass
  `enablePictureInPicture: true` to `StreamHlsVideoRenderer`.
- **Web:** the browser can open the video in a picture-in-picture window when the user switches
  tabs, unless `WebPictureInPictureConfiguration.enableAutomaticPictureInPicture` is false. In a
  custom UI, pass `enablePictureInPicture: true` to `StreamHlsVideoRenderer`.
- macOS has no picture in picture for HLS.
