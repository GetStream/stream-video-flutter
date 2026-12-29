package io.getstream.video.flutter.stream_video_hls

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.Format
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.ParserException
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.Timeline
import androidx.media3.common.VideoSize
import androidx.media3.common.util.UnstableApi
import androidx.media3.common.util.Util
import androidx.media3.datasource.DataSourceException
import androidx.media3.exoplayer.DecoderCounters
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.analytics.AnalyticsListener
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.exoplayer.source.LoadEventInfo
import androidx.media3.exoplayer.source.MediaLoadData
import io.flutter.plugin.common.EventChannel
import io.flutter.view.TextureRegistry
import java.io.IOException
import kotlin.math.roundToInt

/**
 * Plays one HLS playlist with ExoPlayer into a Flutter texture, and reports what happens on its
 * event channel. Main thread only.
 */
@OptIn(UnstableApi::class)
internal class HlsTexturePlayer(
    private val context: Context,
    private val playlistUrl: String,
    private val surfaceProducer: TextureRegistry.SurfaceProducer,
    private val eventChannel: EventChannel,
) : TextureRegistry.SurfaceProducer.Callback {

    private val events = QueuingEventSink()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val timelineWindow = Timeline.Window()
    private val bitrate = PlayedBitrate()
    private val droppedFrames = DroppedFrames()
    private val loadErrorPolicy = HlsLoadErrorHandlingPolicy { error ->
        val code = loadErrorCodeOf(error)
        mainHandler.post { onRetriedLoadError(code) }
    }

    // Before the player: building it clears it when a surface is there.
    private var needsSurface = true
    private val player: ExoPlayer = buildPlayer()
    private var lifecycle = Lifecycle.CREATED
    private var muted = false
    private var reportedState: String? = null
    private var hasPlayed = false
    private var seeking = false

    // Set right before a seek to the live edge of our own, so the rebuffer after it is reported
    // as `seeking`. A recovery seek leaves it unset, and its rebuffer counts as a stall.
    private var liveEdgeSeekPending = false

    init {
        surfaceProducer.setCallback(this)
        eventChannel.setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                    events.setDelegate(sink)
                }

                override fun onCancel(arguments: Any?) {
                    events.setDelegate(null)
                }
            },
        )
    }

    /** Starts loading and playing; reports `loading` first. Calling it again does nothing. */
    fun start() {
        if (lifecycle != Lifecycle.CREATED) return
        lifecycle = Lifecycle.STARTED
        reportedState = STATE_LOADING
        events.success(mapOf("event" to "state", "state" to STATE_LOADING))
        player.prepare()
    }

    fun pause() {
        if (lifecycle == Lifecycle.RELEASED) return
        player.pause()
    }

    /** Resumes at the live edge. */
    fun resume() {
        if (lifecycle == Lifecycle.RELEASED) return
        if (player.isCurrentMediaItemLive) seekToLiveEdge()
        player.play()
    }

    /** Mutes the player; a muted player gives up audio focus and takes it again on unmute. */
    fun setMuted(muted: Boolean) {
        if (lifecycle == Lifecycle.RELEASED || muted == this.muted) return
        this.muted = muted
        player.volume = if (muted) 0f else 1f
        applyAudioFocus()
    }

    fun metrics(): Map<String, Any?> {
        if (lifecycle != Lifecycle.STARTED) return emptyMap()
        val format: Format? = player.videoFormat
        val width = format?.width?.takeIf { it != Format.NO_VALUE } ?: player.videoSize.width
        val height = format?.height?.takeIf { it != Format.NO_VALUE } ?: player.videoSize.height
        val liveOffsetMs = player.currentLiveOffset
        return mapOf(
            "width" to width,
            "height" to height,
            "droppedFrames" to droppedFrames.total(player.videoDecoderCounters?.droppedBuffers()),
            "bufferLengthMs" to player.totalBufferedDuration,
            "playedBits" to bitrate.bits,
            "playedDurationMs" to bitrate.durationMs,
            "liveEdgeOffsetMs" to playlistEdgeOffsetMs(),
            "programDateTimeMs" to programDateTimeMs(liveOffsetMs, System.currentTimeMillis()),
        )
    }

    fun release() {
        if (lifecycle == Lifecycle.RELEASED) return
        lifecycle = Lifecycle.RELEASED
        player.release()
        eventChannel.setStreamHandler(null)
        events.setDelegate(null)
        surfaceProducer.release()
    }

    override fun onSurfaceAvailable() {
        if (lifecycle == Lifecycle.RELEASED) return
        if (needsSurface) player.setVideoSurface(surfaceProducer.surface)
        needsSurface = false
    }

    // The producer drops its surface while the app is in the background; the audio plays on.
    override fun onSurfaceCleanup() {
        if (lifecycle == Lifecycle.RELEASED) return
        player.setVideoSurface(null)
        needsSurface = true
    }

    private fun buildPlayer(): ExoPlayer {
        val player = ExoPlayer.Builder(context)
            .setMediaSourceFactory(
                DefaultMediaSourceFactory(context)
                    .setLoadErrorHandlingPolicy(loadErrorPolicy),
            )
            // An HLS viewer has no WebRTC audio, so the unmuted stream takes media audio focus:
            // it pauses for a phone call and resumes after, and pauses when headphones are
            // unplugged.
            .setAudioAttributes(MEDIA_AUDIO, true)
            .setHandleAudioBecomingNoisy(true)
            .setWakeMode(C.WAKE_MODE_NETWORK)
            .build()
        try {
            player.addListener(PlayerListener(player))
            player.addAnalyticsListener(StatsListener())
            surfaceProducer.surface?.let {
                player.setVideoSurface(it)
                needsSurface = false
            }
            // The MIME type lets playlist URLs without an .m3u8 extension play as HLS.
            player.setMediaItem(
                MediaItem.Builder()
                    .setUri(playlistUrl)
                    .setMimeType(MimeTypes.APPLICATION_M3U8)
                    .build(),
            )
            player.playWhenReady = true
        } catch (error: Throwable) {
            player.release()
            throw error
        }
        return player
    }

    private fun applyAudioFocus() {
        player.setAudioAttributes(MEDIA_AUDIO, !muted)
        player.setHandleAudioBecomingNoisy(!muted)
    }

    /** Reports a load error that is retried. */
    private fun onRetriedLoadError(code: String) {
        if (lifecycle == Lifecycle.RELEASED) return
        events.success(mapOf("event" to "recoverableError", "code" to code))
    }

    private fun reportState(player: Player) {
        val state = hlsPlaybackStateOf(
            playbackState = player.playbackState,
            playWhenReady = player.playWhenReady,
            isPlaying = player.isPlaying,
            hasPlayed = hasPlayed,
            seeking = seeking,
        ) ?: return
        if (state == STATE_PLAYING) {
            hasPlayed = true
            loadErrorPolicy.onPlaybackStarted()
            seeking = false
        }
        if (state == reportedState) return
        reportedState = state
        events.success(mapOf("event" to "state", "state" to state))
    }

    private fun seekToLiveEdge() {
        liveEdgeSeekPending = true
        player.seekToDefaultPosition()
    }

    private fun playlistEdgeOffsetMs(): Long? {
        val timeline = player.currentTimeline
        if (timeline.isEmpty) return null
        val window = timeline.getWindow(player.currentMediaItemIndex, timelineWindow)
        if (window.durationUs == C.TIME_UNSET) return null
        return (Util.usToMs(window.durationUs) - player.contentPosition).coerceAtLeast(0)
    }

    private inner class PlayerListener(private val player: ExoPlayer) : Player.Listener {

        override fun onEvents(player: Player, events: Player.Events) {
            if (events.containsAny(
                    Player.EVENT_PLAYBACK_STATE_CHANGED,
                    Player.EVENT_PLAY_WHEN_READY_CHANGED,
                    Player.EVENT_IS_PLAYING_CHANGED,
                )
            ) {
                reportState(player)
            }
        }

        override fun onPositionDiscontinuity(
            oldPosition: Player.PositionInfo,
            newPosition: Player.PositionInfo,
            reason: Int,
        ) {
            if (reason != Player.DISCONTINUITY_REASON_SEEK) return
            seeking = liveEdgeSeekPending
            liveEdgeSeekPending = false
        }

        override fun onRenderedFirstFrame() {
            events.success(mapOf("event" to "firstFrame"))
        }

        override fun onVideoSizeChanged(videoSize: VideoSize) {
            if (videoSize.width <= 0 || videoSize.height <= 0) return
            // Decodes into buffers of the stream's size rather than the producer's default.
            surfaceProducer.setSize(videoSize.width, videoSize.height)
            val width = (videoSize.width * videoSize.pixelWidthHeightRatio).roundToInt()
            events.success(
                mapOf("event" to "videoSize", "width" to width, "height" to videoSize.height),
            )
        }

        override fun onPlayerError(error: PlaybackException) {
            // The live window moved past the playback position, after a long stall or pause. A
            // recovery that never plays runs into the call's stall timeout.
            if (recoversFromPlayerError(error.errorCode)) {
                onRetriedLoadError(hlsErrorCodeOf(error))
                player.seekToDefaultPosition()
                player.prepare()
                return
            }
            events.success(
                mapOf(
                    "event" to "failed",
                    "code" to hlsErrorCodeOf(error),
                    "message" to error.message,
                ),
            )
        }
    }

    private inner class StatsListener : AnalyticsListener {

        override fun onVideoDisabled(
            eventTime: AnalyticsListener.EventTime,
            decoderCounters: DecoderCounters,
        ) {
            droppedFrames.onDecoderDisabled(decoderCounters.droppedBuffers())
        }

        override fun onLoadCompleted(
            eventTime: AnalyticsListener.EventTime,
            loadEventInfo: LoadEventInfo,
            mediaLoadData: MediaLoadData,
        ) {
            if (!countsAsPlayedVideo(mediaLoadData.dataType, mediaLoadData.trackType)) return
            val startMs = mediaLoadData.mediaStartTimeMs
            val endMs = mediaLoadData.mediaEndTimeMs
            if (startMs == C.TIME_UNSET || endMs == C.TIME_UNSET) return
            bitrate.add(loadEventInfo.bytesLoaded, endMs - startMs)
        }
    }

    private companion object {
        val MEDIA_AUDIO: AudioAttributes = AudioAttributes.Builder()
            .setUsage(C.USAGE_MEDIA)
            .setContentType(C.AUDIO_CONTENT_TYPE_MOVIE)
            .build()

        const val STATE_LOADING = "loading"
        const val STATE_PLAYING = "playing"
    }

    private enum class Lifecycle { CREATED, STARTED, RELEASED }
}

