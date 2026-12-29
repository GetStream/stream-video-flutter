# stream_video_hls example

Joins a livestream as a viewer with HLS playback enabled, and shows the HLS stream when the
backend sends the viewer there. Set your API key, user token and call id in `lib/main.dart`.

`integration_test/hls_player_test.dart` plays a public HLS stream through the native player on a
device or emulator:

```bash
flutter test integration_test
```
