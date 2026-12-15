# stream-video-flutter

Melos monorepo for the Stream Video Flutter SDK.

| Package | What it is |
|---|---|
| `packages/stream_video` | Pure-Dart low-level client. No Flutter. |
| `packages/stream_video_flutter` | UI toolkit — widgets, themes, call screens. |
| `packages/stream_video_*` | Filters, noise cancellation, push notifications, screen sharing. |
| `dogfooding/` | The internal sample app. The first place a UI change gets tried. |
| `webrtc/` | Our fork of the WebRTC plugin: `stream_webrtc_flutter`, `stream_dart_webrtc` (web) and `stream_webrtc_interface`. The SDK builds against these, not pub.dev. |

```bash
melos bootstrap          # after any pubspec change
melos run analyze        # dart analyze --fatal-infos, every package
melos run format
melos run generate:flutter   # build_runner, for *.g.theme.dart and friends
melos run test:all
melos run test:native:android   # JVM unit tests (android/src/test), each via its package's example app
melos run test:native:ios       # RunnerTests of the example apps, iPhone simulator
melos run test:native:macos     # RunnerTests of the macOS example apps
melos run webrtc:analyze     # and webrtc:test, webrtc:format:verify: webrtc/ only
```

Reviewing a PR? See [`REVIEW.md`](REVIEW.md). New public API follows
[`style_guides/API_DESIGN.md`](style_guides/API_DESIGN.md).

The `test:native:*` scripts ask which package to run; pass `--no-select` for
all of them. Each runs `.github/workflows/scripts/native-tests.sh`, which CI
calls directly, and skips a package without tests for that platform. Native
tests live in the package's `android/src/test`, or in the `RunnerTests` target
of its example app, which the example's `Runner` scheme has to test.

CI runs a package's native tests only when native code they build changed:
the `Detect Native Changes` filters in `stream_video_flutter_workflow.yml`,
and the `*_tests` filters in `webrtc.yml`. A package that gets its first
`RunnerTests` needs an `ios_<package>` filter there, or CI never runs them, and
so does a package's first `android/src/test` without an `android_<package>`
filter. A filter lists native paths only: changes to `pubspec.lock`, the
setup actions or the workflows don't run native tests.

The `webrtc/` packages include the root `analysis_options.yaml` like the rest,
but turn off the rules their upstream code doesn't follow yet.

## Public repository

This repository is public. Every commit, and every pull request, even a closed one, can be read by anyone, and removing content once it was pushed needs GitHub Support. Never add details of Stream's private backend or internal tooling, in code, docs, scripts, agent instructions or skills:
- database names, schemas, tables and columns;
- service names, ports, topology and internal hostnames;
- names, paths and layout of private repositories, and their binaries and flags;
- internal environment variables, feature flags, test profiles and credentials;
- logs, configs or command output from those systems.

The public API, as the SDK uses it, is fine. Tooling and agent skills that need backend internals, such as running the backend locally, belong in a private repository. If a change needs such details, stop and ask instead of committing them.

## Releases

The `packages/` packages share one version and release together under one tag,
`stream-video-vX.Y.Z`. Each `webrtc/` package has its own version and tag, named
after the package without its `stream_` prefix, in kebab case: `webrtc-flutter-vX.Y.Z`
for `stream_webrtc_flutter`. A webrtc package
can take a major bump without the others. Open a release PR with `/release-pr`;
`release_tag.yml` tags whatever is unpublished once it merges, and
`release_publish.yml` publishes each tag. Never push a release tag by hand.

## The design system lives in another repository

`stream_core_flutter` is the design system and is **not** in this repo. It is a
git dependency pinned in the root `pubspec.yaml`, so its source is at:

```text
~/.pub-cache/git/stream-core-flutter-<ref>/packages/stream_core_flutter
```

That checkout also carries `CLAUDE.md`, `STYLE_GUIDE.md` and `TESTING.md` at its
root. **`STYLE_GUIDE.md` is the authority for anything below** — this file only
records what is specific to the video repo, or what is easy to get wrong here.

Design comes from Figma, read through the Figma MCP. When a value looks like it
needs inventing, it usually already exists: pull the component and read its
geometry rather than deriving proportions from a size. Raw token values live in
the `design-system-tokens` repo, whose `build/flutter/` output is a useful
cross-check when a token seems to be missing from core.

## Theming

**Two theme systems coexist.** `StreamVideoTheme` is this repo's older,
hand-written `ThemeExtension`, with non-nullable sub-themes carrying hardcoded
defaults. `StreamTheme` is the design system's, and is what new code uses. New
component themes in this repo follow the core pattern but are still registered
on `StreamVideoTheme`, since video cannot add fields to `StreamTheme`.

