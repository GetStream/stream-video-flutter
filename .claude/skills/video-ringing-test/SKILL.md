---
name: video-ringing-test
description: >
  Run a smoke test of the Stream Video Flutter ringing flow on an Android emulator by placing real
  ringing calls through the coordinator and asserting what the SDK does with them. Covers push
  delivery, the incoming call notification, Telecom registration, accept, decline and ring-out with a
  missed call notification, a ring the caller cancels, the Android 17 ringing foreground service,
  and leak-free teardown — with the app foregrounded, backgrounded and terminated. An edge-case run
  covers a stale push after the callee was offline, back-to-back and simultaneous rings, Doze, the
  caller's outgoing Telecom call, re-registration on restart, and phone calls before and during a
  Stream call. A separate
  multi-device run signs the callee in on two emulators and asserts that answering or declining on
  one ends the ring on the other. Rings come from a
  real second instance of the app through its Direct Call button, on a second emulator or the iOS
  simulator. The device under test is always Android: iOS CallKit cannot be tested on a simulator.
disable-model-invocation: true
argument-hint: "[core|edge|elsewhere] [android|ios]"
arguments: [mode, caller]
allowed-tools:
  - Bash
  - Read
---

# Ringing flow smoke test

Place real ringing calls at a dogfooding app on an emulator and assert the SDK's response from
native logs and live `dumpsys` probes. Fully scripted with the default Android caller; an iOS caller
is driven by you, from the coordinate tables in steps 2b and 3b.

Budget: ~5 minutes of checks after the build for the core matrix, ~10 more for the edge cases.

## How this differs from `video-smoke-test`

That skill drives a two-party call under `flutter run` and explicitly excludes ringing. This one
inverts three of its choices, each for a reason that matters here:

- **The app runs standalone** (`adb install` + `am start`), never under `flutter run`. The whole
  point is to kill the app and have a push revive it; `flutter run` owns the process and detaches
  when it dies, taking the run with it.
- **The ring comes from a real second instance of the app**, through its Direct Call button, so call
  creation and ring targeting go through the SDK instead of being simulated. That instance runs on a
  second emulator by default, or on the iOS simulator.
- **Taps on the ringing UI resolve by resource id** through `uiautomator dump`, not fixed
  coordinates. The full-screen incoming call and the notification are native Android views, so their
  ids (`ivAcceptCall`, `llDecline`, …) are visible and stable across screen sizes. The caller's
  Flutter screens are not — Flutter publishes no semantics tree unless an accessibility service is
  running — so the Direct Call flow is the one place coordinates are unavoidable.

It reuses `video-smoke-test/scripts/lib.sh` for results, log assertions, geometry and permission
grants, and its login sequence. Both skills must not run at once — each pins the emulator and wipes
app state.

## Prerequisites

- **Two booted emulators**, both Play-enabled: the first is the device under test, the second runs
  the caller. Without Google Play services FCM cannot deliver and every check fails for one reason
  that has nothing to do with the SDK. Preflight refuses to run otherwise.
  With `RING_CALLER_PLATFORM=ios`, boot **one** emulator and one iPhone 17 simulator instead.
- **API 26 or newer** on the device under test. Below that Telecom does not exist.
- **Network access to `pronto.getstream.io`** for token minting.
- **No host microphone or speakers.** None of the traps that make the other skill's audio checks
  intermittent apply here.

