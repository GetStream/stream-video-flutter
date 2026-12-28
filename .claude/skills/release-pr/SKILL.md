---
name: release-pr
description: >
  Open a release PR, for the stream_video packages (one shared version, tag stream-video-vX.Y.Z) or for one webrtc
  package (its own version, e.g. webrtc-flutter-vX.Y.Z): bumps the versions, finalises CHANGELOGs, updates the
  SDK size badges for stream-video, opens a PR against main.
disable-model-invocation: true
argument-hint: "[product] [version]"
arguments: [product, version]
allowed-tools:
  # Only what the steps need. Pushing, dispatching a workflow and opening the PR are left out so that they prompt.
  - Bash(git fetch origin main --tags)
  - Bash(git status *)
  - Bash(git diff *)
  - Bash(git log *)
  - Bash(git rev-parse *)
  - Bash(git branch --list *)
  - Bash(git tag --list *)
  - Bash(git ls-remote *)
  - Bash(git checkout --no-track -b release/*)
  - Bash(git add pubspec.yaml *)
  - Bash(git commit *)
  - Bash(gh auth status)
  - Bash(gh pr list *)
  - Bash(gh pr diff *)
  - Bash(gh run list *)
  - Bash(gh run view *)
  - Bash(gh run watch *)
  - Bash(melos bs)
  - Bash(melos list *)
  - Bash(melos run analyze:error)
  - Bash(melos run lint:pub)
  - Bash(which *)
  - Bash(grep *)
  - Read
  - Edit
  - Write
---

# release-pr

Opens a release PR for stream-video-flutter. Branch `release/<tag>` → base `main` →
title `chore(repo): release <product> v<X.Y.Z>`.

The repo releases two kinds of product, each under its own tag:

| Product | Packages | Version | Tag |
|---|---|---|---|
| `stream-video` | the seven `packages/stream_video*` packages | one shared `X.Y.Z` | `stream-video-vX.Y.Z` |
| `webrtc-flutter` | `webrtc/stream_webrtc_flutter` | its own | `webrtc-flutter-vX.Y.Z` |
| `dart-webrtc` | `webrtc/stream_dart_webrtc` | its own | `dart-webrtc-vX.Y.Z` |
| `webrtc-interface` | `webrtc/stream_webrtc_interface` | its own | `webrtc-interface-vX.Y.Z` |

Only `stream-video` keeps `stream` in its tag. A webrtc tag is the package name without its `stream_` prefix, in
kebab case; `release_publish.yml` adds the prefix back to find the package.

A webrtc package's version is not aligned with the others or with stream-video, and it can take a major bump on its
own. `stream_dart_webrtc` and `stream_webrtc_interface` are new on pub.dev and not published yet (`lint:pub`,
`release:pub` and `release_tag.yml` skip them): their first version is published by hand. Until then, refuse a
release of either, of `stream_webrtc_flutter` and of `stream-video`, which all depend on them, and tell the user.

`stream_video_hls` is one of the seven `stream-video` packages and takes the shared version bump, but it is not on
pub.dev yet either: `release_tag.yml`, `release_publish.yml` and the root `pubspec.yaml` skip it until its first
version is published by hand. Tell the user a `stream-video` release does not publish it.

`<tag>` below is `<product>-v<version>`, e.g. `stream-video-v2.0.0`.

**This skill only opens the PR.** After merge, tagging and pub.dev publishing happen via `release_tag.yml` +
`release_publish.yml` — automatic for both stable and pre-release.

If `$product` and `$version` are provided (e.g. `/release-pr stream-video 2.1.0` or
`/release-pr webrtc-flutter 4.0.1`), use them. A bare version (`/release-pr 2.1.0`) means `stream-video`.
Accept the package name too (`stream_webrtc_flutter` → `webrtc-flutter`). Strip any leading `v`. Otherwise ask
the user.

## Release types

| Type | Base | Version shape | Tagging |
|---|---|---|---|
| **Stable** | `main` | `X.Y.Z` | Auto via `release_tag.yml` on merge |
| **Pre-release** | `main` | `X.Y.Z-<name>.N` | Auto via `release_tag.yml` on merge (published as a GitHub pre-release) |

`app-distribute.yml` builds and distributes the dogfooding app — **not** a release. Don't use this skill for that.

## Inputs

1. **Product** — see the table above. Use `$product` if supplied, otherwise ask.
2. **Version** (`X.Y.Z` or `X.Y.Z-suffix`). Use `$version` if supplied, otherwise ask. Don't infer. A hyphen in the
   version makes it a pre-release. Before using it in any command, check that it matches
   `^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$`, the shape `release_publish.yml` accepts; if not,
   ask again.
3. **Previous tag** for the release-notes diff. Run `git tag --list '<product>-v*' --sort=-v:refname | head`; pick the
   most recent tag of the same train (stable = no hyphen in the version; pre-release = the same suffix prefix).
   stream-video releases before this tag scheme are plain `vX.Y.Z` tags: if no `stream-video-v*` tag of the train
   exists yet, use the most recent of those (`git tag --list 'v[0-9]*' --sort=-v:refname | head`). The first
   pre-release of a suffix has no earlier tag of its train: use the latest stable one.

Base is always `main` — no branch derivation needed.

## Pre-flight

Start with `git fetch origin main --tags`, then run these checks. **If any fail, stop the skill, surface the failing
check to the user, and do not try to auto-fix** (no stashing or deleting files, no force-pulling, no killing
processes).

- `git status --short` prints nothing. Untracked files count too.
- `which melos` succeeds.
- `gh auth status` succeeds.
- `git ls-remote --tags origin <tag>` and `git tag --list <tag>` print nothing.
- No earlier attempt exists: `git branch --list release/<tag>` and `git ls-remote --heads origin release/<tag>` print
  nothing, and `gh pr list --head release/<tag> --state all --json number,state,url` returns `[]`. If one does, show
  the user what is there and ask whether to continue from it or start over. Don't delete or reset a branch yourself.
- CI passed for the commit being released. Take the SHA from `git rev-parse origin/main`, then
  `gh run list --commit <sha> --event push --json name,status,conclusion,databaseId`. Runs still in progress: wait for
  them. A failure stops the skill, except `pana`, which isn't a required check: list its failed jobs with
  `gh run view <run-id> --json jobs` and ask the user whether to go on.
- stream-video only: the `sdk_size` run in that list succeeded, so the size benchmark matches what is released.

## Steps

### 1. Branch off main

```bash
git checkout --no-track -b release/<tag> origin/main
```

This also works in a worktree, where `git checkout main` fails if `main` is checked out elsewhere.

Then list what isn't on pub.dev yet:

```bash
melos list --no-published --no-private --long
```

`release_tag.yml` tags **every** unpublished version when the PR merges, whatever the PR's title says. If the list has
a package of another product, stop: tell the user this release would publish it too, and ask whether that is intended.
It is when this release depends on that version; otherwise the other product has to be released or reverted first.
Skip `stream_dart_webrtc`, `stream_webrtc_interface` and `stream_video_hls` here while `release_tag.yml` ignores them;
the rules above cover them.

### 2. Bump versions

Edit these by hand, then let `melos bs` propagate the rest.

**stream-video — edit:**

- Root `pubspec.yaml` — in the `melos.command.bootstrap.dependencies` block, bump all seven `stream_video*: ^<version>`
  entries. Locate with `grep -n "stream_video.*: \^" pubspec.yaml`.
- Each `packages/*/pubspec.yaml` (7 files) — set `version: <version>`. Do **not** touch the intra-package
  `stream_video*` constraints, `packages/*/example/pubspec.yaml`, or `dogfooding/pubspec.yaml` — bootstrap syncs all
  of those from the deps block, and sets the `dogfooding` app version to the SDK version without its suffix.

**A webrtc package — edit:**

- Its `webrtc/<package>/pubspec.yaml` — set `version: <version>`.
- Root `pubspec.yaml` — set its entry in the `melos.command.bootstrap.dependencies` block to `^<version>`. Bootstrap
  syncs that into the other webrtc packages and the stream_video packages that depend on it. Don't touch the
  stream_video versions.

**Then run:**

```bash
melos bs
```

`melos bs` does the rest:

- Propagates the root `pubspec.yaml` deps block into every workspace pubspec — each package's intra-package
  `stream_video*` constraints, every `packages/*/example/pubspec.yaml`, and `dogfooding/pubspec.yaml`.
- Fires the `command.bootstrap.hooks.post: melos run version:update` hook, which runs `tools/generate_version.dart`.
  It regenerates `streamVideoVersion` in `packages/stream_video/lib/globals.dart` and the dogfooding app version.
  (Don't hand-edit `globals.dart`.)
- Rewrites generated files that are tracked, such as `pubspec.lock` and the example apps' `*.xcconfig` and
  `generated_plugins.cmake`, and may create `Podfile`s. They are not part of a release; step 4 leaves them out.

Verify the diff shape matches the previous release PR of the same product. Find its number with:

```bash
gh pr list --search '"chore(repo): release <product>" in:title' --state merged --limit 5 --json number,title
```

Keep the inner quotes: without them the search returns nothing. (The first release of a product under this tag scheme
has none; for stream-video, search `'"chore(repo): release" in:title'` instead and take the latest `vX.Y.Z` one.)

Then compare:

```bash
git diff --stat
gh pr diff <prev-release-pr-number> --name-only   # for comparison
```

### 3. Finalise the CHANGELOGs

**A webrtc package:** only its own `webrtc/<package>/CHANGELOG.md`. Rename the top `[Unreleased]` section to
`[<version>] - <date>`, keeping the file's existing heading and date format. If there is no `[Unreleased]` section,
ask the user what goes in it; don't release a package with an empty section. Then skip to step 4.

**stream-video:** seven files: `packages/{stream_video, stream_video_flutter, stream_video_push_notification,
stream_video_noise_cancellation, stream_video_screen_sharing, stream_video_filters, stream_video_hls}/CHANGELOG.md`.

For each, **apply the first matching rule below** — it's a decision tree, not a sequence:

1. **The file starts with one or more `## Upcoming…` sections** (`## Upcoming`, `## Upcoming Changes`,
   `## Upcoming (major)`, `## Upcoming (minor)`) → make them one `## <version>` section. Keep the bullets and any
   intro paragraph. With several, merge the bullets under matching headings, the major section's first, and drop a
   bullet that an already released version below also lists.
