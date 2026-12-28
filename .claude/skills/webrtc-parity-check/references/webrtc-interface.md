# Upstream: flutter-webrtc/webrtc-interface → `webrtc/stream_webrtc_interface`

Label prefix for issues: `[webrtc-interface parity]`. Link title:
`webrtc-interface #<N>: <PR title>`.

## How our copy relates to upstream

`webrtc/stream_webrtc_interface` was forked from upstream **v1.5.1** (commit
`3ab237b`) by GetStream/stream-video-flutter#1496. Any upstream PR merged
after that tag is missing unless someone ported it. Its `CHANGELOG.md` shows
what changed since, and `THIRD_PARTY.md` and the `ATTRIBUTION.md` files under
`lib/src/third_party/` say which files come from upstream.

The SDK builds against this in-repo copy, published as
`stream_webrtc_interface`, not against `webrtc_interface` from pub.dev.

Upstream's part is the abstract API (`RTCPeerConnection`, `MediaStreamTrack`,
`RTCRtpSender`, enums, parameter classes) that `stream_webrtc_flutter`
implements natively and `stream_dart_webrtc` implements for web. We added much
more: `WebRtcEngine` and its parts (audio, camera, peer connection factory),
`WebRtcCapabilities`, platform events, audio renderers, stream filters, and
the encryption and audio configuration types.

A change to the abstract API is never complete on its own: it needs
implementations in both of those packages too. Say so in the proposed change.

## Layout

| Upstream | Ours |
|---|---|
| `lib/webrtc_interface.dart` | `lib/stream_webrtc_interface.dart` |
| `lib/src/` (one file per type: `rtc_peerconnection.dart`, `rtc_rtp_parameters.dart`, `enums.dart`, …) | `lib/src/third_party/webrtc_interface/`, same file names |

- `lib/src/third_party/flutter_webrtc/` comes from **flutter-webrtc**, not
  from webrtc-interface: the Android and Apple audio configuration types and
  the `EncryptionManager` types.
- The rest of `lib/src/` is Stream's own code.
- A new upstream file, such as `rtc_ice_candidate_pair.dart`, has no
  counterpart here until it is ported.

## Skip

- Release PRs, version bumps, changelog-only, `README`
- CI, `renovate.json`, lint config

## Keep and look closely

- New or changed abstract members, parameters and enum values
- Fixes to parameter (de)serialization (`toMap` / `fromMap`), which both
  implementations depend on

Companion PRs in `flutter-webrtc` and `dart-webrtc` are one feature: see the
companion rule in `references/flutter-webrtc.md`.