For the **multi-device run** (step 3c) add one more emulator for the callee's second device: three
Play-enabled emulators (callee, callee's second device, caller), or two plus the iOS simulator with
`RING_CALLER_PLATFORM=ios`. Both callee emulators must have the reference aspect ratio — the second
one is logged in by the same coordinates as the first.

Optional: an **API 37 emulator** to cover the Android 17 ringing foreground service. On anything
lower those checks report `SKIP`, which is correct rather than a gap.

## Rules — read before doing anything

1. **Do not investigate failures during the run.** Record and move on. Root-cause only if asked.
2. **Do not read logs looking for problems.** The scripts assert what matters. Do not grep for extra
   errors and do not comment on warnings.
3. **Do not interpret screenshots.** They are evidence for the human.
4. **Each `checks.sh` run places a real call.** Do not run a state twice to "confirm" a pass.
5. If a setup phase (`preflight.sh`, `install.sh`) exits non-zero, **stop** and relay the single
   `FATAL:` line. Do not repair the environment beyond what the scripts already do.
6. **Out of scope:** iOS, CallKit, in-call behaviour (mute, camera, chat, PiP, reconnect). Do not
   test them and do not list them as gaps — `video-smoke-test` covers the in-call surface.

## Known non-issues — never report these as findings

- **No entry appears in the phone's call history.** Correct, and not a defect. Self-managed Telecom
  calls are excluded from the system `CallLog` unless the `PhoneAccount` carries
  `EXTRA_LOG_SELF_MANAGED_CALLS`, and `androidx.core.telecom` builds that account internally with no
  way to set it. The React Native and native Android SDKs behave identically.
- **`ring-fgs-*` reports `SKIP` below API 37.** The ringing foreground service is gated on
  Android 17 by design.
- **The full-screen incoming call UI is never exercised.** Android only shows it over a keyguard, and
  no scenario here locks the device, so every ring resolves through its notification. Verify the
  full-screen UI by hand.
- **`telecom-*` reports `SKIP`.** Telecom is opt-in via `AndroidPushConfiguration.telecom`. The run
  reports this once as `telecom-config` rather than silently passing checks that assert nothing.
- **Answering from a watch or Bluetooth headset is not covered.** The emulator has no Wear pairing
  or real Bluetooth, so the system-originated answer path (`source=SYS`) cannot be reached here. It
  stays a manual check.
- **The ringtone's audibility is not asserted.** Audio cannot be heard over adb. `ring-fgs-type-*`
  asserts the mechanism the Android 17 fix actually changes — a `phoneCall` foreground service
  rather than `shortService` — which is the assertable half.

## Choosing the run

Invoked as `/video-ringing-test [mode] [caller]`. Both arguments are optional and positional.

| `$mode` | runs | emulators (android caller) | emulators (ios caller) |
|---------|------|----------------------------|------------------------|
| `core` (default) | the twelve-case matrix, step 3 | 2 | 1 + iPhone simulator |
| `edge` | the edge cases, step 3d | 2 | not supported |
| `elsewhere` | the answered-on-another-device cases, step 3c | 3 | 2 + iPhone simulator |

| `$caller` | the ring is placed from |
|-----------|-------------------------|
| `android` (default) | the last emulator, fully scripted |
| `ios` | the iOS simulator, driven by you (steps 2b and 3b) |

Examples: `/video-ringing-test`, `/video-ringing-test edge`, `/video-ringing-test elsewhere ios`.

Map them onto environment variables and pass those to **`preflight.sh` only** — it records them in
`env.sh` and every later phase reads them from there. The same goes for any other `RING_*` variable
you set (`RING_BUILD_MODE`, `RING_CALLER`, `RING_TTL`, …), except `RING_DIR`: it is where `env.sh`
lives, so a non-default one has to be set for every phase.


- `$mode` = `elsewhere` → prefix preflight with `RING_MULTI_DEVICE=1`. Then run step 3c instead of
  step 3. `edge` → no prefix, run step 3d instead of step 3. Empty or `core` → no prefix, run step 3.
- `$mode` = `edge` with `$caller` = `ios`: stop and say edge cases need the scripted Android caller.
- `$caller` = `ios` → prefix preflight with `RING_CALLER_PLATFORM=ios`. Empty or `android` → no prefix.

Any other value for either argument: stop and print the usage line above. Do not guess. `core` and
`edge` use the same setup, so after a core run the edge cases can follow without another preflight
or install (step 3d). `elsewhere` cannot share a run with either (see step 3c), so there is no
`all`; run the skill again for it, with the emulator count changed.

## Steps

### 1. Preflight

```bash
.claude/skills/video-ringing-test/scripts/preflight.sh
```

Pins the emulator, refuses without Play services or below API 26, checks the token endpoint is
reachable, and grants runtime permissions plus the `USE_FULL_SCREEN_INTENT` appop on API 34+. On
`FATAL:`, relay that line and stop.

It also starts the results and logs over and deletes the previous run's `env.sh`. The later phases
refuse to run without one, or when a serial in it is not an `emulator-*`: they clear app data, switch
radios off and hang up phone calls, which must never reach a real phone.

### 2. Build, install, register for push

```bash
.claude/skills/video-ringing-test/scripts/install.sh
```

Builds the APK once and installs it on both devices. Logs the callee in and waits for
`createDevice` — the run's foundation, because the ring is delivered to the token registered there —
then logs the caller in on its own device. Also reports whether Telecom is enabled.

The caller has to log in for two reasons: it is what places the ring, and it is what brings the
caller *user* into existence. The coordinator rejects a ringing call whose caller or members do not
exist, and minting a token does not create a user — connecting does.

Cold build ~4 min, warm ~1 min. It waits — do not poll it.

**2b. iOS caller only.** With `RING_CALLER_PLATFORM=ios`, `install.sh` prints `ACTION REQUIRED` and
you log the simulator in yourself. Take one screenshot first and confirm the tool reports a
**402x874** coordinate space; if it does not, stop and ask for an iPhone 17 simulator.

| # | Action | Coordinate |
|---|--------|-----------|
| 1 | tap username field | `201, 532` |
| 2 | type | the caller id printed by preflight (`ring_caller_<number>` by default) |
| 3 | tap "Sign up with username" | `201, 594` |

Rows 1 and 3 are the smoke test's verified login coordinates.

If the simulator is **already logged in** as some other user, that user is the caller — either log
out and in as `RING_CALLER`, or point the run at the existing one with
`RING_CALLER=<that user> ./preflight.sh`. The two only have to agree because teardown mints a token
for `RING_CALLER` to end calls; a mismatch leaves calls to expire on their own.

### 3. One ring per app state

Run all twelve, in this order. Each is independent and can be retried alone.

A case is `<app-state>-<action>`. The two are orthogonal: the app state decides how the ring is
surfaced, the action decides how it ends. The twelve that make up the core matrix:

```bash
for state in foreground background terminated; do
  for action in accept decline timeout cancel; do
    .claude/skills/video-ringing-test/scripts/checks.sh "$state-$action"
  done
done
```

Run them one at a time when driving the ring by hand from the iOS simulator — each waits for its own
ring.

| app-state | the app is | how the ring appears |
|-----------|-----------|----------------------|
| `foreground` | open and visible | a shade notification and a status-bar icon — the SDK shows no ring UI of its own |
| `background` | running, home pressed | a heads-up notification |
| `terminated` | process killed, revived by the push | notification, after a cold start |

| action | ends the ring by | additionally asserts |
|--------|------------------|----------------------|
| `accept` | tapping the answer action | Telecom recorded the answer as app-initiated |
| `decline` | tapping the decline action | Telecom disconnected with `REJECTED` |
| `timeout` | nothing — the ring expires | **a missed call notification is shown** |
| `cancel` | the caller withdrawing it 3s in | the ring clears within 20s, **the callee sends no decline of its own**, Telecom disconnects with `REMOTE` |

`cancel` sends the caller's withdrawal over REST: a `reject` with reason `cancel` from the call's
creator, which is exactly what the caller's SDK sends when its user hangs up before an answer. The
caller app's own hang-up button is a Flutter control with no resource id, and the behaviour under
test is the callee's, so one deterministic request beats another coordinate. With an iOS caller,
`cancel` is still sent this way; ring as for any other case and leave the simulator alone after.

`terminated-*` is the one that matters most: it is the only state where the push itself has to start
the process, and the only one that exercises the persisted-configuration path.

A locked-screen state is **deliberately out of scope**. It needs a PIN configured on the AVD to
produce a keyguard at all, doze disabled so FCM is not deferred while the screen is off, and a
coordinate fallback because `uiautomator` reports only `com.android.systemui` behind a keyguard and
cannot see the full-screen call UI. That is a lot of harness for one state, and it was slow and
flaky enough to be worth testing by hand instead.

**3b. iOS caller only.** Each `checks.sh` run prints `>>> RING NOW` and then waits up to 90s.
**Wait for that line before touching the simulator.** Ringing earlier does not help and actively
breaks a `timeout` case: those clear existing notifications first, and an early ring gets cleared
along with them, after which the run waits out its 90s for a call that is already gone.

Place the ring during the wait:

Coordinates below were measured on an **iPhone 17e (390x844pt)**, not on the 402x874pt iPhone 17 that
step 2b and preflight ask for. On the iPhone 17 use them only to know where to look: screenshot each
step once, measure, and use those values for the rest of the run.

| # | Action | Coordinate | Note |
|---|--------|-----------|------|
| 0 | dismiss "We Value Your Feedback!" if present | `350, 144` | see below — it blocks every tap |
| 1 | tap "Direct Call" | `195, 742` | below "Start New Call" |
| 2 | tap the "User ID" field | `195, 437` | hint text is `User ID` |
| 3 | type | — | the callee id (printed by preflight, `ring_callee_<number>` by default) |
| 4 | tap "Call" | `251, 502` | right-aligned in the dialog |

**Step 0 is not optional after the first accepted call.** The app shows a "We Value Your Feedback!"
modal every time a call ends, and it covers the whole home screen — the Direct Call taps then land on
its star rating instead, no ring is placed, and the state fails with `no ring arrived within 90s`
for a reason that has nothing to do with the SDK. Screenshot before ringing if unsure.

The script asserts delivery on the Android side, so a missed tap fails the state rather than passing
quietly.

### 3c. Answered on another device (multi-device run)

The same user is signed in on two Android devices, so one ring rings both. The ring is accepted or
declined on the primary callee through its ringing UI, exactly as in step 3, and the assertions that
matter are about the **other** device: its ring has to end because the user answered elsewhere —
not because it timed out on its own.

This is **its own run**, from preflight onwards — `/video-ringing-test elsewhere`. It cannot share a run with step 3: with a second
device registered, every ring also rings there, and when that copy times out it rejects the call as
the same user — the primary then ends with `user-responded-elsewhere` instead of its own timeout, and
every `timeout-*` case fails for the harness's reason. `checks.sh` refuses to run in a multi-device
run, and `elsewhere.sh` refuses to run outside one.

```bash
RING_MULTI_DEVICE=1 .claude/skills/video-ringing-test/scripts/preflight.sh
.claude/skills/video-ringing-test/scripts/install.sh
for state in foreground background terminated; do
  for action in accept decline; do
    .claude/skills/video-ringing-test/scripts/elsewhere.sh "$state-$action"
  done
done
.claude/skills/video-ringing-test/scripts/finish.sh
```

Emulators are assigned by port, as `adb devices` lists them: the first is the primary callee, the
second the callee's second device (`dev2`), the third the caller. Preflight prints the assignment.
`install.sh` logs `RING_CALLEE` in on both callee devices and waits for **both** `createDevice`
calls, then logs the caller in.

Both callee devices are put into the same app state before each ring. There is no `timeout` action:
with nobody answering, both devices simply time out, which step 3 already covers.

| check | what it asserts on the second device |
|-------|--------------------------------------|
| `dev2-ring-delivered-*` | the same ring reached it — without that the case stops, nothing to observe |
| `dev2-ring-ended-*` | its incoming call notification is gone within `ELSEWHERE_WINDOW` (15s) of the answer |
| `dev2-end-reason-*` | it heard about the answer (`on another device`, `user-responded-elsewhere`, or a `call.accepted`/`call.rejected` by the same user) and never logged `[reject] reason: timeout` |
| `dev2-not-joined-*` | it did not join the call itself |

`dev2-end-reason-*` is the one that separates a real pass from a coincidence: the other device's
ring expiring also clears its notification. It is judged only once the ring is past its ~24s
lifetime plus a margin for Dart log lag, so each case costs ~35s more than a step-3 case.

`terminated-*` is again the one that matters most: the revived process must not only show the ring
but connect, so that it can hear the answer at all.

With an iOS caller, each `elsewhere.sh` waits on `>>> RING NOW` exactly like step 3b.

The finish matrix for this run has two columns:

```
               accept           decline
-------------- ---------------- ----------------
foreground     PASS 13/13       PASS 13/13
background     PASS 13/13       PASS 13/13
terminated     PASS 17/17       PASS 17/17
```

### 3d. Edge cases

Rings that do not split into one app state and one action. Same two emulators and the same install
as step 3, so they can follow the core cases in one run:

```bash
for e in stale back-to-back two-rings doze outgoing reconnect gsm-ring gsm-hold gsm-decline; do
  .claude/skills/video-ringing-test/scripts/edge.sh "$e"
done
```

Each is independent and can be retried alone. Check ids end in `-edge-<case>`.

| case | does | asserts |
|------|------|---------|
| `stale` | callee offline (Wi-Fi and data off), caller rings and withdraws, callee back online | the held push reaches the app, the SDK looks the call up and it **does not ring** |
| `back-to-back` | ring, decline, ring again at once | the second ring shows as a new call and can be accepted |
| `two-rings` | two rings over REST, both in flight | both reach Dart; withdrawing the second leaves the first ringing and shown; withdrawing both clears everything. Fewer than two notifications or Telecom calls is `KNOWN-FAIL` |
| `doze` | app killed, screen off, `deviceidle force-idle`, then a ring | the push starts the app in deep idle and the ring shows |
| `outgoing` | the caller rings, the callee declines | **the caller's** outgoing ring is a live Telecom call and is released by the decline |
| `reconnect` | three kill-and-launch cycles, each of which has to connect, then a ring | no `createDevice` for an unchanged token; the ring shows exactly once |
| `gsm-ring` | the callee is on a phone call, then a ring, declined | the ring shows; the phone call survives the decline |
| `gsm-hold` | in an accepted Stream call, a phone call is answered | Telecom's hold reaches Dart and the SDK leaves the held call; nothing is left in Telecom after |
| `gsm-decline` | in an accepted Stream call, a phone call rings and the other side gives up | the Stream call carries on: no hold, no leave, still in Telecom |

How they get there:

- **Phone calls come from the emulator console**, `adb emu gsm call|cancel`, so they go through the
  device's real telephony stack. `gsm-ring` has the device dial out, which the emulator's modem
  answers, and ends it with `KEYCODE_ENDCALL`. `gsm-hold` answers the incoming call with
  `KEYCODE_HEADSETHOOK`, which Telecom's own media-button handler takes, so no dialer UI is
  tapped. On a phone these stay manual.
- **`two-rings` creates both rings over REST** (`rest_ring`), as the caller user with the same two
  members. Not one through Direct Call: the caller app, mid-ring, saw the second call its own user
  created and cancelled its outgoing ring. Nothing on the callee's side differs from a Direct Call
  ring.
- **`stale` judges only a push that arrived.** After the network returns it looks for this call's own
  `call.ring` payload (`handleRingingFlowNotifications] payload`), then for the state the SDK looked
  up (`getCallRingingState] state`). If FCM never redelivers within 40s, or the lookup failed, the
  case is SKIP rather than a pass that proves nothing.
- **A withdrawn ring has to end because of the cancel.** `two-rings` and `doze` fail when the
  coordinator refused the cancel or the callee never logged it: the ring also ends by itself after
  ~25s, which clears the notification just the same.
- **A case that stops early puts the emulator back**: network on, out of forced idle, phone call hung
  up, its rings ended. This covers Ctrl-C too.
- **`gsm-hold` and `gsm-decline` need Telecom** and SKIP with it off. `outgoing` too: the caller
  reports its ring to Telecom only through Telecom.

Not covered here, and why: a locked screen and the full-screen screen (see step 3), a build without
`firebase_messaging` or with Telecom off (each needs its own dogfooding build), logging out (a
Flutter menu with no resource ids), and in-call audio (`video-smoke-test`'s checks).

### 4. Finish

```bash
.claude/skills/video-ringing-test/scripts/finish.sh
```

Asserts nothing leaked once every ring is over (on both callee devices in a multi-device run) — no
ringing foreground service, no posted notification, no call left in Telecom — and checks for
platform-channel type errors and crashes of the app. Then it stops the log captures, gives the
emulator its power and idle settings back, and prints two tables. Exits non-zero if anything failed
or a case is incomplete.

The first table is one row per check: its id, result, and what it proves. The second is the scenario
matrix, which is the answer:

```
               accept           decline          timeout          cancel
-------------- ---------------- ---------------- ---------------- ----------------
foreground     PASS 11/11       PASS 11/11       PASS 12/12       PASS 12/12
background     PASS 11/11       PASS 11/11       PASS 12/12       PASS 12/12
terminated     PASS 13/13       PASS 13/13       PASS 14/14       PASS 14/14
```

A column whose cases did not run shows `-`. Edge cases run in step 3d follow as one row each:

```
edge case      result
-------------- ----------------
stale          PASS 8/8
gsm-hold       PASS 10/10
```

The count is checks that passed out of all of the scenario's checks. The word is the worst of:

- `FAIL`: a check failed.
- `INCOMPLETE`: the case was interrupted, so its `case-*` row never got its final result. Run it again.
- `SKIP`: the case ran but could not judge what it is about, such as `stale` without a redelivered
  push or `gsm-hold` without Telecom.
- `KNOWN-FAIL`: nothing but a known failure.
- `PASS`: none of these. Below API 37 the skipped `ring-fgs-*` checks show as the difference in the
  count, for example `PASS 8/11`.

A case that is run again replaces every row of its earlier attempt.

### If the run is abandoned partway

Phases deliberately leave the app installed and logged in so a single state can be retried without
another build. When giving up instead of retrying:

```bash
.claude/skills/video-ringing-test/scripts/stop.sh
```

Stops the log captures, ends any call still ringing, stops the app, and restores the screen, network
and idle settings. Logs and screenshots are kept.

## Calibrating the caller's Direct Call taps

The caller is tapped by coordinate: login, Direct Call, the dialog's field and Call button, and the
feedback modal's close. Flutter screens cannot be addressed by resource id. The values live in
`/tmp/stream-video-ringing/caller-coords.sh` as absolute caller pixels (`C_*`). When the file is
missing, `install.sh` writes defaults measured on a Pixel 10 AVD (1080x2424), scaled to the caller's
screen. Check them once per AVD model, after `install.sh`:

```bash
.claude/skills/video-ringing-test/scripts/calibrate.sh
```

It walks the flow without placing a call and screenshots each step at the caller's full resolution,
then prints the current values. Measure on the screenshots, correct the file, re-run.

A wrong value is not silent: `ring_from_caller_app` asserts `getOrCreateCall` in the caller's log,
retries the whole sequence three times, and then fails pointing at this section.

## Release mode

Debug is the default because release signing needs `dogfooding/android/key.properties`, which is not
in the repo. Debug does not weaken any check here — every assertion reads native logcat or a
`dumpsys` probe, neither of which depends on the Dart build mode.

Run release when a keystore is available, because it additionally proves R8 kept the plugin
(`consumer-rules.pro`) and that the timings hold without JIT warmup:

```bash
RING_BUILD_MODE=release .claude/skills/video-ringing-test/scripts/preflight.sh
.claude/skills/video-ringing-test/scripts/install.sh
.claude/skills/video-ringing-test/scripts/checks.sh terminated-accept
```

`RING_BUILD_MODE` also selects the package name. Preflight records it, so set it there only.

## Reporting

Terminal only, in this order, nothing more:

1. One line: `N passed, N failed, N skipped, N known-fail, N incomplete` plus wall-clock.
2. **The scenario matrix `finish.sh` prints, relayed verbatim**, followed by the per-check table.
   Do not rebuild either, do not reorder them, and do not drop the rows that passed — the reader
   needs to see the whole surface that was covered, not only the damage.
3. One sentence per failure on what it means for the SDK. No speculation about cause.
4. The screenshot directory path.

If everything passed, the table plus one sentence is the whole report. Publish an artifact **only if
asked**.

## What each check proves

| id | proves |
|----|--------|
| `login` | the callee reaches a connected coordinator session |
| `push-register` | the device token is registered with Stream — without it no ring can arrive |
| `telecom-config` | whether Telecom is opted in, so the `telecom-*` results can be read honestly |
| `dev2-install` / `caller-install` | the app is installed on the callee's second device / the caller |
| `caller-login` | the caller instance is connected and can place calls |
| `ring-placed-*` | a real second app instance created a ringing call through Direct Call |
| `ring-delivered-*` | the push arrived and the SDK surfaced an incoming call, in that app state |
| `cold-start-*` | a push started the app process from dead |
| `case-*` | the case ran to its end, with the device and the log captures up throughout |
| `ring-event-*` | the ringing event reached Dart |
| `telecom-register-*` | the call reached the Telecom stack and its scope started |
| `telecom-live-*` | the platform holds a self-managed call for this app while it rings |
| `ring-fgs-*` | the ringing service runs in the foreground on Android 17 |
| `ring-fgs-type-*` | it runs as `phoneCall`, not `shortService` — the type Android 17 requires for the ringtone not to be muted |
| `accept-*` / `decline-*` | the ringing UI's controls resolve the call |
| `telecom-timeout-*` | Telecom is released when a ring expires |
| `telecom-answer-*` | Telecom recorded the answer, tagged app-initiated rather than echoed back |
| `telecom-reject-*` | a decline disconnects Telecom with `REJECTED` (`cause=6`) |
| `timeout-*` | an unanswered ring expires — in the foreground by the callee's own timer; in the background or terminated by either timer, and the result line says which |
| `missed-notif-*` | a missed call notification that was not there before is shown after a ring nobody answered |
| `cancel-*` | a ring the caller withdraws clears within 20s, and not by the callee's own timeout |
| `cancel-no-decline-*` | the callee drops a withdrawn ring without sending a reject of its own |
| `telecom-cancel-*` | Telecom records the withdrawn call as ended remotely (`cause=2`) |
| `*-edge-stale` | `offline-` the callee really had no network; `stale-push-arrived-` the held push reached the app; `stale-no-ring-` the SDK looked the call up and did not ring for one that had already ended |
| `*-edge-back-to-back` | a ring straight after a declined one is shown, is a new call, and can be accepted |
| `*-edge-two-rings` | two rings in flight both reach Dart, and withdrawing one leaves the other ringing and shown; `two-notifs-` / `two-telecom-` report whether each ring had its own notification and Telecom call |
| `*-edge-doze` | a high-priority ring push starts a killed app in deep idle |
| `*-edge-outgoing` | the caller's outgoing ring is a Telecom call (`reportOutgoingCalls`) and ends with the callee's decline |
| `*-edge-reconnect` | restarting the app does not register an unchanged token again, and a ring is shown once |
| `*-edge-gsm-ring` | a ring reaches a callee on a phone call, and declining it leaves the phone call up |
| `*-edge-gsm-hold` | answering a phone call during a Stream call makes Telecom hold it, Dart hears of the hold, and the SDK leaves the held call |
| `*-edge-gsm-decline` | a phone call nobody answers leaves the Stream call alone |
| `ring-fgs-stopped-*` | the ringing foreground service does not outlive the call |
| `no-ring-service-leak` / `no-notif-leak` / `no-telecom-leak` | nothing orphaned once every ring is over |
| `no-channel-type-error` | no platform channel type cast failed — invisible unless something looks for it |
| `no-native-crash` | the app did not crash during the run, in Java/Kotlin or native code; fails without a log to judge |
| `dev2-login` / `dev2-push-register` | the callee's second device is signed in as the same user and has its own push token |
| `*-elsewhere` | a multi-device case — see step 3c; checks without the `dev2-` prefix ran on the primary |
| `dev2-ring-delivered-*` / `dev2-cold-start-*` | the ring reached the second device too, from dead when terminated |
| `dev2-telecom-live-*` / `dev2-ring-fgs-*` | baselines: the second device really held a Telecom call / foreground service before the answer |
| `dev2-ring-ended-*` | the second device stopped ringing once the primary answered |
| `dev2-end-reason-*` | it stopped because it learned of the answer, not because it timed out |
| `dev2-telecom-ended-*` / `dev2-fgs-stopped-*` | the second device released Telecom and the ringing service |
| `dev2-not-joined-*` | the second device did not join the call as well |
| `dev2-no-*-leak` / `dev2-no-native-crash` | nothing orphaned or crashed on the second device |

## Traps already handled (do not "fix" these)

- **`am kill`, never `force-stop`.** `force-stop` puts the package into the stopped state, after
  which whether FCM still reaches it is version dependent — the run would be measuring the harness
  instead of the SDK. `am kill` drops the process and leaves the package runnable, which is what
  swiping the app away actually does.
- **Every probe reads current state, never a historical log line.** logcat keeps events forever, so
  a "notification posted" from an earlier ring would satisfy a check that should have failed. This is
  the same trap the other skill documents for PiP, and it applies to every ring here.
- **Delivery is asserted from the native receiver, not the Dart event.** On a cold start the native
  side runs first, and `debugPrint` — which the SDK's logger uses — throttles to roughly 1KB/s, so
  under `Priority.debug` Dart lines lag seconds behind reality. Anything timing-sensitive must
  assert on a native tag or a `dumpsys` probe.
- **The install re-grants permissions.** `adb install` resets them, so preflight's grant is already
  gone by the time the app launches; `install.sh` grants again. A permission dialog on top of the
  ringing UI eats the accept tap.
- **`USE_FULL_SCREEN_INTENT` is an appop, not a runtime permission.** `pm grant` does not touch it,
  and without it the full-screen incoming call never launches while the app is backgrounded on
  API 34+.
- **Accept and decline are looked for in two places.** The controls live either in the full-screen
  activity (`ivAcceptCall` / `ivDeclineCall`) or the notification's RemoteViews
  (`llAccept` / `llDecline`), depending on how the system surfaced the ring. `accept_ring` tries the
  activity, then expands the shade — a check must not assume which one appeared.
- **`app state` is rebuilt per ring, not carried over.** Accepted calls are cancelled at the end of
  each state so the next ring does not arrive into a live call.
- **Both users must exist server-side before a ring is placed.** A minted token does not create a
  user — connecting does. `install.sh` logs both in, which is what creates them; do not change
  `RING_CALLER`/`RING_CALLEE` without running it again. Skipping the caller login gives
  `404 the user ... does not exist`, and an unknown callee gives
  `400 The following users ... don't exist`.
- **Do not set `RING_CALLER` equal to `RING_CALLEE`.** The coordinator rejects it with
  `Duplicate members passed to get or create call`.
- **Flutter screens are invisible to `uiautomator`.** No semantics tree is published unless an
  accessibility service is running, so `tap_id` works on the native ringing UI and nowhere else.
  Do not "improve" the Direct Call flow to use ids — it will silently find nothing.
- **The whole Direct Call sequence retries, not the last tap.** A missed tap leaves the dialog
  half-filled, and repeating only the final tap cannot recover from that.
- **The call id is read off the callee's log**, because the caller app chooses it. Do not try to
  pass one in. It is read only from this ring's lines and waited for: the Dart line carrying it can
  lag seconds behind, and reading the whole log picked up the previous case's id after a cold
  start, so teardown ended the wrong call, the accepted one stayed up, and every later case failed
  with "could not kill the app".
- **REST is used for teardown** (`mark_ended`), the `cancel` action (a `reject` with reason
  `cancel`, the request the caller's SDK sends) and both rings of `two-rings`. None of them
  is a path the SDK under test takes on the callee, and one deterministic request beats taps that
  can miss. Rings in every other case still come from Direct Call.
- **The caller's cancel is a reject, not `mark_ended`.** Ending the call reaches the callee as
  `call.ended`, a different event on a different path; the cancel has to be `call.rejected` by the
  call's creator for `_onRingingCancelled` to run.
- **An emulator is online over Wi-Fi and mobile data.** `stale` turns off both (`svc wifi` and
  `svc data`) and confirms `Active default network: none` before ringing; one alone leaves it
  online. `stop.sh` turns both back on.
- **`am kill` can't be used in `doze` after the screen is off**, so the app is killed first and the
  device put to sleep after. `edge.sh doze` re-disables deviceidle itself, because the rest of the
  run depends on it staying off.
- **Phone calls are read from Telecom, not the console.** On the API 37 Play image `adb emu gsm
  list` lists no call at all, incoming or outgoing, so `phone_call_state` reads the
  `TelephonyConnectionService` call in `dumpsys telecom`.
- **`telecom_call_present` counts every call in `mCalls`**, the phone call included. The phone-call
  cases and `two-rings` read the app's own calls instead (`app_call_states`, matched on the
  call's `tpac`), so a phone call is never mistaken for the Stream call.
- **On API 37 two rings in flight are one notification and one Telecom call.** Both reach Dart,
  but Telecom registers only the first (the second never gets `onCallRegistered`), while the single
  incoming notification switches to the second. `two-notifs-` and `two-telecom-edge-two-rings`
  report the counts as `KNOWN-FAIL` until it is decided whether each ring should be its own system
  call. `one-cancelled-edge-two-rings` is a real failure as of 2026-12-01: withdrawing the second
  ring removes the notification while the first still rings in Telecom and Dart, so the first
  caller rings on with nothing on the callee's screen.
- **A failed accept poisons the accepts after it.** It leaves the call stored as accepted and,
  often, active in Telecom; on the next resume `verifyDisplayedIncomingCalls` consumes that stored
  call instead of the ring on screen, so every later accept "fails" too. After a failed accept, run
  `stop.sh`, `adb shell telecom cleanup-stuck-calls` and `install.sh` (which clears the app) before
  trusting another accept result.
- **The caller is uninstalled, not cleared, before installing.** A replacing install needs room for
  two copies of the ~300MB debug APK, and a 6GB AVD with Play services refused it with
  `INSTALL_FAILED_INSUFFICIENT_STORAGE`.
- **`SMOKE_DIR` is redirected before sourcing the reused library**, so a ringing run cannot overwrite
  the other skill's results, logs or screenshots.
- **A ring lives about 24 seconds**, not a minute, and the resolution loop is bounded by that
  clock rather than by an attempt count. `checks.sh` stamps `RING_START` when the ring is first
  seen and `_ring_action` stops as soon as it is past `RING_TTL`. This matters more than it looks:
  one attempt through the shade costs ~28s on an idle device and ~73s on a loaded one, because a
  single `uiautomator dump` runs 2-11s and the old path did five of them per attempt. A blind three
  attempts therefore spent minutes tapping at a call that had already died — read as a hang, and
  reported `could not accept` for a mechanism that works. Every state resolves through the UI,
  foreground included.
- **The full-screen incoming call activity only appears on a LOCKED screen.** Android honours a
  full-screen intent when the device is locked and substitutes a heads-up notification when the app
  is merely backgrounded — which is why every scenario here resolves through the shade, and why
  `ivAcceptCall`/`ivDeclineCall` are looked for only while `isKeyguardShowing=true`. Looking
  unconditionally cost a 2-13s dump per attempt and lost background and terminated accepts.
- **`uiautomator dump` does not see a heads-up notification.** With the Decline/Video heads-up on
  screen, the dump holds only the launcher, so the shade is always expanded first. The expand is
  not always honoured while a heads-up is up, so `expand_shade` waits for `mCurrentFocus` to be
  `NotificationShade` and expands once more if it is not, rather than sleeping a fixed 2s.
- **`_ring_action` stops once the ring has ended.** It checks the log since `RING_LOGMARK` for the
  caller's cancel, the callee's timeout or a Telecom `cause=2` before each attempt and while
  waiting on a tap, so a dead call fails as `the ring ended before it was resolved` instead of
  being tapped at.
- **A dozing emulator defers FCM.** `preflight.sh` and the start of every case run
  `dumpsys deviceidle disable`; `finish.sh` and `stop.sh` restore it. Without that a ring can simply
  never arrive.
- **"Nothing there" needs a device that answers.** With adb gone every probe reads as cleared, so
  `wait_probe_clears` also asks `adb_alive`, and `end_case` fails a case whose log capture died.
- **Notification action labels are not the strings you expect.** They arrive wrapped in Unicode bidi
  isolates with an icon glyph (`text="<LRI><icon> <FSI>Decline<PDI><PDI>"`), and the answer action is
  named after the call type — a video call's accept button reads **"Video"**, not "Accept". Hence the
  substring match and the label alternation.
- **`tap_text` only considers Button nodes.** The notification's app-name line reads "Stream Video
  Calls (Flutter)", so a bare match on "Video" hits that TextView and taps the notification body,
  which launches the app and lets the ring time out.
- **A ring that times out looks like a decline.** The SDK ends an unaccepted call by rejecting it, so
  `lifecycleCallDisconnected`, `Rejected{byUserId: <self>}` and even Telecom's `cause=6` all appear
  without anyone touching the UI. Only assert a *user* decline inside a short window after the tap.
- **An unanswered ring is ended by whichever side's timer fires first.** The callee rejects
  (`[reject] reason: timeout`) and the caller cancels (`ringing cancelled by the caller`) on the same
  ~25s clock. The callee only starts its timer with the ring when the coordinator socket delivers
  `call.ring`, and on Android 15+ a cached background app has no network at all
  (`dumpsys netpolicy`: `blocked=APP_BACKGROUND`), whatever `keepConnectionsAliveWhenInBackground`
  says. A background or killed callee therefore hears of the ring from the push, starts its timer
  seconds late, and the caller always wins; in the foreground the two race within ~150ms. So
  `background-timeout` and `terminated-timeout` accept either end (the cancel only for this ring's
  call id), and the result line names the timer that fired. Requiring the callee's own reject there
  fails on every branch. `foreground-timeout` does require it: it is the one case where the callee's
  timer is reachable, and accepting the cancel would let a callee timer that never fires pass.
  Every case also fails a ring that ends under 15s after it surfaced — that is not a timeout.
- **`lifecycleCallAccepted` is never logged.** An accept goes
  `lifecycleCallConnecting` -> `lifecycleCallJoining` -> `sfuJoinResponse`; waiting on
  "accepted" fails on an accept that plainly worked.
- **The foreground-service type is `types=0x00000004`**, a bitmask — not `foregroundServiceType=`
  and not a name. Bit `0x4` is phoneCall. Test it as a bit so a combined mask still matches.
- **`telecom_call_present` reads only the `mCalls:` block.** Grepping the whole `dumpsys telecom`
  for the package matches the permanently-registered PhoneAccounts and the `>>>Target PhoneAccount`
  history lines, so it answers true with nothing ringing — which made `telecom-live-*` a false pass
  and `no-telecom-leak` a false failure. A live ring looks like
  `[Call id=…, state=RINGING, handle=streamvideo:…, prop=[ self_mng]], voip=true`.
- **One PhoneAccount is registered for this app**, core-telecom's, and it stays registered for the
  whole process lifetime. It is not evidence of a live call — see `telecom_call_present` above.
- **Whether Telecom is enabled is recorded in env.sh by `install.sh`.** The `[init]` line it is read
  from is only emitted at app startup, so a later phase that finds no such line would silently degrade
  every `telecom-*` check to SKIP.
- **`finish.sh` deduplicates results by check id, keeping the last.** `results.tsv` is append-only
  and only truncated by `preflight.sh`, so a retried case leaves its earlier failure behind and the
  summary counts it as current. A case's opening `INCOMPLETE` row also drops the rows of its earlier
  attempt, so a check written only on failure does not outlive the retry.
- **Start `checks.sh` through a supervisor that outlives the shell.** Launching it with a plain `&`
  from a one-shot shell kills the `adb logcat` child when that shell exits. The next case notices and
  resumes the capture from its last line, but the case it died in fails `log-capture-*`.

- **The second callee device runs every helper through `on_callee2`.** All helpers use bare `adb`,
  so it re-points `ANDROID_SERIAL` (and `ANDROID_LOG`) in a subshell. Do not add `-s` to the
  helpers instead — one wrapper keeps the two devices from ever being mixed up.
- **A missed call notification on the second device is not asserted** after the call was answered
  elsewhere. Whether one should appear is a product decision, not a regression check.

## Files

`/tmp/stream-video-ringing/`: `results.tsv`, `android.log` (device under test), `caller.log`,
`callee2.log` (the callee's second device, multi-device run only), `build.log`, `env.sh`, `ui.xml` (the last hierarchy dump), `shots/*.png`.

The directory is private to you (`0700`), because the logs carry a push token and the scripts source
files from it; a directory owned by someone else is refused.

`results.tsv` and the logs are started over by `preflight.sh` only, so re-running from preflight gives
a clean report and a capture restarted mid-run loses nothing. Screenshots accumulate across runs on purpose — a failed
attempt's evidence is usually what you want to compare against.