/** The bits of video loaded for playback, and the media duration they cover. */
internal class PlayedBitrate {
    var bits = 0L
        private set
    var durationMs = 0L
        private set

    fun add(bytes: Long, durationMs: Long) {
        if (bytes <= 0L || durationMs <= 0L) return
        bits += bytes * 8
        this.durationMs += durationMs
    }
}

/**
 * The video frames dropped since the player started: those of the decoders disabled before, and
 * those the current decoder has dropped so far.
 */
internal class DroppedFrames {
    private var ofDisabledDecoders = 0

    fun onDecoderDisabled(droppedFrames: Int) {
        ofDisabledDecoders += droppedFrames
    }

    /** The total, given what the current decoder dropped, null without one. */
    fun total(ofCurrentDecoder: Int?): Int = ofDisabledDecoders + (ofCurrentDecoder ?: 0)
}

/** The frames a decoder dropped so far; the renderer updates them on the playback thread. */
@OptIn(UnstableApi::class)
private fun DecoderCounters.droppedBuffers(): Int {
    ensureUpdated()
    return droppedBufferCount
}

/** Whether a completed load is a segment of the video the viewer watches. */
internal fun countsAsPlayedVideo(dataType: Int, trackType: Int): Boolean =
    dataType == C.DATA_TYPE_MEDIA &&
        (trackType == C.TRACK_TYPE_DEFAULT || trackType == C.TRACK_TYPE_VIDEO)

