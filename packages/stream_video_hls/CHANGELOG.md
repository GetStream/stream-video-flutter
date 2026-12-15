## Upcoming (major)

### ✅ Added

- The `stream_video_hls` package: pass `StreamHlsPlayerFactory()` as `StreamVideoOptions.hlsPlayerFactory` and join with `enableHlsPlayback: true` to let the backend send livestream viewers to HLS, and show the stream with `StreamHlsVideoRenderer`.
- Android: HLS playback with ExoPlayer (Media3 1.9.2). Needs Android 6.0 (API 23) or later.
- iOS: HLS playback with AVPlayer.
- `StreamHlsVideoRenderer.builder`, to pass as `LivestreamPlayer`'s HLS video builder.
- Web: HLS playback with hls.js 1.6.19, shipped with the package, or the browser's own HLS support. `StreamHlsPlayerFactory.preload()` downloads hls.js ahead of playback.
- Picture in picture: on Android through the livestream UI's picture-in-picture window, on iOS with `StreamHlsVideoRenderer(enablePictureInPicture: true)`.
- macOS: HLS playback with AVPlayer. Needs macOS 10.15 or later.
