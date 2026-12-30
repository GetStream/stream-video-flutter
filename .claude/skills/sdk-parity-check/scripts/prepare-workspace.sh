#!/usr/bin/env bash
# Prepares read-only checkouts of every repository the parity check reads, so
# the check never depends on anyone's local clones or on the branch the current
# checkout happens to be on. Each platform and Flutter ref has its own
# checkouts, so runs that differ in either can overlap.
#
# Every checkout has its push URL disabled. That only stops `git push origin`;
# the real guard against writes is a read-only GitHub token.
#
# Usage: prepare-workspace.sh <android|ios|js> <window> [flutter-ref]
#
# <window> is Nd, Nw, Nm (weeks are 7 days, months 30) or a literal
# YYYY-MM-DD, and is printed back as start_date.
#
# Environment overrides:
#   PARITY_WORKSPACE      where checkouts live (default: ~/.cache/stream-sdk-parity)
#   PARITY_FLUTTER_REF    Flutter branch to compare against (default: v2)
#   PARITY_SOURCE_REF     branch of the source SDK repo
#                         (default: develop for Android/iOS, main for JS)
#   PARITY_LINEAR_TEAM    Linear team, printed back as linear_team
#   PARITY_LINEAR_PROJECT Linear project, printed back as linear_project
#   PARITY_LINEAR_STATE   state of new issues (default: backlog)
#   PARITY_LINEAR_ASSIGNEE  assignee of new issues (default: me)
#
# Prints key=value lines for the skill to read.
set -euo pipefail

platform="${1:-}"
window="${2:-}"
flutter_ref="${3:-${PARITY_FLUTTER_REF:-v2}}"
workspace="${PARITY_WORKSPACE:-${XDG_CACHE_HOME:-$HOME/.cache}/stream-sdk-parity}"

usage() {
  echo "usage: $0 <android|ios|js> <Nd|Nw|Nm|YYYY-MM-DD> [flutter-ref]" >&2
  exit 2
}

case "$platform" in
  android) source_repo="GetStream/stream-video-android" default_source_ref=develop ;;
  ios) source_repo="GetStream/stream-video-swift" default_source_ref=develop ;;
  js) source_repo="GetStream/stream-video-js" default_source_ref=main ;;
  *) usage ;;
esac

start_date="$(python3 -I "$(dirname "${BASH_SOURCE[0]}")/start-date.py" "$window")" || usage
source_ref="${PARITY_SOURCE_REF:-$default_source_ref}"

# Refs reach git as arguments and refspecs, so allow plain branch names only.
for ref in "$flutter_ref" "$source_ref"; do
  if [[ "$ref" == [-+]* ]] || ! git check-ref-format "refs/heads/$ref"; then
    echo "error: invalid branch: $ref" >&2
    exit 2
  fi
done

# Clones on first use and moves an existing checkout to the latest tip of
# <ref>. Refuses to touch a checkout with local changes rather than discarding
# them. Disables pushing, so `git push origin` from the checkout fails. Extra
# arguments, such as `--depth 1`, go to both clone and fetch.
sync_repo() {
  local repo="$1" dir="$2" ref="$3"
  shift 3
  if [ -d "$dir/.git" ]; then
    if [ -n "$(git -C "$dir" status --porcelain)" ]; then
      echo "error: $dir has local changes; clean it or remove it" >&2
      exit 1
    fi
    git -C "$dir" fetch --quiet --no-tags "$@" origin "refs/heads/$ref"
    git -C "$dir" checkout --quiet --detach FETCH_HEAD
  else
    mkdir -p "$(dirname "$dir")"
    # --no-upstream: for a fork, gh otherwise adds an `upstream` remote and
    # fetches its full history.
    gh repo clone "$repo" "$dir" --no-upstream -- --quiet "$@" --single-branch --no-tags --branch "$ref"
    git -C "$dir" checkout --quiet --detach
  fi
  git -C "$dir" remote set-url --push origin "no-push://read-only"
}

run_dir="$workspace/$platform-${flutter_ref//\//-}"
flutter_dir="$run_dir/stream-video-flutter"
source_dir="$run_dir/$(basename "$source_repo")"

# Flutter comes with its full history, which find-port.sh searches.
sync_repo GetStream/stream-video-flutter "$flutter_dir" "$flutter_ref" &
flutter_job=$!
sync_repo "$source_repo" "$source_dir" "$source_ref" --depth 1 &
source_job=$!
failed=0
wait "$flutter_job" || failed=1
wait "$source_job" || failed=1
[ "$failed" -eq 0 ] || exit 1

# The WebRTC packages live in the Flutter repo, under webrtc/, from v2 on.
# Older branches, such as main, take the plugin from pub.dev instead.
webrtc_dir="$flutter_dir/webrtc"
if [ ! -f "$webrtc_dir/stream_webrtc_flutter/pubspec.yaml" ]; then
  echo "warning: $flutter_ref has no webrtc/ folder; WebRTC plugin code can't be checked" >&2
  webrtc_dir=""
fi

echo "run_dir=$run_dir"
echo "start_date=$start_date"
echo "source_repo=$source_repo"
echo "flutter_dir=$flutter_dir"
echo "flutter_ref=$flutter_ref"
echo "flutter_sha=$(git -C "$flutter_dir" rev-parse --short HEAD)"
echo "source_dir=$source_dir"
echo "source_sha=$(git -C "$source_dir" rev-parse --short HEAD)"
echo "webrtc_dir=$webrtc_dir"
echo "linear_team=${PARITY_LINEAR_TEAM:-}"
echo "linear_project=${PARITY_LINEAR_PROJECT:-}"
echo "linear_state=${PARITY_LINEAR_STATE:-backlog}"
echo "linear_assignee=${PARITY_LINEAR_ASSIGNEE:-me}"
