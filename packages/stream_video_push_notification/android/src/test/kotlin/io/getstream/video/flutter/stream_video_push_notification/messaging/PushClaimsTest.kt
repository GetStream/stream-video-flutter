package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.os.Handler
import android.os.Looper
import io.getstream.video.flutter.stream_video_push_notification.background.PushOutcome
import java.time.Duration
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Pins what the app's own handler learns about a push the plugin took on. */
@RunWith(RobolectricTestRunner::class)
class PushClaimsTest {

    private var now = 0L
    private val claims = PushClaims(Handler(Looper.getMainLooper()), { now }, waitTimeoutMs = 1_000)

    private fun answer(type: String? = "call.ring", cid: String = "default:a"): MutableList<PushClaims.State> {
        val answers = mutableListOf<PushClaims.State>()
        claims.query(type, cid) { answers += it }
        return answers
    }

    private fun advance(millis: Long) =
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(millis))

    @Test
    fun `a run that outlived its claim settles nothing of the claim that replaced it`() {
        val first = claims.claim("call.ring", "default:a")
        now += 1_000
        val second = claims.claim("call.ring", "default:a")
        assertNotNull(second)

        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true), first)
        var state: PushClaims.State? = null
        claims.query("call.ring", "default:a") { state = it }
        assertNull("still pending", state)

        claims.resolve("call.ring", "default:a", PushOutcome.Decided(false), second)
        assertEquals(PushClaims.State.UNHANDLED, state)
    }

    @Test
    fun `a run whose claim was replaced counts as released`() {
        val first = claims.claim("call.ring", "default:a")
        now += 1_000
        val second = claims.claim("call.ring", "default:a")

        assertTrue(claims.isReleased("call.ring", "default:a", first))
        assertEquals(false, claims.isReleased("call.ring", "default:a", second))
    }

    @Test
    fun `the wait restarts when the engine starts running the push`() {
        val id = claims.claim("call.ring", "default:a")
        val answers = answer()

        advance(900)
        now += 900
        claims.started("call.ring", "default:a", id)
        advance(900)
        now += 900
        assertTrue("not released while the engine runs it", answers.isEmpty())
        assertNull("still the same push", claims.claim("call.ring", "default:a"))

        advance(100)
        assertEquals(listOf(PushClaims.State.RELEASED), answers)
    }

    @Test
    fun `a push never taken on is unknown`() {
        assertEquals(listOf(PushClaims.State.UNKNOWN), answer())
    }

    @Test
    fun `a pending push is answered with the plugin's own answer once it is decided`() {
        claims.claim("call.ring", "default:a")
        val answers = answer()
        assertTrue(answers.isEmpty())

        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))

        assertEquals(listOf(PushClaims.State.HANDLED), answers)
        assertEquals(listOf(PushClaims.State.HANDLED), answer())
    }

    @Test
    fun `a push the plugin ran but did not handle is answered unhandled`() {
        claims.claim("call.ring", "default:a")
        claims.resolve("call.ring", "default:a", PushOutcome.Decided(false))

        assertEquals(listOf(PushClaims.State.UNHANDLED), answer())
        assertEquals("unhandled", PushClaims.State.UNHANDLED.wireName)
    }

    @Test
    fun `the same push delivered again while pending is not taken on twice`() {
        assertNotNull(claims.claim("call.ring", "default:a"))
        val answers = answer()

        assertNull(claims.claim("call.ring", "default:a"))
        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))

        assertEquals(listOf(PushClaims.State.HANDLED), answers)
        assertNotNull("a decided push may be taken on again", claims.claim("call.ring", "default:a"))
    }

    @Test
    fun `an undecided push stays pending until Dart answers`() {
        claims.claim("call.ring", "default:a")
        val answers = answer()

        claims.resolve("call.ring", "default:a", PushOutcome.Undecided("slow"))
        assertTrue(answers.isEmpty())

        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))
        assertEquals(listOf(PushClaims.State.HANDLED), answers)
    }

    @Test
    fun `an asker that stops waiting releases only the claim it waited on`() {
        claims.claim("call.ring", "default:a")
        val answers = answer()

        now = 1_000
        assertNotNull("a stale pending claim is replaced", claims.claim("call.ring", "default:a"))
        advance(1_000)

        assertEquals(listOf(PushClaims.State.RELEASED), answers)
        assertTrue("the newer claim is still pending", answer().isEmpty())
    }

    @Test
    fun `a released push is answered released`() {
        claims.claim("call.ring", "default:a")
        val answers = answer()

        claims.resolve("call.ring", "default:a", PushOutcome.Released("no handshake"))

        assertEquals(listOf(PushClaims.State.RELEASED), answers)
    }

    @Test
    fun `only the first outcome counts`() {
        claims.claim("call.ring", "default:a")
        claims.resolve("call.ring", "default:a", PushOutcome.Released("late"))
        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))

        assertEquals(listOf(PushClaims.State.RELEASED), answer())
    }

    @Test
    fun `a push still pending after the wait is released to the asker, once`() {
        claims.claim("call.ring", "default:a")
        val answers = answer()
        assertEquals(false, claims.isReleased("call.ring", "default:a"))

        advance(1_000)
        assertEquals(listOf(PushClaims.State.RELEASED), answers)
        assertTrue(claims.isReleased("call.ring", "default:a"))
        assertEquals("unknown", PushClaims.State.RELEASED.wireName)

        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))
        assertEquals(listOf(PushClaims.State.RELEASED), answers)
    }

    @Test
    fun `a claim pending for longer than anyone waits is replaced`() {
        assertNotNull(claims.claim("call.ring", "default:a"))
        now += 999
        assertNull(claims.claim("call.ring", "default:a"))
        now += 1
        assertNotNull(claims.claim("call.ring", "default:a"))
    }

    @Test
    fun `pushes of another type or call are separate`() {
        claims.claim("call.ring", "default:a")
        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))

        assertEquals(listOf(PushClaims.State.UNKNOWN), answer(type = "call.missed"))
        assertEquals(listOf(PushClaims.State.UNKNOWN), answer(cid = "default:b"))
    }

    @Test
    fun `an old claim is forgotten`() {
        claims.claim("call.ring", "default:a")
        claims.resolve("call.ring", "default:a", PushOutcome.Decided(true))

        now += 5 * 60_000L + 1
        assertEquals(listOf(PushClaims.State.UNKNOWN), answer())
    }
}
