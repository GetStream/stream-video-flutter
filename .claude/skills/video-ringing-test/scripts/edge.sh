#!/usr/bin/env bash
# Phase 2 (edge cases) — rings that are not one app state and one action.
#
# Usage: edge.sh <case>
#
#   stale         the ring is withdrawn while the callee is offline; the push
#                 that arrives once it is back must not ring
#   back-to-back  a decline, then a new ring straight away from the same caller
#   two-rings     two rings in flight at once; cancelling one keeps the other
#   doze          the callee is in deep idle when the ring is placed
#   outgoing      the caller's own outgoing ring is a Telecom call, released
#                 when the callee declines
#   reconnect     restarting the app does not register the device again, and
#                 the next ring still shows once
#   gsm-ring      a ring while the callee is on a phone call
#   gsm-hold      a phone call answered during a Stream call, Telecom holds it
#   gsm-decline   a phone call that rings during a Stream call and is not
#                 answered
#
# Runs in the same single-callee setup as checks.sh, so it can follow the core
# cases in one run without another preflight or install. Every check id ends in
# `-edge-<case>`. The gsm-* cases drive the emulator console and need an
# emulator as the callee, which the skill always has.
cd "$(dirname "$0")" && . ./lib.sh || exit 1
load_env || exit 1
android_geometry >/dev/null || exit 1

NAME="${1:-}"
case "$NAME" in
  stale|back-to-back|two-rings|doze|outgoing|reconnect|gsm-ring|gsm-hold|gsm-decline) ;;
  *)
    echo "usage: edge.sh <stale|back-to-back|two-rings|doze|outgoing|reconnect|gsm-ring|gsm-hold|gsm-decline>" >&2
    exit 2 ;;
esac
CASE="edge-$NAME"

if [ "${RING_MULTI_DEVICE:-0}" = "1" ]; then
  echo "edge.sh does not run in a RING_MULTI_DEVICE=1 run — a second callee device rings" >&2
  echo "too and resolves its own copy. Re-run preflight.sh without it." >&2
  exit 2
fi
if [ "$RING_CALLER_PLATFORM" != "android" ]; then
  echo "edge.sh needs the scripted Android caller: its cases place, cancel and time rings" >&2
  echo "without waiting on a person. Re-run preflight.sh without RING_CALLER_PLATFORM=ios." >&2
  exit 2
fi

API="${ANDROID_API:-$(adb shell getprop ro.build.version.sdk | tr -d '\r')}"
if [ -n "${TELECOM_ENABLED:-}" ]; then
  TELECOM_ON="$TELECOM_ENABLED"
else
  TELECOM_ON=0; telecom_enabled_in_app && TELECOM_ON=1
fi

echo "== edge: $NAME =="
begin_case "$CASE"

capture_alive logcat || start_logcat
capture_alive caller-logcat || start_caller_logcat

# A case stopped halfway, by a failure or by Ctrl-C, must not leave the emulator
# offline, in forced idle or on a call: everything after it would fail for that.
FINISHED=0
put_back() {
  local rc=$? id
  trap - EXIT INT TERM
  if [ "$FINISHED" != "1" ]; then
    info "the case stopped early; putting the emulator back"
    callee_online
    adb shell dumpsys deviceidle unforce >/dev/null 2>&1
    keep_awake
    adb shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1
    gsm_hangup
    for id in "${CALL_ID:-}" "${FIRST_ID:-}" "${A_ID:-}" "${B_ID:-}"; do
      [ -n "$id" ] && cancel_ring "$id" >/dev/null 2>&1
    done
  fi
  exit "$rc"
}
# env.sh carries the previous cases' CALL_ID; this case has none yet.
CALL_ID=""
trap put_back EXIT
trap 'exit 130' INT TERM

