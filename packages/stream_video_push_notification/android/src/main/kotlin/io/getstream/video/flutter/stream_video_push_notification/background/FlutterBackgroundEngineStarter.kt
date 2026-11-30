package io.getstream.video.flutter.stream_video_push_notification.background

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.FlutterCallbackInformation

/**
 * Starts a [FlutterEngine] that runs the plugin's Dart dispatcher, as FlutterFire's
 * `FlutterFirebaseMessagingBackgroundExecutor` does for `onBackgroundMessage`. The engine
 * registers the app's plugins itself, this one included.
 */
internal class FlutterBackgroundEngineStarter : BackgroundEngineStarter {

    override fun start(
        context: Context,
        dispatcherHandle: Long,
        onInitialized: () -> Unit,
        onStarted: (Result<BackgroundEngine>) -> Unit,
    ) {
        val app = context.applicationContext
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationCompleteAsync(app, null, Handler(Looper.getMainLooper())) {
            // Only answers once the loader has initialised.
            val callback = FlutterCallbackInformation.lookupCallbackInformation(dispatcherHandle)
            if (callback == null) {
                onStarted(Result.failure(IllegalStateException("the entry point was not found")))
                return@ensureInitializationCompleteAsync
            }

            val engine = try {
                FlutterEngine(app)
            } catch (error: Exception) {
                Log.e(TAG, "[start] the background engine could not be created", error)
                onStarted(Result.failure(error))
                return@ensureInitializationCompleteAsync
            }
            val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            channel.setMethodCallHandler { call, result ->
                if (call.method == "initialized") {
                    result.success(null)
                    onInitialized()
                } else {
                    result.notImplemented()
                }
            }
            engine.dartExecutor.executeDartCallback(
                DartExecutor.DartCallback(app.assets, loader.findAppBundlePath(), callback),
            )
            onStarted(Result.success(FlutterBackgroundEngine(engine, channel)))
        }
    }

    private class FlutterBackgroundEngine(
        private val engine: FlutterEngine,
        private val channel: MethodChannel,
    ) : BackgroundEngine {

        override fun handlePush(arguments: Map<String, Any?>, onResult: (Result<Any?>) -> Unit) {
            channel.invokeMethod(
                "handlePush",
                arguments,
                object : MethodChannel.Result {
                    override fun success(result: Any?) = onResult(Result.success(result))

                    override fun error(code: String, message: String?, details: Any?) =
                        onResult(Result.failure(IllegalStateException("$code: $message")))

                    override fun notImplemented() =
                        onResult(Result.failure(IllegalStateException("handlePush not implemented")))
                },
            )
        }

        override fun destroy() {
            channel.setMethodCallHandler(null)
            engine.destroy()
        }
    }

    companion object {
        /** The channel between the plugin and its background dispatcher. */
        const val CHANNEL = "stream_video_push_notification_background"

        private const val TAG = "StreamBackgroundEngine"
    }
}
