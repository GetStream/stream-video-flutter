## Upcoming (major)

### ⚠️ Breaking

- **Effects manager.** `StreamVideoEffectsManager` is removed. A filter is a `VideoFilter` passed to `Call.setVideoFilter`: `BackgroundBlurFilter`, `VirtualBackgroundFilter`, `FullFrameBlurFilter` or `CustomVideoFilter`, and `null` to clear. A call takes one app filter at a time, and `setVideoFilter` returns a `Result`.
- **`StreamVideoFilters` and `BlurIntensity`.** Check support with the static `StreamVideoFilters.isSupported()`; the instance methods `StreamVideoFilters` had in 1.8.0 are removed. `BlurIntensity` is a class with `light`, `medium` and `heavy` presets, not an enum: `name` is now `effectName` and there is no `index`.
- **iOS below 15.** The built-in filters fail to apply instead of reporting success and sending unprocessed frames; gate the UI on `StreamVideoFilters.isSupported()`.
- **Android.** WebRTC's classes moved from `org.webrtc` to `io.getstream.webrtc`; update the imports of native code such as a custom frame processor. An app that declares its Maven repositories in `settings.gradle` has to add `maven { url "https://stream-io-repo.com" }` there.
- **iOS build.** CocoaPods is no longer supported; enable Flutter's Swift Package Manager.

### ✅ Added

- [Web] The built-in filters run in the browser, and `CustomWebVideoFilter` in `package:stream_video_filters/web.dart` processes the camera track there. A web build gains about 10 MB of assets; serve them from elsewhere with `StreamVideoFilters.webOptions`, and fetch them early with `StreamVideoFilters.preload`.
- [macOS] The built-in filters run on macOS 12 and later. `NativeVideoFilter` is the base of filters that run a frame processor registered natively.

### 🔄 Changed

- The package no longer depends on `stream_video` and requires `stream_webrtc_flutter` `^5.0.0`. Its iOS sources moved from `ios/` to `darwin/`, shared with macOS.

### 🐞 Fixed

- Two filters on one camera, such as a virtual background and the moderation blur, both apply.
- [iOS] Video filters follow the orientation of the app's window scene, and the Swift package declares its missing `FlutterFramework` dependency.

## 1.8.0

### ✅ Added

- `StreamVideoEffectsManager.unregisterAllFilters()` to release native effect processors.

### 🔄 Changed

- Improved the edge quality and performance of background filters.

### 🐞 Fixed

- Fixed stability issues in background blur and virtual background filters on Android and iOS.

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

- Fixed unnecessary video filter reapplication when camera track is disabled.

## 1.1.0

- Sync version with `stream_video_flutter` 1.1.0

## 1.0.2

- Sync version with `stream_video_flutter` 1.0.2

## 1.0.1

- Sync version with `stream_video_flutter` 1.0.1

## 1.0.0

✅ Added

- Extracted video filters from `stream_video_flutter` package. To apply filters follow the [documentation](https://getstream.io/video/docs/flutter/guides/noise-cancellation/).

✨ Improvements

- [Android] Enhanced video filter performance to deliver smoother frame rates during application.