A new component theme, as in `src/theme/components/`:

```dart
@themeGen
@immutable
class StreamWidgetThemeData with _$StreamWidgetThemeData {
  const StreamWidgetThemeData({this.style});
  final StreamWidgetStyle? style;   // every field nullable — no defaults here

  static StreamWidgetThemeData? lerp(a, b, t) =>
      _$StreamWidgetThemeData.lerp(a, b, t);
}

class StreamWidgetTheme extends InheritedTheme {
  static StreamWidgetThemeData of(BuildContext context) {
    final local = context.dependOnInheritedWidgetOfExactType<StreamWidgetTheme>();
    // Merges, so a subtree can override one property and inherit the rest.
    return StreamVideoTheme.of(context).widgetTheme.merge(local?.data);
  }
  // ...wrap(), updateShouldNotify()
}
```

Rules worth stating outright:

- **Never hand-roll `copyWith` / `merge` / `lerp` / `==` / `hashCode`** on a
  theme. `theme_extensions_builder` generates them into `*.g.theme.dart`.
- **Every theme field is nullable.** Null means "no override".
- **Defaults live in the widget**, as a `_StreamXStyleDefaults extends
  StreamXStyle` overriding getters non-nullably off `context.streamColorScheme`,
  `streamTextTheme`, `streamSpacing`, `streamRadius`, `streamElevation`.
  Type the local as the defaults class, not the style — declaring it as the base
  type throws away the non-null overrides.
- **Never let a defaults instance into a theme.** Generated `==` compares
  `runtimeType` and every getter is non-null, so merging one forces every field.
- **Generated `merge` recurses into nested styles**, so handing over an all-null
  sub-style leaves whatever the ambient theme set alone. What does overwrite a
  field is a style that has a value for it — which is why a defaults instance,
  every getter non-null, must never reach a theme. A widget that resolves a
  sub-style itself rather than passing the nested one straight down still has to
  merge it explicitly.
- Naming: `<Component>ThemeData` for the top-level theme, `<Component>Style` for
  the visual style it carries.

## Components

Every replaceable component is a triple:

```dart
class StreamX extends StatelessWidget {
  StreamX({...}) : props = .new(...);
  final StreamXProps props;

  @override
  Widget build(BuildContext context) {
    final builder = context.videoComponentBuilder<StreamXProps>();
    return builder?.call(context, props) ?? DefaultStreamX(props: props);
  }
}
```

Register replacements through `streamVideoComponentBuilders`. Video is external
to core, so its builders go through the type-keyed `extensions` map rather than
named fields on `StreamComponentBuilders`.

Props carry data and decisions; appearance goes in the style object. A `show*`
toggle that an app sets globally *and* a call site overrides lives in both, with
the prop winning.

## Right-to-left

Every widget has to work right to left. Lay out by start and end, not left and
right: `EdgeInsetsDirectional`, `PositionedDirectional`,
`AlignmentDirectional`. A public padding or alignment is typed as the
`…Geometry` base, so a caller can pass the directional form. Code that needs
numbers out of one resolves it against `Directionality.of(context)` first, and
from then on `left` and `right` are physical sides already swapped for the
direction. Core's directional icons, such as `chevronLeft`, `chevronRight`,
`arrowLeft` and `arrowRight`, set `matchTextDirection`, so `Icon` mirrors them
under RTL: name the glyph for the left-to-right layout and never swap it.
`chevronPointsLeft` in `test/test_utils/` checks which way one is drawn. Each
layout gets at least one widget test under `TextDirection.rtl`, with a start
and end that differ.

## Tokens

Read them from the context extensions — `context.streamColorScheme`,
`streamTextTheme`, `streamSpacing`, `streamRadius`, `streamElevation`,
`streamIcons` — not from `StreamVideoTheme.colorTheme` / `.textTheme`, which
belong to the older system.

One trap: the barrel re-exports core as
`export 'package:stream_core_flutter/video.dart' hide StreamTextTheme;`. Naming
`StreamTextTheme` in a file that also imports core directly is therefore
ambiguous — let the accessors infer instead. `StreamIcons` used to be hidden the
same way, because this repo shipped a three-icon class of that name; that class
is gone, so a bare `StreamIcons` is now core's full set and `const StreamIcons()`
is how a test names the icon a widget will resolve.

Every icon comes from `context.streamIcons`. No `Icons.*` from Material.

Shadows come from `StreamElevation` through a `Material`, not a hand-painted
`BoxShadow`. Material clips with `PhysicalShape`, so draw borders in a
`DecoratedBox` outside it.

