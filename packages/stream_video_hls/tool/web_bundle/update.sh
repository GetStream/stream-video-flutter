#!/usr/bin/env bash
# Rebuilds web_files of stream_video_hls, from the pinned hls.js version or
# after moving to another one.
#
#   melos run update:web_hls          # rebuild the pinned version
#   melos run update:web_hls -- 1.7.4 # move to another version
set -euo pipefail
cd "$(dirname "$0")"

if [[ $# -gt 0 ]]; then
  npm install --no-fund --no-audit --ignore-scripts --save-exact "hls.js@$1"
else
  npm ci --no-fund --no-audit --ignore-scripts
fi
npm run --silent build
echo "Rebuilt packages/stream_video_hls/web_files ($(cat ../../web_files/VERSION))."
