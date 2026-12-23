## Upcoming (major)

### ⚠️ Breaking

- **Android WebRTC classes.** They moved from `org.webrtc` to `io.getstream.webrtc`; native code that uses them, such as a custom video filter or audio processor, has to update its imports.
- **Android artifact.** The plugin uses `io.getstream:stream-video-android-noise-cancellation:3.0.1` instead of `stream-video-android-noise-cancellation-libwebrtc`; remove any Gradle dependency or exclusion that names the old one.
- **Android Maven repository.** An app that declares its repositories in `settings.gradle`, for example with `FAIL_ON_PROJECT_REPOS` or through a mirror, has to add `maven { url "https://stream-io-repo.com" }` there; the Android WebRTC build is only published to that repository.
- **iOS build.** CocoaPods is no longer supported; enable Flutter's Swift Package Manager.
- **`NoiseCancellationAudioProcessor`.** It is a `final class`, so it cannot be subclassed or mocked. Its methods return plain values instead of a `Result` and throw on a native error, and `setEnabled(true)` throws `UnsupportedError` where noise cancellation is not supported. Passing it to `StreamVideoOptions(audioProcessor:)` is unchanged.

### 🔄 Changed

- The package no longer depends on `stream_video`, and requires `stream_webrtc_flutter` `^5.0.0`.

### ✅ Added

- [Web] Noise cancellation runs in the browser, with the Krisp or Stream engine the call type selects, loading `@stream-io/audio-filters-web` from jsDelivr and its models from unpkg.
- Added `WebNoiseCancellationOptions`, passed to `NoiseCancellationAudioProcessor` as `webOptions`, with the engine to run when the call type selects none and where to load the files from.

### 🐞 Fixed

- [iOS] Added the missing `FlutterFramework` dependency to the Swift package.

## 1.8.0

- Updated `stream_video` dependency to [`1.8.0`](https://pub.dev/packages/stream_video/changelog).

## 1.7.2

- Updated `stream_video` dependency to [`1.7.2`](https://pub.dev/packages/stream_video/changelog).

## 1.7.1

- Updated `stream_video` dependency to [`1.7.1`](https://pub.dev/packages/stream_video/changelog).

## 1.7.0

### 🔄 Changed

- [Android] Migrated the Android module to AGP's built-in Kotlin. The module no longer applies the Kotlin Gradle Plugin (KGP), whose application Android Gradle Plugin 9.0 removed — apps on AGP 9 failed to build because of it.
- Increased minimum Flutter version to 3.44.0, which is required for the built-in Kotlin migration: from 3.44 Flutter applies the Kotlin Gradle Plugin to plugin modules that no longer declare it, keeping AGP 8 builds working.
- [Android] Added the Stream Maven repository (`https://stream-io-repo.com`) to the Android build repositories.

## 1.6.0

- Updated `stream_video` dependency to [`1.6.0`](https://pub.dev/packages/stream_video/changelog).

## 1.5.0

- Updated `stream_video` dependency to [`1.5.0`](https://pub.dev/packages/stream_video/changelog).

## 1.4.3

- Updated `stream_video` dependency to [`1.4.3`](https://pub.dev/packages/stream_video/changelog).

## 1.4.2

- Increased minimum Flutter version to 3.38.1.

## 1.4.1

- Sync version with `stream_video_flutter` 1.4.1

## 1.4.0

- Sync version with `stream_video_flutter` 1.4.0

## 1.3.3

- Sync version with `stream_video_flutter` 1.3.3

## 1.3.2

- Sync version with `stream_video_flutter` 1.3.2

## 1.3.1

- Sync version with `stream_video_flutter` 1.3.1

## 1.3.0

- Sync version with `stream_video_flutter` 1.3.0

## 1.2.4

- Sync version with `stream_video_flutter` 1.2.4

## 1.2.3

- Sync version with `stream_video_flutter` 1.2.3

## 1.2.2

- Sync version with `stream_video_flutter` 1.2.2

## 1.2.1

- Sync version with `stream_video_flutter` 1.2.1

## 1.2.0

- Sync version with `stream_video_flutter` 1.2.0

## 1.1.0

- Sync version with `stream_video_flutter` 1.1.0

## 1.0.2

- Sync version with `stream_video_flutter` 1.0.2

## 1.0.1

- Sync version with `stream_video_flutter` 1.0.1

## 1.0.0

### 🍏 **Swift Package Manager (SPM)**

- Added Swift Package Manager (SPM) support for iOS.
  > [!IMPORTANT]  
  > Flutter's iOS SPM is experimental and disabled by default. You can enable it via `flutter config --enable-swift-package-manager`. Flutter will fall back to CocoaPods for plugins that don't support SPM. See the [Flutter SPM docs](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

## 0.11.2

- Sync version with `stream_video_flutter` 0.11.2

## 0.11.1

- Sync version with `stream_video_flutter` 0.11.1

## 0.11.0

🚧 Build breaking changes

> **Important:** This release includes breaking changes for Android development.
>
> **Android Requirements:**
>
> - Minimum compileSDK 36
> - Android Gradle Plugin >=8.12.1
> - Gradle wrapper >=8.13
> - Kotlin 2.2.0

- Updated minimum Flutter version to 3.32.0
- Updated minimum supported Dart SDK version to 3.8.0

## 0.10.4

- Sync version with `stream_video_flutter` 0.10.4

## 0.10.3

- Sync version with `stream_video_flutter` 0.10.3

## 0.10.2

- Sync version with `stream_video_flutter` 0.10.2

## 0.10.1

- Sync version with `stream_video_flutter` 0.10.1

## 0.10.0

- Sync version with `stream_video_flutter` 0.10.0

## 0.9.6

- Sync version with `stream_video_flutter` 0.9.6

## 0.9.5

- Sync version with `stream_video_flutter` 0.9.5

## 0.9.4

- Sync version with `stream_video_flutter` 0.9.4

## 0.9.3

- Sync version with `stream_video_flutter` 0.9.3

## 0.9.2

- Sync version with `stream_video_flutter` 0.9.2

## 0.9.1

- Sync version with `stream_video_flutter` 0.9.1

## 0.9.0

✅ Added

- Introducing noise cancellation support to enhance call audio quality. Implement this feature easily by following our [documentation](https://getstream.io/video/docs/flutter/guides/noise-cancellation/).
