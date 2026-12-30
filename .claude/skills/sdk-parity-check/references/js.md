# JS source: GetStream/stream-video-js

Label prefix for issues: `[JS parity]`, `[Web parity]` when the Flutter change
is web-only, or `[RN parity]` when it comes from a React Native PR. Link title:
`JS #<N>: <PR title>`.

This repo feeds three kinds of Flutter changes, so triage asks which one a PR
is:

1. **Shared logic.** `packages/client` is the reference implementation of the
   coordinator and SFU protocol, and usually leads the other SDKs. Compare it
   with Flutter's LLC, on all platforms.
2. **Web.** Browser behavior (autoplay, `setSinkId`, Safari/WebKit quirks,
   device enumeration, `getUserMedia`/`getDisplayMedia`, tab visibility, Web
   Audio) maps to **Flutter web**. These are often the most valuable matches,
   because no other SDK covers web.
3. **React Native.** Cross-platform concerns shared with Flutter: native call
   UI, push, background handling, platform channels to native WebRTC.

## Layout

Nx monorepo, `packages/`:

- `client/src/`: the LLC. `Call.ts`, `StreamVideoClient.ts`,
  `StreamSfuClient.ts`, `coordinator/`, `rtc/` (publisher, subscriber,
  negotiation), `devices/` (camera, mic, speaker, screen share), `events/`,
  `store/`, `ringing/`, `permissions/`, `sorting/`, `stats/`, `reporting/`,
  `timers/`, `helpers/`, `gen/` (generated API)
- `react-sdk/`, `react-bindings/`, `styling/`: React UI and hooks
- `react-native-sdk/`: RN SDK (push, CallKit/Telecom glue, background, PiP,
  screen share, audio routing)
- `react-native-callingx/`: RN native call UI (CallKit / Telecom)
- `audio-filters-web/`, `video-filters-web/`: web noise cancellation and video
  filters
- `noise-cancellation-react-native/`, `video-filters-react-native/`: RN filters
- `sample-apps/`, `codemod/`, `typescript-config/`: tooling and demos
- The repo's `AGENTS.md` has more guidance.

Many PRs are labelled by scope in the title: `fix(client)`, `fix(react-native)`,
`fix(styling)`. Use the scope as a first hint, then confirm from the file list.

## Where each kind lands in Flutter

| JS area | Flutter counterpart |
|---|---|
| `client/src/` (shared) | `packages/stream_video/lib/src/` |
| `client/src/` browser-only paths, `devices/` on web, `rtc/` Safari workarounds | Flutter web: `stream_video` code behind `CurrentPlatform.isWeb` / `kIsWeb` or `dart.library.js_interop` conditional imports (e.g. `webrtc/default_webrtc_engine_web.dart`, `webrtc/media/`, `webrtc/rtc_manager.dart`); the browser engine, audio playback and capabilities in `webrtc/stream_dart_webrtc/lib/src/`, with the `dart_webrtc` code it builds on in its `third_party/dart_webrtc/`; and the plugin's web side in `webrtc/stream_webrtc_flutter/lib/src/web/` |
| `audio-filters-web/`, `video-filters-web/` | `packages/stream_video_noise_cancellation/`, `packages/stream_video_filters/lib/src/web/` |
| `react-native-sdk/` push, ringing, `react-native-callingx/` | `packages/stream_video_push_notification/` (Dart + `android/` + `ios/`) |
| `react-native-sdk/` background, foreground service, keep-alive | `packages/stream_video_flutter/` background service, `stream_video_flutter_background.dart` |
| `react-native-sdk/` PiP, screen share | `packages/stream_video_flutter/` PiP, `packages/stream_video_screen_sharing/` |
| `react-native-sdk/` audio routing, `react-native-webrtc` usage | the fork (`android/`, `ios/`) and Dart audio handling in `stream_video` |
| `noise-cancellation-react-native/`, `video-filters-react-native/` | `packages/stream_video_noise_cancellation/`, `packages/stream_video_filters/` |
| `react-sdk/`, `react-bindings/`, `styling/` | `packages/stream_video_flutter/lib/src/` only for UI *behavior*, never for styling |

## Skip when every changed file is JS-only

- React UI styling, CSS, theming, `styling/`; React components and hooks with
  no behavioral counterpart (`react-bindings/` plumbing)
- Sample apps and dogfood: `sample-apps/` (`react-dogfood`, RN dogfood), demos
- Build and tooling: `package.json`, `yarn.lock`, `nx.json`, `.yarn/`,
  `.github/`, `scripts/`, `typescript-config/`, `codemod/`, eslint/prettier,
  dependabot bumps
- Docs and templates: `ai-docs/`, `*.md`, `.github/pull_request_template.md`
- Release PRs and **backport PRs** ("chore: backport #A, #B to v1"): analyse the
  original PRs instead, if they fall in the window
- RN architecture migrations (New Architecture, TurboModules, codegen) and other
  RN/React toolchain work with no runtime behavior change
- Tests-only changes, unless the test exposes a bug in shared behavior
- TypeScript-only typing changes, and removals of deprecated JS APIs that have no
  Flutter counterpart

## Judging web PRs

- Flutter web runs on the same browsers, so a JS browser fix usually applies
  when Flutter web takes the same path. Check whether Flutter's code reaches
  that browser API, directly or through the fork's web implementation.
- Note the browsers involved (Safari/WebKit, Firefox, Chromium), and say in
  the issue which ones Flutter web is affected on.
- A web PR that changes shared `client` logic may also matter on mobile. Check
  both.
