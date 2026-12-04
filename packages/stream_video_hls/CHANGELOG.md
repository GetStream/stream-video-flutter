## Upcoming (major)

### ✅ Added

- The `stream_video_hls` package: pass `StreamHlsPlayerFactory()` as `StreamVideoOptions.hlsPlayerFactory` and join with `enableHlsPlayback: true` to let the backend send livestream viewers to HLS, and show the stream with `StreamHlsVideoRenderer`.
- Android: HLS playback with ExoPlayer (Media3 1.9.2).
- iOS: HLS playback with AVPlayer.
- Web: HLS playback with hls.js 1.6.19, shipped with the package, or the browser's own HLS support.
- Picture in picture: on Android through the livestream UI's picture-in-picture window, on iOS with `StreamHlsVideoRenderer(enablePictureInPicture: true)`.
- macOS: HLS playback with AVPlayer, sharing the iOS player.
