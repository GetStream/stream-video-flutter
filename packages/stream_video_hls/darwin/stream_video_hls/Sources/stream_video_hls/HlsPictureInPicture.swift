#if os(iOS)
import AVKit
import UIKit

/// The picture-in-picture window of an HLS player on iOS. While enabled, the
/// video moves to the window when the app goes to the background. The window
/// plays from a player layer on the same player, kept at a 1-point size in the
/// key window's root view, as the controller needs a layer on screen.
/// Without a key window yet, it is set up once a window becomes key. Main
/// thread only.
final class HlsPictureInPicture: NSObject, AVPictureInPictureControllerDelegate {
    private enum State {
        case disabled
        /// Enabled, waiting for a key window to host the layer.
        case waitingForKeyWindow(observer: NSObjectProtocol)
        /// Enabled, and moves to the window when the app goes to the
        /// background.
        case ready(layer: AVPlayerLayer, controller: AVPictureInPictureController)
    }

    private let player: AVPlayer
    private var state = State.disabled

    /// Where the app shows the video, in the key window's points, and how
    /// the video fills it. The window returns there when it closes.
    private var restoreFrame: (frame: CGRect, gravity: AVLayerVideoGravity)?

    /// The player layer's frame while the app shows the video itself.
    private static let hiddenLayerFrame = CGRect(x: 0, y: 0, width: 1, height: 1)

    init(player: AVPlayer) {
        self.player = player
    }

    /// Whether this device can show picture in picture.
    static var isSupported: Bool {
        AVPictureInPictureController.isPictureInPictureSupported()
    }

    /// Whether the window can start now.
    var isPossible: Bool {
        guard case let .ready(_, controller) = state else { return false }
        return controller.isPictureInPicturePossible
    }

    /// Sets the window up, or takes it down. Returns false when the device
    /// has no picture in picture.
    func setEnabled(_ enabled: Bool) -> Bool {
        guard enabled else {
            tearDown()
            return true
        }
        guard Self.isSupported else { return false }
        setUp()
        return true
    }

    /// Sets where the app shows the video, so the window shrinks back into
    /// it when it closes. `frame` is in the key window's points; `fill` is
    /// whether the video covers it rather than fits in it.
    func setRestoreFrame(_ frame: CGRect, fill: Bool) {
        restoreFrame = (frame, fill ? .resizeAspectFill : .resizeAspect)
    }

    private func setUp() {
        if case .ready = state { return }
        guard let window = Self.keyWindow() else {
            waitForKeyWindow()
            return
        }
        stopWaitingForKeyWindow()
        state = .disabled

        let layer = AVPlayerLayer(player: player)
        // Inside the root view controller's view: iOS does not start the
        // window automatically for a layer hosted by the window itself.
        let host = window.rootViewController?.view ?? window
        layer.frame = Self.hiddenLayerFrame
        layer.videoGravity = .resizeAspect
        host.layer.addSublayer(layer)

        guard let controller = AVPictureInPictureController(playerLayer: layer) else {
            NSLog("[stream_video_hls] the picture-in-picture controller could not be created")
            layer.removeFromSuperlayer()
            return
        }
        controller.delegate = self
        controller.requiresLinearPlayback = true
        if #available(iOS 14.2, *) {
            controller.canStartPictureInPictureAutomaticallyFromInline = true
        }
        state = .ready(layer: layer, controller: controller)
    }

    private func tearDown() {
        stopWaitingForKeyWindow()
        if case let .ready(layer, controller) = state {
            controller.stopPictureInPicture()
            controller.delegate = nil
            layer.removeFromSuperlayer()
        }
        state = .disabled
    }

    private func waitForKeyWindow() {
        if case .waitingForKeyWindow = state { return }
        let observer = NotificationCenter.default.addObserver(
            forName: UIWindow.didBecomeKeyNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.setUp() }
        state = .waitingForKeyWindow(observer: observer)
    }

    private func stopWaitingForKeyWindow() {
        if case let .waitingForKeyWindow(observer) = state {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    private static func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void
    ) {
        // The window animates back into the layer's frame, so the layer
        // takes the video's place in the app until the window has closed.
        if case let .ready(layer, _) = state, let restoreFrame {
            // The frame is in the window's points; the layer's host is the
            // root view, which usually covers the window.
            let frame = Self.keyWindow().flatMap { window in
                layer.superlayer?.convert(restoreFrame.frame, from: window.layer)
            } ?? restoreFrame.frame
            Self.setLayer(layer, frame: frame, gravity: restoreFrame.gravity)
        }
        completionHandler(true)
    }

    func pictureInPictureControllerDidStopPictureInPicture(
        _ pictureInPictureController: AVPictureInPictureController
    ) {
        // The app's own view shows the video again.
        if case let .ready(layer, _) = state {
            Self.setLayer(layer, frame: Self.hiddenLayerFrame, gravity: .resizeAspect)
        }
    }

    /// Moves and resizes `layer` at once, without Core Animation's implicit
    /// animation.
    private static func setLayer(_ layer: AVPlayerLayer, frame: CGRect, gravity: AVLayerVideoGravity) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.frame = frame
        layer.videoGravity = gravity
        CATransaction.commit()
    }

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        failedToStartPictureInPictureWithError error: Error
    ) {
        NSLog("[stream_video_hls] picture in picture did not start: \(error)")
    }
}
#endif
