// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "stream_video_hls",
    platforms: [
        .iOS("14.0")
    ],
    products: [
        .library(name: "stream-video-hls", targets: ["stream_video_hls"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "stream_video_hls",
            dependencies: []
        )
    ]
)
