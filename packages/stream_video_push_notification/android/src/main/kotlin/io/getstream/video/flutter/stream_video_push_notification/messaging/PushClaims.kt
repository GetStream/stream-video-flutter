package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import androidx.annotation.VisibleForTesting
import io.getstream.video.flutter.stream_video_push_notification.background.PushOutcome

/**
 * Which Stream pushes the plugin took on, and what became of them, so the app's own Firebase
 * handler handles a push only when the plugin does not: one it never took, or released.
 *
 * Keyed by the push's type and call cid, which both handlers see; the plugin takes a push on
 * before Firebase's own isolate can ask, since its receiver runs first. Main thread only.
 */
internal class PushClaims @VisibleForTesting constructor(
    private val handler: Handler,
    private val now: () -> Long,
    private val waitTimeoutMs: Long,
) {

    /** The answer for a push, as Dart reads its [wireName]. */
    enum class State(val wireName: String) {
        /** The plugin did not take the push on. */
        UNKNOWN("unknown"),

        /** The plugin took the push on and has not decided about it yet. */
        PENDING("unknown"),

        /** The plugin ran the push and handled it. */
        HANDLED("handled"),

        /** The plugin ran the push, which needed nothing, such as a ring for an ended call. */
        UNHANDLED("unhandled"),

        /**
         * The push is left to the app's handler: the plugin could not run it, or the app's
         * handler stopped waiting for it. The plugin does not run it any more.
         */
        RELEASED("unknown"),
    }

    private class Claim(var state: State, val at: Long) {
        val waiters = mutableListOf<(State) -> Unit>()
    }

    private val claims = mutableMapOf<String, Claim>()

    /**
     * Takes the push of [type] for [callCid] on. Answers false, taking nothing on, while the same
     * push is pending already: it is the same push delivered again. A claim pending for longer
     * than anyone waits for it is replaced.
     */
    fun claim(type: String?, callCid: String): Boolean {
        prune()
        val key = keyOf(type, callCid)
        val pending = claims[key]?.takeIf { it.state == State.PENDING }
        if (pending != null && now() - pending.at < waitTimeoutMs) return false
        claims[key] = Claim(State.PENDING, now())
        return true
    }

    /**
     * Records what became of a push [claim]ed before, and answers whoever waits for it. An
     * undecided push stays pending: Dart may still be running it.
     */
    fun resolve(type: String?, callCid: String, outcome: PushOutcome) {
        claims[keyOf(type, callCid)]?.let { settle(it, outcome) }
    }

    private fun settle(claim: Claim, outcome: PushOutcome) {
        if (claim.state != State.PENDING) return
        claim.state = when (outcome) {
            is PushOutcome.Decided -> if (outcome.handled) State.HANDLED else State.UNHANDLED
            is PushOutcome.Released -> State.RELEASED
            is PushOutcome.Undecided -> return
        }
        val waiters = claim.waiters.toList()
        claim.waiters.clear()
        waiters.forEach { it(claim.state) }
    }

    /** Whether the push is left to the app's handler, so the plugin must not run it. */
    fun isReleased(type: String?, callCid: String): Boolean =
        claims[keyOf(type, callCid)]?.state == State.RELEASED

    /**
     * Answers what became of the push, waiting while it is pending. A push still pending after
     * the wait is released to the asker: the plugin's engine is stuck, and the app's handler is
     * the last chance to run it.
     */
    fun query(type: String?, callCid: String, onAnswer: (State) -> Unit) {
        prune()
        val claim = claims[keyOf(type, callCid)] ?: return onAnswer(State.UNKNOWN)
        if (claim.state != State.PENDING) return onAnswer(claim.state)

        var answered = false
        lateinit var timeout: Runnable
        val waiter: (State) -> Unit = { state ->
            if (!answered) {
                answered = true
                handler.removeCallbacks(timeout)
                onAnswer(state)
            }
        }
        timeout = Runnable {
            claim.waiters.remove(waiter)
            settle(claim, PushOutcome.Released("the app's handler stopped waiting"))
            if (!answered) {
                answered = true
                onAnswer(State.RELEASED)
            }
        }
        claim.waiters += waiter
        handler.postDelayed(timeout, waitTimeoutMs)
    }

    /** Forgets claims older than a ring could last, keeping the ones still waited on. */
    private fun prune() {
        val oldest = now() - RETENTION_MS
        claims.entries.removeAll { (_, claim) -> claim.at < oldest && claim.waiters.isEmpty() }
    }

    private fun keyOf(type: String?, callCid: String) = "$type|$callCid"

    companion object {
        /**
         * How long an asker waits for a pending push: the background engine's handshake and its
         * decision, at most.
         */
        private const val WAIT_TIMEOUT_MS = 40_000L
        private const val RETENTION_MS = 5 * 60_000L

        val shared: PushClaims by lazy {
            PushClaims(Handler(Looper.getMainLooper()), SystemClock::elapsedRealtime, WAIT_TIMEOUT_MS)
        }
    }
}
