package io.getstream.video.flutter.stream_video_push_notification.channel

import android.app.Activity
import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallBroadcastReceiver
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallNotificationManager
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallConstants
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandlerStore
import io.getstream.video.flutter.stream_video_push_notification.background.BackgroundHandles
import io.getstream.video.flutter.stream_video_push_notification.core.CallPayloadMapper
import io.getstream.video.flutter.stream_video_push_notification.core.CallStore
import io.getstream.video.flutter.stream_video_push_notification.core.DismissReason
import io.getstream.video.flutter.stream_video_push_notification.core.RingingComponents
import io.getstream.video.flutter.stream_video_push_notification.core.RingingCall
import io.getstream.video.flutter.stream_video_push_notification.core.RingingController
import io.getstream.video.flutter.stream_video_push_notification.messaging.FirebaseTokenProvider
import io.getstream.video.flutter.stream_video_push_notification.messaging.StreamFirebaseMessagingService
import io.getstream.video.flutter.stream_video_push_notification.messaging.PushClaims
import io.getstream.video.flutter.stream_video_push_notification.messaging.StreamPushRouter
import io.getstream.video.flutter.stream_video_push_notification.permissions.FullScreenIntentPermission
import io.getstream.video.flutter.stream_video_push_notification.permissions.NotificationPermissionFlow
import io.getstream.video.flutter.stream_video_push_notification.telecom.AudioEndpointUtils
import io.getstream.video.flutter.stream_video_push_notification.telecom.TelecomIntegration

/**
 * The method channel of one Flutter engine: reads each call's arguments and hands it to the
 * controller, the call store, Telecom or the permission flows. Any exception is answered as an
 * `error` result.
 */
