## Upcoming (major)

### ⚠️ Breaking

- [Android] WebRTC's classes moved from `org.webrtc` to `io.getstream.webrtc`; native code that uses them, such as a custom video filter or audio processor, has to update its imports.
- [iOS] CocoaPods is no longer supported; enable Flutter's Swift Package Manager.
- `StreamVideoEffectsManager` is removed; filters are `VideoFilter` values for `Call.setVideoFilter`: `BackgroundBlurFilter`, `VirtualBackgroundFilter`, `FullFrameBlurFilter` and `CustomVideoFilter`.
- The package no longer depends on `stream_video`.
- `BlurIntensity` is a class with `light`, `medium` and `heavy` presets instead of an enum.
- `StreamVideoFilters` methods are static: call `StreamVideoFilters.isSupported()` instead of `StreamVideoFilters().isSupported()`.

### ✅ Added

- Added `StreamVideoFilters.isSupported`, whether the device can run the filters.
- Added `NativeVideoFilter`, the base of filters that run a frame processor registered natively.
- [Web] `BackgroundBlurFilter`, `VirtualBackgroundFilter` and `FullFrameBlurFilter` run in the browser, from files this package ships instead of a CDN.
- Added `StreamVideoFilters.preload`, which downloads what the web filters need ahead of their first use.
- [Web] Added `CustomWebVideoFilter` in `package:stream_video_filters/web.dart`, a filter that processes the camera track in the browser.
- [macOS] `BackgroundBlurFilter`, `VirtualBackgroundFilter` and `FullFrameBlurFilter` run on macOS 12 and later.

### 🐞 Fixed

- Two filters on one camera, such as a virtual background and the moderation blur, both apply.
- Video filters on iOS follow the orientation of the app's window scene, including after it moves to another display.
- [iOS] Added the missing `FlutterFramework` dependency to the Swift package.
- [iOS] Below iOS 15, the built-in filters fail to apply instead of reporting success while sending the frames unprocessed.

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
