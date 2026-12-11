package io.getstream.video.flutter.stream_video_push_notification.notification

import android.app.NotificationManager
import android.content.Context
import android.graphics.Bitmap
import android.graphics.drawable.BitmapDrawable
import android.os.Build
import androidx.test.core.app.ApplicationProvider
import coil.target.Target
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallConstants
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallNotificationManager
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallNotificationService
import io.getstream.video.flutter.stream_video_push_notification.core.CallPayloadMapper
import io.getstream.video.flutter.stream_video_push_notification.core.RingingCall
import io.mockk.every
import io.mockk.mockk
import io.mockk.mockkObject
import io.mockk.unmockkObject
import io.mockk.verify
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNotSame
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/**
 * Pins that calls keep their own notifications and avatars, and that a cleared notification's
 * avatar load changes nothing, with the avatar loads captured instead of run.
 */
@RunWith(RobolectricTestRunner::class)
class IncomingCallNotificationManagerTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()
    private val notifications: NotificationManager
        get() = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    /** The avatar loads started so far, by URL, oldest first. */
    private val loads = mutableMapOf<String, MutableList<Target>>()

    private val ringtone = mockk<RingtonePlayer>(relaxed = true)

    private val manager by lazy {
        IncomingCallNotificationManager(
            context,
            ringtone = ringtone,
            incomingBuilder = IncomingCallNotificationBuilder(
                context,
                Build.VERSION_CODES.UPSIDE_DOWN_CAKE,
            ),
            loadCircleImage = { _, url, _, target ->
                loads.getOrPut(url) { mutableListOf() } += target
            },
        )
    }

    private fun call(id: String) =
        RingingCall(id = id, callerName = id, avatar = "https://x.io/$id.png")

    private fun posted(id: String) =
        notifications.activeNotifications.single { it.id == id.hashCode() }.notification

    /** The call id the posted notification's full-screen intent carries. */
    private fun callIdOf(id: String) = shadowOf(posted(id).fullScreenIntent).savedIntent
        .getBundleExtra(IncomingCallConstants.EXTRA_CALL_INCOMING_DATA)
        ?.getString(IncomingCallConstants.EXTRA_CALL_ID)

    /** Finishes the latest avatar load of call [id], or the one [index] counts from the first. */
    private fun loadAvatar(id: String, index: Int = -1) {
        val started = loads.getValue("https://x.io/$id.png")
        started[if (index < 0) started.lastIndex else index]
            .onSuccess(BitmapDrawable(context.resources, bitmap))
    }

    private val bitmap: Bitmap = Bitmap.createBitmap(4, 4, Bitmap.Config.ARGB_8888)

    @Test
    fun `two calls get their own notifications and avatars`() {
        manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))
        manager.showIncomingNotification(CallPayloadMapper.toBundle(call("b")))

        assertEquals(
            setOf("a".hashCode(), "b".hashCode()),
            notifications.activeNotifications.map { it.id }.toSet(),
        )
        assertEquals("b".hashCode(), manager.currentIncomingNotification?.id)

        loadAvatar("a")

        assertNotNull(posted("a").getLargeIcon())
        assertEquals("a", callIdOf("a"))
        assertNull(posted("b").getLargeIcon())

        loadAvatar("b")

        assertNotNull(posted("b").getLargeIcon())
        assertEquals("b", callIdOf("b"))
        assertEquals("a", callIdOf("a"))
        // The ringing service posts the current notification, which now shows the avatar.
        assertNotNull(manager.currentIncomingNotification?.notification?.getLargeIcon())
    }

    @Test
    fun `an avatar that loads after its call was cleared changes nothing`() {
        manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))
        manager.showIncomingNotification(CallPayloadMapper.toBundle(call("b")))

        manager.clearIncomingNotification(CallPayloadMapper.toBundle(call("a")), false)
        loadAvatar("a")

        assertEquals(listOf("b".hashCode()), notifications.activeNotifications.map { it.id })
        assertEquals("b".hashCode(), manager.currentIncomingNotification?.id)

        // Clearing the first call leaves the second call's avatar load running.
        loadAvatar("b")
        assertNotNull(posted("b").getLargeIcon())
        assertEquals("b", callIdOf("b"))
    }

    @Test
    fun `an older load finishing does not forget the newer load of the same call`() {
        val data = CallPayloadMapper.toBundle(call("a"))
        manager.showIncomingNotification(data)
        manager.showIncomingNotification(data)

        // The first load was replaced by the second; finishing it must leave the second tracked,
        // so clearing the call still cancels it.
        loadAvatar("a", index = 0)
        manager.clearIncomingNotification(data, false)
        loadAvatar("a")

        assertEquals(emptyList<Int>(), notifications.activeNotifications.map { it.id })
    }

    /** Runs [block] with the ringing service taking every ring over, as it does on API 37. */
    private fun withRingingService(block: () -> Unit) {
        mockkObject(IncomingCallNotificationService.Companion)
        every { IncomingCallNotificationService.startRinging(any(), any()) } returns true
        try {
            block()
        } finally {
            unmockkObject(IncomingCallNotificationService.Companion)
        }
    }

    @Test
    fun `a call the ringing service rings is posted by the service alone`() = withRingingService {
        manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))

        // A second post while the heads-up slides in makes it blink: the service posts the
        // notification as it moves to the foreground, and rings from there.
        assertEquals(emptyList<Int>(), notifications.activeNotifications.map { it.id })
        assertEquals("a".hashCode(), manager.currentIncomingNotification?.id)
        verify(exactly = 0) { ringtone.play(any()) }

        // Unless the service cannot move to the foreground.
        manager.postCurrentIncomingNotification()

        assertEquals("a", callIdOf("a"))
    }

    @Test
    fun `an avatar that loads before the ringing service posts is left to the service`() =
        withRingingService {
            manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))

            // A cached avatar loads at once, before the service has posted anything.
            loadAvatar("a")

            assertEquals(emptyList<Int>(), notifications.activeNotifications.map { it.id })
            assertNotNull(manager.currentIncomingNotification?.notification?.getLargeIcon())
        }

    @Test
    fun `an avatar that loads after the ringing service posted is posted here`() =
        withRingingService {
            manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))
            manager.onIncomingNotificationPostedByService()

            loadAvatar("a")

            assertNotNull(posted("a").getLargeIcon())
            assertEquals("a", callIdOf("a"))
        }

    @Test
    fun `a ring that takes the ringing service over posts the ring it replaced`() =
        withRingingService {
            manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))
            manager.showIncomingNotification(CallPayloadMapper.toBundle(call("b")))

            // The service posts only the current ring, so the one it never got to is posted here.
            assertEquals(listOf("a".hashCode()), notifications.activeNotifications.map { it.id })
            assertEquals("b".hashCode(), manager.currentIncomingNotification?.id)
        }

    @Test
    fun `a call cleared before the ringing service posts is not posted`() = withRingingService {
        val data = CallPayloadMapper.toBundle(call("a"))
        manager.showIncomingNotification(data)
        manager.clearIncomingNotification(data, false)

        manager.postCurrentIncomingNotification()

        assertEquals(emptyList<Int>(), notifications.activeNotifications.map { it.id })
    }

    @Test
    fun `with notifications off a call is posted without ringing`() = withRingingService {
        shadowOf(notifications).setNotificationsEnabled(false)

        manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))

        assertEquals("a", callIdOf("a"))
        verify(exactly = 0) { ringtone.play(any()) }
        verify(exactly = 0) { IncomingCallNotificationService.startRinging(any(), any()) }
    }

    @Test
    fun `a call rung without the ringing service is posted and rung here`() {
        manager.showIncomingNotification(CallPayloadMapper.toBundle(call("a")))

        assertEquals("a", callIdOf("a"))
        verify(exactly = 1) { ringtone.play(any()) }
    }

    private fun missedCall(id: String) = call(id).copy(missedNotificationId = MISSED_ID)

    private fun postedMissed() =
        notifications.activeNotifications.singleOrNull { it.id == MISSED_ID }?.notification

    @Test
    fun `a missed-call avatar reposts its notification once it loads`() {
        manager.showMissCallNotification(CallPayloadMapper.toBundle(missedCall("m")))
        val withoutAvatar = postedMissed()

        loadAvatar("m")

        assertNotNull(withoutAvatar)
        assertNotSame(withoutAvatar, postedMissed())
    }

    @Test
    fun `clearing a missed-call notification cancels its avatar load`() {
        val data = CallPayloadMapper.toBundle(missedCall("m"))
        manager.showMissCallNotification(data)

        manager.clearMissCallNotification(data)
        loadAvatar("m")

        assertNull(postedMissed())
    }

    private companion object {
        const val MISSED_ID = 7
    }
}
