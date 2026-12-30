#!/usr/bin/env bash
# Finds commits on another stream-video-flutter branch that add or remove
# <symbol> under <path>, to name a commit to port when the compared ref lacks
# a change. Prints one commit per line; no output means no commit matched.
#
# Usage: find-port.sh <symbol> <path> <branch>
#
# <branch> has no default: not every branch has webrtc/. Fails when <path>
# doesn't exist on it. Run it after prepare-workspace.sh, one call at a time:
# parallel runs fetch into the same repository. Honors PARITY_WORKSPACE like
# prepare-workspace.sh.
set -euo pipefail

if [ "$#" -ne 3 ] || [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]; then
  echo "usage: $0 <symbol> <path> <branch>" >&2
  exit 2
fi
symbol="$1"
path="$2"
branch="$3"
source "$(dirname "${BASH_SOURCE[0]}")/workspace.sh"
flutter_dir="$workspace/stream-video-flutter"
history_dir="$workspace/stream-video-flutter-history.git"

if [[ "$branch" == -* ]] || ! git check-ref-format "refs/heads/$branch"; then
  echo "error: invalid branch: $branch" >&2
  exit 2
fi
if [ ! -d "$flutter_dir/.git" ]; then
  echo "error: $flutter_dir is missing; run prepare-workspace.sh first" >&2
  exit 1
fi
require_owned "$flutter_dir/.git" "$flutter_dir"

# A bare repository of its own, with full history: in the shallow checkout, the
# oldest fetched commit would look like it added everything. File contents are
# left out (blob:none), and git downloads the few the search needs.
if [ -e "$history_dir" ]; then
  require_owned "$history_dir" "$history_dir"
else
  git init --quiet --bare "$history_dir"
  mark_owned "$history_dir"
fi
git -C "$history_dir" config remote.origin.url "$(git -C "$flutter_dir" remote get-url origin)"
git -C "$history_dir" config remote.origin.pushurl "no-push://read-only"
git -C "$history_dir" fetch --quiet --no-tags --filter=blob:none origin \
  "+refs/heads/$branch:refs/heads/$branch"

if [ -z "$(git -C "$history_dir" ls-tree "refs/heads/$branch" -- "${path%/}")" ]; then
  echo "error: $path does not exist on $branch" >&2
  exit 1
fi
git -C "$history_dir" log "refs/heads/$branch" --oneline "-S$symbol" -- "$path"
