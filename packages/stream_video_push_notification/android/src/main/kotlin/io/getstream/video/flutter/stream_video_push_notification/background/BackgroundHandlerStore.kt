package io.getstream.video.flutter.stream_video_push_notification.background

import android.content.Context
import android.content.SharedPreferences

/** The callback handles of a registered background handler, as `PluginUtilities` issued them. */
internal data class BackgroundHandles(
    /** The plugin's own Dart entry point, which starts the background isolate. */
    val dispatcher: Long,
    /** The app's `createStreamVideo`. */
    val factory: Long,
    /** The app's `onDispose`, if it passed one. */
    val onDispose: Long?,
)

/**
 * Keeps the background handler the app registered from Dart, so a push can start it in a process
 * no Dart code ran in yet.
 *
 * The handles are kept across app updates, as FlutterFire keeps its own, so a push that arrives
 * after an update and before the app is opened still runs. A handle stands for a function's
 * library and name: when an update renamed or removed one, its lookup fails and the push is
 * released.
 */
internal class BackgroundHandlerStore(private val preferences: SharedPreferences) {

    constructor(context: Context) : this(
        context.getSharedPreferences(PREFERENCES_FILE_NAME, Context.MODE_PRIVATE),
    )

    fun save(handles: BackgroundHandles) {
        val editor = preferences.edit()
            .putLong(KEY_DISPATCHER, handles.dispatcher)
            .putLong(KEY_FACTORY, handles.factory)
        if (handles.onDispose != null) {
            editor.putLong(KEY_ON_DISPOSE, handles.onDispose)
        } else {
            editor.remove(KEY_ON_DISPOSE)
        }
        editor.apply()
    }

    /** The registered handles, or null when there are none. */
    fun load(): BackgroundHandles? {
        if (!preferences.contains(KEY_DISPATCHER) || !preferences.contains(KEY_FACTORY)) return null

        return BackgroundHandles(
            dispatcher = preferences.getLong(KEY_DISPATCHER, 0),
            factory = preferences.getLong(KEY_FACTORY, 0),
            onDispose = if (preferences.contains(KEY_ON_DISPOSE)) {
                preferences.getLong(KEY_ON_DISPOSE, 0)
            } else {
                null
            },
        )
    }

    fun clear() {
        preferences.edit().clear().apply()
    }

    companion object {
        private const val PREFERENCES_FILE_NAME = "stream_video_push_background_handler"
        private const val KEY_DISPATCHER = "dispatcher"
        private const val KEY_FACTORY = "factory"
        private const val KEY_ON_DISPOSE = "onDispose"
    }
}
