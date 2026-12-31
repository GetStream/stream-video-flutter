# Requirements and build

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

| Platform or tool | Minimum in 2.0                                                                  |
| ---------------- | ------------------------------------------------------------------------------- |
| Flutter          | 3.44.0                                                                          |
| Dart             | 3.12.0                                                                          |
| iOS              | 14.0, with Swift Package Manager                                                |
| macOS            | 11.0, with Swift Package Manager                                                |
| Android          | `minSdk` 21, or 23 with `stream_video_push_notification` or `stream_video_hls` |

### Update dependencies

```yaml
dependencies:
  stream_video_flutter: ^2.0.0-alpha
  stream_video_push_notification: ^2.0.0-alpha
```

The other `stream_video_*` packages share the same version. Then check the following:

- **`stream_video` on its own.** `stream_video` is now a pure Dart package, without the Flutter plugins it needs to run in an app. Depend on `stream_video_flutter`, which exports everything in `stream_video`. Keep `stream_video` in your `pubspec.yaml` only if your code imports `package:stream_video/stream_video.dart`.
- **Packages you used through the SDK.** `stream_video_push_notification` no longer depends on `firebase_core`, `firebase_messaging` and `stream_video_flutter`, and `stream_video` no longer depends on `battery_plus`, `connectivity_plus`, `device_info_plus`, `package_info_plus` or `thermal`. Add the ones your own code imports to your `pubspec.yaml`.
- **`stream_video` through an add-on.** `stream_video_filters` and `stream_video_noise_cancellation` no longer depend on `stream_video`. An app that got the SDK only through one of them has to add `stream_video_flutter`.
- **`permission_handler`.** `stream_video_flutter` now depends on `permission_handler: ^12.0.1`. An app that pins an older major version does not resolve: tell the user, and ask before raising it.
- **`dio`.** `stream_video` now depends on `dio: ^5.10.0`. An app that pins an older version does not resolve: tell the user, and ask before raising it.
- **WebRTC packages.** If your `pubspec.yaml` names them: `stream_webrtc_flutter` is now `^5.0.0`, `dart_webrtc` is replaced by `stream_dart_webrtc` and `webrtc_interface` by `stream_webrtc_interface`. See Using the WebRTC plugin directly.
- **`stream_video_screen_sharing`** has no Dart API any more. Remove any Dart import of it. The package still provides the handler for the iOS broadcast extension.
- **Stream Chat.** The SDK now depends on `stream_core` and `stream_core_flutter`, which Stream Chat uses too. Use a `stream_chat_flutter` version that resolves with them, and see Name clashes.

### iOS and macOS: Swift Package Manager only

The iOS and macOS plugins are distributed as Swift packages. CocoaPods is not supported.

- Flutter 3.44 enables Swift Package Manager by default. If you turned it off, run `flutter config --enable-swift-package-manager` (it applies to every project on the machine) and rebuild, so that Flutter adds the packages to your Xcode project.
- A `Podfile` can stay for other plugins. Remove `pod 'stream_video_screen_sharing'` and any WebRTC `post_install` workaround from it. Keep Flutter's own `post_install` block, which only calls `flutter_additional_ios_build_settings`.
- A broadcast extension for screen sharing has to link the `stream-video-screen-sharing` library from the plugin's Swift package instead of the pod. See [Screen sharing](https://getstream.io/video/docs/flutter/v2/guides/screensharing/).
- Native code that imported a private header of the WebRTC plugin through CocoaPods can only import its public headers now.

### Android, Windows and Linux

- Raise `minSdk` to 23 if you use `stream_video_push_notification` and your app sets a lower value.
- If `android/settings.gradle` declares the repositories itself, for example with `PREFER_SETTINGS`, `FAIL_ON_PROJECT_REPOS` or a Maven mirror, add Stream's repository and JitPack there. The Android WebRTC build is published only to Stream's repository, and the WebRTC plugin takes one dependency from JitPack. Otherwise the plugins add both for you.

  ```groovy
  dependencyResolutionManagement {
      repositories {
          google()
          mavenCentral()
          maven { url = uri("https://stream-io-repo.com") }
          maven { url = uri("https://jitpack.io") }
      }
  }
  ```

- The WebRTC classes moved from `org.webrtc` to `io.getstream.webrtc`. In your own Kotlin or Java code, such as a custom video filter or audio processor, replace `import org.webrtc.` with `import io.getstream.webrtc.`, and update ProGuard rules that name `org.webrtc`. The plugin's own package, `io.getstream.webrtc.flutter`, did not move.
- Remove any explicit Gradle dependency on `io.getstream:stream-video-webrtc-android` or `io.getstream:stream-video-android-noise-cancellation-libwebrtc`. The plugins now use `stream-video-webrtc-android-repackaged` and `stream-video-android-noise-cancellation`.

On Windows and Linux, the WebRTC library is downloaded from `github.com/webrtc-sdk/webrtc-build` instead of `github.com/webrtc-sdk/libwebrtc`. Allow the new host if your CI restricts downloads.