/**
 * The `HlsPlaybackState` name for ExoPlayer's state, or null while idle. Buffering counts as
 * `loading` before the first play and as `seeking` right after a seek.
 */
internal fun hlsPlaybackStateOf(
    playbackState: Int,
    playWhenReady: Boolean,
    isPlaying: Boolean,
    hasPlayed: Boolean,
    seeking: Boolean,
): String? = when {
    playbackState == Player.STATE_IDLE -> null
    playbackState == Player.STATE_ENDED -> "ended"
    isPlaying -> "playing"
    !playWhenReady -> "paused"
    playbackState == Player.STATE_BUFFERING -> when {
        !hasPlayed -> "loading"
        seeking -> "seeking"
        else -> "buffering"
    }
    // Ready and asked to play but not playing: suppressed, such as by a loss of audio focus.
    else -> "paused"
}

/**
 * Whether a player error is recovered from by playing from the live edge again, rather than
 * reported as `failed`: the live window moved past the playback position.
 */
internal fun recoversFromPlayerError(errorCode: Int): Boolean =
    errorCode == PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW

/** The code of a playback error: ExoPlayer's error name without its `ERROR_CODE_` prefix. */
internal fun hlsErrorCodeOf(error: PlaybackException): String = errorCodeName(error.errorCode)

/** The code of a load error, named as the playback error it would become. */
@OptIn(UnstableApi::class)
internal fun loadErrorCodeOf(error: IOException): String {
    val causes = generateSequence<Throwable>(error, Throwable::cause)
    if (causes.any { it is ParserException }) return "PARSING_MANIFEST_MALFORMED"
    val reason = causes
        .filterIsInstance<DataSourceException>()
        .firstOrNull()
        ?.reason
        ?: PlaybackException.ERROR_CODE_IO_UNSPECIFIED
    return errorCodeName(reason)
}

private fun errorCodeName(errorCode: Int): String =
    PlaybackException.getErrorCodeName(errorCode).removePrefix("ERROR_CODE_")

/** When the frame playing was recorded, from ExoPlayer's live offset, or null without one. */
internal fun programDateTimeMs(liveOffsetMs: Long, nowMs: Long): Long? =
    if (liveOffsetMs == C.TIME_UNSET) null else nowMs - liveOffsetMs