2. **User-facing changes since `<prev-tag>`** — new APIs, bug fixes users would notice, deprecations. Check with
   `git log <prev-tag>..HEAD --oneline -- packages/<pkg>`. Add a `## <version>` header with bullets in the existing
   emoji-prefixed sections only, in this order: `### ⚠️ Breaking`, `### ⚠️ Deprecated`, `### ✅ Added`,
   `### 🔄 Changed`, `### 🐞 Fixed`. Don't invent new section names.
3. **No user-facing changes, but the package depends on `stream_video`** → add the dep-bump line:
   ```
   ## <version>

   - Updated `stream_video` dependency to [`<version>`](https://pub.dev/packages/stream_video/changelog).
   ```
4. **No user-facing changes and no `stream_video` dependency** → add the version-sync line:
   ```
   ## <version>

   - Sync version with `stream_video_flutter` <version>
   ```

Rules 3 and 4 are split by the **dependency**, not by how much changed. Internal-only churn (gradle bumps,
`analysis_options.yaml`, lints, test fixes) is not a user-facing change, so it does not promote a package to rule 2 —
it still lands on 3 or 4. Determine which with:

```bash
grep -l "^  stream_video:" packages/*/pubspec.yaml
```

The packages it lists get rule 3, the others rule 4. Go by its output, not by an earlier release: the dependencies
change.

