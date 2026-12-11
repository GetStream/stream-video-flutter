package io.getstream.video.flutter.stream_video_hls

import androidx.annotation.OptIn
import androidx.media3.common.C
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.HttpDataSource
import androidx.media3.exoplayer.upstream.DefaultLoadErrorHandlingPolicy
import androidx.media3.exoplayer.upstream.LoadErrorHandlingPolicy
import java.io.IOException

/**
 * Retries loads until the call gives up on them, with ExoPlayer's 1 to 5 s backoff. Until
 * [onPlaybackStarted], a 4xx answer other than 408 and 429 fails playback; after it, such an
 * answer is retried too. The errors ExoPlayer never retries, such as a malformed playlist,
 * always fail playback.
 *
 * [onRetry] gets every error that is retried, on the loading thread.
 */
@OptIn(UnstableApi::class)
internal class HlsLoadErrorHandlingPolicy(
    private val onRetry: (IOException) -> Unit,
) : DefaultLoadErrorHandlingPolicy() {

    @Volatile
    private var playbackStarted = false

    /** Marks playback as started: from now on a 4xx answer is retried. */
    fun onPlaybackStarted() {
        playbackStarted = true
    }

    override fun getMinimumLoadableRetryCount(dataType: Int): Int = Int.MAX_VALUE

    override fun getRetryDelayMsFor(
        loadErrorInfo: LoadErrorHandlingPolicy.LoadErrorInfo,
    ): Long {
        val delayMs = if (!playbackStarted && isClientError(loadErrorInfo.exception)) {
            C.TIME_UNSET
        } else {
            super.getRetryDelayMsFor(loadErrorInfo)
        }
        if (delayMs != C.TIME_UNSET) onRetry(loadErrorInfo.exception)
        return delayMs
    }
}

/** Whether [exception] is a 4xx answer that a retry will not change. */
@OptIn(UnstableApi::class)
internal fun isClientError(exception: Throwable): Boolean =
    generateSequence(exception, Throwable::cause).any {
        it is HttpDataSource.InvalidResponseCodeException && isPermanentClientError(it.responseCode)
    }

/** Whether an HTTP [responseCode] is a 4xx a retry will not change: not 408 or 429. */
internal fun isPermanentClientError(responseCode: Int): Boolean =
    responseCode in 400..499 && responseCode != 408 && responseCode != 429
