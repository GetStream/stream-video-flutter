#!/usr/bin/env bash
# Phase 3 — leak checks, summary table, teardown.
cd "$(dirname "$0")" && . ./lib.sh || exit 1
load_env || exit 1

API="${ANDROID_API:-$(adb shell getprop ro.build.version.sdk | tr -d '\r')}"
echo "== finish =="

# A capture that died is picked up where it stopped, so the crash checks below read
# the whole run and not only the part before it died.
capture_alive logcat || start_logcat

# --- leaks -------------------------------------------------------------------
# Judged only now, when every ring is over. Polls rather than sampling once: a
# service still unwinding a moment after the last teardown is normal, and a
# single sample would report it as a leak.
assert_probe_clears "no-ring-service-leak" "no ringing foreground service left running" \
  ringing_service_foreground 25

assert_probe_clears "no-notif-leak" "no incoming call notification left posted" \
  incoming_notification_present 25

# Skipped only when install.sh recorded that Telecom is off. The probe reads the
# device, so with nothing recorded it is still worth asking.
if [ "${TELECOM_ENABLED:-1}" = "1" ]; then
  assert_probe_clears "no-telecom-leak" "no call left registered in the Telecom stack" \
    telecom_call_present 25
else
  skip "no-telecom-leak" "Telecom not enabled in the app config"
fi

# --- crashes ----------------------------------------------------------------
# Two targeted checks, not a general log trawl. The type cast is the regression that
# the initData return type caused, and it is invisible unless something looks for it.
#
# check_crashes <prefix> <capture> <log> <where>. Both pass on lines being absent, so
# they need a capture that ran and a log that holds the app's own output.
check_crashes() {
  local p="$1" capture="$2" log="$3" where="$4" name
  name=$(basename "$log")
  if ! capture_alive "$capture" || ! grep -q "flutter" "$log" 2>/dev/null; then
    fail "${p}no-channel-type-error" "no usable log capture$where; nothing was judged"
    fail "${p}no-native-crash" "no usable log capture$where; nothing was judged"
    return
  fi
  if grep -qE "is not a subtype of type" "$log"; then
    fail "${p}no-channel-type-error" "a platform channel type cast failed (see $name)"
  else
    pass "${p}no-channel-type-error" "no platform channel type errors$where"
  fi
  if app_crashed "$log"; then
    fail "${p}no-native-crash" "the app crashed (see $name)"
  else
    pass "${p}no-native-crash" "no native crashes$where"
  fi
}
check_crashes "" logcat "$ANDROID_LOG" ""

# --- the callee's second device (multi-device run) --------------------------
# Same leak and crash checks, against the device that only ever watched its ring
# being answered elsewhere. A ring it never released is exactly what this run is
# looking for, so it is judged here as well as per case.
if [ "${RING_MULTI_DEVICE:-0}" = "1" ] && [ -n "${RING_CALLEE2_SERIAL:-}" ]; then
  capture_alive callee2-logcat || start_callee2_logcat
  on_callee2 assert_probe_clears "dev2-no-ring-service-leak" \
    "no ringing foreground service left running on the second device" ringing_service_foreground 25
  on_callee2 assert_probe_clears "dev2-no-notif-leak" \
    "no incoming call notification left posted on the second device" incoming_notification_present 25
  if [ "${TELECOM_ENABLED:-1}" = "1" ]; then
    on_callee2 assert_probe_clears "dev2-no-telecom-leak" \
      "no call left registered in the second device's Telecom stack" telecom_call_present 25
  else
    skip "dev2-no-telecom-leak" "Telecom not enabled in the app config"
  fi
  check_crashes "dev2-" callee2-logcat "$CALLEE2_LOG" " on the second device"
  stop_callee2_logcat
  on_callee2 restore_device
fi

stop_logcat
stop_caller_logcat
restore_device

# --- summary ----------------------------------------------------------------
echo
DASH="--------------------------------------------------"
# Deduplicated on check id, keeping the LAST result. results.tsv is append-only and
# only truncated by preflight.sh, so a case that failed and was then retried leaves
# both lines behind — reporting every one of them counts historical attempts as
# current failures and makes a clean run look broken. A case that starts again also
# drops every row of its earlier attempt (begin_case), including checks the new
# attempt never reached or only writes when they fail.
DEDUPED="$RING_DIR/results-final.tsv"
awk -F'\t' '
  $1 == "INCOMPLETE" {
    s = substr($2, 5)                       # "case-<name>" -> "-<name>"
    for (id in last)
      if (length(id) > length(s) && substr(id, length(id) - length(s) + 1) == s) {
        delete last[id]; delete order[id]
      }
  }
  { last[$2] = $0; if (!($2 in order)) order[$2] = ++n }
  END { for (id in last) printf "%d\t%s\n", order[id], last[id] }' "$RESULTS" \
  | sort -n | cut -f2- >"$DEDUPED"

