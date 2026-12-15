package io.getstream.video.flutter.stream_video_push_notification

import android.app.Application
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import androidx.test.core.app.ApplicationProvider
import io.getstream.video.flutter.stream_video_push_notification.core.CallPayloadMapper
import io.getstream.video.flutter.stream_video_push_notification.core.RingingCall
import io.getstream.video.flutter.stream_video_push_notification.core.RingingComponents
import io.mockk.every
import io.mockk.mockkObject
import io.mockk.unmockkObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.android.controller.ServiceController

/**
 * Pins what a ringing start of the service posts: the current incoming notification, once, as its
 * foreground notification, or nothing when the call is gone or a newer ring took over.
 *
 * The rings are shown through the shared notification manager with the service's own start
 * captured, and the starts are then delivered to the service by hand, as the system would.
 */
@RunWith(RobolectricTestRunner::class)
class IncomingCallNotificationServiceTest {

    private val context: Application get() = ApplicationProvider.getApplicationContext()
    private val notifications: NotificationManager
        get() = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    private val manager get() = RingingComponents.get(context).notifications

    private lateinit var service: ServiceController<IncomingCallNotificationService>

    @Before
    fun setUp() {
        RingingComponents.reset()
        service = Robolectric.buildService(IncomingCallNotificationService::class.java).create()
    }

    @After
    fun tearDown() {
        service.destroy()
        RingingComponents.reset()
    }

    private fun data(id: String) = CallPayloadMapper.toBundle(RingingCall(id = id, callerName = id))

    /** Shows the ring of [data] with the ringing service taking it over, as it does on API 37. */
    private fun ring(data: Bundle) {
        mockkObject(IncomingCallNotificationService.Companion)
        every { IncomingCallNotificationService.startRinging(any(), any()) } returns true
        try {
            manager.showIncomingNotification(data)
        } finally {
            unmockkObject(IncomingCallNotificationService.Companion)
        }
    }

    private fun start(data: Bundle?) {
        val intent = Intent(context, IncomingCallNotificationService::class.java).apply {
            action = IncomingCallConstants.ACTION_CALL_RINGING
            data?.let { putExtra(IncomingCallConstants.EXTRA_CALL_INCOMING_DATA, it) }
        }
        service.withIntent(intent).startCommand(0, 1)
    }

    private val foregroundId get() = shadowOf(service.get()).lastForegroundNotificationId

    private fun postedIds() = notifications.activeNotifications.map { it.id }

    @Test
    fun `a ringing start posts the current notification as the foreground notification`() {
        val a = data("a")
        ring(a)

        start(a)

        assertEquals("a".hashCode(), foregroundId)
    }

    @Test
    fun `a start without data still posts the current notification`() {
        ring(data("a"))

        start(null)

        assertEquals(listOf("a".hashCode()), postedIds())
    }

    @Test
    fun `a call cleared before the service starts promotes before stopping and posts nothing`() {
        val a = data("a")
        ring(a)
        manager.clearIncomingNotification(a, false)

        start(a)

        // A service started in the foreground that stops without promoting crashes the app.
        assertStoppedAfterPromoting()
        assertEquals(emptyList<Int>(), postedIds())
    }

    @Test
    fun `a start without data or a call promotes before stopping and posts nothing`() {
        start(null)

        assertStoppedAfterPromoting()
        assertEquals(emptyList<Int>(), postedIds())
    }

    private fun assertStoppedAfterPromoting() {
        val shadow = shadowOf(service.get())
        assertEquals(IncomingCallNotificationService.STOP_NOTIFICATION_ID, foregroundId)
        assertTrue(shadow.isForegroundStopped)
        assertTrue(shadow.notificationShouldRemoved)
        assertTrue(shadow.isStoppedBySelf)
    }

    @Test
    fun `a start a newer ring took over leaves the promotion to that ring's start`() {
        val a = data("a")
        val b = data("b")
        ring(a)
        ring(b)

        start(a)

        // The superseded ring was posted by the manager; the service has not posted anything yet.
        assertEquals(0, foregroundId)
        assertEquals(listOf("a".hashCode()), postedIds())

        start(b)

        assertEquals("b".hashCode(), foregroundId)
    }

    @Test
    fun `a start a newer ring took over without the service still promotes`() {
        val a = data("a")
        val b = data("b")
        ring(a)
        // Below API 37 the ringing service does not start, so the manager rings b itself, as it
        // does when the service start is refused or the incoming channel is off.
        manager.showIncomingNotification(b)

        start(a)

        // Promoting is what keeps a service started in the foreground from crashing the app.
        assertEquals("b".hashCode(), foregroundId)
    }
}
