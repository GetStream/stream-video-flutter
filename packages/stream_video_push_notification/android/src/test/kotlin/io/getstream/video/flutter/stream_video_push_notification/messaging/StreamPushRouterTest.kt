package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandlerStore
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandles
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundPushWork
import io.getstream.video.flutter.stream_video_push_notification.background.PushOutcome
import io.mockk.every
import com.google.firebase.messaging.RemoteMessage
import io.mockk.mockk
import java.time.Duration
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Pins which pushes the plugin takes on and where it sends each. */
@RunWith(RobolectricTestRunner::class)
class StreamPushRouterTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    private val store = mockk<BackgroundHandlerStore>()
    private val claims = PushClaims(Handler(Looper.getMainLooper()), { 0L }, waitTimeoutMs = 1_000)
    private val enqueued = mutableListOf<Map<String, String>>()
    private val enqueuedClaims = mutableListOf<Long?>()
    private var foreground = false

    private class FakeTarget(override var isReady: Boolean) : ForegroundPushTarget {
        val pushes = mutableListOf<Map<String, String>>()
        val answers = mutableListOf<(Result<Any?>) -> Unit>()

        override fun handlePush(data: Map<String, String>, onResult: (Result<Any?>) -> Unit) {
            pushes += data
            answers += onResult
        }
    }

    private val ring = mapOf(
        "sender" to "stream.video",
        "type" to "call.ring",
        "call_cid" to "default:a",
    )

    @Before
    fun installHooks() {
        every { store.load() } returns BackgroundHandles(1, 2, null)
        StreamPushRouter.handlers = { store }
        StreamPushRouter.claims = { claims }
        StreamPushRouter.enqueue = { _, data, claim ->
            enqueued += data
            enqueuedClaims += claim
        }
        StreamPushRouter.isForeground = { foreground }
    }

    @After
    fun restoreHooks() {
        StreamPushRouter.handlers = { BackgroundHandlerStore(it) }
        StreamPushRouter.claims = { PushClaims.shared }
        StreamPushRouter.enqueue = BackgroundPushWork::enqueue
        ForegroundPushTargets.clear()
    }

    private fun claimOf(type: String = "call.ring"): PushClaims.State {
        var state: PushClaims.State? = null
        claims.query(type, "default:a") { state = it }
        return state ?: PushClaims.State.PENDING
    }

    @Test
    fun `a push that is not Stream's, not a ring or missed call, names no call, or has no handler is left alone`() {
        assertFalse(StreamPushRouter.handle(context, mapOf("sender" to "other")))
        assertFalse(StreamPushRouter.handle(context, ring - "call_cid"))
        assertFalse(StreamPushRouter.handle(context, ring + ("type" to "call.notification")))
        assertFalse(StreamPushRouter.handle(context, ring + ("type" to "call.live_started")))

        every { store.load() } returns null
        assertFalse(StreamPushRouter.handle(context, ring))

        assertTrue(enqueued.isEmpty())
        assertEquals(PushClaims.State.UNKNOWN, claimOf())
    }

    @Test
    fun `in the background a push goes to the background engine, claimed`() {
        assertTrue(StreamPushRouter.handle(context, ring))

        assertEquals(listOf(ring), enqueued)
        assertEquals(PushClaims.State.PENDING, claimOf())
    }

    @Test
    fun `in the foreground a push goes to the ready engine, and its answer settles the claim`() {
        foreground = true
        val idle = FakeTarget(isReady = false)
        val ready = FakeTarget(isReady = true)
        ForegroundPushTargets.add(ready)
        ForegroundPushTargets.add(idle)

        StreamPushRouter.handle(context, ring)

        assertTrue(enqueued.isEmpty())
        assertTrue(idle.pushes.isEmpty())
        assertEquals(listOf(ring), ready.pushes)

        ready.answers.single()(Result.success(true))
        assertEquals(PushClaims.State.HANDLED, claimOf())
    }

    @Test
    fun `a foreground engine that does not take the push hands it to the background engine, still claimed`() {
        foreground = true
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        ready.answers.single()(Result.failure(ForegroundPushUnanswered("no push manager on Dart")))

        assertEquals(listOf(ring), enqueued)
        assertEquals("under the claim the router took", 1, enqueuedClaims.filterNotNull().size)
        assertEquals(PushClaims.State.PENDING, claimOf())
    }

    @Test
    fun `a push the foreground Dart failed on is settled as not handled, not run again`() {
        foreground = true
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        ready.answers.single()(Result.failure(IllegalStateException("error: getCall failed")))

        assertTrue(enqueued.isEmpty())
        assertEquals(PushClaims.State.UNHANDLED, claimOf())
    }

    @Test
    fun `a foreground engine that never answers hands the push to the background engine in time`() {
        foreground = true
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        shadowOf(Looper.getMainLooper())
            .idleFor(Duration.ofMillis(StreamPushRouter.FOREGROUND_TIMEOUT_MS - 1))
        assertTrue(enqueued.isEmpty())

        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(1))
        assertEquals(listOf(ring), enqueued)

        // Its late answer changes nothing: the background engine settles the claim.
        ready.answers.single()(Result.success(true))
        assertEquals(1, enqueued.size)
        assertEquals(PushClaims.State.PENDING, claimOf())
    }

    @Test
    fun `a foreground engine that answers in time cancels the fallback`() {
        foreground = true
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        ready.answers.single()(Result.success(true))
        shadowOf(Looper.getMainLooper())
            .idleFor(Duration.ofMillis(StreamPushRouter.FOREGROUND_TIMEOUT_MS))

        assertTrue(enqueued.isEmpty())
        assertEquals(PushClaims.State.HANDLED, claimOf())
    }

    @Test
    fun `a missed call is routed too`() {
        val missed = ring + ("type" to "call.missed")

        StreamPushRouter.handle(context, missed)

        assertEquals(listOf(missed), enqueued)
        assertEquals(PushClaims.State.PENDING, claimOf("call.missed"))
    }

    @Test
    fun `the same push delivered again while pending is routed once`() {
        StreamPushRouter.handle(context, ring)
        StreamPushRouter.handle(context, ring)

        assertEquals(1, enqueued.size)
    }

    @Test
    fun `in the foreground with no ready engine a push goes to the background engine`() {
        foreground = true
        ForegroundPushTargets.add(FakeTarget(isReady = false))

        StreamPushRouter.handle(context, ring)

        assertEquals(listOf(ring), enqueued)
    }

    @Test
    fun `the same push after the first was decided is routed again`() {
        StreamPushRouter.handle(context, ring)
        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))
        StreamPushRouter.handle(context, ring)

        assertEquals(2, enqueued.size)
    }

    @Test
    fun `a push handed over off the main thread is routed on it`() {
        var answered: Boolean? = null
        val thread = Thread { answered = StreamPushRouter.handle(context, ring) }
        thread.start()
        thread.join()

        assertEquals(true, answered)
        assertTrue(enqueued.isEmpty())

        shadowOf(Looper.getMainLooper()).idle()
        assertEquals(listOf(ring), enqueued)
    }

    @Test
    fun `the receiver routes the message's own keys`() {
        val intent = Intent("com.google.android.c2dm.intent.RECEIVE").putExtras(
            Bundle().apply {
                ring.forEach { (key, value) -> putString(key, value) }
                putString("google.message_id", "m1")
                putString("google.delivered_priority", "high")
                putString("gcm.n.e", "1")
                putString("from", "1234")
                putString("collapse_key", "app")
            },
        )

        StreamPushReceiver().onReceive(context, intent)

        assertEquals(listOf(ring), enqueued)
    }

    @Test
    fun `an app's own messaging service routes a Stream push through the message handler`() {
        val message = RemoteMessage.Builder("1234@fcm.googleapis.com").setData(ring).build()
        val other = RemoteMessage.Builder("1234@fcm.googleapis.com")
            .setData(mapOf("sender" to "other"))
            .build()

        assertTrue(StreamPushMessageHandler.handleMessage(context, message))
        assertFalse(StreamPushMessageHandler.handleMessage(context, other))

        assertEquals(listOf(ring), enqueued)
    }
}
