package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import com.google.firebase.messaging.FirebaseMessagingService
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallConstants
import io.getstream.video.flutter.stream_video_push_notification.core.RingingComponents

/**
 * Tells Dart when Firebase issues this device a new FCM token, so the client registers it at once
 * rather than the next time it connects.
 *
 * Firebase hands its events to one `FirebaseMessagingService` only, the one of the highest
 * priority. This one sits at -499: just above Firebase's own at -500, which does nothing with a
 * token, and below FlutterFire's, any service an app declares without a priority, and any other
 * library's. When one of those is Firebase's pick, this one never runs, and the token is read
 * again on every connect instead. Everything else, messages included, is left to
 * `FirebaseMessagingService` as Firebase's own service leaves it.
 *
 * Not direct-boot aware, unlike Firebase's own: before the user first unlocks, Firebase resolves
 * its own service, and keeps that pick for the life of the process. A process started then sends
 * every token Firebase issues to Firebase's own service, even after the unlock, so the token is
 * read again on every connect, as when another service is Firebase's pick.
 */
internal class StreamFirebaseMessagingService : FirebaseMessagingService() {

    // Deprecated from firebase-messaging 25 for `onRegistered`, which older versions an app may
    // pin do not have. Firebase still calls this one unless installation-ID mode is on, which
    // [receivesTokens] checks.
    @Suppress("OVERRIDE_DEPRECATION")
    override fun onNewToken(token: String) {
        RingingComponents.get(applicationContext).events.send(
            IncomingCallConstants.ACTION_DID_UPDATE_PUSH_TOKEN,
            mapOf("kind" to FirebaseTokenProvider.KIND, "token" to token),
        )
    }

    companion object {
        private const val MESSAGING_EVENT = "com.google.firebase.MESSAGING_EVENT"

        /**
         * The `<meta-data>` that has Firebase report tokens to `onRegistered` instead of
         * [onNewToken]: this service does not hear those, so it does not count as receiving them.
         */
        private const val INSTALLATION_ID_META_DATA = "firebase_messaging_installation_id_enabled"

        /**
         * Whether Firebase hands its new tokens to [onNewToken] of this service: the service it
         * resolves for its messaging event in the app, as Firebase Messaging itself looks it up.
         */
        fun receivesTokens(context: Context): Boolean {
            if (metaData(context)?.getBoolean(INSTALLATION_ID_META_DATA, false) == true) {
                return false
            }
            val intent = Intent(MESSAGING_EVENT).setPackage(context.packageName)
            // The flags overload Firebase itself calls; the ResolveInfoFlags one needs API 33.
            @Suppress("DEPRECATION")
            val service = context.packageManager.resolveService(intent, 0)?.serviceInfo
            return service?.name == StreamFirebaseMessagingService::class.java.name
        }

        private fun metaData(context: Context) = try {
            @Suppress("DEPRECATION")
            context.packageManager
                .getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
                .metaData
        } catch (error: PackageManager.NameNotFoundException) {
            null
        }
    }
}
