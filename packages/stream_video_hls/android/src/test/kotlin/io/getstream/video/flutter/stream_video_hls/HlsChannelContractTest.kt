package io.getstream.video.flutter.stream_video_hls

import androidx.media3.common.Player
import java.io.File
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test

/**
 * Checks the names on the method and event channels against the Dart side, read from its
 * sources: what this plugin handles, reads and sends has to be what the Dart player calls,
 * passes and parses.
 */
class HlsChannelContractTest {

    private val packageDir = File(
        checkNotNull(System.getProperty("streamVideoHls.packageDir")) {
            "streamVideoHls.packageDir is not set; run the tests through Gradle"
        },
    )
    private val dart = packageDir.resolve("lib/src/method_channel_hls_player.dart").readText()
    private val kotlinDir =
        packageDir.resolve("android/src/main/kotlin/io/getstream/video/flutter/stream_video_hls")
    private val plugin = kotlinDir.resolve("StreamVideoHlsPlugin.kt").readText()
    private val player = kotlinDir.resolve("HlsTexturePlayer.kt").readText()

    private fun Regex.allIn(source: String): Set<String> =
        findAll(source).map { it.groupValues[1] }.toSet()

    // Dart: `_call('pause')`, `invokeMapMethod<String, Object?>('metrics', ...)`.
    private val dartMethods =
        Regex("""(?:_call|invoke(?:Map)?Method(?:<[^>]*>)?)\(\s*'(\w+)'""").allIn(dart)

    // Dart: `raw['event']`, `result?['playerId']` and the metric reads, `count('width')`.
    private val dartReadKeys = Regex("""(?:\[|count\()'(\w+)'""").allIn(dart)

    // Dart: `case 'firstFrame':` and `raw['event'] == 'videoSize'`.
    private val dartEvents = Regex("""(?:case|==)\s*'(\w+)'""").allIn(dart)

    // Dart: the keys of the argument maps, `{'url': playlistUrl, ...}`.
    private val dartArguments = Regex("""'(\w+)':\s*[\w.]""").allIn(dart)

    @Test
    fun `the plugin answers every method the player needs`() {
        val handled = Regex(""""(\w+)" ->|call\.method == "(\w+)"""").findAll(plugin)
            .map { it.groupValues[1].ifEmpty { it.groupValues[2] } }
            .toSet()
        val required = setOf("create", "start", "pause", "resume", "setMuted", "metrics", "dispose")

        assertEquals(required, handled)
        assertTrue(dartMethods.containsAll(required), "Dart calls $dartMethods")
    }

    @Test
    fun `the plugin reads only the arguments the player passes`() {
        val read = Regex("""argument<[^>]*>\("(\w+)"\)""").allIn(plugin)

        assertTrue(read.isNotEmpty())
        assertTrue(dartArguments.containsAll(read), "Kotlin reads $read, Dart passes $dartArguments")
    }

    @Test
    fun `the player reads every key the plugin and the player send`() {
        val sent = Regex(""""(\w+)" to """).allIn(plugin + player)

        assertTrue(sent.containsAll(setOf("playerId", "textureId", "event", "droppedFrames")))
        assertTrue(dartReadKeys.containsAll(sent), "Kotlin sends $sent, Dart reads $dartReadKeys")
    }

    @Test
    fun `the player parses every event the native player sends`() {
        val sent = Regex(""""event" to "(\w+)"""").allIn(player) + "state"

        assertEquals(setOf("state", "firstFrame", "videoSize", "recoverableError", "failed"), sent)
        assertTrue(dartEvents.containsAll(sent), "Kotlin sends $sent, Dart parses $dartEvents")
    }

    @Test
    fun `every state sent is a playback state`() {
        val enum = Regex("""enum HlsPlaybackState \{([^}]*)\}""")
            .find(
                packageDir.resolve("../stream_video/lib/src/models/playback_type.dart").readText(),
            )
            ?.groupValues
            ?.get(1)
        val dartStates = Regex("""^\s*(\w+),?\s*$""", RegexOption.MULTILINE)
            .allIn(checkNotNull(enum) { "no HlsPlaybackState enum" })
        val playbackStates =
            listOf(Player.STATE_IDLE, Player.STATE_BUFFERING, Player.STATE_READY, Player.STATE_ENDED)
        val flags = listOf(false, true)
        val sent = buildSet {
            for (state in playbackStates) for (playWhenReady in flags) for (isPlaying in flags) {
                for (hasPlayed in flags) for (seeking in flags) {
                    hlsPlaybackStateOf(state, playWhenReady, isPlaying, hasPlayed, seeking)
                        ?.let(::add)
                }
            }
        }

        assertTrue(dartStates.containsAll(sent), "Kotlin sends $sent, Dart has $dartStates")
    }

    @Test
    fun `the channels have the same names`() {
        val dartChannel = Regex("""hlsChannelName\s*=\s*'([^']+)'""").find(dart)?.groupValues?.get(1)

        assertEquals(StreamVideoHlsPlugin.CHANNEL, dartChannel)
        assertTrue(dart.contains("'\$hlsChannelName/events/\$playerId'"))
        assertTrue(plugin.contains("\"\$CHANNEL/events/\$playerId\""))
    }
}
