//
// Copyright © 2026 Stream.io Inc. All rights reserved.
//

import CoreImage
import Foundation

#if os(iOS)
    import Flutter
    import UIKit

    typealias PlatformImage = UIImage
#elseif os(macOS)
    import AppKit
    import FlutterMacOS

    typealias PlatformImage = NSImage
#endif

extension PlatformImage {
    /// Loads a bundled Flutter asset, preferring the sharpest resolution variant.
    static func flutterImage(named name: String) -> PlatformImage? {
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

    private static func bundledImage(forKey key: String) -> PlatformImage? {
        #if os(iOS)
            return UIImage(named: key, in: Bundle.main, compatibleWith: nil)
        #else
            // The key is a path relative to the app bundle.
            let url = Bundle.main.bundleURL.appendingPathComponent(key)
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            return NSImage(contentsOf: url)
        #endif
    }

    var asCIImage: CIImage? {
        #if os(iOS)
            return CIImage(image: self)
        #else
            guard let cgImage = cgImage(forProposedRect: nil, context: nil, hints: nil) else {
                return nil
            }
            return CIImage(cgImage: cgImage)
        #endif
    }
}
