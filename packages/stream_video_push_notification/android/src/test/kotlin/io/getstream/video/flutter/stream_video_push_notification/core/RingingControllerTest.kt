package io.getstream.video.flutter.stream_video_push_notification.core

import android.content.Context
import android.os.Bundle
import android.telecom.DisconnectCause
import androidx.test.core.app.ApplicationProvider
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallConstants
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallNotificationManager
import io.getstream.video.flutter.stream_video_push_notification.telecom.TelecomIntegration
import io.mockk.every
import io.mockk.mockk
import io.mockk.slot
import io.mockk.verify
import io.mockk.verifyOrder
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/**
 * Pins each step of [RingingController] against an in-memory store, a mocked notification
 * manager and a mocked Telecom integration.
 */
@RunWith(RobolectricTestRunner::class)
class RingingControllerTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    private val store = InMemoryCallStore()
    private val notifications = mockk<IncomingCallNotificationManager>(relaxed = true)
    private val telecom = mockk<TelecomIntegration>(relaxed = true)
    private val ringTimer = mockk<RingTimer>(relaxed = true)
    private val events = mutableListOf<Pair<String, Map<String, Any?>>>()
    private lateinit var controller: RingingController

    @Before
    fun createController() {
        RingingComponents.silenceEvents = false
        controller = RingingController(
            context,
            store,
            notifications,
            telecom,
            ringTimer,
        ) { event, body -> events += event to body }
    }

    @After
    fun resetSilence() {
        RingingComponents.silenceEvents = false
    }

    private val call = RingingCall(id = CALL_ID, callerName = "Ada")
    private val bundle: Bundle get() = CallPayloadMapper.toBundle(call)

    private fun eventNames() = events.map { it.first }

    @Test
    fun `incoming registers with Telecom before showing, then reports and stores the call`() {
        val data = bundle

        controller.handle(IncomingCallConstants.ACTION_CALL_INCOMING, data)

        verifyOrder {
            telecom.registerIncomingCall(call)
            notifications.showIncomingNotification(data)
        }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_INCOMING), eventNames())
        assertEquals(listOf(call), store.all())
    }

    @Test
    fun `incoming still rings when the Telecom registration throws`() {
        every { telecom.registerIncomingCall(any()) } throws
            IllegalStateException("telecom down")
        val data = bundle

        controller.handle(IncomingCallConstants.ACTION_CALL_INCOMING, data)

        verify { notifications.showIncomingNotification(data) }
        assertEquals(listOf(call), store.all())
    }

    @Test
    fun `start reports the call, stores it accepted and registers it as outgoing`() {
        controller.handle(IncomingCallConstants.ACTION_CALL_START, bundle)

        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_START), eventNames())
        assertEquals(listOf(call.copy(isAccepted = true)), store.all())
        verify { telecom.registerOutgoingCall(call) }
    }

    @Test
    fun `accept clears the ring as accepted, reports, stores accepted and answers Telecom`() {
        store.add(call)
        val data = bundle

        controller.handle(IncomingCallConstants.ACTION_CALL_ACCEPT, data)

        verify { notifications.clearIncomingNotification(data, true) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_ACCEPT), eventNames())
        assertEquals(true, store.byId(CALL_ID)?.isAccepted)
        verify { telecom.answer(CALL_ID) }
    }

    @Test
    fun `stopRinging clears the ring as accepted and reports, stores and answers nothing`() {
        store.add(call)
        val data = bundle

        controller.stopRinging(data)

        verify { ringTimer.cancel(CALL_ID) }
        verify { notifications.clearIncomingNotification(data, true) }
        assertEquals(emptyList<String>(), eventNames())
        assertEquals(listOf(call), store.all())
        verify(exactly = 0) { telecom.answer(any()) }
    }

    @Test
    fun `a second ring of a call already ringing is not shown again`() {
        val first = call.copy(extra = mapOf("callCid" to "default:a"))
        controller.handle(
            IncomingCallConstants.ACTION_CALL_INCOMING,
            CallPayloadMapper.toBundle(first),
        )

        controller.handle(
            IncomingCallConstants.ACTION_CALL_INCOMING,
            CallPayloadMapper.toBundle(first.copy(id = "another-uuid")),
        )

        verify(exactly = 1) { notifications.showIncomingNotification(any()) }
        assertNull(store.byId("another-uuid"))
    }

    @Test
    fun `a ring an earlier process left in the store does not stop a new ring`() {
        val cid = mapOf("callCid" to "default:a")
        store.add(call.copy(extra = cid))

        controller.handle(
            IncomingCallConstants.ACTION_CALL_INCOMING,
            CallPayloadMapper.toBundle(call.copy(id = "another-uuid", extra = cid)),
        )

        verify(exactly = 1) { notifications.showIncomingNotification(any()) }
    }

    @Test
    fun `a repeated incoming for an accepted call keeps it accepted`() {
        controller.handle(IncomingCallConstants.ACTION_CALL_ACCEPT, bundle)

        controller.handle(IncomingCallConstants.ACTION_CALL_INCOMING, bundle)

        assertEquals(true, store.byId(CALL_ID)?.isAccepted)
    }

    @Test
    fun `decline clears the ring, reports, forgets the call and rejects it in Telecom`() {
        store.add(call)
        val data = bundle

        controller.handle(IncomingCallConstants.ACTION_CALL_DECLINE, data)

        verify { notifications.clearIncomingNotification(data, false) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_DECLINE), eventNames())
        assertNull(store.byId(CALL_ID))
        verify { telecom.disconnect(CALL_ID, DisconnectCause.REJECTED) }
    }

    @Test
    fun `ended clears the ring, reports, forgets the call and disconnects Telecom as local`() {
        store.add(call)
        controller.handle(IncomingCallConstants.ACTION_CALL_ENDED, bundle)

        verify { notifications.clearIncomingNotification(any(), false) }
        assertNull(store.byId(CALL_ID))
        verify(exactly = 1) { telecom.disconnect(CALL_ID, DisconnectCause.LOCAL) }
        verify { ringTimer.cancel(CALL_ID) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_ENDED), eventNames())
    }

    @Test
    fun `timeout clears the ring, reports, forgets the call and misses it in Telecom`() {
        store.add(call)

        controller.handle(IncomingCallConstants.ACTION_CALL_TIMEOUT, bundle)

        verify { notifications.clearIncomingNotification(any(), false) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_TIMEOUT), eventNames())
        assertNull(store.byId(CALL_ID))
        verify { telecom.disconnect(CALL_ID, DisconnectCause.MISSED) }
    }

    @Test
    fun `connected reports and activates the Telecom call`() {
        controller.onConnected(bundle)

        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_CONNECTED), eventNames())
        verify { telecom.activate(CALL_ID) }
    }

    @Test
    fun `callback clears the missed-call notification and reports`() {
        val data = bundle

        controller.handle(IncomingCallConstants.ACTION_CALL_CALLBACK, data)

        verify { notifications.clearMissCallNotification(data) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_CALLBACK), eventNames())
    }

    @Test
    fun `an event carries endedBySystem from the Bundle`() {
        val data = bundle.apply {
            putBoolean(IncomingCallConstants.EXTRA_CALL_ENDED_BY_SYSTEM, true)
        }

        controller.handle(IncomingCallConstants.ACTION_CALL_ENDED, data)

        assertEquals(true, events.single().second["endedBySystem"])
    }

    @Test
    fun `a Telecom event is not sent while events are silenced`() {
        RingingComponents.silenceEvents = true

        controller.onEvent(IncomingCallConstants.ACTION_CALL_TOGGLE_HOLD, mapOf("id" to CALL_ID))

        assertEquals(emptyList<String>(), eventNames())
    }

    @Test
    fun `while events are silenced the step runs without reporting`() {
        RingingComponents.silenceEvents = true

        controller.handle(IncomingCallConstants.ACTION_CALL_DECLINE, bundle)

        assertEquals(emptyList<String>(), eventNames())
        verify { telecom.disconnect(CALL_ID, DisconnectCause.REJECTED) }
    }

    @Test
    fun `a step that throws skips the rest of that step only`() {
        every { notifications.clearIncomingNotification(any(), any()) } throws
            IllegalStateException("notification manager down")
        store.add(call)

        controller.handle(IncomingCallConstants.ACTION_CALL_DECLINE, bundle)
        controller.onConnected(bundle)

        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_CONNECTED), eventNames())
        assertEquals(listOf(call), store.all())
    }

    @Test
    fun `endCall ends an accepted call and declines one that was not accepted`() {
        store.add(call.copy(isAccepted = true))
        store.add(RingingCall(id = "other"))

        controller.endCall(CALL_ID)
        controller.endCall("other")
        controller.endCall("unknown")

        assertEquals(
            listOf(
                IncomingCallConstants.ACTION_CALL_ENDED,
                IncomingCallConstants.ACTION_CALL_DECLINE,
            ),
            eventNames(),
        )
        verify { telecom.disconnect(CALL_ID, DisconnectCause.LOCAL) }
        verify { telecom.disconnect("other", DisconnectCause.REJECTED) }
        assertEquals(emptyList<RingingCall>(), store.all())
    }

    @Test
    fun `callConnected reports a stored call and ignores an unknown one`() {
        store.add(call)

        controller.callConnected(CALL_ID)
        controller.callConnected("unknown")

        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_CONNECTED), eventNames())
        verify(exactly = 1) { telecom.activate(any()) }
    }

    @Test
    fun `endAllCalls ends every stored call, forgets them and sweeps Telecom`() {
        store.add(call.copy(isAccepted = true))
        store.add(RingingCall(id = "other"))

        controller.endAllCalls()

        assertEquals(
            listOf(
                IncomingCallConstants.ACTION_CALL_ENDED,
                IncomingCallConstants.ACTION_CALL_DECLINE,
            ),
            eventNames(),
        )
        assertEquals(emptyList<RingingCall>(), store.all())
        // Telecom sees the local sweep before the declined call's own disconnect.
        verifyOrder {
            telecom.disconnectAll(DisconnectCause.LOCAL)
            telecom.disconnect("other", DisconnectCause.REJECTED)
        }
    }

    @Test
    fun `dismissing as accepted answers and ends the ring of the cid's calls, keeping Telecom`() {
        store.add(RingingCall(id = "a", extra = mapOf("callCid" to "default:a")))
        store.add(RingingCall(id = "b", extra = mapOf("callCid" to "default:b")))

        controller.dismissRingingCall("default:a", DismissReason.ACCEPTED)

        verify { telecom.answer("a") }
        verify(exactly = 0) { telecom.answer("b") }
        verify(exactly = 0) { telecom.disconnect(any(), any()) }
        verify { ringTimer.cancel("a") }
        assertEquals(true, store.byId("a")?.isAccepted)
        assertEquals(false, store.byId("b")?.isAccepted)
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_DISMISSED), eventNames())
        assertEquals("accepted", events.single().second["reason"])
    }

    @Test
    fun `a call dismissed as accepted ends in Telecom when it is ended`() {
        store.add(RingingCall(id = "a", extra = mapOf("callCid" to "default:a")))
        controller.dismissRingingCall("default:a", DismissReason.ACCEPTED)

        controller.endCall("a")

        verify { telecom.disconnect("a", DisconnectCause.LOCAL) }
        assertNull(store.byId("a"))
        assertEquals(IncomingCallConstants.ACTION_CALL_ENDED, eventNames().last())
    }

    @Test
    fun `dismissing leaves a call already accepted alone`() {
        store.add(RingingCall(id = "a", extra = mapOf("callCid" to "default:a"), isAccepted = true))

        controller.dismissRingingCall("default:a", DismissReason.ACCEPTED)
        controller.dismissRingingCall("default:a", DismissReason.REMOTE_CANCELLED)

        verify(exactly = 0) { telecom.answer(any()) }
        verify(exactly = 0) { telecom.disconnect(any(), any()) }
        assertEquals(emptyList<String>(), eventNames())
        assertEquals(true, store.byId("a")?.isAccepted)
    }

    @Test
    fun `dismissing for another reason disconnects Telecom with that reason's cause`() {
        val reasons = listOf(
            DismissReason.REMOTE_CANCELLED to DisconnectCause.REMOTE,
            DismissReason.ANSWERED_ELSEWHERE to DisconnectCause.REMOTE,
            DismissReason.MISSED to DisconnectCause.MISSED,
        )
        reasons.forEach { (reason, cause) ->
            store.add(call)

            controller.dismissRingingCall(null, reason)

            verify { telecom.disconnect(CALL_ID, cause) }
            assertEquals(reason.wireName, events.last().second["reason"])
            assertNull(store.byId(CALL_ID))
        }
        verify(exactly = 0) { telecom.answer(any()) }
        verify(exactly = 3) { notifications.clearIncomingNotification(any(), false) }
    }

    @Test
    fun `dismissRingingCall without a cid dismisses every stored call`() {
        store.add(RingingCall(id = "a"))
        store.add(RingingCall(id = "b"))

        controller.dismissRingingCall(null, DismissReason.ACCEPTED)

        verify { telecom.answer("a") }
        verify { telecom.answer("b") }
        assertEquals(listOf(true, true), store.all().map { it.isAccepted })
    }

    @Test
    fun `dismissRingingCall with a cid no stored call has dismisses nothing`() {
        store.add(RingingCall(id = "a", extra = mapOf("callCid" to "default:a")))

        controller.dismissRingingCall("default:none", DismissReason.REMOTE_CANCELLED)

        assertEquals(listOf("a"), store.all().map { it.id })
        assertEquals(emptyList<String>(), eventNames())
        verify(exactly = 0) { telecom.disconnect(any(), any()) }
    }

    // The ring timer.

    @Test
    fun `an incoming call starts the ring timer, and every way the ring ends cancels it`() {
        controller.onIncoming(bundle)
        verify { ringTimer.start(call) }

        controller.onAccept(bundle)
        controller.onDecline(bundle)
        controller.onEnded(bundle)
        controller.onIncoming(bundle)
        controller.showMissedCall(bundle)

        verify(exactly = 4) { ringTimer.cancel(CALL_ID) }
    }

    @Test
    fun `a ring that times out while still ringing ends as missed`() {
        store.add(call)

        controller.onRingTimedOut(CALL_ID)

        verify { notifications.clearIncomingNotification(any(), false) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_TIMEOUT), eventNames())
        verify { telecom.disconnect(CALL_ID, DisconnectCause.MISSED) }
        assertNull(store.byId(CALL_ID))
    }

    @Test
    fun `the timeout broadcast for a call still ringing ends it as missed`() {
        store.add(call)

        controller.handle(IncomingCallConstants.ACTION_CALL_TIMEOUT, bundle)

        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_TIMEOUT), eventNames())
        verify { telecom.disconnect(CALL_ID, DisconnectCause.MISSED) }
        assertNull(store.byId(CALL_ID))
    }

    @Test
    fun `a ring timeout with an unreadable store is logged, not thrown`() {
        val failingStore = mockk<CallStore> {
            every { byId(any()) } throws IllegalStateException("corrupt")
        }
        val withFailingStore = RingingController(
            context,
            failingStore,
            notifications,
            telecom,
            ringTimer,
        ) { event, body -> events += event to body }

        withFailingStore.onRingTimedOut(CALL_ID)

        assertEquals(emptyList<String>(), eventNames())
    }

    @Test
    fun `a ring timeout for a call accepted or no longer stored does nothing`() {
        store.add(call.copy(isAccepted = true))

        controller.onRingTimedOut(CALL_ID)
        controller.onRingTimedOut("unknown")
        controller.handle(IncomingCallConstants.ACTION_CALL_TIMEOUT, bundle)

        assertEquals(emptyList<String>(), eventNames())
        verify(exactly = 0) { telecom.disconnect(any(), any()) }
        assertEquals(true, store.byId(CALL_ID)?.isAccepted)
    }

    @Test
    fun `showMissedCall ends the ringing call with the same cid, whatever the missed call's id`() {
        val ringing = RingingCall(id = "ring-id", extra = mapOf("callCid" to "default:abc"))
        val accepted = RingingCall(
            id = "accepted-id",
            extra = mapOf("callCid" to "default:abc"),
            isAccepted = true,
        )
        store.add(ringing)
        store.add(accepted)
        val missed = CallPayloadMapper.toBundle(
            RingingCall(id = "push-id", extra = mapOf("callCid" to "default:abc")),
        )

        controller.showMissedCall(missed)

        val cleared = slot<Bundle>()
        verify { notifications.clearIncomingNotification(capture(cleared), false) }
        assertEquals("ring-id", cleared.captured.getString(IncomingCallConstants.EXTRA_CALL_ID))
        verify { ringTimer.cancel("ring-id") }
        verify { telecom.disconnect("ring-id", DisconnectCause.MISSED) }
        verify(exactly = 0) { telecom.disconnect("accepted-id", any()) }
        verify { notifications.showMissCallNotification(missed) }
        assertEquals(listOf("accepted-id"), store.all().map { it.id })
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_DISMISSED), eventNames())
        assertEquals("missed", events.single().second["reason"])
    }

    @Test
    fun `showMissedCall replaces the ring with the missed call and dismisses it as missed`() {
        store.add(call)

        controller.showMissedCall(bundle)

        verifyOrder {
            notifications.clearIncomingNotification(any(), false)
            notifications.showMissCallNotification(any())
        }
        assertNull(store.byId(CALL_ID))
        verify { telecom.disconnect(CALL_ID, DisconnectCause.MISSED) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_DISMISSED), eventNames())
    }

    @Test
    fun `showMissedCall for a call it does not store only shows the notification`() {
        val data = bundle

        controller.showMissedCall(data)

        verify { notifications.showMissCallNotification(data) }
        // Nothing rang for it here, so Telecom never had its id.
        verify(exactly = 0) { telecom.disconnect(any(), any()) }
        verify(exactly = 0) { notifications.clearIncomingNotification(any(), any()) }
        verify(exactly = 0) { ringTimer.cancel(any()) }
        assertEquals(emptyList<String>(), eventNames())
    }

    @Test
    fun `an answer from the system runs the accept step`() {
        store.add(call)

        controller.onAnsweredBySystem(call)

        verify { notifications.clearIncomingNotification(any(), true) }
        assertEquals(listOf(IncomingCallConstants.ACTION_CALL_ACCEPT), eventNames())
        assertEquals(true, store.byId(CALL_ID)?.isAccepted)
    }

    @Test
    fun `a system hang-up ends a connected call as by the system and declines a ringing one, disconnecting neither again`() {
        store.add(call)
        store.add(RingingCall(id = "ringing"))

        controller.onDisconnectedBySystem(call, wasConnected = true)
        controller.onDisconnectedBySystem(RingingCall(id = "ringing"), wasConnected = false)

        assertEquals(
            listOf(
                IncomingCallConstants.ACTION_CALL_ENDED,
                IncomingCallConstants.ACTION_CALL_DECLINE,
            ),
            eventNames(),
        )
        assertEquals(true, events.first().second["endedBySystem"])
        assertEquals(false, events.last().second["endedBySystem"])
        verify(exactly = 0) { telecom.disconnect(any(), any()) }
        assertEquals(emptyList<RingingCall>(), store.all())
    }

    @Test
    fun `an event from Telecom is sent as it is`() {
        controller.onEvent("event", mapOf("id" to CALL_ID))

        assertEquals(listOf("event" to mapOf("id" to CALL_ID)), events)
    }

    @Test
    fun `an unknown action does nothing`() {
        controller.handle("io.getstream.video.ACTION_UNKNOWN", bundle)

        assertEquals(emptyList<String>(), eventNames())
        assertEquals(emptyList<RingingCall>(), store.all())
    }

    private companion object {
        const val CALL_ID = "call-uuid"
    }
}

/** A [CallStore] in memory, with the same add semantics as [PrefsCallStore]. */
private class InMemoryCallStore : CallStore {
    private val calls = mutableListOf<RingingCall>()

    override fun add(call: RingingCall) {
        val index = calls.indexOfFirst { it.id == call.id }
        if (index >= 0) {
            calls[index] = calls[index].copy(isAccepted = calls[index].isAccepted || call.isAccepted)
        } else {
            calls += call
        }
    }

    override fun remove(id: String) {
        calls.removeAll { it.id == id }
    }

    override fun removeAll() = calls.clear()

    override fun byId(id: String) = calls.firstOrNull { it.id == id }

    override fun byCallCid(callCid: String) = calls.filter { it.callCid == callCid }

    override fun all(): List<RingingCall> = calls.toList()
}
