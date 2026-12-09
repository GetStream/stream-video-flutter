//
// Copyright © 2026 Stream.io Inc. All rights reserved.
//

import CoreImage
import Foundation

#if os(iOS)
    import Flutter
    import UIKit
#elseif os(macOS)
    import FlutterMacOS
#endif

enum PlatformImage {
    /// Loads a bundled Flutter asset, preferring the sharpest resolution variant.
    static func flutterAsset(named name: String) -> CIImage? {
        let filename = (name as NSString).lastPathComponent
        let path = (name as NSString).deletingLastPathComponent

        // Starts at the sharpest variant Flutter bundles, whatever the screen
        // scale.
        let maxScale = 3
        for scale in stride(from: maxScale, to: 1, by: -1) {
            let assetPath = "\(path)/\(scale).0x/\(filename)"
            if let image = bundledImage(forKey: FlutterDartProject.lookupKey(forAsset: assetPath)) {
                return image
            }
        }

        return bundledImage(forKey: FlutterDartProject.lookupKey(forAsset: name))
    }

    /// Decodes downloaded image data.
    static func decode(_ data: Data) -> CIImage? {
        #if os(iOS)
            return UIImage(data: data).flatMap { CIImage(image: $0) }
        #else
            return CIImage(data: data)
        #endif
    }

    private static func bundledImage(forKey key: String) -> CIImage? {
        #if os(iOS)
            return UIImage(named: key, in: Bundle.main, compatibleWith: nil)
                .flatMap { CIImage(image: $0) }
        #else
            // The key is a path relative to the app bundle.
            return CIImage(contentsOf: Bundle.main.bundleURL.appendingPathComponent(key))
        #endif
    }
}
