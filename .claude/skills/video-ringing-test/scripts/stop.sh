#!/usr/bin/env bash
# Teardown for an abandoned run. Logs and screenshots are kept.
cd "$(dirname "$0")" && . ./lib.sh || exit 1
load_env || exit 1

stop_logcat
stop_caller_logcat

# End anything still ringing, so the next run does not start with a live call
# from this one. Best effort: the call ids come from env.sh.
grep '^CALL_ID=' "$RING_DIR/env.sh" | sed 's/^CALL_ID=//' | while read -r cid; do
  [ -n "$cid" ] && cancel_ring "$cid" >/dev/null 2>&1 || true
done

restore_callee() {
  adb shell am force-stop "$ANDROID_PKG" >/dev/null 2>&1 || true
  restore_device
}
restore_callee

if [ "${RING_MULTI_DEVICE:-0}" = "1" ] && [ -n "${RING_CALLEE2_SERIAL:-}" ]; then
  stop_callee2_logcat
  on_callee2 restore_callee
fi

echo "stopped. logs kept in $RING_DIR"
