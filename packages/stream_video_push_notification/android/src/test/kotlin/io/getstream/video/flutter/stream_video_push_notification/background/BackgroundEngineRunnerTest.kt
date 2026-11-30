package io.getstream.video.flutter.stream_video_push_notification.background

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import io.mockk.every
import io.mockk.mockk
import java.time.Duration
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/**
 * Pins when the runner starts its engine, when a push reaches the Dart dispatcher, and what it
 * reports for each push.
 */
@RunWith(RobolectricTestRunner::class)
class BackgroundEngineRunnerTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()
    private val handles = BackgroundHandles(dispatcher = 1, factory = 2, onDispose = 3)
    private val store = mockk<BackgroundHandlerStore>().also { every { it.load() } returns handles }
    private val starter = FakeStarter()

    private val runner by lazy {
        BackgroundEngineRunner(
            context,
            store,
            starter,
            Handler(Looper.getMainLooper()),
            handshakeTimeoutMs = 1_000,
            decisionTimeoutMs = 5_000,
        )
    }

    private val outcomes = mutableListOf<PushOutcome>()

    private fun run(data: Map<String, String> = mapOf("call_cid" to "default:a")) {
        runner.run(data) { outcomes += it }
        idle()
    }

    private fun idle() = shadowOf(Looper.getMainLooper()).idle()

    private fun advance(millis: Long) =
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(millis))

    /** The engines the runner started, which answer each push the way a test sets. */
    private class FakeStarter : BackgroundEngineStarter {
        val engines = mutableListOf<FakeEngine>()
        var dispatchers = mutableListOf<Long>()
        var startsEngine = true
        var onInitialized: () -> Unit = {}

        /** When set, each start waits for the test to call its entry in [deferred]. */
        var defers = false
        val deferred = mutableListOf<() -> Unit>()

        override fun start(
            context: Context,
            dispatcherHandle: Long,
            onInitialized: () -> Unit,
            onStarted: (Result<BackgroundEngine>) -> Unit,
        ) {
            dispatchers += dispatcherHandle
            this.onInitialized = onInitialized
            val finish = {
                onStarted(
                    if (startsEngine) {
                        Result.success(FakeEngine().also { engines += it })
                    } else {
                        Result.failure(IllegalStateException("the entry point was not found"))
                    },
                )
            }
            if (defers) deferred += finish else finish()
        }
    }

    private class FakeEngine : BackgroundEngine {
        val pushes = mutableListOf<Map<String, Any?>>()
        val answers = mutableListOf<(Result<Any?>) -> Unit>()
        var destroyed = false

        override fun handlePush(arguments: Map<String, Any?>, onResult: (Result<Any?>) -> Unit) {
            pushes += arguments
            answers += onResult
        }

        override fun destroy() {
            destroyed = true
        }
    }

    @Test
    fun `without a registered handler the push is released and nothing starts`() {
        every { store.load() } returns null

        run()

        assertEquals(listOf(PushOutcome.Released(BackgroundEngineRunner.NO_HANDLER)), outcomes)
        assertTrue(starter.dispatchers.isEmpty())
    }

    @Test
    fun `a push waits for the dispatcher, then reaches it with the app's handles`() {
        run(mapOf("call_cid" to "default:a", "type" to "call.ring"))

        val engine = starter.engines.single()
        assertEquals(listOf(1L), starter.dispatchers)
        assertTrue("sent before the handshake", engine.pushes.isEmpty())

        starter.onInitialized()
        idle()

        assertEquals(
            mapOf(
                "data" to mapOf("call_cid" to "default:a", "type" to "call.ring"),
                "factory" to 2L,
                "onDispose" to 3L,
            ),
            engine.pushes.single(),
        )
        assertTrue(outcomes.isEmpty())

        engine.answers.single()(Result.success(true))
        idle()
        assertEquals(listOf(PushOutcome.Decided(true)), outcomes)
    }

    @Test
    fun `a false answer from Dart is reported as decided, unhandled`() {
        run()
        starter.onInitialized()
        idle()

        starter.engines.single().answers.single()(Result.success(false))
        idle()

        assertEquals(listOf(PushOutcome.Decided(false)), outcomes)
    }

    @Test
    fun `later pushes reuse the ready engine`() {
        run()
        starter.onInitialized()
        idle()
        run(mapOf("call_cid" to "default:b"))

        val engine = starter.engines.single()
        assertEquals(2, engine.pushes.size)
        assertEquals(listOf(1L), starter.dispatchers)
    }

    @Test
    fun `pushes that arrive while the engine starts wait for it in order`() {
        run(mapOf("call_cid" to "default:a"))
        run(mapOf("call_cid" to "default:b"))
        starter.onInitialized()
        idle()

        assertEquals(
            listOf("default:a", "default:b"),
            starter.engines.single().pushes.map { (it["data"] as Map<*, *>)["call_cid"] },
        )
    }

    @Test
    fun `no handshake in time releases the waiting pushes and starts over on the next one`() {
        run()
        run()
        advance(1_000)

        assertEquals(2, outcomes.size)
        assertTrue(outcomes.all { it is PushOutcome.Released })
        assertTrue(starter.engines.single().destroyed)

        run()
        assertEquals(2, starter.engines.size)
    }

    @Test
    fun `a push handed over while the waiting pushes are released waits for the next engine`() {
        // As the job does: a released push lets it hand the runner its next one at once.
        val late = mutableListOf<PushOutcome>()
        runner.run(mapOf("call_cid" to "default:a")) { outcome ->
            outcomes += outcome
            runner.run(mapOf("call_cid" to "default:c")) { late += it }
        }
        run(mapOf("call_cid" to "default:b"))
        advance(1_000)

        assertEquals(2, outcomes.size)
        assertTrue("not released with the failed start's reason", late.isEmpty())
        assertEquals(2, starter.engines.size)

        starter.onInitialized()
        idle()
        assertEquals(
            "default:c",
            (starter.engines.last().pushes.single()["data"] as Map<*, *>)["call_cid"],
        )
    }

    @Test
    fun `a handshake after the timeout changes nothing`() {
        run()
        val initialized = starter.onInitialized
        advance(1_000)
        initialized()
        idle()

        assertTrue(starter.engines.single().pushes.isEmpty())
        assertEquals(1, outcomes.size)
    }

    @Test
    fun `an engine that starts after its start timed out is destroyed, not used`() {
        starter.defers = true
        run()
        val stale = starter.deferred.single()
        val staleInitialized = starter.onInitialized
        advance(1_000)

        run(mapOf("call_cid" to "default:b"))
        val fresh = starter.deferred.last()
        val freshInitialized = starter.onInitialized

        stale()
        staleInitialized()
        idle()
        val staleEngine = starter.engines.single()
        assertTrue("stale engine destroyed", staleEngine.destroyed)
        assertTrue("stale engine got no push", staleEngine.pushes.isEmpty())

        fresh()
        freshInitialized()
        idle()
        val freshEngine = starter.engines.last()
        assertEquals(
            "default:b",
            (freshEngine.pushes.single()["data"] as Map<*, *>)["call_cid"],
        )
        assertTrue(!freshEngine.destroyed)
    }

    @Test
    fun `an entry point that cannot be found releases the push with the reason`() {
        starter.startsEngine = false

        run()

        assertEquals(
            PushOutcome.Released(
                "the background handler could not start: the entry point was not found",
            ),
            outcomes.single(),
        )
    }

    @Test
    fun `a push Dart does not decide in time is undecided, then decided, and the engine is kept`() {
        run()
        starter.onInitialized()
        idle()
        val engine = starter.engines.single()

        advance(4_999)
        assertTrue(outcomes.isEmpty())
        advance(1)
        assertEquals(listOf(PushOutcome.Undecided("no decision within 5000 ms")), outcomes)

        engine.answers.single()(Result.success(true))
        idle()
        assertEquals(PushOutcome.Decided(true), outcomes.last())
        assertEquals(2, outcomes.size)
        assertTrue(!engine.destroyed)

        run(mapOf("call_cid" to "default:b"))
        assertEquals(2, engine.pushes.size)
    }

    @Test
    fun `a push decided in time is not also released`() {
        run()
        starter.onInitialized()
        idle()
        starter.engines.single().answers.single()(Result.success(true))
        idle()

        advance(5_000)
        assertEquals(listOf(PushOutcome.Decided(true)), outcomes)
    }

    @Test
    fun `a Dart error releases that push and keeps the engine`() {
        run()
        starter.onInitialized()
        idle()

        val engine = starter.engines.single()
        engine.answers.single()(Result.failure(IllegalStateException("no-factory")))
        idle()

        assertTrue(outcomes.single() is PushOutcome.Released)
        assertTrue(!engine.destroyed)
    }
}
