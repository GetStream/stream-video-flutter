import Flutter

/// Plays HLS playlists into Flutter textures for `stream_video_hls`.
public class StreamVideoHlsPlugin: NSObject, FlutterPlugin {
    static let channelName = "io.getstream.video.flutter/stream_video_hls"

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: channelName,
            binaryMessenger: registrar.messenger()
        )
        registrar.addMethodCallDelegate(StreamVideoHlsPlugin(), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        result(FlutterMethodNotImplemented)
    }
}
