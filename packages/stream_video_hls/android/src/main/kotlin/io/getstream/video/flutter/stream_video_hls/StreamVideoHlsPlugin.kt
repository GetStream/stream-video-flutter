package io.getstream.video.flutter.stream_video_hls

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry

/** Plays HLS playlists into Flutter textures for `stream_video_hls`. */
class StreamVideoHlsPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var context: Context? = null
    private var messenger: BinaryMessenger? = null
    private var textures: TextureRegistry? = null
    private val players = mutableMapOf<Long, HlsTexturePlayer>()
    private var nextPlayerId = 0L

    /** The Dart isolate the players belong to. */
    private var isolate: Long? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        messenger = binding.binaryMessenger
        textures = binding.textureRegistry
        channel = MethodChannel(binding.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        players.values.forEach(HlsTexturePlayer::release)
        players.clear()
        context = null
        messenger = null
        textures = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "create") {
            create(call, result)
            return
        }
        val playerId = call.argument<Number>("playerId")?.toLong()
        val player = playerId?.let(players::get)
        if (player == null) {
            result.error("unknown_player", "No HLS player $playerId", null)
            return
        }
        when (call.method) {
            "start" -> player.start()
            "pause" -> player.pause()
            "resume" -> player.resume()
            "setMuted" -> player.setMuted(call.argument<Boolean>("muted") == true)
            "metrics" -> {
                result.success(player.metrics())
                return
            }
            "dispose" -> {
                players.remove(playerId)
                player.release()
                updateAudioFocus()
            }
            else -> {
                result.notImplemented()
                return
            }
        }
        result.success(null)
    }

    private fun create(call: MethodCall, result: MethodChannel.Result) {
        val url = call.argument<String>("url")
        val context = context
        val messenger = messenger
        val textures = textures
        if (url == null) {
            result.error("bad_arguments", "No playlist url", null)
            return
        }
        if (context == null || messenger == null || textures == null) {
            result.error("unavailable", "The plugin is not attached to an engine", null)
            return
        }
        // A new isolate, such as after a hot restart, no longer knows the players before it.
        val isolate = call.argument<Number>("isolate")?.toLong()
        if (isolate != this.isolate) {
            players.values.forEach(HlsTexturePlayer::release)
            players.clear()
            this.isolate = isolate
        }
        val playerId = nextPlayerId++
        val surfaceProducer = textures.createSurfaceProducer()
        players[playerId] = HlsTexturePlayer(
            context = context,
            playlistUrl = url,
            surfaceProducer = surfaceProducer,
            eventChannel = EventChannel(messenger, "$CHANNEL/events/$playerId"),
        )
        updateAudioFocus()
        result.success(mapOf("playerId" to playerId, "textureId" to surfaceProducer.id()))
    }

    /** The newest player takes audio focus, so two players do not pause each other. */
    private fun updateAudioFocus() {
        val newest = players.keys.maxOrNull()
        players.forEach { (id, player) -> player.setHandlesAudioFocus(id == newest) }
    }

    companion object {
        const val CHANNEL = "io.getstream.video.flutter/stream_video_hls"
    }
}
