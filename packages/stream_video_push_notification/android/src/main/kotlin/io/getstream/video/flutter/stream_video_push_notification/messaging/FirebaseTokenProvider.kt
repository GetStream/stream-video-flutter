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
 * `FirebaseMessaging.getInstance()` would throw. Once it exists, a token Firebase fails to issue,
 * as when the device is offline, is answered as that failure, the way FlutterFire's `getToken`
 * throws.
 */
internal class FirebaseTokenProvider(
    private val context: Context,
    private val messaging: () -> FirebaseMessaging = { FirebaseMessaging.getInstance() },
) {

    private var loggedMissingApp = false

    /**
     * Runs [onResult] once with the token, with null when Firebase is not set up or issued an
     * empty one, or with why Firebase failed to issue one: on the main thread when Firebase
     * answers, right away when it cannot.
     */
    fun token(onResult: (Result<String?>) -> Unit) {
        if (!hasDefaultApp()) {
            if (!loggedMissingApp) {
                loggedMissingApp = true
                Log.w(TAG, "[token] no default FirebaseApp; initialise Firebase for an FCM token")
            }
            onResult(Result.success(null))
            return
        }

        val request = try {
            messaging().token
        } catch (error: Exception) {
            Log.w(TAG, "[token] Firebase Messaging could not be asked", error)
            onResult(Result.failure(error))
            return
        }
        request.addOnCompleteListener { task ->
            if (task.isSuccessful) {
                onResult(Result.success(task.result?.takeIf { it.isNotEmpty() }))
            } else {
                val error = task.exception ?: IllegalStateException("the token request failed")
                Log.w(TAG, "[token] Firebase did not issue a token", error)
                onResult(Result.failure(error))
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
