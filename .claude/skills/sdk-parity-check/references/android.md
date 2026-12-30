# Android source: GetStream/stream-video-android

Label prefix for issues: `[Android parity]`. Link title: `Android #<N>: <PR title>`.

## Layout

Gradle multi-module. Most relevant:

- `stream-video-android-core/src/main/kotlin/io/getstream/video/android/core/`:
  the LLC. Key files and folders: `Call.kt`, `CallState.kt`, `ClientState.kt`,
  `MediaManager.kt`, `ParticipantState.kt`, `call/` (`RtcSession`, components such
  as `CallReconnector`, `CallStatsReporter`), `audio/`, `camera/`, `events/`,
  `notifications/` (Telecom is in `notifications/internal/telecom/`), `ringing/`, `permission/`, `closedcaptions/`, `moderations/`,
  `filter/`, `lifecycle/`
- `stream-video-android-ui-compose/`, `stream-video-android-ui-xml/`,
  `stream-video-android-ui-core/`: UI
- The repo's `AGENTS.md` has more guidance.

## Skip when every changed file is Android-only

- Jetpack Compose / XML UI: `stream-video-android-ui-compose/`,
  `stream-video-android-ui-xml/`, `stream-video-android-ui-core/`, unless the change
  is UI *behavior* the Flutter UI also has (call-control logic, layout rules)
- Build and tooling: `*.gradle*`, `gradle/`, `libs.versions.toml`, `buildSrc/`,
  `.github/`, `scripts/`, lint/detekt/spotless config, `*.api` dumps on their own
- Version bumps, release PRs, changelog-only, docs-only, `README`
- Demo and sample apps: `demo-app/`, `tutorials/`, `dogfooding/`
- Tests-only changes, unless the test exposes a bug in shared behavior
- Branch syncs (e.g. "merge develop into develop-v2"): the code arrives through
  its own PRs
- Android platform APIs with no Flutter counterpart, e.g. Android-only manifest
  permissions

## Android-native features: keep and look closely

Flutter implements these in native Android code too:

- Jetpack Telecom / ConnectionService, ringing notifications, FCM payloads →
  `packages/stream_video_push_notification/android/` and its Dart side
- Audio routing, AudioSwitch, audio focus → the flutter-webrtc fork's `android/`
  (`audio/AudioSwitchManager.java` and similar) plus Dart audio handling in
  `stream_video`
- Camera capture, screen-share foreground service → the fork's `android/` and
  `packages/stream_video_flutter/android/`
- Picture-in-picture → `packages/stream_video_flutter/android/`
