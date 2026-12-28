#!/usr/bin/env bash
# Prepares shallow, read-only checkouts of every repository the WebRTC parity
# check reads, so the check never depends on anyone's local clones or on the
# branch the current checkout happens to be on.
#
# Every checkout has its push URL disabled. That only stops `git push origin`;
# the real guard against writes is a read-only GitHub token.
#
# Usage: prepare-workspace.sh <flutter-webrtc|dart-webrtc|webrtc-interface|all> <window> [flutter-ref]
#
# <window> is Nd, Nw, Nm (weeks are 7 days, months 30) or a literal
# YYYY-MM-DD, and is printed back as start_date.
#
# Environment overrides:
#   PARITY_WORKSPACE      where checkouts live (default: ~/.cache/stream-webrtc-parity);
#                         an absolute path outside any git repository
#   PARITY_FLUTTER_REF    stream-video-flutter branch to compare against (default: v2)
#   PARITY_SOURCE_REF     branch of the upstream repos (default: main)
#   PARITY_LINEAR_TEAM, PARITY_LINEAR_PROJECT, PARITY_LINEAR_STATE,
#   PARITY_LINEAR_ASSIGNEE
#                         where issues go; only printed back, as linear_*
#
# Prints key=value lines for the skill to read. For each upstream repo <key>
# (flutter_webrtc, dart_webrtc, webrtc_interface) it prints <key>_repo,
# <key>_dir, <key>_sha and <key>_local_dir, the in-repo package it maps to.
set -euo pipefail

target="${1:-}"
window="${2:-}"
flutter_ref="${3:-${PARITY_FLUTTER_REF:-v2}}"
source_ref="${PARITY_SOURCE_REF:-main}"
source "$(dirname "${BASH_SOURCE[0]}")/workspace.sh"

usage() {
  echo "usage: $0 <flutter-webrtc|dart-webrtc|webrtc-interface|all> <Nd|Nw|Nm|YYYY-MM-DD> [flutter-ref]" >&2
  exit 2
}

[ "$#" -le 3 ] || usage

case "$target" in
  flutter-webrtc) keys="flutter_webrtc" ;;
  dart-webrtc) keys="dart_webrtc" ;;
  webrtc-interface) keys="webrtc_interface" ;;
  all) keys="flutter_webrtc dart_webrtc webrtc_interface" ;;
  *) usage ;;
esac

start_date="$(python3 -I "$(dirname "${BASH_SOURCE[0]}")/start-date.py" "$window")" || usage

for ref in "$flutter_ref" "$source_ref"; do
  if [[ "$ref" == -* ]] || ! git check-ref-format "refs/heads/$ref"; then
    echo "error: invalid branch: $ref" >&2
    exit 2
  fi
done

# Upstream repo and the in-repo package it was forked into.
upstream_repo() {
  case "$1" in
    flutter_webrtc) echo "flutter-webrtc/flutter-webrtc" ;;
    dart_webrtc) echo "flutter-webrtc/dart-webrtc" ;;
    webrtc_interface) echo "flutter-webrtc/webrtc-interface" ;;
  esac
}
local_package() {
  case "$1" in
    flutter_webrtc) echo "webrtc/stream_webrtc_flutter" ;;
    dart_webrtc) echo "webrtc/stream_dart_webrtc" ;;
    webrtc_interface) echo "webrtc/stream_webrtc_interface" ;;
  esac
}

# Clones on first use and moves an existing checkout to the latest tip of
# <ref>. Refuses to touch a repository the skill didn't create, or a checkout
# with local changes. Disables pushing, so `git push origin` from the checkout fails.
sync_repo() {
  local repo="$1" dir="$2" ref="$3"
  if [ -e "$dir" ]; then
    require_owned "$dir/.git" "$dir"
    if [ -n "$(git -C "$dir" status --porcelain)" ]; then
      echo "error: $dir has local changes; clean it or remove it" >&2
      exit 1
    fi
    git -C "$dir" fetch --quiet --no-tags --depth 1 origin "$ref"
    git -C "$dir" checkout --quiet --detach FETCH_HEAD
  else
    mkdir -p "$(dirname "$dir")"
    # --no-upstream: for a fork, gh otherwise adds an `upstream` remote and
    # fetches its full history.
    gh repo clone "$repo" "$dir" --no-upstream -- --quiet --depth 1 --single-branch --no-tags --branch "$ref"
    mark_owned "$dir/.git"
    git -C "$dir" checkout --quiet --detach
  fi
  git -C "$dir" remote set-url --push origin "no-push://read-only"
}

flutter_dir="$workspace/stream-video-flutter"
sync_repo GetStream/stream-video-flutter "$flutter_dir" "$flutter_ref"

echo "workspace=$workspace"
echo "start_date=$start_date"
echo "flutter_dir=$flutter_dir"
echo "flutter_ref=$flutter_ref"
echo "flutter_sha=$(git -C "$flutter_dir" rev-parse --short HEAD)"
echo "linear_team=${PARITY_LINEAR_TEAM:-}"
echo "linear_project=${PARITY_LINEAR_PROJECT:-}"
echo "linear_state=${PARITY_LINEAR_STATE:-backlog}"
echo "linear_assignee=${PARITY_LINEAR_ASSIGNEE:-me}"

for key in $keys; do
  repo="$(upstream_repo "$key")"
  dir="$workspace/$(basename "$repo")"
  local_dir="$flutter_dir/$(local_package "$key")"
  if [ ! -f "$local_dir/pubspec.yaml" ]; then
    echo "error: $(local_package "$key") does not exist on $flutter_ref" >&2
    exit 1
  fi
  sync_repo "$repo" "$dir" "$source_ref"
  echo "${key}_repo=$repo"
  echo "${key}_dir=$dir"
  echo "${key}_sha=$(git -C "$dir" rev-parse --short HEAD)"
  echo "${key}_local_dir=$local_dir"
done
