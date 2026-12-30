#!/usr/bin/env bash
# Finds commits on another stream-video-flutter branch that add or remove
# <symbol> under <path>, to name a commit to port when the compared ref lacks
# a change. Reads only the checkout made by prepare-workspace.sh.
#
# Usage: find-port.sh <flutter_dir> <symbol> <path> [branch]
#
# <flutter_dir> is the value prepare-workspace.sh printed, <path> is relative
# to the repo root, and <branch> defaults to main. No output means no commit
# matches; a path the branch never had is an error.
set -euo pipefail

flutter_dir="${1:-}"
symbol="${2:-}"
path="${3:-}"
branch="${4:-main}"

if [ -z "$flutter_dir" ] || [ -z "$symbol" ] || [ -z "$path" ]; then
  echo "usage: $0 <flutter_dir> <symbol> <path> [branch]" >&2
  exit 2
fi
if [[ "$branch" == [-+]* ]] || ! git check-ref-format "refs/heads/$branch"; then
  echo "error: invalid branch: $branch" >&2
  exit 2
fi
if [ ! -d "$flutter_dir/.git" ]; then
  echo "error: $flutter_dir is missing; run prepare-workspace.sh first" >&2
  exit 1
fi

ref="refs/remotes/origin/$branch"
if ! git -C "$flutter_dir" fetch --quiet --no-tags origin "+refs/heads/$branch:$ref"; then
  # Subagents run this in parallel, and only one of them can update the ref.
  git -C "$flutter_dir" rev-parse --quiet --verify "$ref" >/dev/null || exit 1
  echo "warning: could not update $branch; using the copy fetched earlier" >&2
fi

if [ -z "$(git -C "$flutter_dir" log -1 --format=%h "$ref" -- "$path")" ]; then
  echo "error: $path never existed on $branch" >&2
  exit 1
fi
git -C "$flutter_dir" log "$ref" --format='%h %cs %s' "-S$symbol" -- "$path"
