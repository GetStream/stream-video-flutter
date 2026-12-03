package io.getstream.video.flutter.stream_video_push_notification.background

import android.annotation.SuppressLint
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.annotation.VisibleForTesting

/** What became of a push handed to the background engine. */
internal sealed interface PushOutcome {
    /** Dart ran the push: [handled] is what `BackgroundPushRouter.handle` answered. */
    data class Decided(val handled: Boolean) : PushOutcome

    /**
     * The plugin could not run the push, so whoever would otherwise handle it should: the app's
     * own FlutterFire handler, as without a registered handler.
     */
    data class Released(val reason: String) : PushOutcome

    /**
     * Dart has the push but did not decide about it in time. It may still be running it, so the
     * push is not released; Dart's answer, should it come, is reported after this one.
     */
    data class Undecided(val reason: String) : PushOutcome
}

/** A started background engine, as far as the runner needs one. */
internal interface BackgroundEngine {
    /** Asks the Dart dispatcher to run a push and reports its answer, or why there is none. */
    fun handlePush(arguments: Map<String, Any?>, onResult: (Result<Any?>) -> Unit)

    fun destroy()
}

/** Starts a background engine running the dispatcher whose callback handle is given. */
internal fun interface BackgroundEngineStarter {
    /**
     * Starts the engine and reports it through [onStarted], or why it could not: the dispatcher's
     * callback was not found, or the engine could not be created. Calls [onInitialized] once the
     * dispatcher said it listens.
     */
    fun start(
        context: Context,
        dispatcherHandle: Long,
        onInitialized: () -> Unit,
        onStarted: (Result<BackgroundEngine>) -> Unit,
    )
}

/**
 * Runs pushes through the Dart background handler the app registered, in a Flutter engine of the
 * plugin's own, the way FlutterFire's background isolate runs `onBackgroundMessage`.
 *
 * One per process. The engine is started for the first push and kept, like FlutterFire's, for the
 * life of the process: the ring sessions it holds outlive the push that started them. Pushes wait
 * until its dispatcher said it is ready. When the engine cannot be started, or its dispatcher does
 * not answer in time, every waiting push is released. A push Dart has not decided about within
 * [decisionTimeoutMs] is reported [PushOutcome.Undecided], and Dart's late answer after it. Main
 * thread only.
 */
