# Reviewing a PR

What reviewers on this repo look for, distilled from the review threads on the
last two months of PRs. It is written for review bots (metis, Jeffery) and for
humans alike. Repo layout and conventions are in [`AGENTS.md`](AGENTS.md); the
shape of new public API is in
[`style_guides/API_DESIGN.md`](style_guides/API_DESIGN.md). Code style and test
structure follow `STYLE_GUIDE.md` and `TESTING.md` in stream-core-flutter.

Before asking for a review, authors run a local pass first. With Claude Code,
the `pr-review-toolkit` plugin covers most of what follows:

```text
/pr-review-toolkit:review-pr
```

## Which branch

`main` is the 1.x release line, `v2` the next major; `main` is merged into `v2`
regularly.

- A bug that exists on both branches is fixed in a PR on `main`, not on `v2`.
- On `main`, a minor release: no behaviour change for an app that doesn't opt
  in. New behaviour goes behind a new opt-in API; a parameter that is no longer
  used stays and gets `@Deprecated`, for `v2` to remove. Renames go to `v2`.
- On `v2`, breaking changes are allowed, but each needs a `⚠️ Breaking` line
  and a `!` in the PR title.

## Correctness

These are the findings that get fixed most often. Look hardest here.

- **Async races.** For each `await`, ask what changed while it was suspended:
  a second call to the same method, a `leave()` or dispose, a reconnect or
  migration. Look for state read before the `await` and used after it, work
  started before a lock is taken, and subscribing to a stream after reading its
  current value. Overlapping operations (start during stop, two filter changes,
  two `end()` calls) need serialising, or the later one has to win.
- **Dispose after an await.** After an `await` in a manager, observer or
  `State`, check for a disposed/closed guard (`mounted` before `setState`).
  Look for `add` on a closed subject, subscriptions re-added after
  `cancelAll()`, and timers that outlive the call. `dispose()` runs the same
  cleanup as the hang-up path.
- **Failure leaves consistent state.** When an apply, attach or switch fails,
  everything set before it rolls back. Cleanup goes in `finally`. Media is never
  sent unfiltered or unmuted while the state reports otherwise.
- **Reconnect, rejoin and migration.** Code in the join path also runs on every
  rejoin and migration; check that it should. A status check like
  `isConnected || isJoined` misses reconnecting and migrating. A remote track
  keeps its id across a subscriber rebuild, so compare instances, not ids.
- **Bounded waits.** Every `firstWhere`, retry loop and queued wait on a
  teardown path needs a timeout or an exit. Leaving a call must not hang behind
  an in-flight request.
- **Per-call vs global state.** Walk through two calls: call waiting, two rings
  at once, `allowMultipleActiveCalls`. A flag held store-wide that belongs to
  one call, a fallback that acts on the wrong call, or a process-wide native
  setting reset when one call ends while another still wants it.
- **No silent failures.** A failure doesn't end in a dropped `Result`, a bare
  `catch (_)`, or a log without its stack trace (`catch (e, st)`). Catch the
  expected exception type, not everything. A native method doesn't return
  success after doing nothing, and an unknown enum value never falls back to
  the one value with side effects. Unexpected failures log at warn. Rate-limit
  per-frame logs.
- **Platforms.** iOS code also runs on macOS; `dart.library.io` also selects
  iOS and Android; web has its own code paths. Logic keyed on a mobile-only
  device (the `speaker` id) needs a desktop and web answer.
- **Android minSdk 21.** Flag API 24+ calls that D8 won't backport, such as
  `ConcurrentHashMap.newKeySet()` and two-argument `Map.remove(k, v)`. Flag a
  dependency that raises minSdk.
- **Native threading.** A flag written on the main thread and read off it, or
  a comment claiming main-thread confinement that isn't true.

## Simplicity

Fixes for races and edge cases tend to pile up: another flag, another guard,
another nullable field to track what is in flight. Each one is small, but
together they make the next bug harder to see.

- When a change, or the fix a review asks for, adds state variables or
  conditions to a class that already juggles several, ask whether the class
  has taken on a second job. That job usually belongs in its own class, with
  its own small state: one enum or sealed state instead of several booleans
  that must stay in sync, one place that serialises the operations.
- Flags that are only valid in some combinations are a sign the states should
  be modelled explicitly.
- Before posting a finding whose fix adds another check, look for the
  structural fix that makes the problem impossible, and suggest that first.
  The extra guard is the fallback, not the default.
- A fix may take more lines than the bug it fixes, but it shouldn't make the
  surrounding code harder to follow.

## Flutter UI

- Call state is read through `PartialCallStateBuilder` /
  `call.partialState(selector)` with a static or top-level selector, never an
  inline closure. Select the derived value shown, not a list. Participants are
  rendered through `CallParticipantsBuilder`, which is throttled.
- Toggling a state doesn't change the root widget type or add a conditional
  wrapper. That discards the subtree, video renderers included.
- No logging or side effects inside `build` or a `builder`.
- Layout by start and end (`EdgeInsetsDirectional`, `PositionedDirectional`),
  with a widget test under `TextDirection.rtl`.
- User-facing strings are localised. No `toUpperCase()` without a locale.
- Icons come from `context.streamIcons`, tokens from the `context.stream*`
  accessors, and theme classes are generated, never hand-written. See
  `AGENTS.md`.
- `showGeneralDialog` and root overlays lose the local themes; capture
  them with `InheritedTheme.capture`.

## Public API

- New public API follows
  [`style_guides/API_DESIGN.md`](style_guides/API_DESIGN.md), so it can grow in
  a minor release: callbacks and builders take one details or props object,
  enums and `sealed` only for closed sets, modes instead of flags, options
  objects, named optional parameters, no abstract members added to types
  consumers implement, and tolerance for values from a newer backend. Flag a
  new shape that will need a breaking change for its next feature, and name
  the section.
