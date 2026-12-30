# iOS source: GetStream/stream-video-swift

Label prefix for issues: `[iOS parity]`. Link title: `iOS #<N>: <PR title>`.

## Layout

- `Sources/StreamVideo/`: the LLC. Key areas: `Call.swift`, `CallState.swift`,
  `CallStateMachine/`, `WebRTC/v2/` (`WebRTCCoordinator` and its state-machine
  stages, SFU adapter, peer connections, `WebRTCStateAdapter`), `WebSockets/`,
  `CallKit/`, `CallSettings/`, `Controllers/`, `OpenApi/generated/`, and
  `Utils/` (`AudioSession/`, `Sorting/`, `ClientEventReporting/`,
  `RingingCallRecoveryAdapter/`, `ParticipantAutoLeavePolicy/`, `Proximity/`, …)
- `Sources/StreamVideoSwiftUI/`, `Sources/StreamVideoUIKit/`: UI
- The repo's `AGENTS.md` has more guidance.

Swift's state-machine stages (`CallStateMachine/`, `WebRTCCoordinator+<Stage>`)
have no class-for-class match in Flutter. Compare their transitions with
Flutter's call connection and session code (`Call`, `CallSession`, and on `v2`
the call connection coordinator), not class names.

## Skip when every changed file is iOS-only

- SwiftUI / UIKit UI: `Sources/StreamVideoSwiftUI/`, `Sources/StreamVideoUIKit/`,
  unless the change is UI *behavior* the Flutter UI also has (incoming/outgoing
  call flow, call-control logic, layout rules, PiP behavior). Pure styling,
  `ViewFactory` API shape and SwiftUI plumbing are skipped.
- Build and tooling: `Package.swift`, `Package.resolved`, `*.xcodeproj`,
  `*.podspec`, `fastlane/`, `Gemfile*`, `Scripts/`, `Dangerfile`, `lefthook.yml`,
  `.github/`, `linkmaps/`, `sonar-project.properties`, SwiftLint/SwiftFormat config
- Version bumps, release PRs (each change in a release has its own PR),
  changelog-only, docs-only, `README`, `DocumentationTests/`
- Demo and sample apps: `DemoApp/`, `DemoAppUIKit/`, `SwiftUIDemoAppUITests/`
- Tests-only changes (`StreamVideoTests/`, `StreamVideoSwiftUITests/`,
  `StreamVideoUIKitTests/`, `TestTools/`), unless the test exposes a bug in
  shared behavior
- Swift-only plumbing: `DependencyInjection/`, Combine/actor/concurrency
  refactors, `@Published` wiring, OpenAPI regeneration with no behavior change

## iOS-native features: keep and look closely

Flutter implements these in native iOS code too. This is where real matches
most often turn up:

- CallKit, VoIP push, PushKit, ringing recovery →
  `packages/stream_video_push_notification/ios/` and its Dart side
- AVAudioSession policy, category/mode, routing, interruptions, proximity, the
  audio device module → the fork's `ios/stream_webrtc_flutter/Sources/` plus
  Dart audio handling in `stream_video`
- Broadcast-extension screen sharing → `packages/stream_video_screen_sharing/ios/`
- Picture-in-picture → `packages/stream_video_flutter/ios/` and its Dart side
- Thermal state, low-power mode, app background/foreground handling
