package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.BroadcastReceiver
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
import io.mockk.spyk
import io.mockk.verify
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

    private class FakeTarget(override var isReady: Boolean) : ForegroundPushTarget {
        val pushes = mutableListOf<Map<String, String>>()
        val answers = mutableListOf<(Result<Any?>) -> Unit>()

        override fun handlePush(data: Map<String, String>, onResult: (Result<Any?>) -> Unit) {
            pushes += data
            answers += onResult
        }
    }

    private var settled = 0

    private fun handleRing() = StreamPushRouter.handle(context, ring) { settled++ }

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
    fun `with no engine attached to the app's activity a push goes to the background engine, claimed`() {
        assertTrue(StreamPushRouter.handle(context, ring))

        assertEquals(listOf(ring), enqueued)
        assertEquals(PushClaims.State.PENDING, claimOf())
    }

    @Test
    fun `a push goes to the engine attached to the app's activity, in the background too, and its answer settles the claim`() {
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
    fun `an app engine that does not take the push hands it to the background engine, still claimed`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        ready.answers.single()(Result.failure(ForegroundPushUnanswered("no push manager on Dart")))

        assertEquals(listOf(ring), enqueued)
        assertEquals("under the claim the router took", 1, enqueuedClaims.filterNotNull().size)
        assertEquals(PushClaims.State.PENDING, claimOf())
    }

    @Test
    fun `a push the app's Dart failed on is settled as not handled, not run again`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        ready.answers.single()(Result.failure(IllegalStateException("error: getCall failed")))

        assertTrue(enqueued.isEmpty())
        assertEquals(PushClaims.State.UNHANDLED, claimOf())
    }

    @Test
    fun `an app engine that never answers hands the push to the background engine in time`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        shadowOf(Looper.getMainLooper())
            .idleFor(Duration.ofMillis(StreamPushRouter.APP_ENGINE_TIMEOUT_MS - 1))
        assertTrue(enqueued.isEmpty())

        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(1))
        assertEquals(listOf(ring), enqueued)

        // Its late answer changes nothing: the background engine settles the claim.
        ready.answers.single()(Result.success(true))
        assertEquals(1, enqueued.size)
        assertEquals(PushClaims.State.PENDING, claimOf())
    }

    @Test
    fun `an app engine that answers in time cancels the fallback`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        StreamPushRouter.handle(context, ring)
        ready.answers.single()(Result.success(true))
        shadowOf(Looper.getMainLooper())
            .idleFor(Duration.ofMillis(StreamPushRouter.APP_ENGINE_TIMEOUT_MS))

        assertTrue(enqueued.isEmpty())
        assertEquals(PushClaims.State.HANDLED, claimOf())
    }

    @Test
    fun `a push is settled once the app's engine answers it`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        handleRing()
        assertEquals("while the app's engine runs it", 0, settled)

        ready.answers.single()(Result.success(true))
        shadowOf(Looper.getMainLooper())
            .idleFor(Duration.ofMillis(StreamPushRouter.APP_ENGINE_TIMEOUT_MS))
        assertEquals(1, settled)
    }

    @Test
    fun `a push the app's Dart failed on is settled`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }

        handleRing()
        ready.answers.single()(Result.failure(IllegalStateException("error: getCall failed")))

        assertEquals(1, settled)
    }

    @Test
    fun `a push the app engine does not take is settled once it is queued for the background engine`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }
        var queuedWhenSettled = 0

        StreamPushRouter.handle(context, ring) { queuedWhenSettled = enqueued.size }
        ready.answers.single()(Result.failure(ForegroundPushUnanswered("the engine went away")))

        assertEquals(1, queuedWhenSettled)
    }

    @Test
    fun `a push the app engine never answers is settled at the timeout, within a broadcast's 10 s`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }
        assertTrue(StreamPushRouter.APP_ENGINE_TIMEOUT_MS < 10_000)

        handleRing()
        shadowOf(Looper.getMainLooper())
            .idleFor(Duration.ofMillis(StreamPushRouter.APP_ENGINE_TIMEOUT_MS))
        assertEquals(1, settled)

        ready.answers.single()(Result.success(true))
        assertEquals("not again by the late answer", 1, settled)
    }

    @Test
    fun `a push for the background engine and one pending already are settled at once`() {
        handleRing()
        assertEquals(1, settled)

        handleRing()
        assertEquals(2, settled)
        assertEquals(1, enqueued.size)
    }

    @Test
    fun `a push the plugin does not take is not settled`() {
        assertFalse(StreamPushRouter.handle(context, mapOf("sender" to "other")) { settled++ })

        assertEquals(0, settled)
    }

    @Test
    fun `the receiver keeps its broadcast open until the app's engine answers`() {
        val ready = FakeTarget(isReady = true).also { ForegroundPushTargets.add(it) }
        val broadcast = mockk<BroadcastReceiver.PendingResult>(relaxed = true)
        val receiver = spyk(StreamPushReceiver()) { every { goAsync() } returns broadcast }

        receiver.onReceive(context, pushIntent(ring))
        verify(exactly = 0) { broadcast.finish() }

        ready.answers.single()(Result.success(true))
        verify(exactly = 1) { broadcast.finish() }
    }

    @Test
    fun `the receiver finishes the broadcast of a push the plugin does not take`() {
        val broadcast = mockk<BroadcastReceiver.PendingResult>(relaxed = true)
        val receiver = spyk(StreamPushReceiver()) { every { goAsync() } returns broadcast }

        receiver.onReceive(context, pushIntent(mapOf("sender" to "other")))

        verify(exactly = 1) { broadcast.finish() }
    }

    private fun pushIntent(data: Map<String, String>) =
        Intent("com.google.android.c2dm.intent.RECEIVE").putExtras(
            Bundle().apply { data.forEach { (key, value) -> putString(key, value) } },
        )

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
    fun `with only engines not attached to an activity a push goes to the background engine`() {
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
