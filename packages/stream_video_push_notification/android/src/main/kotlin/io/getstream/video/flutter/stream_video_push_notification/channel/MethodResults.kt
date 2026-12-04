package io.getstream.video.flutter.stream_video_push_notification.channel

import io.flutter.plugin.common.MethodChannel

/** Calls [method] on Dart and reports its answer, or why there is none, as a [Result]. */
internal fun MethodChannel.invokeForResult(
    method: String,
    arguments: Any?,
    onResult: (Result<Any?>) -> Unit,
) = invokeMethod(
    method,
    arguments,
    object : MethodChannel.Result {
        override fun success(result: Any?) = onResult(Result.success(result))

        override fun error(code: String, message: String?, details: Any?) =
            onResult(Result.failure(IllegalStateException("$code: $message")))

        override fun notImplemented() =
            onResult(Result.failure(IllegalStateException("$method is not handled on Dart")))
    },
)
