import AVFoundation
#if os(iOS)
import Flutter
import UIKit
#else
import AppKit
import FlutterMacOS
#endif

/// Plays one HLS playlist with AVPlayer into a Flutter texture, and reports
/// what happens on its event channel. Main thread only, except
/// `copyPixelBuffer`, which Flutter calls on its raster thread.
final class HlsTexturePlayer: NSObject, FlutterTexture, FlutterStreamHandler {
    private static let maxReloadDelay: TimeInterval = 8
    private static let defaultHoldBack: TimeInterval = 6

    private let url: URL
    private let textures: FlutterTextureRegistry
    private let eventChannel: FlutterEventChannel
    private let player = AVPlayer()
    private let videoOutput = AVPlayerItemVideoOutput(pixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
    ])

    private(set) var textureId: Int64 = 0

    private var eventSink: FlutterEventSink?
    private var queuedEvents: [[String: Any?]] = []

    private var item: AVPlayerItem?
    /// The access-log totals of the items replaced by reloads.
    private var replacedItemTotals = HlsAccessLogTotals()
    /// The observations of the current item, replaced on every reload.
    private var itemObservations: [NSKeyValueObservation] = []
    /// The notifications of the current item, replaced on every reload.
    private var itemNotificationTokens: [NSObjectProtocol] = []
    private var playerObservation: NSKeyValueObservation?
    private var playerStatusObservation: NSKeyValueObservation?
    private var notificationTokens: [NSObjectProtocol] = []
    private var frameTicker: HlsFrameTicker?

    private let bufferLock = NSLock()
    private var latestBuffer: CVPixelBuffer?

    private var lifecycle = HlsLifecycle.created
    private var userPaused = false
    /// Whether an audio interruption, such as a phone call, is in progress.
    private var interrupted = false
    private var hasPlayed = false
    private var seeking = false
    private var sentFirstFrame = false
    /// The item that failed while its reload is pending or loading, until a
    /// newer item plays.
    private var recoveringFrom: AVPlayerItem?
    private var reportedState: String?
    private var reloadCount = 0
    private var reloadWork: DispatchWorkItem?
    private var lastVideoSize: CGSize = .zero
    #if os(iOS)
    private lazy var pictureInPicture = HlsPictureInPicture(player: player)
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
        guard lifecycle == .created else { return }
        lifecycle = .started
        reportedState = "loading"
        send(["event": "state", "state": "loading"])
        HlsAudioSession.shared.acquire { [weak self] failure in self?.sendWarning(failure) }
        observePlayer()
        observeApp()
        startDisplayLink()
        load()
        if !userPaused { player.play() }
    }

    func pause() {
        userPaused = true
        player.pause()
        // A player recovering from an error is paused already, so no status
        // change reports the pause.
        reportState()
    }

    /// Resumes at the live edge. Before the start it only undoes a pause, so
    /// the start plays; once the stream ended or failed it does nothing more.
    func resume() {
        userPaused = false
        guard lifecycle.isPlaying else { return }
        seekToLiveEdge()
        player.play()
    }

    func setMuted(_ muted: Bool) {
        player.isMuted = muted
    }

    #if os(iOS)
    /// Lets the video move to a picture-in-picture window when the app goes
    /// to the background, or stops that. Throws when the device has no
    /// picture in picture, or the window could not be set up.
    func setPictureInPictureEnabled(_ enabled: Bool) throws {
        guard lifecycle != .released else { return }
        try pictureInPicture.setEnabled(enabled)
    }

    /// Whether the picture-in-picture window can start now.
    var isPictureInPicturePossible: Bool { pictureInPicture.isPossible }

    /// Sets where the app shows the video, so the picture-in-picture window
    /// shrinks back into it when it closes. `frame` is in the key window's
    /// points; `fill` is whether the video covers it rather than fits in it.
    func setPictureInPictureFrame(_ frame: CGRect, fill: Bool) {
        pictureInPicture.setRestoreFrame(frame, fill: fill)
    }
    #endif

    /// Whether the picture-in-picture window is open.
    private var isPictureInPictureActive: Bool {
        #if os(iOS)
        return pictureInPicture.isActive
        #else
        return false
        #endif
    }

    func metrics() -> [String: Any?] {
        guard let item else { return [:] }
        let totals = replacedItemTotals + HlsAccessLogTotals(of: item)
        let current = item.currentTime()
        let size = item.presentationSize
        var result: [String: Any?] = [
            "width": Int(size.width),
            "height": Int(size.height),
            "droppedFrames": totals.droppedFrames,
            "bufferLengthMs": milliseconds(bufferedAhead(of: current, in: item)),
            "playedBits": Int(totals.playedBits),
            "playedDurationMs": Int(totals.playedSeconds * 1000),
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
        guard lifecycle != .released else { return }
        let wasStarted = lifecycle.hasStarted
        lifecycle = .released
        reloadWork?.cancel()
        frameTicker?.stop()
        frameTicker = nil
        stopObservingItem()
        playerObservation?.invalidate()
        playerObservation = nil
        playerStatusObservation?.invalidate()
        playerStatusObservation = nil
        notificationTokens.forEach(Self.observedCenter.removeObserver)
        notificationTokens.removeAll()
        #if os(iOS)
        try? pictureInPicture.setEnabled(false)
        #endif
        player.pause()
        player.replaceCurrentItem(with: nil)
        textures.unregisterTexture(textureId)
        eventChannel.setStreamHandler(nil)
        eventSink = nil
        if wasStarted { HlsAudioSession.shared.release() }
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
    }

    private func observe(_ item: AVPlayerItem) {
        itemObservations.append(item.observe(\.status) { [weak self] item, _ in
            DispatchQueue.main.async { self?.didChangeStatus(of: item) }
        })
        itemObservations.append(item.observe(\.presentationSize) { [weak self] item, _ in
            DispatchQueue.main.async { self?.didChangeSize(of: item) }
        })
        let center = NotificationCenter.default
        itemNotificationTokens.append(center.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main
        ) { [weak self] _ in
            guard let self, self.lifecycle == .started else { return }
            self.lifecycle = .ended
            self.reportState()
        })
        itemNotificationTokens.append(center.addObserver(
            forName: .AVPlayerItemFailedToPlayToEndTime, object: item, queue: .main
        ) { [weak self] notification in
            guard let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error
            else { return }
            self?.handle(error)
        })
        itemNotificationTokens.append(center.addObserver(
            forName: .AVPlayerItemNewErrorLogEntry, object: item, queue: .main
        ) { [weak self] _ in
            guard let self, item === self.item, let entry = self.latestLoggedError(of: item) else { return }
            switch hlsLoggedErrorAction(
                isTerminal: entry.isTerminal,
                notFound: entry.notFound,
                itemLoaded: item.status != .unknown,
                hasPlayed: self.hasPlayed
            ) {
            case .fail:
                self.fail(code: entry.name, message: entry.comment)
            case .reload:
                self.recoverFromError(entry.name)
            case .report:
                self.reportRecoverable(entry.name)
            }
        })
    }

    private func stopObservingItem() {
        itemObservations.forEach { $0.invalidate() }
        itemObservations.removeAll()
        itemNotificationTokens.forEach(NotificationCenter.default.removeObserver)
        itemNotificationTokens.removeAll()
    }

    private func didChangeStatus(of item: AVPlayerItem) {
        guard item === self.item, lifecycle.isPlaying else { return }
        switch item.status {
        case .readyToPlay:
            reloadWork?.cancel()
            recoveringFrom = nil
            reloadCount = 0
            // AVPlayer can start an event playlist at its first segment, far
            // behind the live edge. Later, the call catches up.
            if !hasPlayed { seekToLiveEdgeIfBehind() }
        case .failed:
            if let error = item.error {
                handle(error)
            } else {
                recoverFromError("IO_UNSPECIFIED")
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
    /// any other, also when the item still reports itself ready.
    private func handle(_ error: Error) {
        guard lifecycle.isPlaying else { return }
        let entry = HlsErrorCodes.entry(for: error)
        if entry == nil {
            // Only the codes: the error's user info can hold the playlist URL.
            NSLog("[stream_video_hls] unmapped playback error \(HlsErrorCodes.describe(error))")
        }
        let code = entry?.name ?? "IO_UNSPECIFIED"
        // Once the stream played, a 404 is retried: a CDN can answer one for
        // a playlist refresh or a segment it does not have yet.
        let retried = hasPlayed && HlsErrorCodes.isNotFound(error)
        if entry?.isTerminal == true, !retried {
            fail(code: code, message: error.localizedDescription)
            return
        }
        recoverFromError(code)
    }

    /// Reports the error [code] and loads the stream again after the backoff,
    /// once per item: a logged error and the item's failure can both report
    /// the same one.
    private func recoverFromError(_ code: String) {
        guard recoveringFrom !== item else { return }
        reportRecoverable(code)
        recover(after: backoffDelay)
    }

    /// Loads the stream again after [delay], reporting the wait as buffering
    /// rather than as the pause the failed item leaves the player in.
    private func recover(after delay: TimeInterval) {
        guard lifecycle.isPlaying else { return }
        scheduleReload(after: delay)
        recoveringFrom = item
        reportState()
    }

    private var backoffDelay: TimeInterval {
        min(pow(2, Double(reloadCount)), Self.maxReloadDelay)
    }

    /// Loads the stream again after [delay].
    private func scheduleReload(after delay: TimeInterval) {
        guard lifecycle.isPlaying else { return }
        reloadWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.reload() }
        reloadWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func reload() {
        guard lifecycle.isPlaying else { return }
        reloadCount += 1
        if let item { replacedItemTotals = replacedItemTotals + HlsAccessLogTotals(of: item) }
        stopObservingItem()
        // Replacing the item cancels a pending seek without completing it.
        seeking = false
        item?.remove(videoOutput)
        load()
        if !userPaused { player.play() }
    }

    private func latestLoggedError(
        of item: AVPlayerItem
    ) -> (name: String, isTerminal: Bool, notFound: Bool, comment: String?)? {
        guard let event = item.errorLog()?.events.last,
              let entry = HlsErrorCodes.entry(domain: event.errorDomain, code: event.errorStatusCode)
        else { return nil }
        let notFound = HlsErrorCodes.isNotFound(domain: event.errorDomain, code: event.errorStatusCode)
        return (entry.name, entry.isTerminal, notFound, event.errorComment)
    }

    private func fail(code: String, message: String?) {
        guard lifecycle.isPlaying else { return }
        lifecycle = .failed
        reloadWork?.cancel()
        player.pause()
        send([
            "event": "failed",
            "code": code,
            "message": message,
        ])
    }

    private func reportRecoverable(_ code: String) {
        guard lifecycle.isPlaying else { return }
        send(["event": "recoverableError", "code": code])
    }

    // MARK: - State

    private func observePlayer() {
        playerObservation = player.observe(\.timeControlStatus) { [weak self] _, _ in
            DispatchQueue.main.async { self?.didChangeTimeControlStatus() }
        }
        playerStatusObservation = player.observe(\.status) { [weak self] _, _ in
            DispatchQueue.main.async { self?.didChangePlayerStatus() }
        }
    }

    /// A failed AVPlayer cannot play again, whatever item it gets.
    private func didChangePlayerStatus() {
        guard lifecycle.isPlaying, player.status == .failed else { return }
        let error = player.error
        fail(
            code: error.flatMap(HlsErrorCodes.entry(for:))?.name ?? HlsErrorCodes.unspecified,
            message: error?.localizedDescription
        )
    }

    private func didChangeTimeControlStatus() {
        guard lifecycle != .released else { return }
        // iOS does not always send the end of an interruption; playing again
        // means it is over.
        if player.timeControlStatus == .playing { interrupted = false }
        userPaused = hlsUserPaused(
            userPaused,
            timeControlStatus: player.timeControlStatus,
            itemReady: item?.status == .readyToPlay,
            pictureInPictureActive: isPictureInPictureActive,
            recovering: recoveringFrom != nil,
            interrupted: interrupted
        )
        reportState()
    }

    private func reportState() {
        let status = player.timeControlStatus
        if status == .playing {
            hasPlayed = true
            if item !== recoveringFrom { recoveringFrom = nil }
        }
        guard let state = hlsPlaybackState(
            lifecycle: lifecycle,
            timeControlStatus: status,
            itemReady: item?.status == .readyToPlay,
            hasPlayed: hasPlayed,
            seeking: seeking,
            recovering: recoveringFrom != nil,
            userPaused: userPaused
        ), state != reportedState else { return }
        reportedState = state
        send(["event": "state", "state": state])
    }

    // MARK: - Live edge

    /// The live position: the end of the seekable range minus the hold-back.
    private func liveEdge() -> CMTime? {
        // Only a playlist that is still live has an edge to chase.
        guard let item, item.duration.isIndefinite,
              let end = item.seekableTimeRanges.last?.timeRangeValue.end, end.isNumeric
        else { return nil }
        return end - CMTime(seconds: holdBack(of: item), preferredTimescale: 600)
    }

    private func holdBack(of item: AVPlayerItem) -> TimeInterval {
        let recommended = CMTimeGetSeconds(item.recommendedTimeOffsetFromLive)
        return recommended.isFinite && recommended > 0 ? recommended : Self.defaultHoldBack
    }

    /// Seeks to the live position; the rebuffer until the seek completes is
    /// reported as `seeking`.
    private func seekToLiveEdge() {
        guard let target = liveEdge() else { return }
        seeking = true
        player.seek(to: target) { [weak self] finished in
            // A newer seek interrupted it, and clears the flag itself.
            guard finished else { return }
            DispatchQueue.main.async {
                self?.seeking = false
                self?.reportState()
            }
        }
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
    /// paused it. On macOS, sleep pauses it, and waking resumes it.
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
            self?.interrupted = type == .began
            guard type == .ended, options?.contains(.shouldResume) == true else { return }
            self?.resumeAfterSystemPause()
        })
        #else
        // macOS pauses the player while the Mac sleeps, and nothing resumes it.
        notificationTokens.append(Self.observedCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.resumeAfterSystemPause() })
        #endif
    }

    /// Where the app notifications are posted: the workspace's center on
    /// macOS.
    private static var observedCenter: NotificationCenter {
        #if os(iOS)
        NotificationCenter.default
        #else
        NSWorkspace.shared.notificationCenter
        #endif
    }

    /// Plays again; the call catches up with the live edge once it plays.
    private func resumeAfterSystemPause() {
        guard lifecycle == .started, !userPaused else { return }
        if player.rate == 0 { player.play() }
    }

    // MARK: - Frames

    private func startDisplayLink() {
        let ticker = HlsFrameTicker { [weak self] in self?.copyNewFrame() }
        ticker.start()
        frameTicker = ticker
    }

    private func copyNewFrame() {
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

    /// Reports a problem that does not stop playback, for the Dart log.
    private func sendWarning(_ message: String) {
        send(["event": "warning", "message": message])
    }

    private func send(_ event: [String: Any?]) {
        guard lifecycle != .released else { return }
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

/// What an item's access log adds up to, for the cumulative metrics.
struct HlsAccessLogTotals: Equatable {
    var playedBits = 0.0
    var playedSeconds = 0.0
    var droppedFrames = 0

    init() {}

    /// Sums [samples]; a sample without a bitrate or watched time adds only
    /// its dropped frames.
    init(samples: [(bitrate: Double, watchedSeconds: Double, droppedFrames: Int)]) {
        for sample in samples {
            droppedFrames += max(0, sample.droppedFrames)
            guard sample.bitrate >= 0, sample.watchedSeconds > 0 else { continue }
            playedBits += sample.bitrate * sample.watchedSeconds
            playedSeconds += sample.watchedSeconds
        }
    }

    init(of item: AVPlayerItem) {
        self.init(samples: (item.accessLog()?.events ?? []).map {
            ($0.averageVideoBitrate, $0.durationWatched, $0.numberOfDroppedVideoFrames)
        })
    }

    static func + (lhs: HlsAccessLogTotals, rhs: HlsAccessLogTotals) -> HlsAccessLogTotals {
        var sum = lhs
        sum.playedBits += rhs.playedBits
        sum.playedSeconds += rhs.playedSeconds
        sum.droppedFrames += rhs.droppedFrames
        return sum
    }
}

/// Where a player is in its life.
enum HlsLifecycle {
    case created, started, ended, failed, released

    var hasStarted: Bool { self == .started || self == .ended || self == .failed }

    /// Whether the player still loads and plays: started, not ended, failed
    /// or released.
    var isPlaying: Bool { self == .started }
}

/// Whether the viewer paused the stream, once the player's time control
/// status changed. While the picture-in-picture window is open, a pause or a
/// play of a ready item comes from the window's buttons, so it is the
/// viewer's, unless the player is [recovering] from an error or an audio
/// interruption is in progress: then the system paused it.
func hlsUserPaused(
    _ userPaused: Bool,
    timeControlStatus: AVPlayer.TimeControlStatus,
    itemReady: Bool,
    pictureInPictureActive: Bool,
    recovering: Bool,
    interrupted: Bool
) -> Bool {
    guard pictureInPictureActive, itemReady, !recovering, !interrupted else { return userPaused }
    switch timeControlStatus {
    case .paused: return true
    case .playing: return false
    default: return userPaused
    }
}

/// The `HlsPlaybackState` name to report, or nil before the start and after
/// a failure or release. Waiting counts as `loading` before the first play
/// and as `seeking` right after a seek. A pause the viewer did not ask for
/// once the item is ready, such as by an interruption, is `paused`, unless
/// the player is [recovering] from an error: then it waits like a stall.
func hlsPlaybackState(
    lifecycle: HlsLifecycle,
    timeControlStatus: AVPlayer.TimeControlStatus,
    itemReady: Bool,
    hasPlayed: Bool,
    seeking: Bool,
    recovering: Bool,
    userPaused: Bool
) -> String? {
    switch lifecycle {
    case .created, .failed, .released: return nil
    case .ended: return "ended"
    case .started: break
    }
    switch timeControlStatus {
    case .playing:
        return "playing"
    case .waitingToPlayAtSpecifiedRate:
        return !hasPlayed ? "loading" : (seeking ? "seeking" : "buffering")
    default:
        if recovering, !userPaused { return hasPlayed ? "buffering" : "loading" }
        return hasPlayed || userPaused || itemReady ? "paused" : "loading"
    }
}

/// What a player does with an entry in its item's error log.
enum HlsLoggedErrorAction: Equatable {
    case fail, reload, report
}

/// What to do with a logged error. Once the item has loaded, AVPlayer
/// retries a failed refresh itself, so the error is only reported. Before
/// that, a terminal error fails playback, except a 404 once the stream has
/// played, which loads the item again.
func hlsLoggedErrorAction(
    isTerminal: Bool,
    notFound: Bool,
    itemLoaded: Bool,
    hasPlayed: Bool
) -> HlsLoggedErrorAction {
    guard isTerminal, !itemLoaded else { return .report }
    return hasPlayed && notFound ? .reload : .fail
}
