package io.getstream.video.flutter.stream_video_hls

import androidx.media3.common.Player
import java.io.File
import org.json.JSONArray
import org.json.JSONObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test

/**
 * Checks the names on the method and event channels against
 * `test/fixtures/hls_channel_contract.json`, which the Dart player is tested against too.
 */
class HlsChannelContractTest {

    private val packageDir = File(
        checkNotNull(System.getProperty("streamVideoHls.packageDir")) {
            "streamVideoHls.packageDir is not set; run the tests through Gradle"
        },
    )
    private val contract =
        JSONObject(packageDir.resolve("test/fixtures/hls_channel_contract.json").readText())
    private val methods = contract.getJSONObject("methods")
    private val events = contract.getJSONObject("events")

    private val kotlinDir =
        packageDir.resolve("android/src/main/kotlin/io/getstream/video/flutter/stream_video_hls")
    private val plugin = kotlinDir.resolve("StreamVideoHlsPlugin.kt").readText()
    private val player = kotlinDir.resolve("HlsTexturePlayer.kt").readText()

    private fun Regex.allIn(source: String): Set<String> =
        findAll(source).map { it.groupValues[1] }.toSet()

    private fun JSONObject.keyNames(): Set<String> = keys().asSequence().toSet()

    private fun JSONArray?.strings(): Set<String> =
        if (this == null) emptySet() else (0 until length()).map(::getString).toSet()

    private fun methodKeys(name: String) = methods.keyNames().flatMap {
        methods.getJSONObject(it).optJSONArray(name).strings()
    }.toSet()

    @Test
    fun `the plugin answers every method of the contract`() {
        val handled = Regex(""""(\w+)" ->|call\.method == "(\w+)"""").findAll(plugin)
            .map { it.groupValues[1].ifEmpty { it.groupValues[2] } }
            .toSet()

        assertEquals(methods.keyNames(), handled)
    }

    @Test
    fun `the plugin reads only arguments of the contract`() {
        val read = Regex("""argument<[^>]*>\("(\w+)"\)""").allIn(plugin)
        val arguments = methodKeys("arguments")

        assertTrue(read.isNotEmpty())
        assertTrue(arguments.containsAll(read), "Kotlin reads $read, the contract has $arguments")
    }

    @Test
    fun `the plugin and the player send only keys of the contract`() {
        val sent = Regex(""""(\w+)" to """).allIn(plugin + player)
        val keys = methodKeys("result") + contract.getString("eventKey") +
            events.keyNames().flatMap { events.getJSONArray(it).strings() }

        assertTrue(sent.containsAll(setOf("playerId", "textureId", "event", "droppedFrames")))
        assertTrue(keys.containsAll(sent), "Kotlin sends $sent, the contract has $keys")
    }

    @Test
    fun `the player sends every event of the contract`() {
        val sent = Regex(""""event" to "(\w+)"""").allIn(player) + "state"

        // Only iOS sends warnings.
        assertEquals(events.keyNames() - "warning", sent)
    }

    @Test
    fun `every state sent is a state of the contract`() {
        val states = contract.getJSONArray("states").strings()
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

        assertTrue(states.containsAll(sent), "Kotlin sends $sent, the contract has $states")
    }

    @Test
    fun `the channels have the names of the contract`() {
        assertEquals(contract.getString("channel"), StreamVideoHlsPlugin.CHANNEL)
        assertEquals(
            contract.getString("eventChannelPrefix"),
            "${StreamVideoHlsPlugin.CHANNEL}/events/",
        )
        assertTrue(plugin.contains("\"\$CHANNEL/events/\$playerId\""))
    }
}
