// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "stream_webrtc_flutter_audio_only",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "stream-webrtc-flutter-audio-only", targets: ["stream_webrtc_flutter_audio_only"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(
            url: "https://github.com/GetStream/stream-video-swift-webrtc.git", exact: "156.0.10"
        )
    ],
    targets: [
        .target(
            name: "stream_webrtc_flutter_audio_only",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "StreamWebRTCAudioOnly", package: "stream-video-swift-webrtc")
            ],
            resources: [],
            cSettings: [
                .define("STREAM_AUDIO_ONLY", to: "1")
            ]
        )
    ]
)
