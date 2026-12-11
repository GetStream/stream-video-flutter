// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "stream_video_hls",
    platforms: [
        .iOS("14.0"),
        .macOS("10.15")
    ],
    products: [
        .library(name: "stream-video-hls", targets: ["stream_video_hls"])
    ],
    dependencies: [
        // When built via Flutter's SPM integration, this package lives as a
        // sibling under ios/ or macos/Flutter/ephemeral/Packages/.packages/
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "stream_video_hls",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)
