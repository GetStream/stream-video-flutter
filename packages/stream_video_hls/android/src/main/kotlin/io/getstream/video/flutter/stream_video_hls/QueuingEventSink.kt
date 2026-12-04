package io.getstream.video.flutter.stream_video_hls

import io.flutter.plugin.common.EventChannel

/** Holds events until Dart listens, then passes them on in order. Main thread only. */
internal class QueuingEventSink : EventChannel.EventSink {
    private var delegate: EventChannel.EventSink? = null
    private val queue = ArrayDeque<Any?>()

    fun setDelegate(delegate: EventChannel.EventSink?) {
        this.delegate = delegate
        if (delegate == null) return
        while (queue.isNotEmpty()) delegate.success(queue.removeFirst())
    }

    override fun success(event: Any?) {
        val delegate = delegate
        if (delegate == null) queue.addLast(event) else delegate.success(event)
    }

    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
        delegate?.error(errorCode, errorMessage, errorDetails)
    }

    override fun endOfStream() {
        delegate?.endOfStream()
    }
}
