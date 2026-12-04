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
import io.getstream.video.flutter.stream_video_push_notification.messaging.PushClaims
import io.getstream.video.flutter.stream_video_push_notification.messaging.StreamPushRouter
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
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
        return BackgroundEngineRunner(context, store, starter, handler)
    }

    @Test
    fun `the push data survives the intent the work gets`() {
        val data = mapOf("sender" to "stream.video", "call_cid" to "default:a")

        assertEquals(data, BackgroundPushWork.dataOf(BackgroundPushWork.intentFor(data)))
        assertEquals(emptyMap<String, String>(), BackgroundPushWork.dataOf(Intent()))
        assertEquals(emptyMap<String, String>(), BackgroundPushWork.dataOf(null))
    }

    @Test
    fun `the claim a push was taken on under survives the intent, apart from its data`() {
        val data = mapOf("sender" to "stream.video", "call_cid" to "default:a")
        val intent = BackgroundPushWork.intentFor(data, claim = 7L)

        assertEquals(7L, BackgroundPushWork.claimOf(intent))
        assertEquals(data, BackgroundPushWork.dataOf(intent))
        assertEquals(null, BackgroundPushWork.claimOf(BackgroundPushWork.intentFor(data)))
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
    fun `the job id is the meta-data's integer`() {
        setJobIdMetaData(42)
        assertEquals(42, BackgroundPushWork.jobId(context))
    }

    @Test
    fun `a job id meta-data that is not an integer falls back to the default`() {
        setJobIdMetaData("77")
        assertEquals(BackgroundPushWork.DEFAULT_JOB_ID, BackgroundPushWork.jobId(context))

        setJobIdMetaData(1.5f)
        assertEquals(BackgroundPushWork.DEFAULT_JOB_ID, BackgroundPushWork.jobId(context))
    }

    @Test
    fun `the work tells the claims what became of the push`() {
        val claims = PushClaims(handler, { 0L }, waitTimeoutMs = 1_000)
        StreamPushRouter.claims = { claims }
        try {
            BackgroundEngineRunner.reset(silentRunner(null))
            claims.claim("call.ring", "default:a")

            BackgroundPushWork.run(
                context,
                mapOf("call_cid" to "default:a", "type" to "call.ring"),
            ) {}
            shadowOf(Looper.getMainLooper()).idle()

            var state: PushClaims.State? = null
            claims.query("call.ring", "default:a") { state = it }
            assertEquals(PushClaims.State.RELEASED, state)
        } finally {
            StreamPushRouter.claims = { PushClaims.shared }
        }
    }

    @Test
    fun `a push Dart answers late lets the work go once, and its answer settles the claim`() {
        val claims = PushClaims(handler, { 0L }, waitTimeoutMs = 60_000)
        StreamPushRouter.claims = { claims }
        try {
            var answer: ((Result<Any?>) -> Unit)? = null
            val store = mockk<BackgroundHandlerStore>()
            every { store.load() } returns BackgroundHandles(1, 2, null)
            val starter = BackgroundEngineStarter { _, _, onInitialized, onStarted ->
                onStarted(Result.success(object : BackgroundEngine {
                    override fun handlePush(
                        arguments: Map<String, Any?>,
                        onResult: (Result<Any?>) -> Unit,
                    ) {
                        answer = onResult
                    }

                    override fun destroy() = Unit
                }))
                onInitialized()
            }
            BackgroundEngineRunner.reset(
                BackgroundEngineRunner(context, store, starter, handler, decisionTimeoutMs = 1_000),
            )
            claims.claim("call.ring", "default:a")
            var done = 0

            BackgroundPushWork.run(
                context,
                mapOf("call_cid" to "default:a", "type" to "call.ring"),
            ) { done++ }
            shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(1_000))
            assertEquals(1, done)

            var state: PushClaims.State? = null
            claims.query("call.ring", "default:a") { state = it }
            assertNull("an undecided push is not released", state)

            answer!!(Result.success(true))
            shadowOf(Looper.getMainLooper()).idle()
            assertEquals(PushClaims.State.HANDLED, state)
            assertEquals(1, done)
        } finally {
            StreamPushRouter.claims = { PushClaims.shared }
        }
    }

    @Test
    fun `a push queued behind another is not released while the engine runs it`() {
        val claims = PushClaims(handler, { 0L }, waitTimeoutMs = 1_000)
        StreamPushRouter.claims = { claims }
        try {
            BackgroundEngineRunner.reset(silentRunner(BackgroundHandles(1, 2, null)))
            val claim = claims.claim("call.ring", "default:a")
            var state: PushClaims.State? = null
            claims.query("call.ring", "default:a") { state = it }
            shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(900))

            BackgroundPushWork.run(
                context,
                mapOf("call_cid" to "default:a", "type" to "call.ring"),
                claim,
            ) {}
            shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(900))

            assertNull("the wait counts from when it started running", state)
        } finally {
            StreamPushRouter.claims = { PushClaims.shared }
        }
    }

    @Test
    fun `a push left to the app's own handler is not run`() {
        val claims = PushClaims(handler, { 0L }, waitTimeoutMs = 1_000)
        StreamPushRouter.claims = { claims }
        try {
            BackgroundEngineRunner.reset(silentRunner(BackgroundHandles(1, 2, null)))
            claims.claim("call.ring", "default:a")
            claims.query("call.ring", "default:a") {}
            shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(1_000))
            var done = 0

            BackgroundPushWork.run(
                context,
                mapOf("call_cid" to "default:a", "type" to "call.ring"),
            ) { done++ }

            assertEquals(1, done)
        } finally {
            StreamPushRouter.claims = { PushClaims.shared }
        }
    }

    @Test
    fun `a push with no handler registered lets the work go at once`() {
        BackgroundEngineRunner.reset(silentRunner(null))
        var done = 0

        BackgroundPushWork.run(context, mapOf("call_cid" to "default:a")) { done++ }
        shadowOf(Looper.getMainLooper()).idle()

        assertEquals(1, done)
    }
}
