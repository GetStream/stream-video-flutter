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
    fun `a stopped job runs no further push and releases the ones it held`() {
        val claims = PushClaims(Handler(Looper.getMainLooper()), { 0L }, waitTimeoutMs = 1_000)
        StreamPushRouter.claims = { claims }
        try {
            val first = work("default:a")
            val second = work("default:b")
            claims.claim(null, "default:a")
            claims.claim(null, "default:b")
            val params = params(first, second)
            val service = service

            service.onStartJob(params)
            idle()
            assertEquals(false, service.onStopJob(params))

            runs.single().second(PushOutcome.Decided(true))
            idle()

            assertEquals(1, runs.size)
            verify(exactly = 0) { params.completeWork(first) }
            verify(exactly = 1) { params.completeWork(second) }
            for (cid in listOf("default:a", "default:b")) {
                var state: PushClaims.State? = null
                claims.query(null, cid) { state = it }
                assertEquals(PushClaims.State.RELEASED, state)
            }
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
