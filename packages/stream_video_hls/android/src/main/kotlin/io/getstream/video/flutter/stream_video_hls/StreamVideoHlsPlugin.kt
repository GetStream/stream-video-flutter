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
    /** The engine the plugin is attached to, or null while detached. */
    private var engine: Engine? = null
    private val players = mutableMapOf<Long, HlsTexturePlayer>()
    private var nextPlayerId = 0L

    /** The Dart isolate the players belong to. */
    private var isolate: Long? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        engine = Engine(
            context = binding.applicationContext,
            messenger = binding.binaryMessenger,
            textures = binding.textureRegistry,
            channel = MethodChannel(binding.binaryMessenger, CHANNEL).also {
                it.setMethodCallHandler(this)
            },
        )
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        engine?.channel?.setMethodCallHandler(null)
        engine = null
        players.values.forEach(HlsTexturePlayer::release)
        players.clear()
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
            "setMuted" -> {
                val muted = call.argument<Boolean>("muted")
                if (muted == null) {
                    result.error("bad_arguments", "No muted flag", null)
                    return
                }
                player.setMuted(muted)
            }
            "metrics" -> {
                result.success(player.metrics())
                return
            }
            "dispose" -> {
                players.remove(playerId)
                player.release()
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
        val engine = engine
        if (url == null) {
            result.error("bad_arguments", "No playlist url", null)
            return
        }
        if (engine == null) {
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
        val surfaceProducer = engine.textures.createSurfaceProducer()
        try {
            players[playerId] = HlsTexturePlayer(
                context = engine.context,
                playlistUrl = url,
                surfaceProducer = surfaceProducer,
                eventChannel = EventChannel(engine.messenger, "$CHANNEL/events/$playerId"),
            )
        } catch (error: Exception) {
            surfaceProducer.release()
            result.error("create_failed", error.message, null)
            return
        }
        result.success(mapOf("playerId" to playerId, "textureId" to surfaceProducer.id()))
    }

    /** What the plugin uses from the engine it is attached to. */
    private class Engine(
        val context: Context,
        val messenger: BinaryMessenger,
        val textures: TextureRegistry,
        val channel: MethodChannel,
    )

    companion object {
        const val CHANNEL = "io.getstream.video.flutter/stream_video_hls"
    }
}
