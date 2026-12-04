import AVFoundation
import AVKit
#if os(iOS)
import Flutter
import UIKit
#else
import FlutterMacOS
#endif

/// Plays one HLS playlist with AVPlayer into a Flutter texture, and reports
/// what happens on its event channel. Main thread only, except
/// `copyPixelBuffer`, which Flutter calls on its raster thread.
final class HlsTexturePlayer: NSObject, FlutterTexture, FlutterStreamHandler {
    private static let reloadTimeout: TimeInterval = 6
    private static let maxReloadDelay: TimeInterval = 8
    private static let defaultHoldBack: TimeInterval = 6

    private let url: URL
    private let textures: FlutterTextureRegistry
    private let eventChannel: FlutterEventChannel
    private let audioSession = HlsAudioSession()
    private let player = AVPlayer()
    private let videoOutput = AVPlayerItemVideoOutput(pixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
    ])

    private(set) var textureId: Int64 = 0

    private var eventSink: FlutterEventSink?
    private var queuedEvents: [[String: Any?]] = []

    private var item: AVPlayerItem?
    /// The observations of the current item, replaced on every reload.
    private var itemObservations: [NSKeyValueObservation] = []
    private var playerObservation: NSKeyValueObservation?
    private var notificationTokens: [NSObjectProtocol] = []
    #if os(iOS)
    private var displayLink: CADisplayLink?
    #else
    private var frameTimer: Timer?
    #endif

    private let bufferLock = NSLock()
    private var latestBuffer: CVPixelBuffer?

    private var started = false
    private var released = false
    private var userPaused = false
    private var hasPlayed = false
    private var seeking = false
    private var ended = false
    private var failed = false
    private var sentFirstFrame = false
    private var didStall = false
    private var lastTimeControlStatus: AVPlayer.TimeControlStatus?
    private var reportedState: String?
    private var lastRecoverableError: String?
    private var reloadCount = 0
    private var reloadWork: DispatchWorkItem?
    private var lastVideoSize: CGSize = .zero
    #if os(iOS)
    private var pipLayer: AVPlayerLayer?
    private var pipController: AVPictureInPictureController?
    #endif

    init(url: URL, textures: FlutterTextureRegistry, eventChannel: FlutterEventChannel) {
        self.url = url
        self.textures = textures
        self.eventChannel = eventChannel
        super.init()
        textureId = textures.register(self)
        eventChannel.setStreamHandler(self)
        player.automaticallyWaitsToMinimizeStalling = true
    }

    // MARK: - Commands

    /// Starts loading and playing; reports `loading` first. Calling it again does nothing.
    func start() {
        guard !released, !started else { return }
        started = true
        audioSession.activate()
        reportedState = "loading"
        send(["event": "state", "state": "loading"])
        observePlayer()
        observeApp()
        startDisplayLink()
        load()
        if !userPaused { player.play() }
    }

    func pause() {
        userPaused = true
        player.pause()
    }

    /// Resumes at the live edge.
    func resume() {
        userPaused = false
        guard started else { return }
        seekToLiveEdge()
        player.play()
    }

    func setMuted(_ muted: Bool) {
        player.isMuted = muted
    }

    #if os(iOS)
    /// Renderers that asked for picture in picture and still want it.
    private var pipRequests = 0
    private var keyWindowObserver: NSObjectProtocol?

    /// Lets the video move to a picture-in-picture window when the app goes
    /// to the background, while at least one renderer asks for it. The
    /// window plays from a player layer on the same player, kept in the key
    /// window at a 1-point size, as the controller needs a layer in the
    /// window hierarchy. Without a key window yet, it is set up once a window
    /// becomes key. Returns false when the device has no picture in picture.
    func setPictureInPictureEnabled(_ enabled: Bool) -> Bool {
        pipRequests = max(0, pipRequests + (enabled ? 1 : -1))
        guard pipRequests > 0 else {
            stopPictureInPicture()
            return true
        }
        guard Self.isPictureInPictureSupported else {
            return false
        }
        setUpPictureInPicture()
        return true
    }

    private func setUpPictureInPicture() {
        guard !released, pipRequests > 0, pipController == nil else { return }
        guard let window = Self.keyWindow() else {
            waitForKeyWindow()
            return
        }
        stopWaitingForKeyWindow()

        let layer = AVPlayerLayer(player: player)
        layer.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
        layer.videoGravity = .resizeAspect
        window.layer.addSublayer(layer)
        pipLayer = layer

        guard let controller = AVPictureInPictureController(playerLayer: layer) else {
            NSLog("[stream_video_hls] the picture-in-picture controller could not be created")
            pipLayer?.removeFromSuperlayer()
            pipLayer = nil
            return
        }
        controller.delegate = self
        controller.requiresLinearPlayback = true
        if #available(iOS 14.2, *) {
            controller.canStartPictureInPictureAutomaticallyFromInline = true
        }
        pipController = controller
    }

    private func waitForKeyWindow() {
        guard keyWindowObserver == nil else { return }
        keyWindowObserver = NotificationCenter.default.addObserver(
            forName: UIWindow.didBecomeKeyNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.setUpPictureInPicture() }
    }

    private func stopWaitingForKeyWindow() {
        if let keyWindowObserver { NotificationCenter.default.removeObserver(keyWindowObserver) }
        keyWindowObserver = nil
    }

    /// Whether the picture-in-picture window can start now.
    var isPictureInPicturePossible: Bool {
        pipController?.isPictureInPicturePossible ?? false
    }

    private func stopPictureInPicture() {
        stopWaitingForKeyWindow()
        pipController?.stopPictureInPicture()
        pipController?.delegate = nil
        pipController = nil
        pipLayer?.removeFromSuperlayer()
        pipLayer = nil
    }

    private static func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
    }

    #else
    /// Picture in picture is not set up on macOS.
    func setPictureInPictureEnabled(_ enabled: Bool) -> Bool { !enabled }

    var isPictureInPicturePossible: Bool { false }

    private func stopPictureInPicture() {}
    #endif

    /// Whether this device can show picture in picture.
    static var isPictureInPictureSupported: Bool {
        #if os(iOS)
        return AVPictureInPictureController.isPictureInPictureSupported()
        #else
        return false
        #endif
    }

    func metrics() -> [String: Any?] {
        guard let item else { return [:] }
        let events = item.accessLog()?.events ?? []
        let measured = events.filter { $0.averageVideoBitrate >= 0 && $0.durationWatched > 0 }
        let playedBits = measured.reduce(0.0) { $0 + $1.averageVideoBitrate * $1.durationWatched }
        let playedSeconds = measured.reduce(0.0) { $0 + $1.durationWatched }
        let droppedFrames = events.reduce(0) { $0 + max(0, $1.numberOfDroppedVideoFrames) }
        let current = item.currentTime()
        let size = item.presentationSize
        var result: [String: Any?] = [
            "width": Int(size.width),
            "height": Int(size.height),
            "droppedFrames": droppedFrames,
            "bufferLengthMs": milliseconds(bufferedAhead(of: current, in: item)),
            "playedBits": Int(playedBits),
            "playedDurationMs": Int(playedSeconds * 1000),
        ]
        if let liveEnd = item.seekableTimeRanges.last?.timeRangeValue.end, liveEnd.isNumeric {
            result["liveEdgeOffsetMs"] = max(0, milliseconds(CMTimeGetSeconds(liveEnd - current)))
        }
        if let date = item.currentDate() {
            result["programDateTimeMs"] = Int(date.timeIntervalSince1970 * 1000)
        }
        return result
    }

    func release() {
        guard !released else { return }
        released = true
        reloadWork?.cancel()
        #if os(iOS)
        displayLink?.invalidate()
        displayLink = nil
        #else
        frameTimer?.invalidate()
        frameTimer = nil
        #endif
        itemObservations.forEach { $0.invalidate() }
        itemObservations.removeAll()
        playerObservation?.invalidate()
        playerObservation = nil
        notificationTokens.forEach(NotificationCenter.default.removeObserver)
        notificationTokens.removeAll()
        #if os(iOS)
        pipRequests = 0
        #endif
        stopPictureInPicture()
        player.pause()
        player.replaceCurrentItem(with: nil)
        textures.unregisterTexture(textureId)
        eventChannel.setStreamHandler(nil)
        eventSink = nil
        if started { audioSession.release() }
    }

    // MARK: - FlutterTexture

    func copyPixelBuffer() -> Unmanaged<CVPixelBuffer>? {
        bufferLock.lock()
        defer { bufferLock.unlock() }
        guard let buffer = latestBuffer else { return nil }
        return Unmanaged.passRetained(buffer)
    }

    // MARK: - FlutterStreamHandler

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        eventSink = events
        queuedEvents.forEach { events($0) }
        queuedEvents.removeAll()
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }

    // MARK: - Loading

    private func load() {
        let item = AVPlayerItem(url: url)
        item.add(videoOutput)
        observe(item)
        self.item = item
        player.replaceCurrentItem(with: item)
        scheduleReload(after: Self.reloadTimeout)
    }

    private func observe(_ item: AVPlayerItem) {
        itemObservations.append(item.observe(\.status) { [weak self] item, _ in
            DispatchQueue.main.async { self?.didChangeStatus(of: item) }
        })
        itemObservations.append(item.observe(\.presentationSize) { [weak self] item, _ in
            DispatchQueue.main.async { self?.didChangeSize(of: item) }
        })
    }

    private func didChangeStatus(of item: AVPlayerItem) {
        guard item === self.item, !released else { return }
        switch item.status {
        case .readyToPlay:
            reloadWork?.cancel()
            reloadCount = 0
        case .failed:
            if let error = item.error {
                handle(error)
            } else {
                reportRecoverable("IO_UNSPECIFIED")
                scheduleReload(after: backoffDelay)
            }
        default:
            break
        }
    }

    private func didChangeSize(of item: AVPlayerItem) {
        guard item === self.item else { return }
        let size = item.presentationSize
        guard size.width > 0, size.height > 0, size != lastVideoSize else { return }
        lastVideoSize = size
        send(["event": "videoSize", "width": Int(size.width), "height": Int(size.height)])
    }

    /// Fails playback on a terminal error, and loads the stream again after
    /// any other.
    private func handle(_ error: Error) {
        let entry = HlsErrorCodes.entry(for: error)
        if entry == nil {
            let nsError = error as NSError
            NSLog("[stream_video_hls] unmapped playback error \(nsError.domain) \(nsError.code): \(nsError)")
        }
        let code = entry?.name ?? "IO_UNSPECIFIED"
        if entry?.isTerminal == true {
            fail(code: code, message: error.localizedDescription)
            return
        }
        reportRecoverable(code)
        scheduleReload(after: backoffDelay)
    }

    private var backoffDelay: TimeInterval {
        min(pow(2, Double(reloadCount)), Self.maxReloadDelay)
    }

    private func scheduleReload(after delay: TimeInterval) {
        guard !failed, !released else { return }
        reloadWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.reloadIfNotReady() }
        reloadWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func reloadIfNotReady() {
        guard !failed, !released, let item, item.status != .readyToPlay else { return }
        // A hanging load may have a terminal error in its log, or a playlist
        // AVFoundation reports nothing for, such as an empty one.
        if item.status == .unknown {
            if let entry = latestLoggedError(of: item), entry.isTerminal {
                fail(code: entry.name, message: entry.comment)
                return
            }
            inspectPlaylist { [weak self] malformed in
                // The item may have become ready, or been released, meanwhile.
                guard let self, item === self.item, !self.failed, !self.released,
                      item.status != .readyToPlay
                else { return }
                if malformed {
                    self.fail(code: HlsErrorCodes.malformedPlaylist, message: "not a playlist")
                } else {
                    self.reload()
                }
            }
            return
        }
        reload()
    }

    private func reload() {
        guard !failed, !released else { return }
        reloadCount += 1
        itemObservations.forEach { $0.invalidate() }
        itemObservations.removeAll()
        item?.remove(videoOutput)
        load()
        if !userPaused { player.play() }
    }

    private func inspectPlaylist(completion: @escaping (Bool) -> Void) {
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        URLSession.shared.dataTask(with: request) { data, response, _ in
            let malformed: Bool
            if let response = response as? HTTPURLResponse, response.statusCode == 200, let data {
                malformed = !data.starts(with: Data("#EXTM3U".utf8))
            } else {
                malformed = false
            }
            DispatchQueue.main.async { completion(malformed) }
        }.resume()
    }

    private func latestLoggedError(
        of item: AVPlayerItem
    ) -> (name: String, isTerminal: Bool, comment: String?)? {
        guard let event = item.errorLog()?.events.last,
              let entry = HlsErrorCodes.entry(domain: event.errorDomain, code: event.errorStatusCode)
        else { return nil }
        return (entry.name, entry.isTerminal, event.errorComment)
    }

    private func fail(code: String, message: String?) {
        guard !failed else { return }
        failed = true
        reloadWork?.cancel()
        player.pause()
        send([
            "event": "failed",
            "reason": HlsErrorCodes.reason(for: code),
            "code": code,
            "message": message,
        ])
    }

    private func reportRecoverable(_ code: String) {
        guard code != lastRecoverableError else { return }
        lastRecoverableError = code
        send(["event": "recoverableError", "code": code])
    }

    // MARK: - State

    private func observePlayer() {
        playerObservation = player.observe(\.timeControlStatus) { [weak self] _, _ in
            DispatchQueue.main.async { self?.didChangeTimeControlStatus() }
        }
        let center = NotificationCenter.default
        notificationTokens.append(center.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: nil, queue: .main
        ) { [weak self] notification in
            guard let self, (notification.object as? AVPlayerItem) === self.item else { return }
            self.ended = true
            self.reportState()
        })
        notificationTokens.append(center.addObserver(
            forName: .AVPlayerItemFailedToPlayToEndTime, object: nil, queue: .main
        ) { [weak self] notification in
            guard let self, (notification.object as? AVPlayerItem) === self.item,
                  let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error
            else { return }
            self.handle(error)
        })
        notificationTokens.append(center.addObserver(
            forName: .AVPlayerItemNewErrorLogEntry, object: nil, queue: .main
        ) { [weak self] notification in
            guard let self, let item = notification.object as? AVPlayerItem, item === self.item,
                  let entry = self.latestLoggedError(of: item)
            else { return }
            // Once the item plays, AVPlayer retries a failed refresh itself.
            if entry.isTerminal, item.status == .unknown {
                self.fail(code: entry.name, message: entry.comment)
            } else {
                self.reportRecoverable(entry.name)
            }
        })
    }

    private func didChangeTimeControlStatus() {
        guard !released else { return }
        let status = player.timeControlStatus
        defer { lastTimeControlStatus = status }
        switch status {
        case .waitingToPlayAtSpecifiedRate:
            if lastTimeControlStatus == .playing { didStall = true }
        case .playing:
            // A stalled stream resumes where it stalled; the live edge moved on.
            if didStall {
                didStall = false
                seekToLiveEdgeIfBehind()
            }
        default:
            didStall = false
        }
        reportState()
    }

    private func reportState() {
        guard started, !failed else { return }
        let state: String
        if ended {
            state = "ended"
        } else {
            switch player.timeControlStatus {
            case .playing:
                hasPlayed = true
                seeking = false
                lastRecoverableError = nil
                state = "playing"
            case .waitingToPlayAtSpecifiedRate:
                state = !hasPlayed ? "loading" : (seeking ? "seeking" : "buffering")
            default:
                state = hasPlayed || userPaused ? "paused" : "loading"
            }
        }
        guard state != reportedState else { return }
        reportedState = state
        send(["event": "state", "state": state])
    }

    // MARK: - Live edge

    /// The live position: the end of the seekable range minus the hold-back.
    private func liveEdge() -> CMTime? {
        guard let item, let end = item.seekableTimeRanges.last?.timeRangeValue.end, end.isNumeric
        else { return nil }
        return end - CMTime(seconds: holdBack(of: item), preferredTimescale: 600)
    }

    private func holdBack(of item: AVPlayerItem) -> TimeInterval {
        let recommended = CMTimeGetSeconds(item.recommendedTimeOffsetFromLive)
        return recommended.isFinite && recommended > 0 ? recommended : Self.defaultHoldBack
    }

    private func seekToLiveEdge() {
        guard let target = liveEdge() else { return }
        seeking = true
        player.seek(to: target)
    }

    /// Seeks to the live position when playback is behind it by more than
    /// the hold-back.
    private func seekToLiveEdgeIfBehind() {
        guard let item, let target = liveEdge() else { return }
        let behind = CMTimeGetSeconds(target - item.currentTime())
        if behind > holdBack(of: item) { seekToLiveEdge() }
    }

    // MARK: - App

    /// iOS pauses the player in the background and after an audio
    /// interruption, and nothing resumes it. Resumes it unless the viewer
    /// paused it.
    private func observeApp() {
        #if os(iOS)
        let center = NotificationCenter.default
        notificationTokens.append(center.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.resumeAfterSystemPause() })
        notificationTokens.append(center.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] notification in
            let info = notification.userInfo
            let type = (info?[AVAudioSessionInterruptionTypeKey] as? UInt)
                .flatMap(AVAudioSession.InterruptionType.init)
            let options = (info?[AVAudioSessionInterruptionOptionKey] as? UInt)
                .map(AVAudioSession.InterruptionOptions.init)
            guard type == .ended, options?.contains(.shouldResume) == true else { return }
            self?.resumeAfterSystemPause()
        })
        #endif
    }

    private func resumeAfterSystemPause() {
        guard started, !released, !failed, !userPaused else { return }
        if player.rate == 0 {
            seekToLiveEdgeIfBehind()
            player.play()
        } else {
            seekToLiveEdgeIfBehind()
        }
    }

    // MARK: - Frames

    private func startDisplayLink() {
        #if os(iOS)
        let link = CADisplayLink(target: DisplayLinkTarget(self), selector: #selector(DisplayLinkTarget.tick))
        link.add(to: .main, forMode: .common)
        displayLink = link
        #else
        // Polls for new frames at the display rate a Mac commonly has.
        let target = DisplayLinkTarget(self)
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { _ in target.tick() }
        RunLoop.main.add(timer, forMode: .common)
        frameTimer = timer
        #endif
    }

    fileprivate func onDisplayLink() {
        let time = videoOutput.itemTime(forHostTime: CACurrentMediaTime())
        guard videoOutput.hasNewPixelBuffer(forItemTime: time),
              let buffer = videoOutput.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil)
        else { return }
        bufferLock.lock()
        latestBuffer = buffer
        bufferLock.unlock()
        textures.textureFrameAvailable(textureId)
        if !sentFirstFrame {
            sentFirstFrame = true
            send(["event": "firstFrame"])
        }
    }

    // MARK: - Helpers

    private func send(_ event: [String: Any?]) {
        guard !released else { return }
        if let eventSink {
            eventSink(event)
        } else {
            queuedEvents.append(event)
        }
    }

    private func bufferedAhead(of time: CMTime, in item: AVPlayerItem) -> Double {
        for value in item.loadedTimeRanges {
            let range = value.timeRangeValue
            if range.containsTime(time) { return CMTimeGetSeconds(range.end - time) }
        }
        return 0
    }

    private func milliseconds(_ seconds: Double) -> Int {
        seconds.isFinite ? Int(seconds * 1000) : 0
    }
}

/// Holds the player weakly, so the display link does not keep it alive.
private final class DisplayLinkTarget {
    private weak var player: HlsTexturePlayer?

    init(_ player: HlsTexturePlayer) {
        self.player = player
    }

    @objc func tick() {
        player?.onDisplayLink()
    }
}

#if os(iOS)
extension HlsTexturePlayer: AVPictureInPictureControllerDelegate {
    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void
    ) {
        // The app's own view still shows the video.
        completionHandler(true)
    }

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        failedToStartPictureInPictureWithError error: Error
    ) {
        NSLog("[stream_video_hls] picture in picture did not start: \(error)")
    }
}
#endif
