package io.getstream.video.flutter.stream_video_push_notification.channel

import android.app.Activity
import android.app.Application
import android.content.Context
import android.os.Bundle
import androidx.core.telecom.CallEndpointCompat
import androidx.test.core.app.ApplicationProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallConstants
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandlerStore
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandles
import io.getstream.video.flutter.stream_video_push_notification.background.PushOutcome
import io.getstream.video.flutter.stream_video_push_notification.messaging.PushClaims
import io.getstream.video.flutter.stream_video_push_notification.core.CallStore
import io.getstream.video.flutter.stream_video_push_notification.core.DismissReason
import io.getstream.video.flutter.stream_video_push_notification.core.RingingCall
import io.getstream.video.flutter.stream_video_push_notification.core.RingingComponents
import io.getstream.video.flutter.stream_video_push_notification.core.RingingController
import io.getstream.video.flutter.stream_video_push_notification.messaging.FirebaseTokenProvider
import io.getstream.video.flutter.stream_video_push_notification.permissions.FullScreenIntentPermission
import io.getstream.video.flutter.stream_video_push_notification.permissions.NotificationPermissionFlow
import io.getstream.video.flutter.stream_video_push_notification.telecom.TelecomIntegration
import io.mockk.every
import io.mockk.mockk
import io.mockk.slot
import io.mockk.verify
import io.mockk.verifyOrder
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Pins how each method's arguments reach the controller, the store and the other parts. */
@RunWith(RobolectricTestRunner::class)
class PushMethodCallHandlerTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()

    private val controller = mockk<RingingController>(relaxed = true)
    private val store = mockk<CallStore>(relaxed = true)
    private val events = mockk<RingingEventDispatcher>(relaxed = true)
    private val telecom = mockk<TelecomIntegration>(relaxed = true)
    private val notificationPermission = mockk<NotificationPermissionFlow>(relaxed = true)
    private val fullScreenIntent = mockk<FullScreenIntentPermission>(relaxed = true)
    private val firebaseTokens = mockk<FirebaseTokenProvider>(relaxed = true)
    private val backgroundHandlers = mockk<BackgroundHandlerStore>(relaxed = true)
    private val pushClaims = PushClaims(
        android.os.Handler(android.os.Looper.getMainLooper()),
        { 0L },
        waitTimeoutMs = 1_000,
    )
    private val result = mockk<MethodChannel.Result>(relaxed = true)

    private lateinit var handler: PushMethodCallHandler

    @Before
    fun createHandler() {
        handler = PushMethodCallHandler(
            context,
            controller,
            store,
            events,
            telecom,
            notificationPermission,
            fullScreenIntent,
            firebaseTokens,
            backgroundHandlers,
            pushClaims = { pushClaims },
            receivesFcmTokens = { receivesFcmTokens },
        )
    }

    private var receivesFcmTokens = false

    @After
    fun releaseTelecom() {
        RingingComponents.silenceEvents = false
    }

    private fun call(method: String, arguments: Any? = null) =
        handler.onMethodCall(MethodCall(method, arguments), result)

    @Test
    fun `pushClaim answers what became of the push, once it is decided`() {
        call("pushClaim", mapOf("callCid" to "default:a", "type" to "call.ring"))
        verify { result.success("unknown") }

        pushClaims.claim("call.ring", "default:a")
        call("pushClaim", mapOf("callCid" to "default:a", "type" to "call.ring"))
        verify(exactly = 0) { result.success("handled") }

        pushClaims.resolve("call.ring", "default:a", PushOutcome.Decided(true))
        verify { result.success("handled") }
    }

    @Test
    fun `registerBackgroundHandler stores the three handles, ints and longs alike`() {
        call(
            "registerBackgroundHandler",
            mapOf("dispatcher" to 1, "factory" to 5_000_000_000L, "onDispose" to 3),
        )

        verify { backgroundHandlers.save(BackgroundHandles(1L, 5_000_000_000L, 3L)) }
        verify { result.success(null) }
    }

    @Test
    fun `registerBackgroundHandler without onDispose stores none`() {
        call("registerBackgroundHandler", mapOf("dispatcher" to 1, "factory" to 2))

        verify { backgroundHandlers.save(BackgroundHandles(1L, 2L, null)) }
    }

    @Test
    fun `registerBackgroundHandler without a factory stores nothing and fails`() {
        call("registerBackgroundHandler", mapOf("dispatcher" to 1))

        verify(exactly = 0) { backgroundHandlers.save(any()) }
        verify { result.error("error", "factory handle missing", "") }
    }

    @Test
    fun `unregisterBackgroundHandler clears the stored handles`() {
        call("unregisterBackgroundHandler")

        verify { backgroundHandlers.clear() }
        verify { result.success(null) }
    }

    @Test
    fun `endCall, callConnected and endAllCalls go to the controller by call id`() {
        call("endCall", mapOf("id" to "call-1"))
        call("callConnected", mapOf("id" to "call-2"))
        call("endAllCalls")

        verify { controller.endCall("call-1") }
        verify { controller.callConnected("call-2") }
        verify { controller.endAllCalls() }
        verify(exactly = 3) { result.success(true) }
    }

    @Test
    fun `showIncomingCall broadcasts the call to the receiver, startCall starts it at once`() {
        val started = slot<Bundle>()
        every { controller.onStart(capture(started)) } returns Unit

        call("showIncomingCall", mapOf("id" to "call-1", "callerName" to "Ada"))
        call("startCall", mapOf("id" to "call-2"))

        val broadcasts = shadowOf(context as Application).broadcastIntents
        val incoming = broadcasts.single {
            it.action == "${context.packageName}.${IncomingCallConstants.ACTION_CALL_INCOMING}"
        }.getBundleExtra(IncomingCallConstants.EXTRA_CALL_INCOMING_DATA)!!
        assertEquals("call-1", incoming.getString(IncomingCallConstants.EXTRA_CALL_ID))
        assertEquals("Ada", incoming.getString(IncomingCallConstants.EXTRA_CALL_NAME_CALLER))
        assertEquals(
            "notification",
            incoming.getString(IncomingCallConstants.EXTRA_CALL_ACTION_FROM),
        )
        assertEquals(
            "call-2",
            started.captured.getString(IncomingCallConstants.EXTRA_CALL_ID),
        )
        assertTrue(
            broadcasts.none {
                it.action == "${context.packageName}.${IncomingCallConstants.ACTION_CALL_START}"
            },
        )
    }

    @Test
    fun `initData configures Telecom`() {
        val configuration = mapOf("android" to mapOf("telecom" to mapOf("enabled" to true)))

        call("initData", configuration)

        verify { telecom.init(configuration) }
        verify { result.success(null) }
    }

    @Test
    fun `getPushToken answers the FCM token Firebase gives`() {
        val onResult = slot<(Result<String?>) -> Unit>()
        every { firebaseTokens.token(capture(onResult)) } answers {
            onResult.captured(Result.success("fcm-token"))
        }

        call("getPushToken", mapOf("kind" to "fcm"))

        verify { result.success("fcm-token") }
        verify(exactly = 1) { result.success(any()) }
        verify(exactly = 0) { result.error(any(), any(), any()) }
    }

    @Test
    fun `getPushToken answers an empty token when Firebase has none`() {
        val onResult = slot<(Result<String?>) -> Unit>()
        every { firebaseTokens.token(capture(onResult)) } answers {
            onResult.captured(Result.success(null))
        }

        call("getPushToken", mapOf("kind" to "fcm"))

        verify { result.success("") }
        verify(exactly = 1) { result.success(any()) }
        verify(exactly = 0) { result.error(any(), any(), any()) }
    }

    @Test
    fun `getPushToken answers nothing until Firebase does, then once`() {
        val onResult = slot<(Result<String?>) -> Unit>()
        every { firebaseTokens.token(capture(onResult)) } returns Unit

        call("getPushToken", mapOf("kind" to "fcm"))
        verify(exactly = 0) { result.success(any()) }

        onResult.captured(Result.success("fcm-token"))
        verify(exactly = 1) { result.success("fcm-token") }
    }

    @Test
    fun `getPushToken answers an error when Firebase failed to issue a token`() {
        val onResult = slot<(Result<String?>) -> Unit>()
        every { firebaseTokens.token(capture(onResult)) } answers {
            onResult.captured(Result.failure(java.io.IOException("SERVICE_NOT_AVAILABLE")))
        }

        call("getPushToken", mapOf("kind" to "fcm"))

        verify {
            result.error(
                "TOKEN_UNAVAILABLE",
                "Firebase did not issue an FCM token: SERVICE_NOT_AVAILABLE",
                null,
            )
        }
        verify(exactly = 0) { result.success(any()) }
    }

    @Test
    fun `getPushToken names the failure when it has no message`() {
        val onResult = slot<(Result<String?>) -> Unit>()
        every { firebaseTokens.token(capture(onResult)) } answers {
            onResult.captured(Result.failure(IllegalStateException()))
        }

        call("getPushToken", mapOf("kind" to "fcm"))

        verify {
            result.error(
                "TOKEN_UNAVAILABLE",
                "Firebase did not issue an FCM token: IllegalStateException",
                null,
            )
        }
    }

    @Test
    fun `getPushToken answers an empty token for a kind Android has none of`() {
        call("getPushToken", mapOf("kind" to "apns"))
        call("getPushToken", mapOf("kind" to "voip"))
        call("getPushToken")

        verify(exactly = 3) { result.success("") }
        verify(exactly = 0) { firebaseTokens.token(any()) }
    }

    @Test
    fun `receivesPushTokenUpdates answers whether the plugin's service gets FCM tokens`() {
        call("receivesPushTokenUpdates", mapOf("kind" to "fcm"))
        receivesFcmTokens = true
        call("receivesPushTokenUpdates", mapOf("kind" to "fcm"))
        call("receivesPushTokenUpdates", mapOf("kind" to "apns"))

        verifyOrder {
            result.success(false)
            result.success(true)
            result.success(false)
        }
    }

    @Test
    fun `call parameters that are not a map answer an error`() {
        call("showIncomingCall", "call-1")
        call("endCall", listOf("call-1"))

        verify(exactly = 2) { result.error("error", any(), "") }
        verify(exactly = 0) { controller.endCall(any()) }
    }

    @Test
    fun `dismissRingingCall passes the call cid and the reason, accepted by default`() {
        call("dismissRingingCall", mapOf("id" to "default:abc", "reason" to "remoteCancelled"))
        call("dismissRingingCall", mapOf("id" to "default:abc", "reason" to "answeredElsewhere"))
        call("dismissRingingCall", mapOf("reason" to "missed"))
        call("dismissRingingCall")

        verify { controller.dismissRingingCall("default:abc", DismissReason.REMOTE_CANCELLED) }
        verify { controller.dismissRingingCall("default:abc", DismissReason.ANSWERED_ELSEWHERE) }
        verify { controller.dismissRingingCall(null, DismissReason.MISSED) }
        verify { controller.dismissRingingCall(null, DismissReason.ACCEPTED) }
    }

    @Test
    fun `dismissRingingCall with an unknown reason fails and dismisses nothing`() {
        call("dismissRingingCall", mapOf("id" to "default:abc", "reason" to "unknown"))

        verify { result.error("error", any(), "") }
        verify(exactly = 0) { controller.dismissRingingCall(any(), any()) }
    }

    @Test
    fun `muteCall answers and reports nothing`() {
        call("muteCall", mapOf("id" to "call-1", "isMuted" to true))

        verify { result.success(true) }
        verify(exactly = 0) { events.send(any(), any()) }
    }

    @Test
    fun `holdCall only asks Telecom for the hold`() {
        call("holdCall", mapOf("id" to "call-1", "isOnHold" to false))

        verify(exactly = 0) { events.send(IncomingCallConstants.ACTION_CALL_TOGGLE_HOLD, any()) }
        verify { telecom.setOnHold("call-1", false) }
    }

    @Test
    fun `requestAudioEndpoint asks Telecom for the cid's endpoint and answers what it did`() {
        val onResult = slot<(Boolean) -> Unit>()
        every {
            telecom.requestEndpoint(
                "default:abc",
                CallEndpointCompat.TYPE_SPEAKER,
                null,
                capture(onResult),
            )
        } answers { onResult.captured(true) }

        call("requestAudioEndpoint", mapOf("cid" to "default:abc", "type" to "speaker"))

        verify { result.success(true) }
    }

    @Test
    fun `requestAudioEndpoint passes the endpoint name`() {
        call(
            "requestAudioEndpoint",
            mapOf("cid" to "default:abc", "type" to "bluetooth", "name" to "Car"),
        )

        verify {
            telecom.requestEndpoint(
                "default:abc",
                CallEndpointCompat.TYPE_BLUETOOTH,
                "Car",
                any(),
            )
        }
    }

    @Test
    fun `requestAudioEndpoint answers false for an unknown endpoint or no cid`() {
        call("requestAudioEndpoint", mapOf("cid" to "default:abc", "type" to "car"))
        call("requestAudioEndpoint", mapOf("type" to "speaker"))

        verify(exactly = 2) { result.success(false) }
        verify(exactly = 0) { telecom.requestEndpoint(any(), any(), any(), any()) }
    }

    @Test
    fun `activeCalls answers the stored calls in their stored form`() {
        every { store.all() } returns listOf(RingingCall(id = "call-1", isAccepted = true))
        val answer = slot<Any>()
        every { result.success(capture(answer)) } returns Unit

        call("activeCalls")

        @Suppress("UNCHECKED_CAST")
        val calls = answer.captured as List<Map<String, Any?>>
        assertEquals("call-1", calls.single()["id"])
        assertEquals(true, calls.single()["isAccepted"])
    }

    @Test
    fun `showMissCallNotification hands the call to the controller's missed-call step`() {
        call("showMissCallNotification", mapOf("id" to "call-1"))

        val shown = slot<Bundle>()
        verify { controller.showMissedCall(capture(shown)) }
        assertEquals("call-1", shown.captured.getString(IncomingCallConstants.EXTRA_CALL_ID))
        assertEquals(
            "notification",
            shown.captured.getString(IncomingCallConstants.EXTRA_CALL_ACTION_FROM),
        )
    }

    @Test
    fun `silenceEvents sets the flag`() {
        call("silenceEvents", true)
        assertTrue(RingingComponents.silenceEvents)

        call("silenceEvents", false)
        assertFalse(RingingComponents.silenceEvents)
    }

    @Test
    fun `the permission methods use the attached activity`() {
        val activity = mockk<Activity>()
        handler.activity = activity
        every { fullScreenIntent.canUse() } returns false

        call("requestNotificationPermission", mapOf("title" to "Notifications", "other" to null))
        call("ensureFullScreenIntentPermission")
        call("canUseFullScreenIntent")

        verify { notificationPermission.request(activity, mapOf("title" to "Notifications")) }
        verify { fullScreenIntent.request(activity) }
        verify { result.success(false) }
    }

    @Test
    fun `a permission result is handled only for the plugin's own request code`() {
        val grants = intArrayOf(0)

        assertTrue(
            handler.onRequestPermissionsResult(NotificationPermissionFlow.REQUEST_CODE, grants),
        )
        assertFalse(handler.onRequestPermissionsResult(1234, grants))

        verify(exactly = 1) {
            notificationPermission.onRequestPermissionsResult(any(), any(), any())
        }
    }

    @Test
    fun `an unknown method is not implemented and a failing one answers an error`() {
        every { controller.endAllCalls() } throws IllegalStateException("boom")

        call("noSuchMethod")
        call("endAllCalls")

        verify { result.notImplemented() }
        verify { result.error("error", "boom", "") }
    }
}
