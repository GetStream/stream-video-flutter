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
    fun `is behind the live edge past the hold-back`() {
        assertFalse(isBehindLiveEdge(positionMs = 0, livePositionMs = C.TIME_UNSET, holdBackMs = 0))
        assertFalse(isBehindLiveEdge(positionMs = 10_000, livePositionMs = 14_000, holdBackMs = 6_000))
        assertTrue(isBehindLiveEdge(positionMs = 10_000, livePositionMs = 17_000, holdBackMs = 6_000))
        // Without a hold-back, the default tolerance applies.
        assertFalse(
            isBehindLiveEdge(positionMs = 0, livePositionMs = DEFAULT_LIVE_EDGE_TOLERANCE_MS, holdBackMs = C.TIME_UNSET),
        )
        assertTrue(
            isBehindLiveEdge(positionMs = 0, livePositionMs = DEFAULT_LIVE_EDGE_TOLERANCE_MS + 1, holdBackMs = C.TIME_UNSET),
        )
    }

    @Test
    fun `the hold-back is the window duration past the live position`() {
        assertEquals(6_000L, playlistHoldBackMs(durationUs = 30_000_000, defaultPositionMs = 24_000))
        assertEquals(0L, playlistHoldBackMs(durationUs = 10_000_000, defaultPositionMs = 12_000))
        assertEquals(C.TIME_UNSET, playlistHoldBackMs(durationUs = C.TIME_UNSET, defaultPositionMs = 0))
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
}
