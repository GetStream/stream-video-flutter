package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.app.ActivityManager
import android.app.KeyguardManager
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.annotation.VisibleForTesting
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandlerStore
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundPushWork
import io.getstream.video.flutter.stream_video_push_notification.background.PushOutcome

/**
 * Takes on the Stream pushes of an app that registered a background handler, and sends each where
 * FlutterFire would: to the running app in the foreground, to a background engine otherwise.
 *
 * - With the app in the foreground and unlocked, the push goes to the engine showing the app,
 *   whose push manager hands it to its client, as an app's `onMessage` handler does. When no
 *   engine shows the app, or its Dart has no push manager, goes away or does not answer within
 *   [FOREGROUND_TIMEOUT_MS], it goes to the background engine: unlike FlutterFire, which only
 *   posts it to `onMessage`, so a push nobody listens for still rings. A push the app's Dart
 *   failed on is settled as not handled, not run again: it may have rung already.
 * - Otherwise, backgrounded, locked or not running, the plugin's background engine runs it.
 *
 * Each push is recorded in [PushClaims], so the app's own Firebase handler leaves it alone unless
 * the plugin released it. A push without a registered handler is left to the app entirely.
 */
internal object StreamPushRouter {

    private const val TAG = "StreamPushRouter"

    /** How long the foreground engine may take to answer a push before the background one runs it. */
    const val FOREGROUND_TIMEOUT_MS = 15_000L
    private const val SENDER = "stream.video"

    /**
     * The pushes the plugin runs: the ones that ring or end a ring. Any other Stream push, such
     * as `call.notification`, stays with the app.
     */
    private val ROUTED_TYPES = setOf("call.ring", "call.missed")

    @VisibleForTesting
    var isForeground: (Context) -> Boolean = ::isApplicationForeground

    @VisibleForTesting
    var claims: () -> PushClaims = { PushClaims.shared }

    @VisibleForTesting
    var enqueue: (Context, Map<String, String>, Long?) -> Unit = BackgroundPushWork::enqueue

    private val mainHandler by lazy { Handler(Looper.getMainLooper()) }

    @VisibleForTesting
    var handlers: (Context) -> BackgroundHandlerStore = { BackgroundHandlerStore(it) }

    /**
     * Whether the plugin takes [data] on: a Stream push that rings or ends a ring, while the app
     * registered a background handler. Any thread.
     */
    fun accepts(context: Context, data: Map<String, String>): Boolean =
        data["sender"] == SENDER &&
            data["type"] in ROUTED_TYPES &&
            data["call_cid"] != null &&
            handlers(context).load() != null

    /**
     * Routes [data] if the plugin [accepts] it, on the main thread, and answers whether it does.
     * The same push delivered again while it is pending is not routed again. Any thread.
     */
    fun handle(context: Context, data: Map<String, String>): Boolean {
        if (!accepts(context, data)) return false

        if (Looper.myLooper() == Looper.getMainLooper()) {
            route(context, data)
        } else {
            Handler(Looper.getMainLooper()).post { route(context, data) }
        }
        return true
    }

    private fun route(context: Context, data: Map<String, String>) {
        val callCid = data.getValue("call_cid")
        val type = data["type"]
        val claims = claims()
        val claim = claims.claim(type, callCid)
        if (claim == null) {
            Log.d(TAG, "[route] $type for $callCid is pending already")
            return
        }

        val target = if (isForeground(context)) ForegroundPushTargets.ready() else null
        if (target == null) {
            Log.i(TAG, "[route] $type for $callCid to the background engine")
            enqueue(context, data, claim)
            return
        }

        Log.i(TAG, "[route] $type for $callCid to the running app")
        var settled = false
        fun toBackground(reason: String) {
            // The background engine runs it instead, under the same claim.
            Log.w(TAG, "[route] the running app did not take $type for $callCid: $reason")
            enqueue(context, data, claim)
        }
        val timeout = Runnable {
            if (settled) return@Runnable
            settled = true
            toBackground("no answer within $FOREGROUND_TIMEOUT_MS ms")
        }
        mainHandler.postDelayed(timeout, FOREGROUND_TIMEOUT_MS)
        target.handlePush(data) { result ->
            mainHandler.removeCallbacks(timeout)
            if (settled) return@handlePush
            settled = true
            result.fold(
                onSuccess = {
                    claims.resolve(type, callCid, PushOutcome.Decided(it == true), claim)
                },
                onFailure = { error ->
                    if (error is ForegroundPushUnanswered) {
                        toBackground(error.message.orEmpty())
                    } else {
                        Log.w(TAG, "[route] the running app failed on $type for $callCid", error)
                        claims.resolve(type, callCid, PushOutcome.Decided(false), claim)
                    }
                },
            )
        }
    }

    /**
     * FlutterFire's own test (`FlutterFirebaseMessagingUtils.isApplicationForeground`): the app's
     * process is in the foreground and the screen is not locked.
     */
    private fun isApplicationForeground(context: Context): Boolean {
        val keyguard = context.getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
        if (keyguard?.isKeyguardLocked == true) return false

        val activityManager =
            context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager ?: return false
        return activityManager.runningAppProcesses.orEmpty().any {
            it.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND &&
                it.processName == context.packageName
        }
    }
}
