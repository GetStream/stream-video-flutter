package io.getstream.video.flutter.stream_video_push_notification.background

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import io.mockk.every
import io.mockk.mockk
import java.time.Duration
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Pins what the work carries and when it lets go of a push. */
@RunWith(RobolectricTestRunner::class)
class BackgroundPushWorkTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()
    private val handler = Handler(Looper.getMainLooper())

    @After
    fun resetRunner() {
        BackgroundEngineRunner.reset()
    }

    /** A runner whose store answers [handles] and whose engine never answers a push. */
    private fun silentRunner(handles: BackgroundHandles?): BackgroundEngineRunner {
        val store = mockk<BackgroundHandlerStore>().also { every { it.load() } returns handles }
        val starter = BackgroundEngineStarter { _, _, onInitialized, onStarted ->
            onStarted(Result.success(object : BackgroundEngine {
                override fun handlePush(
                    arguments: Map<String, Any?>,
                    onResult: (Result<Any?>) -> Unit,
                ) = Unit

                override fun destroy() = Unit
            }))
            onInitialized()
        }
        // Outlasts the work's own cap, so that cap is what lets the push go.
        return BackgroundEngineRunner(
            context,
            store,
            starter,
            handler,
            decisionTimeoutMs = BackgroundPushWork.WORK_TIMEOUT_MS * 2,
        )
    }

    @Test
    fun `the push data survives the intent the work gets`() {
        val data = mapOf("sender" to "stream.video", "call_cid" to "default:a")

        assertEquals(data, BackgroundPushWork.dataOf(BackgroundPushWork.intentFor(data)))
        assertEquals(emptyMap<String, String>(), BackgroundPushWork.dataOf(Intent()))
        assertEquals(emptyMap<String, String>(), BackgroundPushWork.dataOf(null))
    }

    private fun setJobIdMetaData(value: Any?) {
        val info = shadowOf(context.packageManager)
            .getInternalMutablePackageInfo(context.packageName)
            .applicationInfo!!
        info.metaData = Bundle().apply {
            when (value) {
                is Int -> putInt(BackgroundPushWork.JOB_ID_META_DATA, value)
                is String -> putString(BackgroundPushWork.JOB_ID_META_DATA, value)
                is Float -> putFloat(BackgroundPushWork.JOB_ID_META_DATA, value)
            }
        }
    }

    @Test
    fun `the job id defaults without the meta-data`() {
        assertEquals(BackgroundPushWork.DEFAULT_JOB_ID, BackgroundPushWork.jobId(context))
    }

    @Test
    fun `the job id is the meta-data's integer, decimal or hexadecimal`() {
        setJobIdMetaData(42)
        assertEquals(42, BackgroundPushWork.jobId(context))

        setJobIdMetaData("77")
        assertEquals(77, BackgroundPushWork.jobId(context))

        setJobIdMetaData("0x1F")
        assertEquals(31, BackgroundPushWork.jobId(context))
    }

    @Test
    fun `a job id meta-data that is not an integer falls back to the default`() {
        setJobIdMetaData("not a number")
        assertEquals(BackgroundPushWork.DEFAULT_JOB_ID, BackgroundPushWork.jobId(context))

        setJobIdMetaData(1.5f)
        assertEquals(BackgroundPushWork.DEFAULT_JOB_ID, BackgroundPushWork.jobId(context))
    }

    @Test
    fun `a push with no handler registered lets the work go at once`() {
        BackgroundEngineRunner.reset(silentRunner(null))
        var done = 0

        BackgroundPushWork.run(context, mapOf("call_cid" to "default:a"), handler) { done++ }
        shadowOf(Looper.getMainLooper()).idle()

        assertEquals(1, done)
    }

    @Test
    fun `the work lets a push go once after its own cap, should the runner never answer`() {
        BackgroundEngineRunner.reset(silentRunner(BackgroundHandles(1, 2, null)))
        var done = 0

        BackgroundPushWork.run(context, mapOf("call_cid" to "default:a"), handler) { done++ }
        shadowOf(Looper.getMainLooper())
            .idleFor(Duration.ofMillis(BackgroundPushWork.WORK_TIMEOUT_MS - 1))
        assertEquals(0, done)

        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(1))
        assertEquals(1, done)
    }
}
