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
    private var behindLiveWindowRecoveries = 0
    private val timelineWindow = Timeline.Window()
    private val bitrate = PlayedBitrate()
    private val droppedFrames = DroppedFrames()
    private val loadErrorPolicy = HlsLoadErrorHandlingPolicy { error ->
        val code = loadErrorCodeOf(error)
        mainHandler.post { onRetriedLoadError(code) }
    }

    private var player: ExoPlayer? = null
    private var handlesAudioFocus = true
    private var needsSurface = true
    private var muted = false
    private var paused = false
    private var released = false
    private var reportedState: String? = null
    private var hasPlayed = false
    private var seeking = false

    // Set right before a seek to the live edge of our own, so the rebuffer after it is reported
    // as `seeking`. A recovery seek leaves it unset, and its rebuffer counts as a stall.
    private var liveEdgeSeekPending = false
    private var resumedFromStall = false
    private var lastLoadError: String? = null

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
        if (released || player != null) return
        val player = buildPlayer()
        this.player = player
        reportedState = STATE_LOADING
        events.success(mapOf("event" to "state", "state" to STATE_LOADING))
        player.playWhenReady = !paused
        player.prepare()
    }

    fun pause() {
        paused = true
        player?.pause()
    }

    /** Resumes at the live edge. */
    fun resume() {
        paused = false
        val player = player ?: return
        if (player.isCurrentMediaItemLive) seekToLiveEdge(player)
        player.play()
    }

    /**
     * Whether this player takes media audio focus while unmuted. Only one player should, or each
     * would pause the other.
     */
    fun setHandlesAudioFocus(handles: Boolean) {
        if (handles == handlesAudioFocus) return
        handlesAudioFocus = handles
        player?.let(::applyAudioFocus)
    }

    /** Mutes the player; a muted player gives up audio focus and takes it again on unmute. */
    fun setMuted(muted: Boolean) {
        if (muted == this.muted) return
        this.muted = muted
        val player = player ?: return
        player.volume = if (muted) 0f else 1f
        applyAudioFocus(player)
    }

    fun metrics(): Map<String, Any?> {
        val player = player ?: return emptyMap()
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
            "liveEdgeOffsetMs" to playlistEdgeOffsetMs(player),
            "programDateTimeMs" to programDateTimeMs(liveOffsetMs, System.currentTimeMillis()),
        )
    }

    fun release() {
        if (released) return
        released = true
        player?.release()
        player = null
        eventChannel.setStreamHandler(null)
        events.setDelegate(null)
        surfaceProducer.release()
    }

    override fun onSurfaceAvailable() {
        if (needsSurface) player?.setVideoSurface(surfaceProducer.surface)
        needsSurface = false
    }

    // The producer drops its surface while the app is in the background; the audio plays on.
    override fun onSurfaceCleanup() {
        player?.setVideoSurface(null)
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
            .setAudioAttributes(MEDIA_AUDIO, takesAudioFocus)
            .setHandleAudioBecomingNoisy(!muted)
            .setWakeMode(C.WAKE_MODE_NETWORK)
            .build()
        try {
            player.addListener(PlayerListener(player))
            player.addAnalyticsListener(StatsListener())
            player.volume = if (muted) 0f else 1f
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
        } catch (error: Throwable) {
            player.release()
            throw error
        }
        return player
    }

    private val takesAudioFocus: Boolean
        get() = handlesAudioFocus && !muted

    private fun applyAudioFocus(player: ExoPlayer) {
        player.setAudioAttributes(MEDIA_AUDIO, takesAudioFocus)
        player.setHandleAudioBecomingNoisy(!muted)
    }

    /** Reports a load error that is retried, once per code until playback plays again. */
    private fun onRetriedLoadError(code: String) {
        if (released || code == lastLoadError) return
        lastLoadError = code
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
            lastLoadError = null
            behindLiveWindowRecoveries = 0
        }
        if (state == reportedState) return
        reportedState = state
        events.success(mapOf("event" to "state", "state" to state))
    }

    private fun jumpToLiveEdgeIfBehind(player: Player) {
        if (!player.isPlaying || !player.isCurrentMediaItemLive) return
        val timeline = player.currentTimeline
        if (timeline.isEmpty) return
        val window = timeline.getWindow(player.currentMediaItemIndex, timelineWindow)
        val behind = isBehindLiveEdge(
            positionMs = player.currentPosition,
            livePositionMs = window.defaultPositionMs,
            holdBackMs = playlistHoldBackMs(window.durationUs, window.defaultPositionMs),
        )
        if (behind) seekToLiveEdge(player)
    }

    private fun seekToLiveEdge(player: Player) {
        liveEdgeSeekPending = true
        player.seekToDefaultPosition()
    }

    private fun playlistEdgeOffsetMs(player: Player): Long? {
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

        // After a stall or a pause, playback resumes at the live edge when it fell behind.
        override fun onIsPlayingChanged(isPlaying: Boolean) {
            if (!isPlaying || !hasPlayed) return
            resumedFromStall = true
            jumpToLiveEdgeIfBehind(player)
        }

        // The playlist refresh that moves the live position can arrive after playback resumed.
        override fun onTimelineChanged(timeline: Timeline, reason: Int) {
            if (!resumedFromStall || reason != Player.TIMELINE_CHANGE_REASON_SOURCE_UPDATE) return
            resumedFromStall = false
            jumpToLiveEdgeIfBehind(player)
        }

        override fun onRenderedFirstFrame() {
            events.success(mapOf("event" to "firstFrame"))
        }

        override fun onVideoSizeChanged(videoSize: VideoSize) {
            if (videoSize.width <= 0 || videoSize.height <= 0) return
            val width = (videoSize.width * videoSize.pixelWidthHeightRatio).roundToInt()
            events.success(
                mapOf("event" to "videoSize", "width" to width, "height" to videoSize.height),
            )
        }

        override fun onPlayerError(error: PlaybackException) {
            // The live window moved past the playback position, after a long stall or pause.
            if (error.errorCode == PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW &&
                behindLiveWindowRecoveries < MAX_BEHIND_LIVE_WINDOW_RECOVERIES
            ) {
                behindLiveWindowRecoveries++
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

        /** Recoveries from falling behind the live window before playback fails. */
        const val MAX_BEHIND_LIVE_WINDOW_RECOVERIES = 3
    }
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

/** Whether the playback position is further behind the live position than the hold-back. */
internal fun isBehindLiveEdge(positionMs: Long, livePositionMs: Long, holdBackMs: Long): Boolean {
    if (livePositionMs == C.TIME_UNSET) return false
    val toleranceMs = if (holdBackMs == C.TIME_UNSET) DEFAULT_LIVE_EDGE_TOLERANCE_MS else holdBackMs
    return livePositionMs - positionMs > toleranceMs
}

/** The hold-back in the live window: its duration minus the live position. */
@OptIn(UnstableApi::class)
internal fun playlistHoldBackMs(durationUs: Long, defaultPositionMs: Long): Long {
    if (durationUs == C.TIME_UNSET || defaultPositionMs == C.TIME_UNSET) return C.TIME_UNSET
    return (Util.usToMs(durationUs) - defaultPositionMs).coerceAtLeast(0)
}

/** When the frame playing was recorded, from ExoPlayer's live offset, or null without one. */
internal fun programDateTimeMs(liveOffsetMs: Long, nowMs: Long): Long? =
    if (liveOffsetMs == C.TIME_UNSET) null else nowMs - liveOffsetMs

internal const val DEFAULT_LIVE_EDGE_TOLERANCE_MS = 6_000L
