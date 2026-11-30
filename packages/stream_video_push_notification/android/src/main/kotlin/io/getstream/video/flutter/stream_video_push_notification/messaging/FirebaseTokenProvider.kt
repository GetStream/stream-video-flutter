package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.Context
import android.util.Log
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging

/**
 * Reads this device's Firebase Cloud Messaging token from the Firebase SDK the app set up.
 *
 * The app initialises Firebase, with `google-services.json` and the Google Services Gradle
 * plugin, or from Dart with `Firebase.initializeApp`. Until its default app exists there is no
 * token: the provider answers null, and logs why once per provider, where
 * `FirebaseMessaging.getInstance()` would throw.
 */
internal class FirebaseTokenProvider(
    private val context: Context,
    private val messaging: () -> FirebaseMessaging = { FirebaseMessaging.getInstance() },
) {

    private var loggedMissingApp = false

    /**
     * Runs [onResult] once with the token, or with null when Firebase is not set up or did not
     * issue one: on the main thread when Firebase answers, right away when it cannot.
     */
    fun token(onResult: (String?) -> Unit) {
        if (!hasDefaultApp()) {
            if (!loggedMissingApp) {
                loggedMissingApp = true
                Log.w(TAG, "[token] no default FirebaseApp; initialise Firebase for an FCM token")
            }
            onResult(null)
            return
        }

        val request = try {
            messaging().token
        } catch (error: Exception) {
            Log.w(TAG, "[token] Firebase Messaging could not be asked", error)
            onResult(null)
            return
        }
        request.addOnCompleteListener { task ->
            if (task.isSuccessful) {
                onResult(task.result?.takeIf { it.isNotEmpty() })
            } else {
                Log.w(TAG, "[token] Firebase did not issue a token", task.exception)
                onResult(null)
            }
        }
    }

    private fun hasDefaultApp() =
        FirebaseApp.getApps(context).any { it.name == FirebaseApp.DEFAULT_APP_NAME }

    companion object {
        /** The token kind in `getPushToken`. */
        const val KIND = "fcm"

        private const val TAG = "StreamFirebaseToken"
    }
}