Neither line is `- Minor bug fixes and improvements`. That wording has been used in past releases but says nothing
useful to an integrator — don't reach for it, and don't invent a third variant.

**Every package gets a `## <version>` header**, even if it's only a dep-bump line. Empty version sections and
missing headers both fail pana.

#### Then: mirror `stream_video` into `stream_video_flutter`

This runs **after** the decision tree, on top of whatever rule 1 or 2 produced for `stream_video_flutter`.

Integrators read `stream_video_flutter`'s CHANGELOG as the changelog for the release — most never open
`stream_video`'s. So `stream_video_flutter`'s `## <version>` section must be the **union**: every bullet from
`stream_video`'s `## <version>` section, plus `stream_video_flutter`'s own.

- Copy the bullets **verbatim**. Don't re-summarise, re-word, or attribute them to `stream_video`.
- Merge into matching emoji-prefixed sections. Within a section put `stream_video_flutter`'s own bullets first, then
  the ones carried over from `stream_video`.
- If `stream_video` has a section `stream_video_flutter` lacks, add it, following the section order already used in
  the file.
- Skip any bullet already present in `stream_video_flutter` — don't duplicate.
- `stream_video`'s own `## <version>` section is left as-is; this copies out of it, never into it.
- For a major version, ask first. Its two sections may be written as separate overviews, each with an intro and
  topic-labelled bullets, and the user may want them kept apart.

Verify: every bullet under `stream_video`'s `## <version>` appears under `stream_video_flutter`'s `## <version>`.

### 4. Commit

Commit before the checks: `lint:pub` fails on uncommitted changes to tracked files. Stage by path, never with
`git add -A`, `git add .` or `git add -u`: this repository is public, and `melos bs` leaves files that don't belong
in the commit.

**stream-video:**

```bash
git add pubspec.yaml dogfooding/pubspec.yaml packages/*/pubspec.yaml packages/*/example/pubspec.yaml \
  packages/*/CHANGELOG.md packages/stream_video/lib/globals.dart
```

**A webrtc package:**

```bash
git add pubspec.yaml dogfooding/pubspec.yaml packages/*/pubspec.yaml packages/*/example/pubspec.yaml \
  webrtc/*/pubspec.yaml webrtc/<package>/CHANGELOG.md
```

Then look at what is staged and what is left:

```bash
git diff --cached --stat
git status --short
```

Stop if a staged file has changes other than versions, constraints and changelog text. What is left should only be
output of `melos bs`, since the tree was clean before; stop and ask about anything else. Then commit, and restore the
tracked files that are left, by path:

