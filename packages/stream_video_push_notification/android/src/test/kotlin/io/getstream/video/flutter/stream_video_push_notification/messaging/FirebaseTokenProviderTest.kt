package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.Context
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import com.google.android.gms.tasks.TaskCompletionSource
import com.google.android.gms.tasks.Tasks
import com.google.firebase.FirebaseApp
import com.google.firebase.FirebaseOptions
import com.google.firebase.messaging.FirebaseMessaging
import io.mockk.every
import io.mockk.mockk
import java.io.IOException
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.shadows.ShadowLog

/** Pins when the provider asks Firebase Messaging for the token, and what it answers. */
@RunWith(RobolectricTestRunner::class)
class FirebaseTokenProviderTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    private val messaging = mockk<FirebaseMessaging>()
    private var messagingAsked = 0

    private val provider by lazy {
        FirebaseTokenProvider(context) {
            messagingAsked++
            messaging
        }
    }

    private val options = FirebaseOptions.Builder()
        .setApplicationId("1:1:android:1")
        .setProjectId("project")
        .setApiKey("key")
        .build()

    @After
    fun clearFirebase() {
        FirebaseApp.clearInstancesForTest()
    }

    /**
     * The token the provider answers, once the main thread ran Firebase's listener. Fails unless
     * it answered exactly once: the method channel accepts one reply per call.
     */
    private fun answer(): Result<String?> {
        val answers = mutableListOf<Result<String?>>()
        provider.token { answers += it }
        shadowOf(Looper.getMainLooper()).idle()
        assertEquals("answers", 1, answers.size)
        return answers.single()
    }

    private fun token(): String? = answer().getOrThrow()

    private fun missingAppWarnings() = ShadowLog.getLogsForTag("StreamFirebaseToken").count {
        it.msg.contains("no default FirebaseApp")
    }

    @Test
    fun `without a default FirebaseApp there is no token, and Firebase Messaging is not asked`() {
        assertNull(token())
        assertNull(token())

        assertEquals(0, messagingAsked)
        assertEquals(1, missingAppWarnings())
    }

    @Test
    fun `an app named other than the default does not count`() {
        FirebaseApp.initializeApp(context, options, "secondary")

        assertNull(token())
        assertEquals(0, messagingAsked)
    }

    @Test
    fun `with the default FirebaseApp the token is Firebase Messaging's`() {
        FirebaseApp.initializeApp(context, options)
        every { messaging.token } returns Tasks.forResult("fcm-token")

        assertEquals("fcm-token", token())
        assertEquals(1, messagingAsked)
    }

    @Test
    fun `an empty token counts as none`() {
        FirebaseApp.initializeApp(context, options)
        every { messaging.token } returns Tasks.forResult("")

        assertNull(token())
    }

    @Test
    fun `a token Firebase failed to issue is answered as the failure`() {
        FirebaseApp.initializeApp(context, options)
        val offline = IOException("SERVICE_NOT_AVAILABLE")
        every { messaging.token } returns Tasks.forException(offline)

        assertSame(offline, answer().exceptionOrNull())
        assertEquals(0, missingAppWarnings())
    }

    @Test
    fun `Firebase Messaging throwing is answered as the failure`() {
        FirebaseApp.initializeApp(context, options)
        val notReady = IllegalStateException("not ready")
        every { messaging.token } throws notReady

        assertSame(notReady, answer().exceptionOrNull())
    }

    @Test
    fun `a default FirebaseApp set up after the first request is found by the next`() {
        // The usual start-up order: the plugin is asked before Dart's Firebase.initializeApp ran.
        every { messaging.token } returns Tasks.forResult("fcm-token")
        assertNull(token())

        FirebaseApp.initializeApp(context, options)

        assertEquals("fcm-token", token())
    }

    @Test
    fun `a token Firebase issues later is answered once, when it does`() {
        FirebaseApp.initializeApp(context, options)
        val pending = TaskCompletionSource<String>()
        every { messaging.token } returns pending.task
        val answers = mutableListOf<Result<String?>>()

        provider.token { answers += it }
        shadowOf(Looper.getMainLooper()).idle()
        assertTrue("answered before Firebase", answers.isEmpty())

        pending.setResult("late-token")
        shadowOf(Looper.getMainLooper()).idle()

        assertEquals(listOf(Result.success<String?>("late-token")), answers)
    }

    @Test
    fun `the token is read again on every request`() {
        FirebaseApp.initializeApp(context, options)
        every { messaging.token } returnsMany listOf(
            Tasks.forResult("first"),
            Tasks.forResult("second"),
        )

        assertEquals("first", token())
        assertEquals("second", token())
    }
}