# ---------------------------------------------------------------- helpers
# ring <label> — places a ring through Direct Call and waits until the callee
# shows it. Sets RING_START, RING_LOGMARK and CALL_ID for that ring. The label
# keeps the check ids of two rings in one case apart.
ring() {
  local label="$1" M id
  M=$(logline "$ANDROID_LOG")
  if ! ring_from_caller_app "$RING_CALLEE"; then
    fail "ring-placed-$label-$CASE" "the caller app could not create a ringing call"
    return 1
  fi
  if ! wait_probe incoming_notification_present 45; then
    fail "ring-delivered-$label-$CASE" "no incoming call notification within 45s of the ring"
    shot "err-$CASE-$label-delivery"
    return 1
  fi
  RING_START=$(date +%s)
  RING_LOGMARK=$(logline "$ANDROID_LOG")
  pass "ring-delivered-$label-$CASE" "the ring reached the device and was shown"
  # The id is read off the Dart line, which debugPrint can hold back for seconds.
  wait_log "$ANDROID_LOG" "callCid: default:" 20 "$M" || true
  id=$(tail -n "+$M" "$ANDROID_LOG" | grep -oE "callCid: default:[A-Za-z0-9_-]+" | tail -1 | sed 's/.*://')
  CALL_ID="$id"
  remember_call "$CALL_ID"
  return 0
}

# withdraw <check-id> <description> <call-id> — the caller cancels that ring, and the
# check passes once the callee has heard of it and nothing is shown any more. A ring
# also ends by itself after ~25s, so a cancel that was refused, or that the callee
# never logged, fails here instead of passing on the expiry.
withdraw() {
  local id="$1" desc="$2" cid="$3" M
  M=$(logline "$ANDROID_LOG")
  if ! caller_cancel_ring "$cid"; then
    fail "$id" "the caller's cancel was refused, so the ring's end proves nothing"
  elif ! wait_log "$ANDROID_LOG" \
      "ringing cancelled by the caller, cid: default:$cid|\[onIsCallDisconnected\].*cause=2" 20 "$M"; then
    fail "$id" "the callee never logged the caller's cancel (the ring may have ended on its own first)"
  else
    assert_probe_clears "$id" "$desc" incoming_notification_present 20
  fi
}

# Ends whatever this case left running, so the next case starts clean.
cleanup() {
  local id
  for id in "$@"; do [ -n "$id" ] && cancel_ring "$id" >/dev/null 2>&1; done
  sleep 3
}

# The caller app shows "We Value Your Feedback!" after every ended call;
# ring_from_caller_app dismisses it, but give it the moment to appear first.
settle_caller() { sleep 3; }

