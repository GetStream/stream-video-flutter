# Sourced by the other scripts. Sets $workspace and keeps every git command
# inside it, so a run can't change a repository the skill didn't create.

# An inherited GIT_DIR or GIT_WORK_TREE, as in a git hook, would point the
# commands below at the caller's repository, even with `git -C`.
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

# Don't run the hooks the user configured for their own repositories.
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.hooksPath GIT_CONFIG_VALUE_0=/dev/null

workspace="${PARITY_WORKSPACE:-${XDG_CACHE_HOME:-$HOME/.cache}/stream-webrtc-parity}"
if [[ "$workspace" != /* ]]; then
  echo "error: the workspace must be an absolute path: $workspace" >&2
  exit 2
fi

# A workspace inside a repository would add files to it.
if [ -n "${PARITY_WORKSPACE:-}" ]; then
  parent="$workspace"
  while [ ! -d "$parent" ]; do parent="$(dirname "$parent")"; done
  if git -C "$parent" rev-parse --git-dir >/dev/null 2>&1; then
    echo "error: PARITY_WORKSPACE is inside a git repository: $workspace" >&2
    exit 2
  fi
fi

# Never fall back to a repository above the workspace.
export GIT_CEILING_DIRECTORIES="$workspace"

# The scripts mark each repository they create, and touch no other: the
# workspace may be a folder that holds someone's own clones.
mark_owned() { touch "$1/stream-webrtc-parity"; }
require_owned() {
  if [ -L "$2" ] || [ ! -f "$1/stream-webrtc-parity" ]; then
    echo "error: $2 wasn't created by this skill, so it is left alone;" \
      "use an empty PARITY_WORKSPACE" >&2
    exit 1
  fi
}
