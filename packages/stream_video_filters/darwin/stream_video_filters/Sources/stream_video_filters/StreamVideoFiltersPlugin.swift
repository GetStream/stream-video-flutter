import Foundation
import stream_webrtc_flutter

#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#endif

public class StreamVideoFiltersPlugin: NSObject, FlutterPlugin {
  // Names we add to the global ProcessorProvider, so unregisterAllFilters can
  // release them. Otherwise the processors live for the app's lifetime.
  private static var registeredNames = Set<String>()

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    let channel = FlutterMethodChannel(
      name: "stream_video_filters", binaryMessenger: messenger)
    let instance = StreamVideoFiltersPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isBackgroundEffectSupported":
      if #available(iOS 15.0, macOS 12.0, *) {
        result(true)
      } else {
        result(false)
      }
    case "registerBlurEffectProcessors":
      if #available(iOS 15.0, macOS 12.0, *) {
        ProcessorProvider.addProcessor(
          BlurBackgroundVideoFrameProcessor(blurIntensity: BlurIntensity.light),
          forName: "BackgroundBlurLight")
        ProcessorProvider.addProcessor(
          BlurBackgroundVideoFrameProcessor(blurIntensity: BlurIntensity.medium),
          forName: "BackgroundBlurMedium")
        ProcessorProvider.addProcessor(
          BlurBackgroundVideoFrameProcessor(blurIntensity: BlurIntensity.heavy),
          forName: "BackgroundBlurHeavy")
        Self.registeredNames.formUnion([
          "BackgroundBlurLight", "BackgroundBlurMedium", "BackgroundBlurHeavy",
        ])
        result(nil)
      } else {
        result(Self.unsupported("Background blur effects"))
      }
    case "registerImageEffectProcessors":
      guard #available(iOS 15.0, macOS 12.0, *) else {
        result(Self.unsupported("Image overlay effects"))
        return
      }

      guard
        let arguments = call.arguments as? [String: Any],
        let backgroundImageUrl = arguments["backgroundImageUrl"] as? String
      else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENT",
            message: "Invalid argument",
            details: nil
          )
        )
        return
      }

      let name = "VirtualBackground-\(backgroundImageUrl)"
      ProcessorProvider.addProcessor(
        ImageBackgroundVideoFrameProcessor(backgroundImageUrl),
        forName: name
      )
      Self.registeredNames.insert(name)

      result(nil)
    case "registerFullFrameBlurEffectProcessor":
      if #available(iOS 15.0, macOS 12.0, *) {
        ProcessorProvider.addProcessor(
          FullFrameBlurVideoFrameProcessor(),
          forName: "FullFrameBlur")
        Self.registeredNames.insert("FullFrameBlur")
        result(nil)
      } else {
        result(Self.unsupported("Full frame blur effects"))
      }
    case "unregisterAllFilters":
      for name in Self.registeredNames {
        ProcessorProvider.removeProcessor(name)
      }
      Self.registeredNames.removeAll()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // Fails the registration, so a filter never reports itself applied while
  // its frames go out unprocessed.
  private static func unsupported(_ effect: String) -> FlutterError {
    return FlutterError(
      code: "UNSUPPORTED",
      message: "\(effect) are not supported \(unsupportedOSDescription)",
      details: nil
    )
  }

  #if os(iOS)
    private static let unsupportedOSDescription = "on iOS versions earlier than 15.0"
  #else
    private static let unsupportedOSDescription = "on macOS versions earlier than 12.0"
  #endif
}
