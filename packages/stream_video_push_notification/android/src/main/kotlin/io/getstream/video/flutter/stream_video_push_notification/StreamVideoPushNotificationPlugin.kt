package io.getstream.video.flutter.stream_video_push_notification

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import io.getstream.video.flutter.stream_video_push_notification.channel.PushMethodCallHandler
import io.getstream.video.flutter.stream_video_push_notification.channel.RingingEventDispatcher
import io.getstream.video.flutter.stream_video_push_notification.core.RingingComponents
import io.getstream.video.flutter.stream_video_push_notification.messaging.ForegroundPushTarget
import io.getstream.video.flutter.stream_video_push_notification.messaging.ForegroundPushUnanswered
import io.getstream.video.flutter.stream_video_push_notification.messaging.ForegroundPushTargets

/**
 * The plugin of one Flutter engine: it handles the engine's method channel and sends the engine
 * the ringing events. Every engine of the process shares the same calls and notifications.
 */
class StreamVideoPushNotificationPlugin : FlutterPlugin, ActivityAware {

    companion object {
        const val EXTRA_CALL_CALL_DATA = "EXTRA_CALL_CALL_DATA"

        private const val METHOD_CHANNEL = "stream_video_push_notification"
        private const val EVENT_CHANNEL = "stream_video_push_notification_events"
    }

    private var components: RingingComponents? = null
    private var handler: PushMethodCallHandler? = null
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var eventSink: RingingEventDispatcher.EngineSink? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var pushTarget: EnginePushTarget? = null

    private val permissionsResultListener =
        PluginRegistry.RequestPermissionsResultListener { requestCode, _, grantResults ->
            handler?.onRequestPermissionsResult(requestCode, grantResults) ?: false
        }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val context = binding.applicationContext
        val components = RingingComponents.get(context).also { this.components = it }

        val handler = PushMethodCallHandler.create(context, components).also { this.handler = it }
        val channel = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL).apply {
            setMethodCallHandler(handler)
        }
        methodChannel = channel

        pushTarget = EnginePushTarget(handler, channel).also { ForegroundPushTargets.add(it) }

        val sink = components.events.attach().also { eventSink = it }
        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL).apply {
            setStreamHandler(sink)
        }
    }

    /**
     * Releases this engine's channels and event sink. The Telecom registration is released only
     * when no other engine is attached, such as the app's while a push's background engine
     * detaches, and no call is in flight.
     */
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        pushTarget?.let {
            ForegroundPushTargets.remove(it)
            it.detach()
        }
        pushTarget = null
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        eventChannel?.setStreamHandler(null)
        eventChannel = null
        val events = components?.events
        val telecom = components?.telecom
        eventSink?.let { events?.detach(it) }
        eventSink = null
        handler = null
        components = null
        if (events?.hasAttachedEngines != true) telecom?.releaseIfIdle()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) = attachActivity(binding)

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        attachActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = detachActivity()

    override fun onDetachedFromActivity() = detachActivity()

    private fun attachActivity(binding: ActivityPluginBinding) {
        detachActivity()
        activityBinding = binding
        handler?.activity = binding.activity
        binding.addRequestPermissionsResultListener(permissionsResultListener)
    }

    /**
     * This engine as a target for foreground pushes, while it is attached to an activity, also one
     * in the background. Background engines never are. Its Dart answers `notImplemented` while no
     * push manager takes pushes, and the router then sends the push to the background engine.
     * Flutter drops the reply of a call in flight when its engine goes away, so [detach] answers
     * those itself.
     */
    private class EnginePushTarget(
        private val handler: PushMethodCallHandler,
        private val channel: MethodChannel,
    ) : ForegroundPushTarget {

        private val inFlight = mutableSetOf<(Result<Any?>) -> Unit>()

        override val isReady: Boolean get() = handler.activity != null

        override fun handlePush(data: Map<String, String>, onResult: (Result<Any?>) -> Unit) {
            var answered = false
            lateinit var answer: (Result<Any?>) -> Unit
            answer = { result ->
                if (!answered) {
                    answered = true
                    inFlight -= answer
                    onResult(result)
                }
            }
            inFlight += answer
            channel.invokeMethod("handlePush", data, object : MethodChannel.Result {
                override fun success(result: Any?) = answer(Result.success(result))

                override fun error(code: String, message: String?, details: Any?) =
                    answer(Result.failure(IllegalStateException("$code: $message")))

                override fun notImplemented() =
                    answer(Result.failure(ForegroundPushUnanswered("no push manager on Dart")))
            })
        }

        /** Answers the pushes still in flight: their replies will never come. */
        fun detach() {
            inFlight.toList().forEach {
                it(Result.failure(ForegroundPushUnanswered("the engine went away")))
            }
        }
    }

    private fun detachActivity() {
        activityBinding?.removeRequestPermissionsResultListener(permissionsResultListener)
        activityBinding = null
        handler?.activity = null
    }
}