internal class PushMethodCallHandler(
    private val context: Context,
    private val controller: RingingController,
    private val store: CallStore,
    private val events: RingingEventDispatcher,
    private val telecom: TelecomIntegration,
    private val notificationPermission: NotificationPermissionFlow,
    private val fullScreenIntentPermission: FullScreenIntentPermission,
    private val firebaseTokens: FirebaseTokenProvider,
    private val backgroundHandlers: BackgroundHandlerStore,
    private val pushClaims: () -> PushClaims = { StreamPushRouter.claims() },
    private val receivesFcmTokens: () -> Boolean = {
        StreamFirebaseMessagingService.receivesTokens(context)
    },
) : MethodChannel.MethodCallHandler {

    /** The activity this engine is attached to, for the permission requests. */
    var activity: Activity? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            handle(call, result)
        } catch (error: Exception) {
            result.error("error", error.message, "")
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initData" -> {
                telecom.init(mapArgument(call))
                result.success(null)
            }

            "showIncomingCall" -> {
                val data = callArgument(call).copy(from = "notification")
                context.sendBroadcast(
                    IncomingCallBroadcastReceiver.getIntentIncoming(
                        context,
                        CallPayloadMapper.toBundle(data),
                    ),
                )
                result.success(true)
            }

            "showMissCallNotification" -> {
                controller.showMissedCall(
                    CallPayloadMapper.toBundle(callArgument(call).copy(from = "notification")),
                )
                result.success(true)
            }

            // Run here, not through a broadcast, so Telecom tracks the call by the time Dart
            // gets the answer and can ask for its audio route.
            "startCall" -> {
                controller.onStart(CallPayloadMapper.toBundle(callArgument(call)))
                result.success(true)
            }

            // Telecom takes no mute request, so there is nothing to change: the mute event comes
            // only from Telecom, when the system UI mutes a call the Telecom integration holds.
            // The reply only acknowledges the call, as iOS replies before CallKit has muted; an
            // error would make a documented no-op throw for every app that calls it on Android.
            "muteCall" -> result.success(true)

            // The hold event follows once Telecom has held or resumed the call.
            "holdCall" -> {
                val args = mapArgument(call)
                (args["id"] as? String)?.let { callId ->
                    telecom.setOnHold(
                        callId,
                        args["isOnHold"] as? Boolean ?: true,
                    )
                }
                result.success(true)
            }

            // Answers whether Telecom routed the cid's calls to the endpoint; false without
            // Telecom or for an endpoint type it does not name. The optional name picks among
            // several endpoints of the type.
            "requestAudioEndpoint" -> {
                val args = mapArgument(call)
                val callCid = args["cid"] as? String
                val type = AudioEndpointUtils.endpointTypeFromString(args["type"] as? String)
                val name = args["name"] as? String
                if (callCid == null || type == null) {
                    result.success(false)
                } else {
                    telecom.requestEndpoint(callCid, type, name) { routed ->
                        result.success(routed)
                    }
                }
            }

            "isMuted" -> {
                val callId = idArgument(call)
                result.success(callId?.let { telecom.isMuted(it) } ?: false)
            }

            "telecomCallCids" -> result.success(telecom.registeredCallCids())

            "endCall" -> {
                controller.endCall(callArgument(call).id)
                result.success(true)
            }

            "callConnected" -> {
                controller.callConnected(callArgument(call).id)
                result.success(true)
            }

            "endAllCalls" -> {
                controller.endAllCalls()
                result.success(true)
            }

            // Ends the ring of the cid's calls for the reason Dart gives; see DismissReason. An
            // unknown reason fails and dismisses nothing.
            "dismissRingingCall" -> {
                val wireName = (call.arguments as? Map<*, *>)?.get("reason") as? String
                val reason = DismissReason.fromWireName(wireName)
                if (reason == null) {
                    result.error("error", "Unknown dismiss reason: $wireName", "")
                } else {
                    controller.dismissRingingCall(idArgument(call), reason)
                    result.success(true)
                }
            }

            "activeCalls" -> result.success(store.all().map(CallPayloadMapper::toStoredMap))

            "registerBackgroundHandler" -> {
                val arguments = mapArgument(call)
                backgroundHandlers.save(
                    BackgroundHandles(
                        dispatcher = longArgument(arguments, "dispatcher")
                            ?: throw IllegalArgumentException("dispatcher handle missing"),
                        factory = longArgument(arguments, "factory")
                            ?: throw IllegalArgumentException("factory handle missing"),
                        onDispose = longArgument(arguments, "onDispose"),
                    ),
                )
                result.success(null)
            }

            "pushClaim" -> {
                val arguments = mapArgument(call)
                val callCid = arguments["callCid"] as? String
                if (callCid == null) {
                    result.success(PushClaims.State.UNKNOWN.wireName)
                } else {
                    pushClaims().query(arguments["type"] as? String, callCid) {
                        result.success(it.wireName)
                    }
                }
            }

            "unregisterBackgroundHandler" -> {
                backgroundHandlers.clear()
                result.success(null)
            }

            // Answers the FCM token, the only kind Android has: empty when Firebase isn't set up
            // or for any other kind, and an error when Firebase fails to issue one.
            "getPushToken" -> {
                if (mapArgument(call)["kind"] == FirebaseTokenProvider.KIND) {
                    firebaseTokens.token { token ->
                        token.fold(
                            onSuccess = { result.success(it ?: "") },
                            onFailure = {
                                val reason = it.message ?: it.javaClass.simpleName
                                result.error(
                                    "TOKEN_UNAVAILABLE",
                                    "Firebase did not issue an FCM token: $reason",
                                    null,
                                )
                            },
                        )
                    }
                } else {
                    result.success("")
                }
            }

            // Whether the plugin sends the FCM tokens Firebase issues from now on: only when its
            // own messaging service is the one Firebase hands them to.
            "receivesPushTokenUpdates" -> {
                result.success(
                    mapArgument(call)["kind"] == FirebaseTokenProvider.KIND && receivesFcmTokens(),
                )
            }

            "silenceEvents" -> {
                RingingComponents.silenceEvents = call.arguments as? Boolean ?: false
                result.success(true)
            }

            "requestNotificationPermission" -> {
                notificationPermission.request(
                    activity,
                    buildMap { mapArgument(call).forEach { (k, v) -> if (v != null) put(k, v) } },
                )
                result.success(true)
            }

            "canUseFullScreenIntent" -> result.success(fullScreenIntentPermission.canUse())

            "ensureFullScreenIntentPermission" -> {
                fullScreenIntentPermission.request(activity)
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    /**
     * Runs the result of a permission request this engine's activity received. Returns true only
     * for the notification permission request this plugin made.
     */
    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != NotificationPermissionFlow.REQUEST_CODE) return false
        notificationPermission.onRequestPermissionsResult(activity, requestCode, grantResults)
        return true
    }

    /** The call the arguments describe; the default call without arguments. */
    private fun callArgument(call: MethodCall): RingingCall {
        val arguments = call.arguments ?: return CallPayloadMapper.fromArgs(emptyMap())
        require(arguments is Map<*, *>) { "${call.method} expects a map of call parameters" }
        @Suppress("UNCHECKED_CAST")
        val parameters = arguments as Map<String, Any?>
        return CallPayloadMapper.fromArgs(parameters)
    }

    /** The arguments as a map with String keys; empty when they are not a map. */
    private fun mapArgument(call: MethodCall): Map<String, Any?> = buildMap {
        (call.arguments as? Map<*, *>)?.forEach { (key, value) ->
            if (key is String) put(key, value)
        }
    }

    /** A callback handle: Dart sends one as an int, or a long when it does not fit one. */
    private fun longArgument(arguments: Map<String, Any?>, key: String) =
        (arguments[key] as? Number)?.toLong()

    private fun idArgument(call: MethodCall) = (call.arguments as? Map<*, *>)?.get("id") as? String

    companion object {
        fun create(context: Context, components: RingingComponents) = PushMethodCallHandler(
            context = context,
            controller = components.controller,
            store = components.callStore,
            events = components.events,
            telecom = components.telecom,
            notificationPermission = components.notificationPermission,
            fullScreenIntentPermission = components.fullScreenIntentPermission,
            firebaseTokens = FirebaseTokenProvider(context),
            backgroundHandlers = BackgroundHandlerStore(context),
        )
    }
}