```bash
git commit -m "chore(repo): release <product> v<version>"
git restore <path>...
```

One release commit. `release_tag.yml` runs for a commit on `main` whose message starts with `chore(repo): release`,
so keep that prefix. The tags come from the unpublished package versions, not from the message.

### 5. Sanity-check

```bash
melos run analyze:error
melos run lint:pub
```

`analyze:error` is the check CI requires; `analyze` also fails on infos. `lint:pub` is the same dry run
`release_publish.yml` does, so a warning here also stops the publish. If either fails, surface to the user and stop;
nothing has been pushed yet.

### 6. Generate the PR body

**A webrtc package:** the body is its `[<version>]` CHANGELOG section, as is. Write it to `/tmp/release-notes.md`
and go to step 7.

**stream-video:** the body **must be exactly what GitHub's release UI produces when you click "Generate release notes"** — no template
wrapper, no extra description, no CLA checkboxes. The "New Contributors" block GitHub auto-appends stays in; that's
part of the convention.

```bash
gh api repos/GetStream/stream-video-flutter/releases/generate-notes \
  -f tag_name=<tag> \
  -f previous_tag_name=<prev-tag> \
  -f target_commitish=main \
  --jq .body > /tmp/release-notes.md
```

- `tag_name`: the tag we'll create (need not exist yet).
- `previous_tag_name`: most recent tag of the same train.
- `target_commitish`: `main` — the notes should cover every commit between `previous_tag_name` and where the tag
  will land after merge.

Read the file once to skim. If a PR title looks wrong, report it to the user and don't edit it: the PR may be someone
else's. Once the title is fixed, re-run the API call; don't hand-edit `/tmp/release-notes.md`.

GitHub refuses a PR body over 65,536 characters, which the notes of a major version can reach. Check with
`wc -m /tmp/release-notes.md`; if it is over, ask the user what to leave out.

### 7. Ask before pushing

Nothing has left the machine so far. Show the user:

- `git show --stat HEAD`, and the new `## <version>` section of each changelog;
- any failing `pana` job or unpublished package they accepted earlier;
- what comes next: pushing the new branch `release/<tag>`, running `update_size_badges` on it (stream-video only), and
  opening the PR.

Wait for an explicit yes. If they ask for a change, make it, amend the commit, repeat steps 5 and 6 and ask again.

### 8. Push

```bash
git push -u origin release/<tag>
```

### 9. Update the SDK size badges (stream-video only)

The size badges in the root `README.md` show the latest `main` benchmark from the `sdk_size` workflow. The
`update_size_badges` workflow writes them and commits `chore(repo): update the SDK size badges` to the release branch.
Anyone releasing by hand runs the same workflow, from the Actions tab or with:

```bash
gh workflow run update_size_badges.yml --ref release/<tag> -f base_branch=main
```

Take the run id from the URL it prints. If it prints none, list the runs, and list them again until one shows up that
was created after the dispatch:

```bash
gh run list --workflow update_size_badges.yml --branch release/<tag> --limit 1 --json databaseId,status,createdAt
```

See the run through before opening the PR:

```bash
gh run watch <run-id> --exit-status
git pull --ff-only
```

If the badges already matched, the workflow commits nothing and the pull is a no-op. If the run fails, surface it to
the user and stop.

### 10. Open the PR

```bash
gh pr create \
  --base main \
  --head release/<tag> \
  --title "chore(repo): release <product> v<version>" \
  --body-file /tmp/release-notes.md
```

Return the PR URL and stop. Tagging is automatic on merge for both stable and pre-release — no manual tag step.

## After merge (FYI)

`release_tag.yml` tags every package version that isn't on pub.dev yet — one `stream-video-vX.Y.Z` tag for the
stream_video packages, one tag per webrtc package — and pushes them one at a time, in dependency order, with the bot
token. `release_publish.yml` runs per tag: it publishes that tag's packages with `melos run release:pub`, after
waiting for any in-workspace dependency to be live on pub.dev, and creates the GitHub release from the CHANGELOG
section (`stream_video_flutter`'s for stream-video). Hyphenated versions publish as pre-releases; only a stable
stream-video release is marked latest, and only it builds the prod dogfooding app.

## Don't

- **Never create a GitHub release** (`gh release create`, `POST /repos/.../releases`). Step 6 uses
  `generate-notes`, which is read-only. The release itself is created by `release_publish.yml` after the tag is
  pushed.
- **Never push a tag.** Tagging is automatic on merge.
- **Never run `melos run release:pub`.** That's the publish step, triggered by the workflow on tag push. Even if the
  user asks, refuse — running it locally publishes from an unreviewed working tree.
- **Never merge the PR.** Return the URL and stop.
