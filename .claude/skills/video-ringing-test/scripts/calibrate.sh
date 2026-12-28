#!/usr/bin/env bash
# Screenshots each step of the caller's Direct Call flow, so the coordinates in
# $RING_DIR/caller-coords.sh can be checked against the caller's real screen.
#
# Needed because Flutter does not publish a semantics tree to uiautomator unless
# an accessibility service is running, so the home screen and the Direct Call
# dialog cannot be addressed by resource id the way the native ringing UI can —
# they have to be tapped by coordinate, and a coordinate has to be verified.
#
# Run after install.sh, with the caller logged in. It places no call: the final
# Call button is not tapped. Without a coordinates file it writes the defaults
# first (write_default_caller_coords), which install.sh also does on its own.
cd "$(dirname "$0")" && . ./lib.sh
. "$RING_DIR/env.sh" 2>/dev/null || true
derive_pkg || exit 1

[ "$RING_CALLER_PLATFORM" = "android" ] || {
  echo "calibrate.sh only applies to RING_CALLER_PLATFORM=android." >&2
  echo "For the iOS caller, screenshot the simulator and correct the table in SKILL.md." >&2
  exit 2
}
[ -n "${RING_CALLER_SERIAL:-}" ] || { echo "FATAL: run preflight.sh first" >&2; exit 1; }

caller_geometry || exit 1
caller_calibrated || write_default_caller_coords || exit 1

echo "== calibrate: caller Direct Call flow on $RING_CALLER_SERIAL (${CW}x${CH}) =="

adbc shell pm list packages 2>/dev/null | grep -q "package:$ANDROID_PKG\$" || {
  echo "The app is not installed on the caller yet. Run install.sh, then this again." >&2
  exit 1
}

adbc shell am start -n "$(resolve_main_activity)" >/dev/null 2>&1; sleep 4
adbc shell input keyevent KEYCODE_ESCAPE >/dev/null 2>&1; sleep 1
tapc "$C_FEEDBACK_X" "$C_FEEDBACK_Y"; sleep 1
shotc "cal-1-home"
echo "  cal-1-home.png    — the logged-in home screen; 'Direct Call' is C_DIRECT"

tapc "$C_DIRECT_X" "$C_DIRECT_Y"; sleep 2
shotc "cal-2-dialog"
echo "  cal-2-dialog.png  — did the dialog open? its 'User IDs' field is C_DLG_FIELD"

tapc "$C_DLG_FIELD_X" "$C_DLG_FIELD_Y"; sleep 1
adbc shell input text "calibration_probe"; sleep 1
hide_keyboard_caller; sleep 1
shotc "cal-3-filled"
echo "  cal-3-filled.png  — is the id in the field? the 'Call' button is C_DLG_CALL"

adbc shell input keyevent KEYCODE_ESCAPE >/dev/null 2>&1

cat <<EOF

Values in $CALLER_COORDS (absolute caller pixels — measure on the screenshots,
which are at the caller's full resolution, and edit that file):

$(sed -n '/^C_/p' "$CALLER_COORDS")

Shots: $SHOTS
EOF
