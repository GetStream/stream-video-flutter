# HLS playback for livestream viewers (FLU-1266)

Branch base: `v2`. Linear: [FLU-1266](https://linear.app/stream/issue/FLU-1266/add-hls-fallback-support-for-flutter-livestreaming).

A viewer who opts in can get an HLS playlist from the coordinator join instead of SFU credentials.
The backend picks the route at join (`hls_percentage`, becoming a min/max range). There is no
mid-call switch between WebRTC and HLS.

Platforms: Android and iOS in v1, web in v1 if it stays on schedule, macOS as a stretch.
Windows and Linux never declare the capability, so they always get WebRTC.

## Where the other SDKs are (2026-12-03)

| | Android | iOS | JS / React |
| -- | -- | -- | -- |
| State | All merged on `develop` (#1908, #1909, #1917, #1925, #1930–#1944, #1950, #1954). No open HLS PRs. | Six open PRs, stacked on #1422: #1408 → #1409 → #1445 → #1448 → #1463 → #1465. All approved except #1465. | #2656 (v2 line) and #2657 (v1) merged 2026-12-02. #2635 (backstage, WebRTC only) open. |
| Release | None yet (latest v1.38.0) | None yet (1.57.0); release planned for 2026-12-04 | None yet (client 1.67.2) |
| Docs | getstream.io#1279 (draft) | getstream.io#1271 | getstream.io#1276 |
| Opt-in | `Call.join(enableHlsPlayback)` + a registered `ExoHlsPlayerFactory` | `Call.join(enableHLSPlayback:)` | `call.join({ enableHlsPlayback })`; never on React Native |
| Player | Separate `stream-video-android-hls` artifact, Media3 1.6.1 (~0.4–0.5 MB), `SurfaceView` | `HLSPlayer` (an `AVPlayer` subclass) in core, `AVPlayerLayer` | hls.js (lazy `import`, also on Safari via MMS), native `<video>` only as fallback |
| PiP | None | `ContentSource(playerLayer:)` (#1463) | None |

What all three agree on, and what we copy:

- **Join.** Only the first join sends `playback_capabilities: ["hls"]`; rejoin and migrate never do.
  `prefer` is never sent. `unified_session_id` goes into the coordinator join.
- **Grant validation.** A grant the join did not ask for, an unknown type, or a playlist URL that is
  not https fails the join, without retries (JS: `UnsupportedPlaybackError`).
- **On a grant.** No SFU, no peer connections, no local media, no RTC stats. The call goes to joined
  and connected. Reconnect returns early; the player's own retries cover network loss.
- **State.** `playbackType` (`webRtc` / `hls(playlistUrl)`, URL kept out of `toString`),
  `hlsPlaybackState` (loading, playing, buffering, seeking, paused, ended),
  `hlsPlaybackError` (`reason`: network, source, decoder, other, plus a string `code`).
  The error clears when playback reaches playing again.
- **Failure.** Loads retry with a 1–5 s backoff; a 4xx other than 408/429 is terminal; no first frame
  after 60 s gives `load_timeout`. The SDK does not leave the call; the app decides.
- **Ending.** Leave when `session.ended_at` is set. When the live goes back to backstage, leave if the
  user lacks `join-backstage`. `call.hls_broadcasting_started` (or a running egress) with a new URL
  restarts the player and its stats session.
- **Live edge.** On resume after a stall, pause or background, jump to the live edge when behind by
  more than the playlist hold-back (6 s fallback). Resume after a user pause seeks to live.
- **Telemetry.** `POST /video/call/{type}/{id}/hls_stats` with `stats_token` (from `playback`),
  `unified_session_id` and a per-player `user_session_id`. Gated on `enable_hls_stats` and a token.
  Interval `reporting_hls_interval_ms` → `reporting_interval_ms` → 10 s. `started` at player start
  (before the first frame), `stats` after the first frame, `ended` with `end_reason` `left` or `error`.
  Events: `first_frame`, `stall_start`, `stall_end {duration_ms}`, `error {code}`, `stream_ended`.
  `started` and `ended` retry at 1, 2, 4 s on network/408/429/5xx; 403 stops reporting. 100 events per
  report, 1000 buffered, kept until a 2xx.
- **Metrics.** Stall = playing → buffering. `bitrate_kbps` = measured average of what was played
  (iOS access log `averageVideoBitrate` weighted by `durationWatched`; Android and web: loaded bytes ÷
  media duration of main-playlist segments). `live_latency_ms` from `EXT-X-PROGRAM-DATE-TIME`, else
  distance to the end of the seekable range.

Where they differ, and the Flutter choice:

- **Packaging.** Android splits the player into an opt-in artifact; iOS keeps it in core; JS keeps
  hls.js a lazy-loaded dependency. → A separate `stream_video_hls` package, like Android.
- **`first_frame`.** Android and JS send it as an event; the iOS PR does not. → Event, like Android/JS.
- **Mute.** Android reuses `setIncomingAudioEnabled`; iOS uses the speaker output. → Reuse the
  existing call audio-output/mute API; no HLS-only mute.
- **Pause.** Android `setHlsPlaybackPaused`; iOS the player's own `pause()`. → A call-level API, so the
  player type can stay internal.
- **Ringing/CallKit.** iOS does not support joining HLS through CallKit. → Out of scope.

## Flutter design

**Layers.**

| Package | Owns |
| -- | -- |
| `stream_video` | Join branch, `CallState` fields, grant validation, ending/backstage/restart watchers, the `HlsPlayer` contract and its registration, the 60 s load timeout, the state/stall mapping, and the `hls_stats` reporter. |
| `stream_video_hls` (new) | Android ExoPlayer, iOS/macOS AVPlayer, web hls.js, the player factory, `StreamHlsVideoRenderer`. |
| `stream_video_flutter` | `LivestreamPlayer` / `LivestreamContent` branch, pause/error/mute UI, PiP wiring. Takes the HLS video as a slot, so it does not depend on `stream_video_hls`. |

Telemetry, state mapping and stall counting live once in Dart. The natives (and web) only report raw
samples: state changes, video size, errors with a native code, loaded bytes/durations or access-log
entries, dropped frames, buffer length and the program-date-time position. This is the main gain over
the native SDKs: one reporter instead of three.

**Rendering.** The video is drawn inside Flutter on every platform, never as a platform view: the
livestream UI always draws controls over it. This matches the WebRTC renderer: `SurfaceProducer` on
Android, `FlutterTexture` on iOS, and frames copied from a hidden `<video>` on web.
- Android: ExoPlayer into `SurfaceProducer.getSurface()`; re-set the surface in
  `onSurfaceAvailable`, because the producer drops it in the background.
- iOS/macOS: `AVPlayerItemVideoOutput` → `copyPixelBuffer`, driven by a display link. Keep an
  `AVPlayerLayer` on the same player for PiP.
- Web: the same frame copy the WebRTC web renderer uses by default
  (`webrtc/stream_webrtc_flutter/lib/src/third_party/flutter_webrtc/web/rtc_video_view_impl.dart`).
  hls.js plays into a hidden `<video playsinline>`. Each new frame (`requestVideoFrameCallback`, with
  a fallback) goes through `ui_web.createImageFromTextureSource` into a `ui.Image`, which a
  `CustomPaint` draws. Overlays, clipping, fit and fullscreen then work as on mobile, with no platform
  view. `stream_video_hls` keeps its own small copy of this loop rather than reaching into the WebRTC
  plugin's third-party code.
  - The copy needs frames that aren't cross-origin tainted. Under hls.js the element plays a `blob:`
    MediaSource URL, so that's fine. The native `<video src>` fallback needs `crossOrigin =
    'anonymous'` and CORS headers on the playlist and segments; check the HLS CDN sends them.
  - Safari: #1744 found that copying a `<video>` that plays a worker's track returns its first frame
    forever. hls.js on Safari plays through Managed Media Source, not a worker track, so it should not
    hit this, but verify it early.
- A new `StreamHlsVideoRenderer(call)` widget. It shares only the fit logic with `VideoTrackRenderer`;
  `RTCVideoRenderer` is bound to a `MediaStream` and stays WebRTC-only.

**Ownership.** One player per call, created on the grant and owned by the call. It starts loading when
the first renderer attaches (as on Android); detaching keeps it playing, so rotation, fullscreen and the
Android PiP overlay need no re-attach. Leave sends `ended` and releases it.

**Web player.** Follow JS: hls.js wherever `Hls.isSupported()` (Safari included), native `<video>`
HLS as fallback. Ship hls.js as a package asset and inject it lazily on the first HLS grant, so apps
add nothing to `index.html`. Use JS's config (`liveSyncDurationCount: 3`,
`liveMaxLatencyDurationCount: 6`, `initialLiveManifestSize: 1`, retry policy as above). Autoplay may be
blocked: surface it through the existing blocked-audio handling rather than muting.

## Packaging: a separate `stream_video_hls` package (decided 2026-12-03)

Like Android's `stream-video-android-hls` artifact. An app that wants HLS:

1. adds `stream_video_hls` to its `pubspec.yaml`;
2. registers the player once, e.g. `StreamVideo(..., hlsPlayerFactory: StreamHlsPlayerFactory())`;
3. joins with `call.join(enableHlsPlayback: true)`;
4. passes `StreamHlsVideoRenderer` to the livestream UI's HLS slot, or branches on `playbackType` in
   a custom UI.

- The capability is declared only when a factory is registered **and** the join passes
  `enableHlsPlayback`. Without the package the join silently stays on WebRTC.
- `stream_video` keeps the contract (`HlsPlayer`, `HlsPlayerFactory`, raw-sample types). They are
  `@internal` to apps; only the factory class from `stream_video_hls` is public, so apps cannot plug in
  their own player (same as Android).
- `stream_video_hls` is a Flutter plugin with `android`, `ios` (and later `macos`) implementations and
  a Dart-only web implementation. It depends on `stream_video` and `stream_video_flutter`.
- Apps without it never compile Media3 (~0.5 MB on Android) and never ship the hls.js asset. iOS saves
  nothing, since AVFoundation is already linked.
- Versioned and released with the other packages through melos, like
  `stream_video_noise_cancellation` and `stream_video_screen_sharing`. Add it to the melos package
  list, CI (analyze, tests), the release workflow, the pana check and the SDK size job (FLU-899).

## Decisions to confirm

1. **Web in v1 or a follow-up.** Recommendation: in v1 (JS has a tested reference, and the web player
   is mostly Dart + JS interop), but last in the order, so it can slip without blocking mobile.
2. **macOS.** Recommendation: share the iOS Swift sources (darwin) once iOS works; needs a `macos`
   `pluginClass`. Windows/Linux: no capability.

## Unresolved upstream (track, don't block)

- Viewer count: coordinator-only HLS viewers may not be counted by the SFU-based count.
- Whether to let delayed viewers play the last 10–13 s using `EXT-X-ENDLIST` before leaving (proposal).
- `browser` / `browser_version` values for native SDKs.
- `hls_stats` error codes are still a TODO in VID-1546.
- Server ends an HLS session after 150 s without `hls_stats`; keep the interval clamp well below that.

## Todo

Each item is one PR on `v2`, stacked in this order. Items 4, 5 and 6 depend only on 2 and 3b and can
be built in parallel.

- [x] **1. OpenAPI models.** Regenerate: `playback_capabilities`, `prefer`, `unified_session_id` on
  `JoinCallRequest`; `playback { type, playlist_url, reason, stats_token }` on `JoinCallResponse`;
  `enable_hls_stats`, `reporting_hls_interval_ms` on `StatsOptions`; the `hls_stats` endpoint and its
  request. Test that blank credentials decode.
- [x] **2. HLS join in `stream_video`.** #1788
  - `Call.join(enableHlsPlayback: false)`; `CallState.playbackType`, `hlsPlaybackState`,
    `hlsPlaybackError`; the `@internal` `HlsPlayer` / `HlsPlayerFactory` contract and the
    `hlsPlayerFactory` registration on `StreamVideo`; a fake player for tests.
  - The capability is sent only with a registered factory and `enableHlsPlayback`.
  - Branch in `_doJoin` after the coordinator join, before `makeCallSession`: no `CallSession`, no RTC
    stats, local audio/video forced off, no permission prompts. Connected state.
  - Grant validation; `unified_session_id` on every coordinator join.
  - Reconnect returns early in HLS mode; leave releases the player and resets `playbackType`.
  - Watchers: `ended_at` → leave; backstage without `join-backstage` → leave;
    `hls_broadcasting_started` / running egress with a new URL → restart. Also copy the playlist URL
    in `coordinatorCallBroadcastingStarted`, which drops it today.
  - Apply the coordinator participant-count event while joined over HLS (ignored once joined today).
  - Call-level pause/resume and audio mute that drive the player.
  - Android: keep `StreamLivestreamViewerService` running for HLS viewers (background audio).
- [x] **3. `hls_stats` reporter** #1789 (Dart, in `stream_video`): sessions, cumulative stats, stall
  definition, events buffer, retries, 403 stop, `ended` on leave/error/restart. Pure unit tests.
- [x] **3b. `stream_video_hls` package skeleton.** #1790 Plugin pubspec (`android`, `ios`, web), the public
  `StreamHlsPlayerFactory`, the Dart side of the player (method/event channels, texture id), an empty
  `StreamHlsVideoRenderer`; melos, CI, release workflow, pana and size-job wiring. Items 4–6 fill it.
- [x] **4. Android player.** #1791 ExoPlayer + exoplayer-hls into a `SurfaceProducer`; load-error policy
  (4xx terminal, rest retried); live-edge jump on resume and `BEHIND_LIVE_WINDOW`; audio focus and
  `USAGE_MEDIA`; raw metrics from `onLoadCompleted` and `currentLiveOffset`. Pick the Media3 version
  (Android pinned 1.6.1; `video_player` pulls newer, Gradle resolves to the highest).
- [x] **5. iOS player** (darwin sources). #1793 AVPlayer + `AVPlayerItemVideoOutput` texture; reload with
  1/2/4/8 s backoff for recoverable errors, terminal for 401/403/404 and malformed playlists; empty
  master playlist check; live-edge seek on stall recovery and foreground; `.playback` /
  `.moviePlayback` audio session that hands back to WebRTC only while HLS owns it; keep playing in the
  background; metrics from the access log and `currentDate()`.
- [x] **6. Web player.** #1794 Hidden `<video>` + lazily injected hls.js asset, frames copied into a
  `ui.Image` like the WebRTC web renderer, native fallback (with `crossOrigin`), JS's config and
  retry policy, autoplay-blocked handling, `setSinkId`/volume from the call's speaker, metrics from
  `FRAG_BUFFERED`, `playingDate` and `getVideoPlaybackQuality()`.
- [x] **7. UI.** #1795 `StreamHlsVideoRenderer` (in `stream_video_hls`); an HLS video slot on
  `LivestreamPlayer` / `LivestreamContent` (in `stream_video_flutter`); `LivestreamContent` branches on `playbackType` before the
  hosts check (an HLS join shows "host not available" today, because hosts come from participants);
  tap-to-pause; an error view that keeps the leave button; the speaker toggle drives the player;
  participant-dependent UI handles an empty list.
- [x] **8. Picture in picture.** #1796
  - Android: a `RenderedVideoSizes` key for the HLS texture; the overlay renders the HLS widget.
  - iOS: `AVPictureInPictureController.ContentSource(playerLayer:)` with
    `requiresLinearPlayback = true`, on a layer kept in the window hierarchy. iOS found an
    `AVPlayerLayer` inside the video-call PiP view stops drawing ~1 s after backgrounding, so prove
    this first.
  - Web: waits (decided 2026-12-04), to be aligned with the web PiP work in #1763 later.
- [x] **9. macOS** (stretch): enable the darwin player on macOS. #1797
- [x] **10. Dogfooding.** #1819 `stream_video_hls` in dogfooding, the factory registered, the livestream
  viewers opted in. See the step details.
- [ ] **11. Device test on pronto.** On `livestream-patreon` (`hls_percentage` 50%), against the
  shared HLS test scenarios in Notion.
- [ ] **12. Docs, changelog, size.** `Upcoming` entries; docs page "HLS playback"; measure the size
  cost with the FLU-899 size job.

## Step details

### 2. HLS join in `stream_video` (#1788)

- **Contract** (`lib/src/call/hls/hls_player.dart`, exported from `package:stream_video/hls.dart`
  for `stream_video_hls`; only `HlsPlayerFactory` is in the main barrel; `@sealed`, so
  `stream_video_hls` adds `// ignore: subtype_of_sealed_class`):
  `HlsPlayerFactory { isSupported; create(playlistUrl) }`;
  `HlsPlayer { events, start(), pause(), resume() (to live), setMuted(), metrics(), dispose() }`;
  raw events `HlsPlayerStateChanged`, `HlsPlayerFirstFrame`, `HlsPlayerFailed`; `HlsPlayerMetrics`
  with `playedBits` / `playedDurationMs` (one shape for Android's bytes per segment and iOS's
  bitrate × watched time), `liveEdgeOffsetMs` and `programDateTime`. `hlsPlayerOf(call)` gives
  the renderer the current player.
- **Registration**: `StreamVideoOptions.hlsPlayerFactory`.
- **State**: `PlaybackType` (sealed, `webRtc` / `hls(playlistUrl)`, URL not in `toString`),
  `HlsPlaybackState`, `HlsPlaybackError { reason (string extension type), code, message }` on
  `CallState`.
- **Join**: `Call.join(enableHlsPlayback)`. `_performJoinCallRequest` sends
  `playback_capabilities: [hls]` only on a first join with the flag and a supported factory, before
  any SFU session exists (a retry after a failed SFU connection stays on WebRTC), and
  `unified_session_id` on every coordinator join (generated before the first one; the first SFU
  session takes it as its id). The grant is validated there (`UnsupportedPlaybackException`,
  never retried); a grant skips `applyJoinSettings` and auto-on noise cancellation.
  `_doJoin` branches right after the coordinator join into `_joinHls`: no `CallSession`, phase
  connected. A factory that throws fails the join without retries.
- **`CallHlsPlayback`** (owned by the connection coordinator): creates the player, maps its events
  to the state, clears the coordinator's participants (they have no tracks), and on a terminal
  failure (`HlsPlayerFailed`, an error on the event stream, or 60 s `load_timeout` from the first
  `loading` to the first frame) sets `hlsPlaybackError` and releases the player; mute follows `PlatformAudioController.audioPlayoutPausedChanges`, pause/resume via
  `Call.setHlsPlaybackPaused`, `call.session_ended` → disconnected, back to backstage →
  `sfuLiveEnded()` (leaves unless backstage is enabled and the user has `join-backstage`), egress
  `running` with a changed https URL (compared to the egress URL seen at the grant, which may
  differ from the signed grant URL) → new player, then `playbackType`; a generation counter drops
  overtaken restarts. Disposed in `_clear`.
- **Reconnect** returns early while on HLS.
- **Counts**: the coordinator participant-count event and session counts apply while on HLS.
  `call.hls_broadcasting_started` now copies the call and the playlist URL into the egress.
- **Android service**: an HLS call is an active call, so `StreamLivestreamViewerService` (or the
  call service, per the audio policy) already runs for it; nothing to change here.
- Tests: `call_hls_join_test.dart` (harness, fake player) and `call_hls_playback_test.dart`.

### 3. `hls_stats` reporter (#1789)

- `CoordinatorClient.reportHlsStats(callCid, request)` on the generated `reportHLSStats`.
- `HlsStatsTracer` (per player): watch time while `playing`; a stall is `playing → buffering` and
  ends on the next state (buffering after loading, seeking or pausing is not a stall); `stall_start`,
  `stall_end {duration_ms}`, `first_frame` (from `HlsPlayerFirstFrame`), `error {code}`, not repeated
  while the code is unchanged, for the new contract event `HlsPlayerRecoverableError`, `stream_ended`. The error code is
  cleared on `playing`; a terminal failure sets it for `ended`. Events: 100 per report, 1000
  buffered (oldest dropped), rolled back on a retryable failure.
- `hlsPlaybackStats()`: bitrate = `playedBits / playedDurationMs` (kbps), latency from
  `programDateTime` else `liveEdgeOffsetMs`, plus the player's size, dropped frames and buffer.
- `HlsStatsReporter`: created only with `enable_hls_stats != false`, a `stats_token` and a call
  session id. Interval `reporting_hls_interval_ms` → `reporting_interval_ms` → 10 s, clamped to
  1–60 s (the server ends a session after twice the interval plus 30 s). `started` on the player's first
  `loading`, `stats` every interval, `ended` (`left` / `error` + `error_code`) when the player is
  released, fails or the stream ends. Reports go out one at a time; `started` and `ended` retry at
  1, 2, 4 s on network/408/429/5xx; 403 stops all reports. One `user_session_id` per player, so a
  broadcast restart opens a new session. `stop()` returns once the final stats are read (2 s
  timeout), so the player is released only after that; `ended` goes out afterwards, preceded by
  extra `stats` reports when more than 100 events wait. A reporter that fails to build is logged
  and playback goes on without stats.
- Tests: tracer, reporter (fake async) and the playback integration.


### 3b. `stream_video_hls` package skeleton (#1790)

- `packages/stream_video_hls`: a Flutter plugin (`android`, `ios` with Swift Package Manager; web
  joins in step 6), depending on `stream_video` and `stream_video_flutter`. Versioned with the
  other packages (2.0.0-alpha); release, publish and the dependency sync pick it up from
  `packages/*` and the root `pubspec.yaml`.
- Public API: `StreamHlsPlayerFactory` (implements the `@sealed` `HlsPlayerFactory`;
  `isSupported` is false until a platform's player lands, via the internal `supportedPlatforms`)
  and `StreamHlsVideoRenderer(call:, fit:)`.
- `MethodChannelHlsPlayer` is the Dart side of every native player. Channel
  `io.getstream.video.flutter/stream_video_hls`: `create {url} → {playerId, textureId}`, `start`,
  `pause`, `resume`, `setMuted {muted}`, `metrics → {width, height, droppedFrames, bufferLengthMs,
  playedBits, playedDurationMs, liveEdgeOffsetMs?, programDateTimeMs?}`, `dispose`. Events on
  `<channel>/events/<playerId>`: `state {state}`, `firstFrame`, `videoSize {width, height}`,
  `recoverableError {code}`, `failed {reason, code, message?}`. A native player that cannot be
  created is reported as `failed` with `player_unavailable`.
- `StreamHlsVideoRenderer` (minimal until step 7): follows `playbackType`, starts the call's player
  when it first shows it, and draws its texture fitted to the video size.
- Native stubs: `StreamVideoHlsPlugin` on Android (Kotlin) and iOS (Swift) register the channel and
  answer `notImplemented`.
- Wiring: workspace and dependency sync in the root `pubspec.yaml`, dependabot, the cognitive
  complexity targets, the package-analysis action (analyze + tests), a pana job (min score 50 while
  `stream_core` is a git dependency), and an SDK size variant `stream_video_hls`, whose size minus
  `stream_video_flutter` is the HLS cost.
- Native CI filters (`android_*` / `ios_*`) come with the first native tests in steps 4 and 5.

### 4. Android player (#1791)

- `HlsTexturePlayer` (Kotlin): ExoPlayer + exoplayer-hls 1.9.2; an app gets the highest Media3
  version any of its dependencies asks for (Android pinned 1.6.1). It renders into a
  `SurfaceProducer`, sets the surface again in `onSurfaceAvailable`, and drops it in
  `onSurfaceCleanup` (background), so the audio keeps playing. Main thread only.
- States: `loading` on `start`, then ExoPlayer's state mapped as the Android SDK does (buffering
  before the first play is `loading`, after a seek `seeking`, ready but not playing is `paused`).
- Errors: `HlsLoadErrorHandlingPolicy` retries every load with ExoPlayer's 1–5 s backoff, except
  what ExoPlayer never retries (such as a malformed playlist), and, until playback first plays, a
  4xx other than 408/429: those fail at once. Only the loads the policy retries go out as `recoverableError` (once per code until
  playback plays). Codes are ExoPlayer's error names without `ERROR_CODE_` (`IO_BAD_HTTP_STATUS`,
  `PARSING_MANIFEST_MALFORMED`), the same names the iOS player uses. `BEHIND_LIVE_WINDOW` seeks to
  the live position and prepares again, reported as `recoverableError`, up to 3 times before
  playback plays again. The 60 s load timeout is the Dart one from step 2. After the first frame an
  outage is retried without a limit, as on the native SDKs: the player recovers when the network
  returns.
- minSdk 23, as Media3 1.9.2 requires.
- Live edge: when playback resumes after a stall or pause and is behind the live position by more
  than the playlist hold-back (6 s without one), it seeks to the live position, also once the
  playlist refresh arrives; `resume()` always seeks to it.
- Audio: `USAGE_MEDIA` / movie content with audio focus, pause on becoming noisy, network wake
  lock. Mute is the player volume; a muted player gives up audio focus until unmuted.
- Metrics: played bits and duration from `onLoadCompleted` of video media segments, dropped
  frames, `totalBufferedDuration`, the window edge offset, and the program date time from
  `currentLiveOffset`.
- `example/` is now a full app (workspace member) with `integration_test/hls_player_test.dart`,
  which plays a public HLS stream on a device (first frame, playing, metrics, pause, resume) and
  checks that a 404 playlist fails with `IO_BAD_HTTP_STATUS`. Run locally; CI has no device.


### 5. iOS player (#1793)

- `HlsTexturePlayer` (Swift, in the package's `ios/` Swift package; shared with macOS in step 9):
  `AVPlayer` + `AVPlayerItemVideoOutput` (BGRA) → `FlutterTexture.copyPixelBuffer`, pulled by a
  `CADisplayLink` that calls `textureFrameAvailable` on each new buffer. The first buffer sends
  `firstFrame`; `presentationSize` sends `videoSize`.
- States: `loading` on start; `timeControlStatus` mapped like Android (waiting before the first
  play is `loading`, after a seek `seeking`, else `buffering`; paused is `paused`), `ended` on
  `AVPlayerItemDidPlayToEndTime`.
- Errors: AVFoundation, CoreMedia and URL errors are named with Android's codes
  (`HlsErrorCodes`, the table of the iOS SDK, except that an HTTP 404 is `IO_BAD_HTTP_STATUS` as on
  Android) and marked terminal or not. A terminal error fails
  playback; any other is `recoverableError` and loads the item again after 1, 2, 4, 8 s (8 s max). A
  load still unknown after 6 s checks the error log for a terminal entry and fetches the playlist:
  a 200 that is not `#EXTM3U` (an empty master playlist) fails with `PARSING_MANIFEST_MALFORMED`,
  anything else reloads. The 60 s load timeout stays in Dart.
- Live edge: after a stall (playing → waiting → playing), on foreground and after an audio
  interruption that should resume, it seeks to the end of the seekable range minus
  `recommendedTimeOffsetFromLive` (6 s without one) when behind by more than that; `resume()` always
  seeks there. A player the viewer paused is not resumed.
- Audio session: `.playback` / `.moviePlayback` while the player plays; on release the category it
  found is put back only while the session still has the playback one, so a WebRTC call that
  configured it meanwhile keeps its own. Mute is `AVPlayer.isMuted`. Background audio needs the
  app's `audio` background mode.
- Metrics: the access log's `averageVideoBitrate × durationWatched` and `durationWatched`, dropped
  frames, the loaded range ahead of the playhead, `presentationSize`, the seekable end, and
  `currentDate()` for the program date time.
- `StreamHlsPlayerFactory` supports iOS. The example's integration test runs on the simulator too.

### 6. Web player (#1794)

- `WebHlsPlayer` (Dart, `package:web` + `dart:js_interop`): a hidden 1 px `<video playsinline>` in
  the page, played by hls.js where Media Source Extensions (or Safari's Managed Media Source) exist,
  else natively with `crossOrigin = 'anonymous'` (the CDN then needs CORS headers for the frame
  copy). `StreamHlsPlayerFactory.isSupported` on web checks for either.
- hls.js 1.6.19 is vendored like the video filters: `tool/web_bundle` (npm, pinned in
  `package-lock.json`) builds its ES module (`dist/hls.mjs`, minified by esbuild, without the
  source-map comment) into `web_files/hls.min.js` with its Apache-2.0 `LICENSE` and a `VERSION`,
  a web-only asset; `melos run update:web_hls [-- <version>]` rebuilds it, and a test checks that
  `VERSION` matches the pin. The player imports it with `import()` on its first start, so it needs
  no `window.Hls` and no page loader can capture it (the UMD build registers with an AMD loader).
  The `.js` name keeps hosts that do not know `.mjs` serving it as JavaScript.
- Config as the JS SDK: loads retried with a 1–5 s exponential backoff until they load, except a
  permanent 4xx; `initialLiveManifestSize: 1`, `liveSyncDurationCount: 3`,
  `liveMaxLatencyDurationCount: 6`, `backBufferLength: 10`. `capLevelToPlayerSize` is off: the
  video element is 1 px.
- States and errors follow the JS SDK's `HLSPlayer`: video events mapped to states, a permanent
  playlist 4xx fails at once, non-fatal network errors are recoverable, one media-error recovery,
  then any fatal error fails.
- Frames: `requestVideoFrameCallback` (else `requestAnimationFrame`) →
  `ui_web.createImageFromTextureSource` → a `ui.Image` the renderer paints with `RawImage`; the
  first image sends `firstFrame`. `HlsVideoView.buildVideo` lets the renderer show the texture or
  the image without knowing the platform.
- Autoplay: a play the browser refuses reports `paused` and the new contract event
  `HlsPlayerAutoplayBlocked`. `CallHlsPlayback` then marks the call's HLS playback as a blocked
  source in `RemoteAudioPlayback` (`setSourceBlocked`), so `CallState.isWebAudioPlaybackBlocked`
  turns true and `PlatformAudioController.resumeWebAudioPlayback()` from a gesture resumes it; the
  load timeout stops while blocked.
- Output: the contract gains `setAudioOutput(deviceId)`; `CallHlsPlayback` follows
  `CallState.audioOutputDevice`, and the web player uses `setSinkId` (the natives follow the
  system route).
- Metrics: bytes and duration of `FRAG_BUFFERED` main fragments, `getVideoPlaybackQuality()`,
  buffered and seekable ranges, `hls.playingDate`.
- Failures: a `start` that throws (`startFailed`), hls.js that does not load
  (`hlsJsLoadFailed`, not `hlsNotSupported`), an exception in an hls.js callback
  (`callbackFailed`) and 10 frame copies failing in a row (`frameCopyFailed`) fail playback;
  hls.js's non-fatal `otherError`s are recoverable. Native `<video>` errors map 2 → network,
  3 → decoder, 4 → source. A refused `setSinkId` reaches the call, which logs it.
- The load timer stops while autoplay is blocked and starts again once a gesture resumes the
  player; a broadcast restart clears the blocked state. `Call.setAudioOutputDevice` on an HLS
  call records the device (there is no SFU session) and the player follows it.
- Checked in Chrome (built-in browser) with a public stream: frames drawn in Flutter, `loading` →
  `playing` → `firstFrame`, metrics, pause, resume (seek to live). Safari is not checked yet.

### 7. UI (#1795)

- `LivestreamPlayer` and `LivestreamContent` gain `hls: LivestreamHlsOptions` (the player joins
  with `enableHlsPlayback` when it is set), and `LivestreamHlsContent` takes it too.
  The builder takes `LivestreamHlsVideoProperties { call, videoFit }`, so the player's `videoFit`
  and `fullscreenVideoFit` reach the HLS video. `stream_video_flutter` does not depend on
  `stream_video_hls`: apps pass `(context, p) => StreamHlsVideoRenderer(call: p.call,
  videoFit: p.videoFit)`. `StreamHlsVideoRenderer` takes a `VideoFit` and resolves `adaptive`
  with `resolveVideoFit`, exported only from `stream_video_flutter/hls.dart`.
- `LivestreamContent` branches on `playbackType` before the participants: on HLS it shows
  `LivestreamHlsContent` (exported) while connected, so an HLS join no longer shows "host not
  available". The back button and diagnostics frame both branches.
- `LivestreamHlsContent`: the video from the builder (a "could not be played" card without one),
  a spinner while `hlsPlaybackState` is null/loading/buffering/seeking, a play icon while paused,
  tap to pause and resume (`Call.setHlsPlaybackPaused`; resume jumps to live), a failure card
  while `hlsPlaybackError` is set (the player's back button stays), and on web a "Tap to play"
  button calling `PlatformAudioController.resumeWebAudioPlayback()` while
  `isWebAudioPlaybackBlocked`. Without a builder it logs a warning.
- `LivestreamPlayer` listens for a double tap only while `allowDiagnostics`, so tap to pause is
  not held for the double-tap timeout.
- The speaker toggle (`LivestreamSpeakerphoneOption`) pauses the audio playout, which the HLS
  player follows as mute (step 2). The viewer count comes from the coordinator on HLS (step 2);
  the hosts filter is not used on HLS.
- New strings: `livestreamPlaybackFailed`, `livestreamAutoplayBlocked`, `livestreamTapToPlay`,
  `livestreamPlay` (en, nl). Golden `livestream_hls_content` covers playing, paused, failed and
  blocked.
- Picture in picture stays WebRTC-only until step 8.

### 8. Picture in picture (#1796)

- Android: on HLS, `LivestreamHlsContent` hosts `StreamPictureInPictureAndroidView` with the HLS
  video builder as its window content (an app's own `callPictureInPictureWidgetBuilder` still
  wins). `StreamHlsVideoRenderer` reports its video size to `RenderedVideoSizes` under
  `hlsVideoTrackId(callCid)`, and the PiP view uses that id on HLS, so the window takes the
  stream's shape and animates in from where it is drawn. `package:stream_video_flutter/hls.dart`
  exports both for `stream_video_hls`.
- iOS: `LivestreamHlsVideoProperties.enablePictureInPicture` →
  `StreamHlsVideoRenderer(enablePictureInPicture:)` → channel `setPictureInPictureEnabled`. The
  player adds an `AVPlayerLayer` on the same `AVPlayer` to the key window at 1 pt (the controller
  needs a layer in the window hierarchy) and creates an
  `AVPictureInPictureController(playerLayer:)` with `requiresLinearPlayback` and
  `canStartPictureInPictureAutomaticallyFromInline`, so the window opens when the app goes to the
  background. The player counts the renderers that ask for it (a renderer withdraws its request on
  dispose), sets up once a window becomes key when none is yet, answers `pip_unsupported` on a
  device without picture in picture, and logs a window that fails to start. Released with the
  player. Apps need the `audio` background mode.
  Not verified yet: iOS 27 simulators report `isPictureInPictureSupported()` false (checked on
  the iPhone Duo and iPhone 17 Pro simulators), so the example's PiP test skips there; it needs a
  device. The iOS SDK found an `AVPlayerLayer` inside a PiP view stops drawing after
  backgrounding, which is why the layer sits in the key window here.
- Web: waits (decided 2026-12-04), to be aligned with #1763.

### 9. macOS (#1797)

- The Swift package moves from `ios/` to `darwin/` and the pubspec declares
  `sharedDarwinSource: true` for `ios` and a new `macos` platform, so both build from one package
  (`.iOS("14.0")`, `.macOS("10.15")`).
- `#if os(iOS)` keeps to iOS: the audio session (macOS has none; `HlsAudioSession` is a no-op),
  the foreground and interruption resumes, picture in picture (`setPictureInPictureEnabled`
  answers unsupported on macOS) and `CADisplayLink`; macOS pulls frames with a 60 Hz main-run-loop
  timer. The plugin reads the registrar's `messenger`/`textures` as properties on macOS.
- `StreamHlsPlayerFactory` supports macOS. The example gains a macOS target with the
  network-client entitlement; its integration tests pass on macOS (real playback of the public
  stream) and still on the iOS simulator and the Android emulator.

### 10. Dogfooding (#1819)

- Dogfooding depends on `stream_video_hls` and registers `StreamHlsPlayerFactory` on its client and
  on the livestream demo's own client.
- Both livestream viewers (the join route and the livestream demo) pass `hls: LivestreamHlsOptions` with
  `StreamHlsVideoRenderer.builder`, which opts the join in to HLS, and picture in picture. Viewers whose
  join the backend keeps on WebRTC see no change.
