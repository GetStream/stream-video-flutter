package io.getstream.video.flutter.stream_video_hls

import androidx.annotation.OptIn
import androidx.media3.common.C
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.HttpDataSource
import androidx.media3.exoplayer.upstream.DefaultLoadErrorHandlingPolicy
import androidx.media3.exoplayer.upstream.LoadErrorHandlingPolicy

/**
 * Retries loads until the call gives up on them, with ExoPlayer's 1 to 5 s backoff, except a
 * 4xx answer other than 408 and 429, which fails playback at once.
 */
@OptIn(UnstableApi::class)
internal class HlsLoadErrorHandlingPolicy : DefaultLoadErrorHandlingPolicy() {

    override fun getMinimumLoadableRetryCount(dataType: Int): Int = Int.MAX_VALUE

    override fun getRetryDelayMsFor(
        loadErrorInfo: LoadErrorHandlingPolicy.LoadErrorInfo,
    ): Long = if (isClientError(loadErrorInfo.exception)) {
        C.TIME_UNSET
    } else {
        super.getRetryDelayMsFor(loadErrorInfo)
    }
}

/** Whether [exception] is a 4xx answer that a retry will not change. */
@OptIn(UnstableApi::class)
internal fun isClientError(exception: Throwable): Boolean =
    generateSequence(exception, Throwable::cause).any {
        it is HttpDataSource.InvalidResponseCodeException &&
            it.responseCode in 400..499 &&
            it.responseCode != 408 &&
            it.responseCode != 429
    }