# ---------------------------------------------------------------- cases
case "$NAME" in

  stale)
    # The callee is offline while the call rings and is withdrawn. FCM
    # holds the push and delivers it when the callee is back, by which time the
    # call is over: the SDK has to look the call up before ringing and drop it.
    launch_app; background_app
    callee_offline
    if wait_probe_clears callee_has_network 15; then
      pass "offline-$CASE" "the callee has no network"
    else
      fail "offline-$CASE" "the callee still had a network; the push would not be held"
      callee_online; exit 1
    fi
    M=$(logline "$ANDROID_LOG")
    CM=$(logline "$CALLER_LOG")
    if ! ring_from_caller_app "$RING_CALLEE"; then
      fail "ring-placed-$CASE" "the caller app could not create a ringing call"
      callee_online; exit 1
    fi
    pass "ring-placed-$CASE" "the caller rang the offline callee"
    # The call id comes from the caller here: the callee cannot log it yet.
    wait_log "$CALLER_LOG" "callCid: default:" 15 "$CM" || true
    CALL_ID=$(tail -n "+$CM" "$CALLER_LOG" | grep -oE "callCid: default:[A-Za-z0-9_-]+" | tail -1 | sed 's/.*://')
    remember_call "$CALL_ID"
    sleep 5
    if [ -n "$CALL_ID" ] && caller_cancel_ring "$CALL_ID"; then
      pass "cancel-sent-$CASE" "the caller withdrew the ring while the callee was offline"
    else
      fail "cancel-sent-$CASE" "could not cancel the ring (call id '${CALL_ID:-none}')"
      callee_online; exit 1
    fi
    sleep 3
    callee_online
    wait_probe callee_has_network 30 || info "the callee's network took over 30s to return"
    # 40s covers FCM's redelivery after the network returns. Only this call's own
    # `call.ring` push counts: a missed-call push, or one for another call, says
    # nothing about whether a stale ring is dropped.
    if wait_log "$ANDROID_LOG" "handleRingingFlowNotifications\] payload: .*(call\.ring[,}].*default:$CALL_ID[,}]|default:$CALL_ID[,}].*call\.ring[,}])" 40 "$M"; then
      pass "stale-push-arrived-$CASE" "the held push reached the app once it was back online"
      if wait_probe incoming_notification_present 10; then
        fail "stale-no-ring-$CASE" "a ring for a call that had already ended was shown"
        shot "err-$CASE-rang"
      elif wait_log "$ANDROID_LOG" "getCallRingingState\] state" 10 "$M"; then
        pass "stale-no-ring-$CASE" "the SDK looked the withdrawn call up and did not ring"
      else
        # A lookup that failed also ends in "no ring", but not because of the state.
        skip "stale-no-ring-$CASE" "the SDK never read the call's state, so nothing can be judged"
        UNJUDGED="the SDK never read the call's state"
      fi
    else
      skip "stale-push-arrived-$CASE" "FCM did not redeliver the push within 40s, so nothing can be judged"
      skip "stale-no-ring-$CASE" "no push arrived to judge"
      UNJUDGED="FCM did not redeliver the push"
    fi
    cleanup "$CALL_ID"
    ;;

  back-to-back)
    # A new ring straight after a declined one, in one process. The second
    # must not be swallowed as a repeat of the first, and must be its own call.
    launch_app; background_app
    ring first || exit 1
    FIRST_ID="$CALL_ID"
    if decline_ring; then
      pass "decline-first-$CASE" "the first ring was declined"
    else
      fail "decline-first-$CASE" "could not decline the first ring"
    fi
    settle_caller
    unset RING_START RING_LOGMARK
    ring second || { cleanup "$FIRST_ID"; exit 1; }
    if [ -n "$CALL_ID" ] && [ "$CALL_ID" != "$FIRST_ID" ]; then
      pass "second-is-new-$CASE" "the second ring is a new call ($CALL_ID)"
    else
      fail "second-is-new-$CASE" "the second ring did not carry a new call id ('$FIRST_ID' then '${CALL_ID:-none}')"
    fi
    if accept_ring; then
      pass "accept-second-$CASE" "the second ring was accepted"
    else
      fail "accept-second-$CASE" "could not accept the second ring"; shot "err-$CASE-accept"
    fi
    cleanup "$FIRST_ID" "$CALL_ID"
    ;;

  two-rings)
    # Two rings in flight at once, both created over REST by the caller user
    # (see rest_ring). Both have to reach the app, withdrawing one must not end
    # the other, and nothing may be left once both are withdrawn.
    #
    # Not one of them through Direct Call: the caller app, mid-ring, saw the
    # second call its own user created and cancelled its outgoing ring, so the
    # first ring ended for the harness's reason. With both over REST the caller
    # app stays idle on its home screen.
    #
    # Judged in Dart, not on Telecom or the shade. On API 37 Telecom kept one
    # ringing call from the app and the shade one incoming notification, for two
    # rings that both reached Dart. Whether each ring should be its own system
    # call is a product question, so those counts are KNOWN-FAIL, not FAIL.
    launch_app; background_app
    A_ID="ring-edge-a-$(date +%s)"
    B_ID="ring-edge-b-$(date +%s)"
    remember_call "$A_ID"; remember_call "$B_ID"
    M=$(logline "$ANDROID_LOG")
    if rest_ring "$A_ID" && wait_probe incoming_notification_present 45; then
      pass "ring-delivered-first-$CASE" "the first ring reached the device and was shown"
    else
      fail "ring-delivered-first-$CASE" "the first ring was not shown within 45s"
      cleanup "$A_ID"; exit 1
    fi
    if rest_ring "$B_ID"; then
      pass "ring-placed-second-$CASE" "a second ringing call was created while the first rang"
    else
      fail "ring-placed-second-$CASE" "the coordinator refused the second ringing call"
      cleanup "$A_ID"; exit 1
    fi
    if wait_log "$ANDROID_LOG" "ActionCallIncoming.*default:$B_ID" 20 "$M" \
       && tail -n "+$M" "$ANDROID_LOG" | grep -qE "ActionCallIncoming.*default:$A_ID"; then
      pass "both-in-dart-$CASE" "both rings reached the app as incoming calls"
    else
      fail "both-in-dart-$CASE" "not both rings reached the app as incoming calls"
    fi
    sleep 2
    N=$(incoming_notification_count); C=$(app_call_count)
    if [ "$N" -ge 2 ]; then
      pass "two-notifs-$CASE" "each ring has its own incoming notification"
    else
      known "two-notifs-$CASE" "$N incoming notification(s) for two rings in flight (API $API)"
    fi
    if [ "$TELECOM_ON" = "1" ]; then
      if [ "$C" -ge 2 ]; then
        pass "two-telecom-$CASE" "each ring is its own Telecom call"
      else
        known "two-telecom-$CASE" "$C Telecom call(s) for two rings in flight (API $API)"
      fi
    fi
    # Withdraw the second; the first must go on ringing until its own end.
    CM=$(logline "$ANDROID_LOG")
    if ! caller_cancel_ring "$B_ID"; then
      fail "one-cancelled-$CASE" "the cancel of the second ring was refused; nothing was judged"
    elif ! wait_log "$ANDROID_LOG" "ringing cancelled by the caller, cid: default:$B_ID" 15 "$CM"; then
      fail "one-cancelled-$CASE" "the callee never logged the cancel of the second ring"
    elif sleep 4; tail -n "+$CM" "$ANDROID_LOG" | grep -E "default:$A_ID" \
         | grep -qE "ringing cancelled|\[reject\]|\[leave\] reason|unregisterCall"; then
      fail "one-cancelled-$CASE" "withdrawing the second ring ended the first as well"
    elif incoming_notification_present; then
      pass "one-cancelled-$CASE" "withdrawing the second ring left the first ringing"
    else
      fail "one-cancelled-$CASE" "nothing rings after withdrawing only the second ring"
      shot "err-$CASE-one"
    fi
    withdraw "both-cleared-$CASE" "withdrawing the other ends it too" "$A_ID"
    if [ "$TELECOM_ON" = "1" ]; then
      assert_probe_clears "telecom-cleared-$CASE" "no Telecom call left for either ring" \
        app_telecom_call_present 15
    fi
    cleanup "$A_ID" "$B_ID"
    ;;

  doze)
    # A killed app on a device in deep idle. Stream's ring pushes are high
    # priority, which FCM delivers through Doze.
    kill_app || { fail "state-$CASE" "could not kill the app"; exit 1; }
    adb shell dumpsys deviceidle enable >/dev/null 2>&1
    adb shell input keyevent KEYCODE_SLEEP >/dev/null 2>&1
    sleep 2
    adb shell dumpsys deviceidle force-idle >/dev/null 2>&1
    if adb shell dumpsys deviceidle get deep 2>/dev/null | tr -d '\r' | grep -q IDLE; then
      pass "idle-$CASE" "the callee is in deep idle"
    else
      fail "idle-$CASE" "could not put the callee into deep idle"
    fi
    ring idle; DELIVERED=$?
    adb shell dumpsys deviceidle unforce >/dev/null 2>&1
    adb shell dumpsys deviceidle disable >/dev/null 2>&1
    adb shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1
    if [ "$DELIVERED" = "0" ]; then
      pid_of_app >/dev/null && pass "cold-start-$CASE" "the push started the app in deep idle" \
        || fail "cold-start-$CASE" "no app process after the push"
      withdraw "cleared-$CASE" "the ring ends when the caller withdraws it" "$CALL_ID"
    fi
    cleanup "${CALL_ID:-}"
    ;;

  outgoing)
    # The caller app reports its outgoing ring to Telecom
    # (AndroidPushConfiguration.reportOutgoingCalls, on in dogfooding), and
    # releases it when the callee declines. The caller is the device under test.
    if [ "$TELECOM_ON" != "1" ]; then
      skip "caller-telecom-live-$CASE" "Telecom not enabled in the app config"
      skip "caller-telecom-ended-$CASE" "Telecom not enabled in the app config"
      skip_case "Telecom not enabled in the app config"; FINISHED=1
      exit 0
    fi
    launch_app; background_app
    ring out || exit 1
    if wait_probe caller_telecom_call_present 15; then
      pass "caller-telecom-live-$CASE" "the caller's outgoing ring is a live Telecom call"
    else
      fail "caller-telecom-live-$CASE" "the caller's outgoing ring never reached Telecom"
    fi
    CM=$(logline "$CALLER_LOG")
    if decline_ring; then
      pass "decline-$CASE" "the callee declined"
    else
      fail "decline-$CASE" "could not decline on the callee"
    fi
    if wait_probe_clears caller_telecom_call_present 20; then
      pass "caller-telecom-ended-$CASE" "the caller's Telecom call ended with the decline"
    else
      fail "caller-telecom-ended-$CASE" "the caller's Telecom call outlived the decline"
    fi
    settle_caller
    cleanup "$CALL_ID"
    ;;

  reconnect)
    # The registrar remembers the token it registered, so starting the app
    # again connects without another createDevice. Three restarts, then one
    # ring that has to show exactly once.
    M=$(logline "$ANDROID_LOG")
    for i in 1 2 3; do
      if ! kill_app; then
        fail "no-reregister-$CASE" "could not kill the app for restart $i; nothing was judged"
        exit 1
      fi
      LMARK=$(logline "$ANDROID_LOG")
      launch_app
      if ! wait_log "$ANDROID_LOG" "$CONNECTED_PAT" 30 "$LMARK"; then
        fail "no-reregister-$CASE" "the app did not reconnect after restart $i; nothing was judged"
        exit 1
      fi
      sleep 3
    done
    CREATES=$(tail -n "+$M" "$ANDROID_LOG" | grep -cE "\[createDevice\] input" || true)
    if [ "${CREATES:-0}" -eq 0 ]; then
      pass "no-reregister-$CASE" "three restarts connected again without registering the device again"
    else
      fail "no-reregister-$CASE" "$CREATES createDevice call(s) across three restarts with an unchanged token"
    fi
    background_app
    ring after || exit 1
    sleep 5
    N=$(incoming_notification_count)
    if [ "$N" -eq 1 ]; then
      pass "single-notif-$CASE" "the ring is shown once"
    else
      fail "single-notif-$CASE" "$N incoming notifications for one ring"
      shot "err-$CASE-notifs"
    fi
    caller_cancel_ring "$CALL_ID" || true
    cleanup "$CALL_ID"
    ;;

  gsm-ring)
    # A ring while the callee is on a phone call. It still has to show, a
    # decline must leave the phone call alone.
    launch_app; background_app
    if gsm_outgoing_active; then
      pass "phone-call-$CASE" "the callee is on a phone call"
    else
      fail "phone-call-$CASE" "could not set up a phone call ($(phone_call_state))"
      gsm_hangup; exit 1
    fi
    ring during || { gsm_hangup; exit 1; }
    RMARK=$(logline "$ANDROID_LOG")
    if decline_ring; then
      pass "decline-$CASE" "declined the ring during the phone call"
    else
      fail "decline-$CASE" "could not decline the ring during the phone call"; shot "err-$CASE-decline"
    fi
    sleep 3
    if gsm_active; then
      pass "phone-call-kept-$CASE" "the phone call is still active after the decline"
    else
      fail "phone-call-kept-$CASE" "the phone call did not survive the decline ($(phone_call_state))"
    fi
    gsm_hangup
    cleanup "$CALL_ID"
    ;;

  gsm-hold|gsm-decline)
    # A phone call arrives during an accepted Stream call. Answered (gsm-hold),
    # Telecom holds the Stream call to make room, and the SDK leaves a call
    # Telecom holds: Telecom never resumes it by itself. Not answered
    # (gsm-decline), the Stream call has to carry on untouched.
    if [ "$TELECOM_ON" != "1" ]; then
      skip "stream-call-$CASE" "Telecom not enabled in the app config; these cases are about Telecom"
      skip_case "Telecom not enabled in the app config"; FINISHED=1
      exit 0
    fi
    launch_app; background_app
    ring call || exit 1
    if accept_ring && wait_log "$ANDROID_LOG" "sfuJoinResponse" 30 "$RING_LOGMARK"; then
      pass "stream-call-$CASE" "the callee is in a Stream call"
    else
      fail "stream-call-$CASE" "could not get into a Stream call"; cleanup "$CALL_ID"; exit 1
    fi
    wait_probe app_call_active 10 || info "Telecom shows no active call for the app before the phone call"
    HMARK=$(logline "$ANDROID_LOG")
    gsm_incoming
    if wait_probe gsm_ringing 15; then
      pass "phone-rings-$CASE" "a phone call rings during the Stream call"
    else
      fail "phone-rings-$CASE" "the phone call never rang ($(phone_call_state))"; gsm_hangup; cleanup "$CALL_ID"; exit 1
    fi
    if [ "$NAME" = "gsm-hold" ]; then
      if answer_ringing_phone_call; then
        pass "phone-answered-$CASE" "the phone call was answered"
      else
        fail "phone-answered-$CASE" "could not answer the phone call ($(phone_call_state))"
        gsm_hangup; cleanup "$CALL_ID"; exit 1
      fi
      if wait_log "$ANDROID_LOG" "ActionCallToggleHold received.*isOnHold=true" 20 "$HMARK"; then
        pass "hold-reported-$CASE" "Telecom's hold reached Dart"
      else
        fail "hold-reported-$CASE" "no hold reached Dart after the phone call was answered"
      fi
      if wait_log "$ANDROID_LOG" "\[leave\] reason: .*Call put on hold" 20 "$HMARK"; then
        pass "held-call-left-$CASE" "the SDK left the Stream call Telecom held"
      else
        fail "held-call-left-$CASE" "the Stream call was not left after Telecom held it"
      fi
      assert_probe_clears "telecom-released-$CASE" "the app's held call is gone from Telecom" \
        app_telecom_call_present 20
      gsm_hangup
    else
      sleep 5
      gsm_hangup
      wait_probe gsm_gone 10 || true
      sleep 5
      if tail -n "+$HMARK" "$ANDROID_LOG" | grep -qE "ActionCallToggleHold received.*isOnHold=true|\[leave\] reason"; then
        fail "stream-call-kept-$CASE" "an unanswered phone call held or ended the Stream call"
      else
        pass "stream-call-kept-$CASE" "the Stream call carried on through a phone call that was not answered"
      fi
      assert_probe "telecom-kept-$CASE" "the Stream call is still active in Telecom" app_call_active 5
    fi
    cleanup "$CALL_ID"
    ;;
esac

# Nothing of this case may still ring.
assert_probe_clears "no-ring-left-$CASE" "no incoming call notification left behind" \
  incoming_notification_present 25
if [ "$API" -ge 37 ]; then
  assert_probe_clears "ring-fgs-stopped-$CASE" "ringing foreground service stopped" \
    ringing_service_foreground 30
fi

shot "40-$CASE-done"
if [ -n "${UNJUDGED:-}" ]; then skip_case "$UNJUDGED"; else end_case; fi
FINISHED=1
echo "OK edge/$NAME"
