#if os(iOS)
import Flutter
#else
import FlutterMacOS
#endif

/// Plays HLS playlists into Flutter textures for `stream_video_hls`.
public class StreamVideoHlsPlugin: NSObject, FlutterPlugin {
    static let channelName = "io.getstream.video.flutter/stream_video_hls"

    private let registrar: FlutterPluginRegistrar
    private var players: [Int64: HlsTexturePlayer] = [:]
    private var nextPlayerId: Int64 = 0
    /// The Dart isolate the players belong to.
    private var isolate: Int64?

    init(registrar: FlutterPluginRegistrar) {
        self.registrar = registrar
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: channelName,
            binaryMessenger: messenger(of: registrar)
        )
        let plugin = StreamVideoHlsPlugin(registrar: registrar)
        registrar.addMethodCallDelegate(plugin, channel: channel)
        #if os(iOS)
        registrar.publish(plugin)
        #endif
    }

    private static func messenger(of registrar: FlutterPluginRegistrar) -> FlutterBinaryMessenger {
        #if os(iOS)
        return registrar.messenger()
        #else
        return registrar.messenger
        #endif
    }

    private static func textures(of registrar: FlutterPluginRegistrar) -> FlutterTextureRegistry {
        #if os(iOS)
        return registrar.textures()
        #else
        return registrar.textures
        #endif
    }

    public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
        players.values.forEach { $0.release() }
        players.removeAll()
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let arguments = call.arguments as? [String: Any]
        if call.method == "create" {
            create(arguments, result: result)
            return
        }
        if call.method == "isPictureInPictureSupported" {
            #if os(iOS)
            result(HlsPictureInPicture.isSupported)
            #else
            result(false)
            #endif
            return
        }
        guard let playerId = (arguments?["playerId"] as? NSNumber)?.int64Value,
              let player = players[playerId]
        else {
            result(FlutterError(code: "unknown_player", message: "No HLS player", details: nil))
            return
        }
        switch call.method {
        case "start": player.start()
        case "pause": player.pause()
        case "resume": player.resume()
        case "setMuted": player.setMuted(arguments?["muted"] as? Bool ?? false)
        #if os(iOS)
        case "setPictureInPictureEnabled":
            let enabled = arguments?["enabled"] as? Bool ?? false
            do {
                try player.setPictureInPictureEnabled(enabled)
            } catch HlsPictureInPicture.SetupError.unsupported {
                result(FlutterError(
                    code: "pip_unsupported",
                    message: "This device does not support picture in picture",
                    details: nil
                ))
                return
            } catch {
                result(FlutterError(
                    code: "pip_failed",
                    message: "The picture-in-picture controller could not be created",
                    details: nil
                ))
                return
            }
        case "setPictureInPictureFrame":
            func value(_ key: String) -> CGFloat {
                CGFloat((arguments?[key] as? NSNumber)?.doubleValue ?? 0)
            }
            player.setPictureInPictureFrame(
                CGRect(x: value("x"), y: value("y"), width: value("width"), height: value("height")),
                fill: arguments?["fill"] as? Bool ?? false
            )
        case "isPictureInPicturePossible":
            result(player.isPictureInPicturePossible)
            return
        #endif
        case "metrics":
            result(player.metrics())
            return
        case "dispose":
            players.removeValue(forKey: playerId)
            player.release()
        default:
            result(FlutterMethodNotImplemented)
            return
        }
        result(nil)
    }

    private func create(_ arguments: [String: Any]?, result: @escaping FlutterResult) {
        guard let urlString = arguments?["url"] as? String, let url = URL(string: urlString) else {
            result(FlutterError(code: "bad_arguments", message: "No playlist url", details: nil))
            return
        }
        // A new isolate, such as after a hot restart, no longer knows the
        // players before it.
        let isolate = (arguments?["isolate"] as? NSNumber)?.int64Value
        if isolate != self.isolate {
            players.values.forEach { $0.release() }
            players.removeAll()
            self.isolate = isolate
        }
        let playerId = nextPlayerId
        nextPlayerId += 1
        let player = HlsTexturePlayer(
            url: url,
            textures: Self.textures(of: registrar),
            eventChannel: FlutterEventChannel(
                name: "\(Self.channelName)/events/\(playerId)",
                binaryMessenger: Self.messenger(of: registrar)
            )
        )
        players[playerId] = player
        result(["playerId": playerId, "textureId": player.textureId])
    }
}
