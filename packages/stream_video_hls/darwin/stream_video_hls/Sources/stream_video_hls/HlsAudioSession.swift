import AVFoundation

#if os(iOS)
/// Configures the shared audio session for playback while any HLS player
/// plays, and puts back the configuration it found once the last one is
/// done. Main thread only.
///
/// A session the app configured for recording, such as for a WebRTC call,
/// is left as it is, so its microphone keeps working.
final class HlsAudioSession {
    static let shared = HlsAudioSession()

    private var users = 0
    private var previous: (category: AVAudioSession.Category, mode: AVAudioSession.Mode,
                           options: AVAudioSession.CategoryOptions)?

    private init() {}

    /// Called when a player starts.
    func acquire() {
        users += 1
        guard users == 1 else { return }
        let session = AVAudioSession.sharedInstance()
        if session.category != .playAndRecord {
            previous = (session.category, session.mode, session.categoryOptions)
            do {
                try session.setCategory(.playback, mode: .moviePlayback, options: [])
            } catch {
                previous = nil
                NSLog("[stream_video_hls] configuring the audio session failed: \(error)")
            }
        }
        do {
            try session.setActive(true)
        } catch {
            NSLog("[stream_video_hls] activating the audio session failed: \(error)")
        }
    }

    /// Called when a started player is released.
    func release() {
        guard users > 0 else { return }
        users -= 1
        guard users == 0, let previous else { return }
        self.previous = nil
        let session = AVAudioSession.sharedInstance()
        // Another owner, such as a WebRTC call, configured it since.
        guard session.category == .playback, session.mode == .moviePlayback else { return }
        do {
            try session.setActive(false, options: .notifyOthersOnDeactivation)
            try session.setCategory(previous.category, mode: previous.mode, options: previous.options)
        } catch {
            NSLog("[stream_video_hls] restoring the audio session failed: \(error)")
        }
    }
}
#else
/// macOS has no audio session to configure.
final class HlsAudioSession {
    static let shared = HlsAudioSession()

    private init() {}

    func acquire() {}
    func release() {}
}
#endif
