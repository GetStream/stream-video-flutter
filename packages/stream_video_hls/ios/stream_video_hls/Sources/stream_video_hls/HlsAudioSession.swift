import AVFoundation

#if os(iOS)
/// Configures the shared audio session for playback while any HLS player
/// plays, and puts back the configuration it found once the last one is
/// done.
///
/// A session the app configured for recording, such as for a WebRTC call,
/// keeps its category, so its microphone keeps working; it is only
/// activated.
///
/// The session calls run in order on a background queue: they can block for
/// hundreds of milliseconds.
final class HlsAudioSession {
    static let shared = HlsAudioSession(session: AVAudioSession.sharedInstance())

    /// The categories with input, which the player leaves as they are.
    private static let recordingCategories: Set<AVAudioSession.Category> = [
        .playAndRecord, .record, .multiRoute,
    ]

    private let session: HlsAudioSessionControl
    private let queue = DispatchQueue(label: "io.getstream.video.flutter.stream_video_hls.audio_session")
    // Only touched on `queue`.
    private var users = 0
    private var previous: (category: AVAudioSession.Category, mode: AVAudioSession.Mode,
                           options: AVAudioSession.CategoryOptions)?

    init(session: HlsAudioSessionControl) {
        self.session = session
    }

    /// Called when a player starts. Calls [onFailure] on the main thread
    /// with what failed while configuring the session, if anything; the
    /// player still plays.
    func acquire(onFailure: @escaping (String) -> Void = { _ in }) {
        queue.async { [self] in
            users += 1
            guard users == 1, let failure = configure() else { return }
            DispatchQueue.main.async { onFailure(failure) }
        }
    }

    /// Called when a started player is released.
    func release() {
        queue.async { [self] in
            guard users > 0 else { return }
            users -= 1
            guard users == 0, let previous else { return }
            self.previous = nil
            // Another owner, such as a WebRTC call, configured it since.
            guard isOwnConfiguration else { return }
            do {
                try session.setActive(false, options: .notifyOthersOnDeactivation)
            } catch {
                NSLog("[stream_video_hls] deactivating the audio session failed: \(error)")
            }
            // Checked again: deactivating can take a while.
            guard isOwnConfiguration else { return }
            do {
                try session.setCategory(previous.category, mode: previous.mode, options: previous.options)
            } catch {
                NSLog("[stream_video_hls] restoring the audio session failed: \(error)")
            }
        }
    }

    /// Waits for the session calls queued so far. For tests.
    func waitForQueuedCalls() {
        queue.sync {}
    }

    private var isOwnConfiguration: Bool {
        session.category == .playback && session.mode == .moviePlayback
    }

    private func configure() -> String? {
        var failure: String?
        if !Self.recordingCategories.contains(session.category) {
            previous = (session.category, session.mode, session.categoryOptions)
            do {
                try session.setCategory(.playback, mode: .moviePlayback, options: [])
            } catch {
                previous = nil
                failure = "configuring the audio session failed: \(error)"
            }
        }
        do {
            try session.setActive(true, options: [])
        } catch {
            failure = failure ?? "activating the audio session failed: \(error)"
        }
        if let failure { NSLog("[stream_video_hls] \(failure)") }
        return failure
    }
}

/// The parts of `AVAudioSession` that `HlsAudioSession` uses.
protocol HlsAudioSessionControl: AnyObject {
    var category: AVAudioSession.Category { get }
    var mode: AVAudioSession.Mode { get }
    var categoryOptions: AVAudioSession.CategoryOptions { get }
    func setCategory(
        _ category: AVAudioSession.Category,
        mode: AVAudioSession.Mode,
        options: AVAudioSession.CategoryOptions
    ) throws
    func setActive(_ active: Bool, options: AVAudioSession.SetActiveOptions) throws
}

extension AVAudioSession: HlsAudioSessionControl {}
#else
/// macOS has no audio session to configure.
final class HlsAudioSession {
    static let shared = HlsAudioSession()

    private init() {}

    func acquire(onFailure: @escaping (String) -> Void = { _ in }) {}
    func release() {}
}
#endif
