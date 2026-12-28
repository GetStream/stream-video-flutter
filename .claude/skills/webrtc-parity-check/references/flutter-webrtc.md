# Upstream: flutter-webrtc/flutter-webrtc → `webrtc/stream_webrtc_flutter`

Label prefix for issues: `[flutter-webrtc parity]`. Link title:
`flutter-webrtc #<N>: <PR title>`.

## How our copy relates to upstream

`webrtc/stream_webrtc_flutter` was forked from upstream **v1.5.2**, through
`GetStream/webrtc-flutter` (the fork), and moved into this repo by
GetStream/stream-video-flutter#1494. It carries many Stream fixes, so its code
differs from upstream in places that have nothing to do with the PR at hand.
Compare behavior, not lines: find the code that owns the same responsibility
and decide whether it has the bug or lacks the improvement.

Which files come from upstream is recorded in the package:
`lib/src/third_party/flutter_webrtc/ATTRIBUTION.md` for the Dart code, and a
`THIRD_PARTY.md` in the package root and in `android/`, `ios/`, `macos/`,
`common/`, `windows/`, `linux/` and `elinux/`, each with a file list. A file
that is not on a list is Stream code, which can still have the same bug.

Things that differ on purpose:

- **Native WebRTC build.** On Android, iOS and macOS we use Stream's builds:
  `io.getstream:stream-video-webrtc-android-repackaged`
  (`android/build.gradle`) and `GetStream/stream-video-swift-webrtc`
  (`Package.swift` under `ios/` and `macos/`). There, an upstream libwebrtc
  version bump is **Not applicable** as such. If the bump carries a fix that
  matters (a security fix, a CA-root removal, a crash), the verdict is
  **Affected** and the proposed change is to check and, if needed, pick the
  fix into Stream's WebRTC build, not into this package. Windows and Linux
  download the same `webrtc-sdk` build as upstream, at the version in
  `third_party/libwebrtc_version.ini`, so a desktop bump does apply: compare
  the versions.
- **Package and namespace.** Dart package `stream_webrtc_flutter`, Android
  namespace `io.getstream.webrtc.flutter`. The Android build is repackaged:
  its classes are in `io.getstream.webrtc`, not `org.webrtc`, so ported Java
  or Kotlin needs its imports changed.
- **No CocoaPods.** iOS and macOS build with Swift Package Manager only, and
  there are no podspecs. An upstream podspec change is **Not applicable**
  unless it also needs a `Package.swift` change.
- **End-to-end encryption.** Upstream's frame cryptor plugin code is replaced
  by `EncryptionManager`: `FlutterRTCEncryptionManager` on Android and
  iOS/macOS, `native/encryption_manager_impl.dart` in Dart, and the types in
  `stream_webrtc_interface`. `frameCryptorFactory` throws, and the data packet
  cryptor has Dart code but no native implementation. Compare a frame cryptor
  fix with `EncryptionManager`; there is no desktop counterpart.
- **Multiple factories.** Ours supports more than one peer connection
  factory (`NativePeerConnectionFactory` on Android, iOS/macOS and in Dart).
  An upstream fix that assumes the single global factory may need to be
  applied per factory.
- **Threading.** Our iOS/macOS code runs peer-connection calls on a serial
  queue per peer connection and audio-session changes on a dedicated queue
  (see `CHANGELOG.md`). An upstream fix for a main-thread freeze or a race
  may already be covered by that, or may need adapting to it.

Our own `CHANGELOG.md` at the package root (the `[Unreleased]` section and
the latest releases) is the quickest way to see what we already fixed.

## Layout

Paths are relative to each package's root.

