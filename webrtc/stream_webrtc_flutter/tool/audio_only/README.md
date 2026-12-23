# stream_webrtc_flutter_audio_only

The audio-only build of [`stream_webrtc_flutter`](../stream_webrtc_flutter), for
voice-only apps on Android and iOS. It links Stream's audio-only WebRTC
binaries, about a third of the size of the full ones: Opus only, with no video,
screen share, data channels or end-to-end encryption.

**Don't edit this package.** It is generated from `stream_webrtc_flutter`:

```bash
cd webrtc/stream_webrtc_flutter && dart tool/audio_only_package.dart
```

It registers itself as `WebRtcEngine.instance` before the app's `main`, unless
an engine is registered already. A member that needs video or encryption throws
an `UnsupportedError`.

An app has either this package or `stream_webrtc_flutter`, never both: they hold
the same native classes. An app that uses `stream_video_flutter` has the full
one already, which does everything this one does.
