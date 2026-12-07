import Foundation
import UIKit

/// The CallKit options `CallData` and `StreamVideoPushConfiguration` both
/// carry, read from the `ios` sub-map Dart sends or, when there is none, from the top level.
///
/// A missing `supportsHolding`, `supportsDTMF` or `maximumCallGroups` takes the default the SDK
/// sends from Dart (no holding, no keypad, one call group), so a call reported before Dart sent
/// its configuration, or from native code with only some keys, offers the same CallKit controls
/// as a call reported from Dart.
struct CallKitOptions {
    var iconName: String
    var handleType: String
    var useComplexHandle: Bool
    var supportsVideo: Bool
    var maximumCallGroups: Int
    var supportsDTMF: Bool
    var supportsHolding: Bool
    var includesCallsInRecents: Bool
    var ringtonePath: String

    /// The icon CallKit shows when no `iconName` is given.
    static let defaultIconName = "CallKitLogo"

    /// The icon CallKit shows instead of `defaultIconName` when the app has no image of that name.
    static let fallbackIconName = "AppLogo"

    /// The image named `name`, from `images`. For `defaultIconName`, the `fallbackIconName` image
    /// when the app has none of that name.
    static func iconImage(
        named name: String,
        images: (String) -> UIImage? = { UIImage(named: $0) }
    ) -> UIImage? {
        if let image = images(name) { return image }
        guard name == defaultIconName else { return nil }
        return images(fallbackIconName)
    }

    init(args: [String: Any?]) {
        let source: [String: Any?]
        if let ios = args["ios"] as? [String: Any] {
            source = ios
        } else {
            source = args
        }

        self.iconName = source["iconName"] as? String ?? CallKitOptions.defaultIconName
        self.handleType = source["handleType"] as? String ?? ""
        self.useComplexHandle = source["useComplexHandle"] as? Bool ?? false
        self.supportsVideo = source["supportsVideo"] as? Bool ?? true
        self.maximumCallGroups = source["maximumCallGroups"] as? Int ?? 1
        self.supportsDTMF = source["supportsDTMF"] as? Bool ?? false
        self.supportsHolding = source["supportsHolding"] as? Bool ?? false
        self.includesCallsInRecents = source["includesCallsInRecents"] as? Bool ?? true
        self.ringtonePath = source["ringtonePath"] as? String ?? ""
    }
}
