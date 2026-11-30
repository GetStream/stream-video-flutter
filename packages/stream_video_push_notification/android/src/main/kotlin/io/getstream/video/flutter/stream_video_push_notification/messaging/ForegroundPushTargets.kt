package io.getstream.video.flutter.stream_video_push_notification.messaging

/**
 * An engine a foreground push can be handed to: one whose push manager said its client is ready,
 * and which shows an activity. Background engines, FlutterFire's or the plugin's own, never show
 * one, so a push never reaches a client that only lives for background pushes.
 */
internal interface ForegroundPushTarget {
    val isReady: Boolean

    /** Hands [data] to the engine's client and reports what it answered. */
    fun handlePush(data: Map<String, String>, onResult: (Result<Any?>) -> Unit)
}

/** The engines of this process that can take a foreground push. Main thread only. */
internal object ForegroundPushTargets {
    private val targets = mutableListOf<ForegroundPushTarget>()

    fun add(target: ForegroundPushTarget) {
        targets += target
    }

    fun remove(target: ForegroundPushTarget) {
        targets -= target
    }

    /** The engine attached last of those that are ready, if any. */
    fun ready(): ForegroundPushTarget? = targets.lastOrNull { it.isReady }

    /** Forgets every target, for tests. */
    internal fun clear() = targets.clear()
}
