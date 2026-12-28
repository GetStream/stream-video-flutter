# Upstream: flutter-webrtc/dart-webrtc → `webrtc/stream_dart_webrtc`

Label prefix for issues: `[dart-webrtc parity]`. Link title:
`dart-webrtc #<N>: <PR title>`.

## How our copy relates to upstream

`webrtc/stream_dart_webrtc` was forked from upstream **v1.8.2** (commit
`978c41d`) by GetStream/stream-video-flutter#1495. Any upstream PR merged
after that tag is missing unless someone ported it, so check our code rather
than assuming. Its `CHANGELOG.md` shows what changed since, and
`THIRD_PARTY.md` and `lib/src/third_party/dart_webrtc/ATTRIBUTION.md` say
which files come from upstream.

The SDK builds against this in-repo copy, published as `stream_dart_webrtc`,
not against `dart_webrtc` from pub.dev, so the change goes into the in-repo
copy.

This package is the **web** implementation behind `stream_webrtc_flutter` on
Flutter web, built on `package:web` and JS interop. A fix here matters to
Flutter web only.

## Layout

| Upstream | Ours |
|---|---|
| `lib/dart_webrtc.dart` | `lib/stream_dart_webrtc.dart` |
| `lib/src/` (`rtc_peerconnection_impl.dart`, `media_devices.dart`, `rtc_video_element.dart`, …) | `lib/src/third_party/dart_webrtc/`, same paths below it |
| `lib/src/e2ee.worker/` | `lib/src/third_party/dart_webrtc/e2ee.worker/`; see below |
| `web/` (browser test pages and a demo, not shipped code) | same path |

The rest of our `lib/src/` is Stream's own code: `browser_webrtc_engine.dart`,
`web_audio_renderer.dart`, `audio_playback_watchdog.dart`,
`speech_activity_detector.dart`, `e2ee/` and others. Read it too: it can wrap
or replace what the PR changes.

**E2EE exists twice.** `EncryptionManager` on web uses
`lib/src/e2ee/browser_encryption_manager.dart` with a worker built from the
`@stream-io/video-client` npm package (`tool/e2ee_worker/`), not upstream's
worker. Upstream's `frame_cryptor_impl.dart` and `e2ee.worker/` are still here
behind `frameCryptorFactory`. Check both, and say which one a fix is for: a
bug in the npm worker is fixed in that package, not here.

## Skip

- Release PRs, version bumps, changelog-only, `README`
- CI, `renovate.json`, lint config
- `web/` and `example/` only: demo and browser test pages
- Tests-only, unless the test exposes a bug

## Keep and look closely

- Browser compatibility fixes (Safari, Firefox), `getUserMedia` and
  `getDisplayMedia` constraints, device enumeration
- Peer connection, transceivers, stats, `setParameters` and simulcast
- Video element lifetime and rendering, audio output selection
- E2EE / frame cryptor and its worker
- JS interop migrations (`dart:html` → `package:web`), wasm compatibility

Companion PRs in `flutter-webrtc` and `webrtc-interface` are one feature: see
the companion rule in `references/flutter-webrtc.md`.