Components from the design system come from `stream_core_flutter`; the
experimental ones are exported through its `video.dart` library.

## Reading call state in widgets

`CallState` is one immutable object, replaced on every change — many times a
second in a large call. Build from the part that is shown, not from the whole
state:

- `PartialCallStateBuilder` in a build, `call.partialState(selector)` in code.
  Both run the selector on each emission and pass a value on only when it
  differs from the previous one.
- **Pass a selector that keeps its identity.** The builder subscribes again
  whenever its `selector` changes, so an inline closure — a new object on every
  build — makes it resubscribe each time the parent rebuilds. Use a static
  method or a top-level function:

  ```dart
  static bool _isRecording(CallState state) => state.isRecording;

  PartialCallStateBuilder(
    call: call,
    selector: _isRecording,
    builder: (context, isRecording) => ...,
  );
  ```

  Not an instance method of a `StatelessWidget`: the widget is a new instance
  on every build, and so is its tear-off.
- Select a value with `==`: a primitive, an enum, or a record of them. Records
  compare field by field with `==`. Lists, maps and sets selected on their own
  compare by content, so their elements need `==` too — but inside a record a
  collection compares by identity. Keep `CallState` fields in a record as they
  are; a list the selector builds itself (`.where(...).toList()`) is new on
  every run, so select its length or a flag instead.
- Select the derived value the widget shows — `state.callParticipants.length`,
  not the list.
- Render participants through `CallParticipantsBuilder` or
  `Call.participantsStream`, which are throttled, not by selecting
  `state.callParticipants`.
- A `call.partialState(...)` listener is subscribed in `initState` and
  cancelled in `dispose`.

## Testing

Golden tests use `alchemist`, through `streamGoldenTest` and `TestWrapper` in
`test/test_utils/` — never a bare `MaterialApp`, or the snapshot picks up
Flutter's defaults instead of the pinned theme, platform and locale.

- Only `goldens/ci/*.png` is committed. `goldens/<platform>/` is local and
  gitignored, and is generated on first run — a fresh checkout fails until
  `flutter test --tags golden --update-goldens` has run once.
- Regenerate the committed ones by dispatching the `update_goldens` workflow
  from the branch, not locally: it runs on the same Linux host CI compares
  against. Dispatch it with the `gh` CLI:

  ```bash
  gh workflow run update_goldens.yml --ref <branch>
  ```

  It checks out the ref, runs `melos run update:goldens` and commits the PNGs
  back to that branch, so the branch has to be pushed first — which needs
  confirmation, see Conventions.
- **After dispatching it, see it through**: poll the run to completion, then
  `git pull` the bot's `chore: update goldens` commit, then say what came back
  — which PNGs changed, or that the run failed and why. Do not dispatch and
  hand the run back to the user to watch.
- The CI capture path drops anything painted into an `Overlay`, so a menu,
  tooltip or dialog snapshots blank. Assert those in a widget test.
- `BackdropFilter` is a no-op under `flutter test`; a blurred surface snapshots
  as a flat fill.
- `pumpBeforeTest` defaults to `onlyPumpAndSettle`, which never returns against a
  repeating animation. Pump an explicit duration instead.

## Running the macOS app

A macOS app started by `flutter run -d macos` from an agent's shell gets no
camera: macOS checks the permission against the process that launched it, the
agent's terminal, which has no camera entitlement. `getUserMedia` then fails
with `NotAllowedError` and no prompt appears, even when the microphone works.

Build the app first, then launch it through LaunchServices so it asks for
permission itself. From `dogfooding/`:

```bash
flutter build macos --debug
open -n build/macos/Build/Products/Debug/dogfooding.app
```

A `--profile` build goes to `build/macos/Build/Products/Profile/` instead.

`flutter attach` cannot find an app launched that way. To reach its VM service,
for Marionette or the profiler, pass engine switches as environment variables:

```bash
open -n \
  --env FLUTTER_ENGINE_SWITCHES=3 \
  --env FLUTTER_ENGINE_SWITCH_1=vm-service-port=8199 \
  --env FLUTTER_ENGINE_SWITCH_2=disable-service-auth-codes \
  --env FLUTTER_ENGINE_SWITCH_3=enable-dart-profiling \
  build/macos/Build/Products/Debug/dogfooding.app
```

The VM service is then at `http://127.0.0.1:8199`, and Marionette connects to
`ws://127.0.0.1:8199/ws` in debug builds. `enable-dart-profiling` is only needed
for CPU samples.

- If an earlier launch was refused, the user runs
  `tccutil reset Camera io.getstream.video.flutter.dogfooding`, then allows the
  camera and microphone when the app asks.