| Upstream | Ours |
|---|---|
| `lib/flutter_webrtc.dart` | `lib/stream_webrtc_flutter.dart` |
| `lib/src/` (`helper.dart`, `media_devices.dart`, `native/`, `web/`, …) | `lib/src/third_party/flutter_webrtc/`, same paths below it |
| `lib/src/native/android/audio_configuration.dart`, `lib/src/native/ios/audio_configuration.dart` | same paths there; the types they define are in `webrtc/stream_webrtc_interface/lib/src/third_party/flutter_webrtc/` |
| `lib/src/native/frame_cryptor_impl.dart` | `lib/src/third_party/flutter_webrtc/native/encryption_manager_impl.dart` |
| `android/src/main/java/com/cloudwebrtc/webrtc/` | `android/src/main/java/io/getstream/webrtc/flutter/`, same paths below it |
| `…/FlutterRTCFrameCryptor.java` in that folder | `FlutterRTCEncryptionManager.java` |
| `android/src/main/java/org/webrtc/` (`Camera1Helper`, `Camera2Helper`, `audio/`, `video/`) | `android/src/main/java/io/getstream/webrtc/`, same paths below it |
| `common/darwin/Classes/`, and `ios/` or `macos/` `flutter_webrtc/Sources/flutter_webrtc/`, which link to it | **two copies**: `ios/stream_webrtc_flutter/Sources/stream_webrtc_flutter/` and `macos/stream_webrtc_flutter/Sources/stream_webrtc_flutter/`, with headers in `include/stream_webrtc_flutter/` |
| `FlutterRTCFrameCryptor.m` there | `FlutterRTCEncryptionManager.m` |
| `macos/…/FlutterScreenCaptureKitCapturer.m` | `macos/…/FlutterSCStreamCapturer.m` |
| `common/cpp/` | same paths, except `flutter_utf8_sanitize` → `flutter_utf8.h` |
| `windows/`, `linux/`, `elinux/` | same paths, with `flutter_webrtc` → `stream_webrtc_flutter` in names |

The rest of our `lib/src/` (`native/` and `web/` next to `third_party/`) is
Stream's own code. Read it too: it can wrap or replace what the PR changes.

Upstream also adds files after the version we forked, so some have no
counterpart here, such as `RemoteTrackRegistry.java`,
`rtc_rtp_fec_protection.dart` and the desktop `loopback_capturer` files. A
missing file doesn't make a PR **Not applicable**: look for the code that owns
the behavior, and if there is none, we lack the improvement.

A darwin fix lands in both the `ios/` and the `macos/` copy, unless the file
exists on only one of them. Files in both are byte-identical. The one-platform
files are listed in `iosOnly` and `macosOnly` in `tool/darwin_parity.dart`,
which checks this. Say so in the proposed change.

## Skip

- Release PRs (`release: vX.Y.Z`), package version bumps, changelog-only,
  docs, `README`, `Documentation/`. A libwebrtc bump is not one of these: see
  "Native WebRTC build".
- CI and tooling: `.github/`, `format.sh`, `renovate.json`, lint config
- `example/` only: the demo app. Keep it if it shows a new API the SDK would
  use, e.g. a video processor hook.
- Tests-only, unless the test exposes a bug in shared behavior
- Desktop-only (`windows/`, `linux/`, `elinux/`, `common/cpp/`): keep them.
  The Flutter SDK supports desktop, so these are lower priority but not out of
  scope. Note the priority in the issue.

## Keep and look closely

- Peer connection, transceivers, senders/receivers, stats, data channels
- Audio session, audio routing, `AudioSwitchManager`, Bluetooth, speakerphone
- Camera capture, formats and rotation, screen capture (ReplayKit,
  ScreenCaptureKit, MediaProjection)
- Video rendering and texture lifetime, frame cryptors (E2EE)
- Crashes, leaks, threading and races in plugin code
- Plugin lifecycle: engine attach/detach, multiple engines

## Companion PRs

A new API often lands as one PR per repo: `webrtc-interface` adds the
abstract type, `dart-webrtc` the web implementation and `flutter-webrtc` the
native one. Treat them as one feature and file one issue for it, linking
every PR.
