package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Bundle
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import io.flutter.plugin.common.EventChannel
import io.getstream.video.flutter.stream_video_push_notification.core.RingingComponents
import io.mockk.mockk
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Pins which FCM tokens reach Dart, and when the plugin's service is the one Firebase uses. */
@RunWith(RobolectricTestRunner::class)
class StreamFirebaseMessagingServiceTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    @Before
    fun components() {
        RingingComponents.reset()
        RingingComponents.telecomFactory = { mockk(relaxed = true) }
    }

    @After
    fun resetComponents() {
        RingingComponents.reset()
    }

    @Test
    fun `a new token reaches Dart as an FCM token update`() {
        val received = mutableListOf<Any?>()
        RingingComponents.get(context).events.attach().onListen(
            null,
            object : EventChannel.EventSink {
                override fun success(event: Any?) {
                    received += event
                }

                override fun error(code: String?, message: String?, details: Any?) = Unit
                override fun endOfStream() = Unit
            },
        )

        Robolectric.buildService(StreamFirebaseMessagingService::class.java).create().get()
            .onNewToken("new-token")
        shadowOf(Looper.getMainLooper()).idle()

        assertEquals(
            listOf(
                mapOf(
                    "event" to "io.getstream.video.DID_UPDATE_PUSH_TOKEN",
                    "body" to mapOf("kind" to "fcm", "token" to "new-token"),
                ),
            ),
            received,
        )
    }

    @Test
    fun `the plugin's service gets the tokens unless a service of a higher priority is declared`() {
        // The library's merged manifest declares Firebase's own service too, which the plugin's
        // outranks.
        @Suppress("DEPRECATION")
        val declared = context.packageManager.queryIntentServices(
            Intent("com.google.firebase.MESSAGING_EVENT").setPackage(context.packageName),
            0,
        ).map { it.serviceInfo.name }
        assertTrue(declared.toString(), "com.google.firebase.messaging.FirebaseMessagingService" in declared)
        assertTrue(StreamFirebaseMessagingService.receivesTokens(context))

        val flutterFire = ComponentName(context, "com.example.FlutterFireMessagingService")
        shadowOf(context.packageManager).apply {
            addServiceIfNotPresent(flutterFire)
            addIntentFilterForService(
                flutterFire,
                IntentFilter("com.google.firebase.MESSAGING_EVENT").apply { priority = 0 },
            )
        }

        assertFalse(StreamFirebaseMessagingService.receivesTokens(context))
    }

    @Test
    fun `a library service just above Firebase's own outranks the plugin's`() {
        val library = ComponentName(context, "com.example.LibraryMessagingService")
        shadowOf(context.packageManager).apply {
            addServiceIfNotPresent(library)
            addIntentFilterForService(
                library,
                IntentFilter("com.google.firebase.MESSAGING_EVENT").apply { priority = -200 },
            )
        }

        assertFalse(StreamFirebaseMessagingService.receivesTokens(context))
    }

    @Test
    fun `with Firebase's installation-ID mode the plugin's service gets no tokens`() {
        shadowOf(context.packageManager)
            .getInternalMutablePackageInfo(context.packageName)
            .applicationInfo!!
            .metaData = Bundle().apply {
                putBoolean("firebase_messaging_installation_id_enabled", true)
            }

        assertFalse(StreamFirebaseMessagingService.receivesTokens(context))
    }
}
