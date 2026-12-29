package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle
import com.google.firebase.messaging.RemoteMessage

/**
 * Receives every Firebase Cloud Messaging message of the app through Play services'
 * `com.google.android.c2dm.intent.RECEIVE` broadcast, which every receiver of the app gets, and
 * routes the Stream pushes. It takes no message away from the app's own Firebase handling or any
 * other SDK's, and never aborts the broadcast.
 *
 * It keeps the broadcast open until the app's engine answered the push or the background engine
 * took it over. Nothing else keeps a backgrounded app running meanwhile: the system may freeze its
 * process seconds after the broadcast ends, and the ring with it.
 *
 * An app that wants to route Stream pushes itself removes this receiver from its merged manifest
 * with `tools:node="remove"` and calls [StreamPushMessageHandler.handleMessage].
 */
internal class StreamPushReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val extras = intent.extras ?: return
        // Null only when the system did not deliver the broadcast, as in a test.
        val broadcast: PendingResult? = goAsync()
        val taken = StreamPushRouter.handle(context.applicationContext, dataOf(extras)) {
            broadcast?.finish()
        }
        if (!taken) broadcast?.finish()
    }

    companion object {
        /** The message's data keys: every string extra but the ones Firebase adds. */
        fun dataOf(extras: Bundle): Map<String, String> = extras.keySet()
            .filterNot { it.startsWith("google.") || it.startsWith("gcm.") || it in FIREBASE_KEYS }
            .mapNotNull { key -> extras.getString(key)?.let { key to it } }
            .toMap()

        private val FIREBASE_KEYS = setOf("from", "collapse_key", "message_type")
    }
}

/**
 * Routes Stream Video's pushes for an app that has its own `FirebaseMessagingService` and removed
 * [StreamPushReceiver] from its manifest.
 */
object StreamPushMessageHandler {

    /**
     * Routes [remoteMessage] if it is a Stream Video push and the app registered a background
     * handler with `StreamVideoPushHandler.registerBackgroundHandler`. Answers whether it did; for
     * anything else, handle the message as before. Callable from any thread, such as
     * `FirebaseMessagingService.onMessageReceived`'s.
     */
    @JvmStatic
    fun handleMessage(context: Context, remoteMessage: RemoteMessage): Boolean =
        StreamPushRouter.handle(context.applicationContext, remoteMessage.data)
}