- The TestFlight build and a local build share the bundle id but not the
  permission. After a reset, each asks again.
- Changing the permission in System Settings quits the app; launch it again.

## Ready for review

When the human author of a PR says it is ready for review, the agent may:

1. Check that the PR's branch has no unpushed commits, so Jeffery reviews the
   latest head. Pushing them still waits for the author's yes, as under
   Conventions.
2. Mark the PR ready for review, if it is still a draft.
3. Add the `ready` label.
4. Ask Jeffery, the review bot, for a review by commenting exactly:

   ```text
   /jeffery review
   ```

The author's own word is the trigger. A passing CI run, an approval or a
comment from someone else is not. Jeffery replies on the PR and leaves its
findings as inline comments.

## Conventions

- **Ask before pushing, every time.** Committing locally is fine once the work
  is asked for, but `git push` and anything that needs a pushed branch — a
  workflow dispatch, opening a PR — waits for explicit confirmation on that
  push. Approval for one push does not carry to the next.
- **Creating a remote branch needs its name confirmed.** When a push would
  create a new upstream branch, propose the remote name and wait for agreement
  before pushing. Never inherit it silently from the local branch — a worktree's
  generated name (`claude/<slug>-<hash>`) is not a branch name anyone wants on
  the remote. Repo convention is `feat/…` or `fix/…`.
- Changelog entries go under `## Upcoming (next major)` in the affected
  package's `CHANGELOG.md`, using the `### ✅ Added` / `### ⚠️ Deprecated` /
  `### ⚠️ Breaking` / `### 🔄 Changed` headings already there.
- Deprecations pair `@Deprecated('Use X instead.')` with a transform in
  `lib/fix_data.yaml`, so `dart fix --apply` migrates call sites. A bulk `rename`
  is only safe when the old and new APIs accept the same parameters.
- Conventional Commit titles: `feat(ui):`, `fix(llc):`, `chore(repo):`.
- A public interface that only the SDK implements, such as
  `RingingFlowCoordinator`, is annotated `@sealed` from `package:meta`. Not the
  `sealed` / `final` / `base` modifiers: those are enforced per library, so the
  implementation could not live in its own file and nothing could mock it. A
  test mock in another package adds `// ignore: subtype_of_sealed_class`.
- **Platform-specific behaviour sits behind an interface.** When the same
  platform difference would otherwise be checked in several places, or tangles
  the code it sits in, define an interface for it with one implementation per
  behaviour, and pick the implementation once, in a factory constructor that
  reads `rtc.webRtcCapabilities` (or the platform). Callers hold the interface
  instead of repeating `if (supported)`; a condition that is not about the
  platform (which track, which device) stays inside the implementations.
  Examples: `AdmMicrophoneMute` (`AppleAdmMicrophoneMute`,
  `NoAdmMicrophoneMute`) and `AudioInputSwitcher`. A single, simple check may
  read the capability directly, and so may a yes/no question such as
  `supportsAudioOutputSelection`, to show a control or refuse a request.
- **State must not allow impossible combinations.** When some combinations of
  fields cannot happen or mean nothing — `loaded` without `started`, a failed
  player that still reports `playing`, blank credentials next to an HLS grant
  — model the state as one type. Use an enum for steps that only move forward,
  a sealed class whose cases carry the data that exists only in that state,
  or one nullable object for fields that are set and cleared together. A
  method returns a small class, not a positional record. Facts that really
  are independent, such as a pause the user asked for and an autoplay block,
  stay separate fields. The same goes for Kotlin (sealed class) and Swift
  (enum with associated values).

## CI Runners

The `GetStream` organization's IP allow list refuses every GitHub API call made with a token from GitHub's standard
runners, reads included, and pushes with git. Checking out and OIDC (Codecov, pub.dev, the web deploys) work there. So
jobs that only check out, build and test run on `ubuntu-latest`; jobs that call the API or push run on the static-IP
group (`github-public-amd64`), billed per minute, and stay small — do the heavy work in a free job and hand the result
over. `legacy_version_analyze` gates on stream-core-flutter's reusable `detect_changes.yml`; the main and `webrtc` gates
keep `dorny/paths-filter`, with `token: ''` so it diffs with git, because they emit per-package and per-platform lists.
When a gate fails, the main and `webrtc` workflows' final checks (`sdk-verified`, `webrtc-verified`) fail too, while
`legacy_version_analyze`'s job still runs, since a skipped required check passes. `update_goldens` commits through
stream-core-flutter's `commit_artifact.yml`. Every action except stream-core-flutter's own (called at `@main`) is pinned to a commit SHA with its version in a comment, which
Dependabot keeps current on `main` and `v2`.
