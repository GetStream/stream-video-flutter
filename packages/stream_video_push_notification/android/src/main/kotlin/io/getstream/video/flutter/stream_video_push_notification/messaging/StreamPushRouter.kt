package io.getstream.video.flutter.stream_video_push_notification.messaging

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.annotation.VisibleForTesting
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandlerStore
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundPushWork
import io.getstream.video.flutter.stream_video_push_notification.background.PushOutcome

/**
 * Takes on the Stream pushes of an app that registered a background handler, and sends each to
 * the running app's engine when there is one, to a background engine otherwise.
 *
 * - While an engine is attached to the app's activity, the push goes to it, whose push manager
 *   hands it to its client. That holds in the background and on the lock screen too, unlike
 *   FlutterFire, which hands a push to `onMessage` only while the app is in front: the app's
 *   client is still connected there, and a background engine would build a second client that
 *   answers the same ring, both of them declining it when the user does. When the engine's Dart
 *   has no push manager, goes away or does not answer within [APP_ENGINE_TIMEOUT_MS], the push
 *   goes to the background engine, so a push nobody listens for still rings. A push the app's
 *   Dart failed on is settled as not handled, not run again: it may have rung already.
 * - With no engine attached to an activity, the app not running or its activity finished, the
 *   plugin's background engine runs it.
 *
 * Each push is recorded in [PushClaims], so the app's own Firebase handler leaves it alone unless
 * the plugin released it. A push without a registered handler is left to the app entirely.
 */
internal object StreamPushRouter {

    private const val TAG = "StreamPushRouter"

    /**
     * How long the app's engine may take to answer a push before the background one runs it.
     * [StreamPushReceiver] keeps its broadcast open that long, so it has to stay below the 10 s
     * the system gives a foreground broadcast, which a high-priority push is.
     */
    const val APP_ENGINE_TIMEOUT_MS = 8_000L
    private const val SENDER = "stream.video"

    /**
     * The pushes the plugin runs: the ones that ring or end a ring. Any other Stream push, such
     * as `call.notification`, stays with the app.
     */
    private val ROUTED_TYPES = setOf("call.ring", "call.missed")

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
     *
     * For a push it accepts, [onSettled] is called once, on the main thread: when the app's engine
     * answered, or when the push is queued for the background engine, whose job keeps the process
     * alive from there. Until then the caller has to keep the process alive.
     */
    fun handle(
        context: Context,
        data: Map<String, String>,
        onSettled: () -> Unit = {},
    ): Boolean {
        if (!accepts(context, data)) return false

        if (Looper.myLooper() == Looper.getMainLooper()) {
            route(context, data, onSettled)
        } else {
            Handler(Looper.getMainLooper()).post { route(context, data, onSettled) }
        }
        return true
    }

    private fun route(context: Context, data: Map<String, String>, onSettled: () -> Unit) {
        val callCid = data.getValue("call_cid")
        val type = data["type"]
        val claims = claims()
        val claim = claims.claim(type, callCid)
        if (claim == null) {
            Log.d(TAG, "[route] $type for $callCid is pending already")
            onSettled()
            return
        }

        val target = ForegroundPushTargets.ready()
        if (target == null) {
            Log.i(TAG, "[route] $type for $callCid to the background engine")
            enqueue(context, data, claim)
            onSettled()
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
            toBackground("no answer within $APP_ENGINE_TIMEOUT_MS ms")
            onSettled()
        }
        mainHandler.postDelayed(timeout, APP_ENGINE_TIMEOUT_MS)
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
            onSettled()
        }
    }
}
