package io.getstream.video.flutter.stream_video_push_notification.background

import android.app.job.JobParameters
import android.app.job.JobWorkItem
import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import io.mockk.verifyOrder
import io.getstream.video.flutter.stream_video_push_notification.messaging.PushClaims
import io.getstream.video.flutter.stream_video_push_notification.messaging.StreamPushRouter
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Pins how the job takes its pushes: one at a time, each completed once it is decided. */
@RunWith(RobolectricTestRunner::class)
class BackgroundPushJobServiceTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    /** The pushes the runner received, with the callbacks that decide them. */
    private val runs = mutableListOf<Pair<String?, (PushOutcome) -> Unit>>()

    @Before
    fun installRunner() {
        val store = mockk<BackgroundHandlerStore>()
        every { store.load() } returns BackgroundHandles(1, 2, null)
        val starter = BackgroundEngineStarter { _, _, onInitialized, onStarted ->
            onStarted(Result.success(object : BackgroundEngine {
                override fun handlePush(
                    arguments: Map<String, Any?>,
                    onResult: (Result<Any?>) -> Unit,
                ) {
                    val cid = (arguments["data"] as Map<*, *>)["call_cid"] as String?
                    runs += cid to { outcome: PushOutcome ->
                        onResult(Result.success((outcome as PushOutcome.Decided).handled))
                    }
                }

                override fun destroy() = Unit
            }))
            onInitialized()
        }
        BackgroundEngineRunner.reset(
            BackgroundEngineRunner(context, store, starter, Handler(Looper.getMainLooper())),
        )
    }

    @After
    fun resetRunner() {
        BackgroundEngineRunner.reset()
    }

    private fun idle() = shadowOf(Looper.getMainLooper()).idle()

    private fun work(cid: String) = JobWorkItem(
        BackgroundPushWork.intentFor(mapOf("sender" to "stream.video", "call_cid" to cid)),
    )

    private fun params(vararg items: JobWorkItem): JobParameters {
        val queue = ArrayDeque(items.toList())
        return mockk(relaxed = true) {
            every { dequeueWork() } answers { queue.removeFirstOrNull() }
        }
    }

    private val service get() = Robolectric.buildService(BackgroundPushJobService::class.java)
        .create().get()

    @Test
    fun `runs the queued pushes one at a time, completing each once decided`() {
        val first = work("default:a")
        val second = work("default:b")
        val params = params(first, second)

        assertTrue(service.onStartJob(params))
        idle()
        assertEquals(listOf("default:a"), runs.map { it.first })

        runs.single().second(PushOutcome.Decided(true))
        idle()
        assertEquals(listOf("default:a", "default:b"), runs.map { it.first })

        runs.last().second(PushOutcome.Decided(false))
        idle()

        verifyOrder {
            params.completeWork(first)
            params.completeWork(second)
        }
    }

    @Test
    fun `a stopped job releases the pushes it had not started, and Dart settles the one it runs`() {
        val claims = PushClaims(Handler(Looper.getMainLooper()), { 0L }, waitTimeoutMs = 60_000)
        StreamPushRouter.claims = { claims }
        try {
            BackgroundPushWork.releaseWaiting("an earlier test")
            val a = mapOf("sender" to "stream.video", "call_cid" to "default:a")
            val b = mapOf("sender" to "stream.video", "call_cid" to "default:b")
            claims.claim(null, "default:a")
            claims.claim(null, "default:b")
            BackgroundPushWork.enqueue(context, a)
            BackgroundPushWork.enqueue(context, b)

            // A stopping job is handed no more work.
            var stopping = false
            val queue = ArrayDeque(listOf(work("default:a"), work("default:b")))
            val params = mockk<JobParameters>(relaxed = true) {
                every { dequeueWork() } answers { if (stopping) null else queue.removeFirstOrNull() }
            }
            val service = service

            service.onStartJob(params)
            idle()
            stopping = true
            // Over binder, onStopJob gets its own copy of the parameters.
            assertEquals(false, service.onStopJob(params()))

            var b2: PushClaims.State? = null
            claims.query(null, "default:b") { b2 = it }
            assertEquals(PushClaims.State.RELEASED, b2)

            var a2: PushClaims.State? = null
            claims.query(null, "default:a") { a2 = it }
            assertEquals("the push Dart runs is not released", null, a2)

            runs.single().second(PushOutcome.Decided(true))
            idle()

            assertEquals(1, runs.size)
            assertEquals(PushClaims.State.HANDLED, a2)
            verify(exactly = 0) { params.completeWork(any()) }
        } finally {
            StreamPushRouter.claims = { PushClaims.shared }
        }
    }

    @Test
    fun `a push of a stopped job decided after the next job started touches neither job`() {
        val stopped = params(work("default:a"))
        val next = params(work("default:b"), work("default:c"))
        val service = service

        service.onStartJob(stopped)
        idle()
        // Over binder, onStopJob gets its own copy of the parameters.
        service.onStopJob(params())
        service.onStartJob(next)
        idle()
        assertEquals(listOf("default:a", "default:b"), runs.map { it.first })

        runs.first().second(PushOutcome.Decided(true))
        idle()

        verify(exactly = 0) { stopped.completeWork(any()) }
        verify(exactly = 0) { next.completeWork(any()) }
        assertEquals("the next job took no extra push", 2, runs.size)

        runs[1].second(PushOutcome.Decided(true))
        idle()
        assertEquals(listOf("default:a", "default:b", "default:c"), runs.map { it.first })
    }

    @Test
    fun `a job with nothing queued does nothing`() {
        service.onStartJob(params())
        idle()

        assertTrue(runs.isEmpty())
    }
}
