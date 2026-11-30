package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.Context
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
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

    /** The token the provider answers, once the main thread ran Firebase's listener. */
    private fun token(): String? {
        var answer: String? = "not answered"
        provider.token { answer = it }
        shadowOf(Looper.getMainLooper()).idle()
        return answer
    }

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
    fun `a token Firebase failed to issue counts as none`() {
        FirebaseApp.initializeApp(context, options)
        every { messaging.token } returns Tasks.forException(IOException("SERVICE_NOT_AVAILABLE"))

        assertNull(token())
        assertEquals(0, missingAppWarnings())
    }

    @Test
    fun `Firebase Messaging throwing counts as no token`() {
        FirebaseApp.initializeApp(context, options)
        every { messaging.token } throws IllegalStateException("not ready")

        var answers = 0
        var answer: String? = "not answered"
        provider.token {
            answers++
            answer = it
        }
        shadowOf(Looper.getMainLooper()).idle()

        assertNull(answer)
        assertEquals(1, answers)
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
