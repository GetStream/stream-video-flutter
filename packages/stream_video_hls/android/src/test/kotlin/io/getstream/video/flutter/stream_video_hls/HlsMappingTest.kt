package io.getstream.video.flutter.stream_video_hls

import androidx.media3.common.C
import androidx.media3.common.ParserException
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.datasource.DataSourceException
import java.io.IOException
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test

class HlsMappingTest {

    private fun stateOf(
        playbackState: Int,
        playWhenReady: Boolean = true,
        isPlaying: Boolean = false,
        hasPlayed: Boolean = false,
        seeking: Boolean = false,
    ) = hlsPlaybackStateOf(playbackState, playWhenReady, isPlaying, hasPlayed, seeking)

    @Test
    fun `maps ExoPlayer states to playback states`() {
        assertNull(stateOf(Player.STATE_IDLE))
        assertEquals("ended", stateOf(Player.STATE_ENDED))
        assertEquals("playing", stateOf(Player.STATE_READY, isPlaying = true))
        assertEquals("paused", stateOf(Player.STATE_READY, playWhenReady = false))
        // Asked to play but suppressed, such as by a loss of audio focus.
        assertEquals("paused", stateOf(Player.STATE_READY))
    }

    @Test
    fun `buffering is loading before the first play, then seeking or buffering`() {
        assertEquals("loading", stateOf(Player.STATE_BUFFERING))
        assertEquals("seeking", stateOf(Player.STATE_BUFFERING, hasPlayed = true, seeking = true))
        assertEquals("buffering", stateOf(Player.STATE_BUFFERING, hasPlayed = true))
        assertEquals("paused", stateOf(Player.STATE_BUFFERING, playWhenReady = false))
    }

    @Test
    fun `retries 408 and 429 but not other 4xx answers`() {
        assertTrue(isPermanentClientError(400))
        assertTrue(isPermanentClientError(403))
        assertTrue(isPermanentClientError(404))
        assertFalse(isPermanentClientError(408))
        assertFalse(isPermanentClientError(429))
        assertFalse(isPermanentClientError(500))
        assertFalse(isPermanentClientError(302))
    }

    @Test
    fun `names load errors as the playback errors they would become`() {
        assertEquals(
            "PARSING_MANIFEST_MALFORMED",
            loadErrorCodeOf(ParserException.createForMalformedManifest("bad", null)),
        )
        assertEquals(
            "IO_NETWORK_CONNECTION_FAILED",
            loadErrorCodeOf(
                IOException(
                    DataSourceException(PlaybackException.ERROR_CODE_IO_NETWORK_CONNECTION_FAILED),
                ),
            ),
        )
        assertEquals("IO_UNSPECIFIED", loadErrorCodeOf(IOException("other")))
    }

    @Test
    fun `the program date time is now minus the live offset`() {
        assertEquals(1_000L, programDateTimeMs(liveOffsetMs = 4_000, nowMs = 5_000))
        assertNull(programDateTimeMs(liveOffsetMs = C.TIME_UNSET, nowMs = 5_000))
    }

    @Test
    fun `the played bitrate counts only loads with bytes and a duration`() {
        val bitrate = PlayedBitrate()
        bitrate.add(bytes = 1_000, durationMs = 2_000)
        bitrate.add(bytes = 0, durationMs = 2_000)
        bitrate.add(bytes = 1_000, durationMs = 0)

        assertEquals(8_000L, bitrate.bits)
        assertEquals(2_000L, bitrate.durationMs)
    }

    @Test
    fun `only media loads of the video count as played video`() {
        assertTrue(countsAsPlayedVideo(C.DATA_TYPE_MEDIA, C.TRACK_TYPE_VIDEO))
        assertTrue(countsAsPlayedVideo(C.DATA_TYPE_MEDIA, C.TRACK_TYPE_DEFAULT))
        assertFalse(countsAsPlayedVideo(C.DATA_TYPE_MEDIA, C.TRACK_TYPE_AUDIO))
        assertFalse(countsAsPlayedVideo(C.DATA_TYPE_MANIFEST, C.TRACK_TYPE_DEFAULT))
    }

    @Test
    fun `dropped frames add up across decoders`() {
        val droppedFrames = DroppedFrames()
        assertEquals(0, droppedFrames.total(ofCurrentDecoder = null))
        assertEquals(3, droppedFrames.total(ofCurrentDecoder = 3))

        droppedFrames.onDecoderDisabled(4)

        assertEquals(4, droppedFrames.total(ofCurrentDecoder = null))
        assertEquals(5, droppedFrames.total(ofCurrentDecoder = 1))
    }

    @Test
    fun `recovers only from falling behind the live window`() {
        assertTrue(recoversFromPlayerError(PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW))
        assertFalse(recoversFromPlayerError(PlaybackException.ERROR_CODE_IO_BAD_HTTP_STATUS))
        assertFalse(recoversFromPlayerError(PlaybackException.ERROR_CODE_DECODING_FAILED))
    }
}
