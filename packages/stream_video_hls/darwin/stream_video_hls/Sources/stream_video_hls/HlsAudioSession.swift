import AVFoundation

#if os(iOS)
/// Configures the shared audio session for playback while any HLS player
/// plays, and puts back the configuration it found once the last one is
/// done. Main thread only.
///
/// A session the app configured for recording, such as for a WebRTC call,
/// keeps its category, so its microphone keeps working; it is only
/// activated.
final class HlsAudioSession {
    static let shared = HlsAudioSession(session: AVAudioSession.sharedInstance())

    /// The categories with input, which the player leaves as they are.
    private static let recordingCategories: Set<AVAudioSession.Category> = [
        .playAndRecord, .record, .multiRoute,
    ]

    private let session: HlsAudioSessionControl
    private var users = 0
    private var previous: (category: AVAudioSession.Category, mode: AVAudioSession.Mode,
                           options: AVAudioSession.CategoryOptions)?

    init(session: HlsAudioSessionControl) {
        self.session = session
    }

    /// Called when a player starts. Returns what failed while configuring
    /// the session, if anything; the player still plays.
    @discardableResult
    func acquire() -> String? {
        users += 1
        guard users == 1 else { return nil }
        return configure(savingPrevious: true)
    }

    /// Called when a started player is released.
    func release() {
        guard users > 0 else { return }
        users -= 1
        guard users == 0, let previous else { return }
        self.previous = nil
        // Another owner, such as a WebRTC call, configured it since.
        guard session.category == .playback, session.mode == .moviePlayback else { return }
        do {
            try session.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            NSLog("[stream_video_hls] deactivating the audio session failed: \(error)")
        }
        do {
            try session.setCategory(previous.category, mode: previous.mode, options: previous.options)
        } catch {
            NSLog("[stream_video_hls] restoring the audio session failed: \(error)")
        }
    }

    /// Configures the session again while a player plays, after a reset of
    /// the media services put it back to its defaults. Returns what failed,
    /// if anything.
    @discardableResult
    func mediaServicesWereReset() -> String? {
        guard users > 0 else { return nil }
        return configure(savingPrevious: false)
    }

    private func configure(savingPrevious: Bool) -> String? {
        var failure: String?
        if !Self.recordingCategories.contains(session.category) {
            if savingPrevious {
                previous = (session.category, session.mode, session.categoryOptions)
            }
            do {
                try session.setCategory(.playback, mode: .moviePlayback, options: [])
            } catch {
                if savingPrevious { previous = nil }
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

    @discardableResult
    func acquire() -> String? { nil }
    func release() {}
}
#endif