# Elsewhere ids carry a longer suffix and a dev2- prefix, so the column grows.
W=34
[ "${RING_MULTI_DEVICE:-0}" = "1" ] && W=50
printf "%-${W}s %-11s %s\n" "CHECK" "RESULT" "WHAT IT PROVES"
printf "%-${W}s %-11s %s\n" "$(printf "%.${W}s" "$DASH")" "$(printf '%.11s' "$DASH")" \
  "$(printf '%.44s' "$DASH")"
while IFS=$'\t' read -r result id desc; do
  [ -n "${id:-}" ] || continue
  printf "%-${W}s %-11s %s\n" "$id" "$result" "$desc"
done <"$DEDUPED"

P=$(grep -c '^PASS' "$DEDUPED" || true)
F=$(grep -c '^FAIL' "$DEDUPED" || true)
S=$(grep -c '^SKIP' "$DEDUPED" || true)
K=$(grep -c '^KNOWN-FAIL' "$DEDUPED" || true)
I=$(grep -c '^INCOMPLETE' "$DEDUPED" || true)
# ---- scenario matrix -------------------------------------------------------
# The per-check table above is the evidence; this is the answer. Worst result first:
#   FAIL        a check carrying the scenario's suffix failed
#   INCOMPLETE  its case-* row says it never ran to its end, or is missing
#   SKIP        the case ran but could not judge what it is about (skip_case)
#   KNOWN-FAIL  a check hit a known failure
#   PASS        none of these
# The count is checks that really passed out of all of them, so checks skipped for
# the platform (ring-fgs-* below API 37) show as the difference.
scenario_cell() {
  awk -F'\t' -v s="-$1" '
    $2 ~ (s "$") { total++; n[$1]++; if ($2 == "case" s) ran = $1 }
    END {
      if (!total) { printf "%-16s", "-"; exit }
      if (n["FAIL"]) v = "FAIL"
      else if (ran == "" || ran == "INCOMPLETE") v = "INCOMPLETE"
      else if (ran == "SKIP") v = "SKIP"
      else if (n["KNOWN-FAIL"]) v = "KNOWN-FAIL"
      else v = "PASS"
      printf "%-16s", v " " (n["PASS"] + 0) "/" total
    }' "$DEDUPED"
}

# matrix <case-suffix> <action...> — one row per app state, one column per action.
matrix() {
  local tail="$1" state action; shift
  echo
  printf '%-14s' ""
  for action in "$@"; do printf ' %-16s' "$action"; done; printf '\n'
  printf '%.14s' "$DASH"
  for action in "$@"; do printf ' %.16s' "$DASH"; done; printf '\n'
  for state in foreground background terminated; do
    printf '%-14s ' "$state"
    for action in "$@"; do
      scenario_cell "$state-$action$tail"; printf ' '
    done
    printf '\n'
  done
}

# A multi-device run only has elsewhere cases, and a regular run has none, so one
# matrix per run. The core suffix `-<state>-<action>` never matches an elsewhere
# id, which always ends in `-elsewhere`.
if [ "${RING_MULTI_DEVICE:-0}" = "1" ]; then
  echo
  echo "answered on the primary — did the second device stop ringing?"
  matrix "-elsewhere" accept decline
else
  matrix "" accept decline timeout cancel
fi

# Edge cases (edge.sh) are one row each: they do not split into a state and an
# action. Their ids all end in `-edge-<case>`; cases not run are left out.
EDGE_ROWS=""
for e in stale back-to-back two-rings doze outgoing reconnect gsm-ring gsm-hold gsm-decline; do
  if awk -F'\t' -v s="-edge-$e" '$2 ~ (s "$")' "$DEDUPED" | grep -q .; then
    EDGE_ROWS="$EDGE_ROWS $e"
  fi
done
if [ -n "$EDGE_ROWS" ]; then
  echo
  printf '%-14s %s\n' "edge case" "result"
  printf '%.14s %.16s\n' "$DASH" "$DASH"
  for e in $EDGE_ROWS; do
    printf '%-14s ' "$e"; scenario_cell "edge-$e"; printf '\n'
  done
fi

echo
echo "$P passed, $F failed, $S skipped, $K known-fail, $I incomplete"
echo "logs: $ANDROID_LOG   shots: $SHOTS"
[ "${RING_MULTI_DEVICE:-0}" = "1" ] && echo "second device log: $CALLEE2_LOG"

if [ "$API" -lt 37 ]; then
  echo
  echo "note: API $API — the Android 17 ringing foreground service was not exercised."
  echo "      Re-run on an API 37 emulator to cover ring-fgs-*."
fi

[ "$F" = "0" ] && [ "$I" = "0" ]
