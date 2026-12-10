import Cocoa
import FlutterMacOS
import stream_video_filters
import stream_webrtc_flutter

class MainFlutterWindow: NSWindow {
  private let channelName = "io.getstream.video.flutter.dogfooding.channel"

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController.init()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: channelName, binaryMessenger: flutterViewController.engine.binaryMessenger)
    channel.setMethodCallHandler { call, result in
      if call.method == "registerGreyscaleEffect" {
        ProcessorProvider.addProcessor(GrayScaleVideoFrameProcessor(), forName: "grayscale")
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }
}

final class GrayScaleVideoFrameProcessor: stream_video_filters.VideoFilter {
  @available(*, unavailable)
  override public init(
    filter: @escaping (Input) -> CIImage
  ) { fatalError() }

  init() {
    super.init(
      filter: { input in
        let filter = CIFilter(name: "CIPhotoEffectMono")
        filter?.setValue(input.originalImage, forKey: kCIInputImageKey)
        return filter?.outputImage ?? input.originalImage
      }
    )
  }
}