internal class BackgroundEngineRunner @VisibleForTesting constructor(
    private val context: Context,
    private val handlers: BackgroundHandlerStore,
    private val starter: BackgroundEngineStarter,
    private val handler: Handler = Handler(Looper.getMainLooper()),
    private val handshakeTimeoutMs: Long = HANDSHAKE_TIMEOUT_MS,
    private val decisionTimeoutMs: Long = DECISION_TIMEOUT_MS,
) {

    private enum class State { IDLE, STARTING, READY }

    private class Pending(
        val data: Map<String, String>,
        val handles: BackgroundHandles,
        val onOutcome: (PushOutcome) -> Unit,
    )

    private var state = State.IDLE
    private var engine: BackgroundEngine? = null

    /** Counts engine starts, so a callback from a start that was given up is ignored. */
    private var generation = 0
    private val pending = ArrayDeque<Pending>()
    private val handshakeTimeout = Runnable {
        fail("the background handler did not start within $handshakeTimeoutMs ms")
    }

    /**
     * Runs [data] through the registered handler and reports what became of it: once, or
     * [PushOutcome.Undecided] and then Dart's late answer, if it comes. Released at once when no
     * handler is registered.
     */
    fun run(data: Map<String, String>, onOutcome: (PushOutcome) -> Unit) {
        val handles = handlers.load()
            ?: return onOutcome(PushOutcome.Released(NO_HANDLER))

        pending.addLast(Pending(data, handles, onOutcome))
        when (state) {
            State.READY -> flush()
            State.STARTING -> Unit
            State.IDLE -> start(handles.dispatcher)
        }
    }

    private fun start(dispatcher: Long) {
        state = State.STARTING
        val started = ++generation
        handler.postDelayed(handshakeTimeout, handshakeTimeoutMs)
        starter.start(
            context,
            dispatcher,
            onInitialized = { handler.post { onInitialized(started) } },
            onStarted = { result -> onStarted(started, result) },
        )
    }

    private fun onStarted(started: Int, result: Result<BackgroundEngine>) {
        if (started != generation || state != State.STARTING) {
            // This start timed out and released its pushes; a later one may be under way.
            result.getOrNull()?.destroy()
            return
        }
        result.fold(
            onSuccess = { engine = it },
            onFailure = { fail("the background handler could not start: ${it.message}") },
        )
    }

    private fun onInitialized(started: Int) {
        if (started != generation || state != State.STARTING || engine == null) return
        handler.removeCallbacks(handshakeTimeout)
        state = State.READY
        Log.i(TAG, "[onInitialized] background handler ready")
        flush()
    }

    private fun flush() {
        val engine = engine ?: return
        while (pending.isNotEmpty()) send(engine, pending.removeFirst())
    }

    /**
     * Hands [push] to Dart and reports its answer. Without one within [decisionTimeoutMs], reports
     * the push undecided first, so the work can move on, and the answer when it comes. The engine
     * is kept either way: it may hold the sessions of rings still waiting on the user.
     */
    private fun send(engine: BackgroundEngine, push: Pending) {
        val timeout = Runnable {
            Log.w(TAG, "[send] no decision within $decisionTimeoutMs ms")
            push.onOutcome(PushOutcome.Undecided("no decision within $decisionTimeoutMs ms"))
        }
        handler.postDelayed(timeout, decisionTimeoutMs)

        val arguments = mapOf(
            "data" to push.data,
            "factory" to push.handles.factory,
            "onDispose" to push.handles.onDispose,
        )
        var answered = false
        engine.handlePush(arguments) { result ->
            handler.post {
                if (answered) return@post
                answered = true
                handler.removeCallbacks(timeout)
                push.onOutcome(outcomeOf(result))
            }
        }
    }

    private fun outcomeOf(result: Result<Any?>): PushOutcome = result.fold(
        onSuccess = { PushOutcome.Decided(it == true) },
        onFailure = { PushOutcome.Released("the background handler failed: ${it.message}") },
    )

    /** Releases every waiting push and drops the engine, so the next push starts over. */
    private fun fail(reason: String) {
        Log.w(TAG, "[fail] $reason")
        handler.removeCallbacks(handshakeTimeout)
        state = State.IDLE
        engine?.destroy()
        engine = null
        // A released push lets the job hand over the next one, which may reach run() while this
        // loop is still releasing, and start a new engine. Releasing only the pushes waiting now
        // leaves that one to the new start.
        val waiting = pending.toList()
        pending.clear()
        waiting.forEach { it.onOutcome(PushOutcome.Released(reason)) }
    }

    companion object {
        private const val TAG = "StreamBackgroundEngine"

        /**
         * How long the dispatcher may take to say it listens. A push grants the app about 20 s to
         * start the ringing foreground service, so a push released after this one still leaves
         * time for its fallback.
         */
        private const val HANDSHAKE_TIMEOUT_MS = 10_000L

        /** How long Dart may take to decide about one push, about a ring's default timeout. */
        private const val DECISION_TIMEOUT_MS = 30_000L

        /** The reason a push is released when the app registered no handler. */
        const val NO_HANDLER = "no background handler is registered"

        @SuppressLint("StaticFieldLeak") // Holds the application context only.
        @Volatile
        private var instance: BackgroundEngineRunner? = null

        fun get(context: Context): BackgroundEngineRunner =
            instance ?: synchronized(this) {
                instance ?: context.applicationContext.let { app ->
                    BackgroundEngineRunner(
                        app,
                        BackgroundHandlerStore(app),
                        FlutterBackgroundEngineStarter(),
                    )
                }.also { instance = it }
            }

        /** Replaces the instance; null forgets it, so the next [get] builds a new one. */
        @VisibleForTesting
        fun reset(runner: BackgroundEngineRunner? = null) {
            instance = runner
        }
    }
}