- A new non-exported class, extension or helper under `lib/src` is
  `@internal`, even when the barrel doesn't export it. So is anything made
  public only so another file can call it.
- Test-only members are private where possible, `@visibleForTesting`
  otherwise. No new public API that exists only for tests.
- Public docs don't name internal or unexported classes.
- Removing or changing a released public API: `@Deprecated('Use X instead.')`
  plus a transform in `lib/fix_data.yaml`, and a `⚠️ Deprecated` line. On
  `v2`, with no replacement, removing it with a `⚠️ Breaking` line is fine.
- `copyWith` with `x ?? this.x` can't clear a nullable field. Flag it only if a
  caller needs to clear it. New fields also go into `props` and `toString`.
- No dead code: a field, interface or listener that nothing reads yet goes in
  the PR that first reads it.
- Existing helpers before new ones, such as core's `InFlightCache`.
  Logic that must stay identical in two places gets one shared helper.

## Tests

- Every new branch has a test: the failure path, dispose before the future
  completes, a second call or ring, the reconnect path, the timeout. When one
  is missing, name the exact scenario.
- A test fails without the fix. Mentally revert the change and check:
  - fixtures that equal the defaults, so the new key is never read
  - a stub that hides the branch, or inputs built by hand that skip the real path
  - `verify` without a `verifyNever` on the effect that must not happen
  - asserting before `await pumpEventQueue()`
  - `thenThrow` where a method-channel failure is a `Future.error`
  - a test named after a fallback it never reaches
  - assertions that are trivially true on Linux CI
- One behaviour per test, named after the behaviour. Group by shared
  precondition, not by method. Local helpers with `addTearDown` over shared
  `late` state; helpers at the bottom of the file.
- Pure Kotlin or Swift logic gets native unit tests.
- Golden tests use `TestWrapper`, not a bare `MaterialApp`. Committed goldens
  come from the `update_goldens` workflow, not a local run.
- Changes to audio session, CallKit, Telecom, ringing or capture need a device
  check. The PR description says what was run on which device.

## Changelog

- User-facing changes get one short sentence in the affected package's
  `CHANGELOG.md`, describing what an app or user notices. No cause, mechanism,
  internal class names or "used to" history; that belongs in the PR
  description. Offer a `suggestion` block with the one-liner.
- New API is `✅ Added`, a behaviour change `🔄 Changed`, a removal or retype
  `⚠️ Breaking` (with a `!` in the PR title). One heading of each kind per
  section.
- Heading: `## Upcoming` on `main`; on `v2`, `## Upcoming (major)` for v2-only
  entries and `## Upcoming (minor)` for entries merged in from `main`.
- No entry for a fix to a bug that was never released, or for internal-only
  changes.
- Every user-visible side effect has an entry, including changed text an app
  might match on.

## Comments, docs and the PR description

- Comments and docs describe current behaviour. Flag history ("the old…",
  "used to"), arguing for the choice ("rather than…"), ticket or plan step
  references, and text that repeats the code.
- No references to other Stream SDKs in code, comments or test names. Parity
  goes in the PR description.
- Private members use `//`, not `///`. Don't ask to convert a file that
  already uses `///`.
- `@override` doesn't repeat the base doc. Link symbols with `[Symbol]`.
- Docs, test names and the PR body claim no more than the code does. When a
  "pure refactor" or "verbatim move" changes behaviour, flag it: it needs a
  changelog line and a test, or a revert.
- The PR body says what changed, why and how it was verified. No review-round
  logs or "not in this PR" sections; a follow-up gets its own issue.
- PR titles use an allowed scope from `.github/workflows/pr_title.yml`:
  `llc`, `ui`, `ci`, `deps`, `repo`, `push`, `samples`, `webrtc`.

## CI and workflows

- Every action is pinned to a commit SHA with its version in a comment.
- A new gating job is added to its workflow's final check's `needs`
  (`sdk-verified`, or `webrtc-verified` in `webrtc.yml`), or it can't block a
  merge.
- Secrets are scoped to the job that uses them.
- A step never fails open: an empty filter output doesn't test nothing and
  pass.
- Job names and pinned versions stay the same on `main` and `v2`.

## How to report

- **Read the stack first.** Most larger work comes as stacked PRs. Check the
  description for "stacked on" and read the follow-up PRs before flagging an
  intermediate state. If a later PR handles it, don't flag it.
- **Pre-existing is not a regression.** Check the base branch. Label a
  pre-existing issue `Pre-existing:` with low severity, and don't block on it.
- **Save "should fix" for real risk.** A rare edge case the author has already
  weighed is a `consider` at most.
- **Accept a reasoned decline.** When the author explains why a finding is
  intentional or not worth the cost, acknowledge it. Don't repeat "the finding
  stands".
- **Offer the fix as an option**, and say so when the root cause sits
  elsewhere. When several findings on one class each add a flag or guard,
  group them under one comment that proposes the restructure (see
  Simplicity).
- **Not findings:**
  - A red pana score, or a check that fails the same way on the base branch.
  - Behaviour that matches the other Stream SDKs or the upstream WebRTC plugin
    (`webrtc/` on `v2` ports upstream code as is).
  - Dogfooding code, unless it breaks the sample app or is code integrators
    will copy.
  - Settings that live outside the repo (pub.dev environments, runner groups).
- **Backend semantics:** pre-join participant counts come only from the
  `call.session_participant_count_updated` event; anonymous viewers are counted
  separately; `liveEndedAt` is never cleared, and the backend sets backstage
  again when a livestream stops.
