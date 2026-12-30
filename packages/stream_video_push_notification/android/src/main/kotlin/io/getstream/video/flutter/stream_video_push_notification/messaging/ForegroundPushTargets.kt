package io.getstream.video.flutter.stream_video_push_notification.messaging

/**
 * An engine a foreground push can be handed to: one attached to the app's activity, whether the
 * app is in front, in the background or behind the lock screen. Background engines, FlutterFire's
 * or the plugin's own, are never attached to one, so a push never reaches a client that only lives
 * for background pushes. Whether the engine's Dart has a push manager to take it shows only in its
 * answer.
 */
internal interface ForegroundPushTarget {
    val isReady: Boolean

    /**
     * Hands [data] to the engine's client and reports what it answered, once: a
     * [ForegroundPushUnanswered] when the engine's Dart has no push manager or the engine went
     * away before answering.
     */
    fun handlePush(data: Map<String, String>, onResult: (Result<Any?>) -> Unit)
}

/** The engine a foreground push was handed to gave no answer, so another engine has to run it. */
internal class ForegroundPushUnanswered(message: String) : IllegalStateException(message)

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
