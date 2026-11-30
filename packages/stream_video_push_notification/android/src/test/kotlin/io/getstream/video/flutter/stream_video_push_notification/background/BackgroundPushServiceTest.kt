package io.getstream.video.flutter.stream_video_push_notification.background

import android.app.job.JobScheduler
import android.content.ComponentName
import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import io.mockk.every
import io.mockk.mockk
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.shadows.ShadowPowerManager

/**
 * Pins how a push is handed to the work: the job [BackgroundPushWork.enqueue] schedules, and the
 * service used below Android 8.
 */
@RunWith(RobolectricTestRunner::class)
class BackgroundPushServiceTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    /** The pushes the runner received, with the callbacks that decide them. */
    private val runs = mutableListOf<Pair<String?, (Boolean) -> Unit>>()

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
                    runs += cid to { handled: Boolean -> onResult(Result.success(handled)) }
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

    @Test
    fun `enqueue schedules the job right away, under its id`() {
        BackgroundPushWork.enqueue(context, mapOf("call_cid" to "default:a"))

        val job = context.getSystemService(JobScheduler::class.java).allPendingJobs.single()
        assertEquals(BackgroundPushWork.DEFAULT_JOB_ID, job.id)
        assertEquals(ComponentName(context, BackgroundPushJobService::class.java), job.service)
        assertEquals(0L, job.maxExecutionDelayMillis)
    }

    @Test
    fun `the service stops only once every push it was started with is decided`() {
        val service = Robolectric.buildService(BackgroundPushService::class.java).create().get()

        service.onStartCommand(BackgroundPushWork.intentFor(mapOf("call_cid" to "default:a")), 0, 1)
        service.onStartCommand(BackgroundPushWork.intentFor(mapOf("call_cid" to "default:b")), 0, 2)
        idle()
        assertEquals(listOf("default:a", "default:b"), runs.map { it.first })

        runs[1].second(true)
        idle()
        assertFalse("stopped with a push in flight", shadowOf(service).isStoppedBySelf)

        runs[0].second(false)
        idle()
        assertTrue(shadowOf(service).isStoppedBySelf)
    }

    @Test
    fun `each push holds a wake lock until it is decided`() {
        val service = Robolectric.buildService(BackgroundPushService::class.java).create().get()

        service.onStartCommand(BackgroundPushWork.intentFor(mapOf("call_cid" to "default:a")), 0, 1)
        idle()
        val wakeLock = ShadowPowerManager.getLatestWakeLock()
        assertTrue(wakeLock.isHeld)

        runs.single().second(true)
        idle()
        assertFalse(wakeLock.isHeld)
    }
}
