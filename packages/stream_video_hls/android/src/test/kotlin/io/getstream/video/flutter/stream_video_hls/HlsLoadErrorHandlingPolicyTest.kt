package io.getstream.video.flutter.stream_video_hls

import androidx.media3.common.C
import java.io.IOException
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test

class HlsLoadErrorHandlingPolicyTest {

    private val retried = mutableListOf<IOException>()
    private val policy = HlsLoadErrorHandlingPolicy(onRetry = { retried += it })

    private fun retryDelayMsFor(
        exception: IOException,
        errorCount: Int = 1,
        dataType: Int = C.DATA_TYPE_MEDIA,
    ): Long = policy.getRetryDelayMsFor(LoadErrors.loadError(exception, errorCount, dataType))

    private fun httpError(responseCode: Int) = LoadErrors.httpError(responseCode)

    @Test
    fun `fails fast on a permanent client error, also when it is wrapped`() {
        assertEquals(C.TIME_UNSET, retryDelayMsFor(httpError(404)))
        assertEquals(C.TIME_UNSET, retryDelayMsFor(IOException("load failed", httpError(404))))
        assertEquals(C.TIME_UNSET, retryDelayMsFor(httpError(403), dataType = C.DATA_TYPE_MANIFEST))
        assertTrue(retried.isEmpty())
    }

    @Test
    fun `retries a server error with a growing delay`() {
        val error = httpError(503)

        assertEquals(1000, retryDelayMsFor(error, errorCount = 2))
        assertEquals(5000, retryDelayMsFor(error, errorCount = 10))
        assertEquals(listOf<IOException>(error, error), retried)
    }

    @Test
    fun `retries a timeout and too many requests`() {
        assertTrue(retryDelayMsFor(httpError(408), errorCount = 2) > 0)
        assertTrue(retryDelayMsFor(httpError(429), errorCount = 2) > 0)
        assertEquals(2, retried.size)
    }

    @Test
    fun `retries a segment 404 after playback started`() {
        val error = httpError(404)
        policy.onPlaybackStarted()

        assertEquals(1000, retryDelayMsFor(error, errorCount = 2))
        assertEquals(5000, retryDelayMsFor(error, errorCount = 10))
        assertEquals(listOf<IOException>(error, error), retried)
    }

    @Test
    fun `retries a playlist 404 or 410 after playback started`() {
        policy.onPlaybackStarted()

        assertTrue(retryDelayMsFor(httpError(404), 2, C.DATA_TYPE_MANIFEST) > 0)
        assertTrue(retryDelayMsFor(httpError(410), 2, C.DATA_TYPE_MANIFEST) > 0)
        assertEquals(2, retried.size)
    }

    @Test
    fun `keeps retrying a load without a limit`() {
        assertEquals(Int.MAX_VALUE, policy.getMinimumLoadableRetryCount(C.DATA_TYPE_MEDIA))
        assertEquals(Int.MAX_VALUE, policy.getMinimumLoadableRetryCount(C.DATA_TYPE_MANIFEST))
    }
}
