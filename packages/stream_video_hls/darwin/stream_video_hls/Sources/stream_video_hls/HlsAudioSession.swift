import AVFoundation

#if os(iOS)
/// Configures the audio session for playback while an HLS player plays, and
/// puts back the configuration it found when it is done, while the session
/// still has the playback configuration it set.
final class HlsAudioSession {
    private var previous: (category: AVAudioSession.Category, mode: AVAudioSession.Mode,
                           options: AVAudioSession.CategoryOptions)?

    func activate() {
        guard previous == nil else { return }
        let session = AVAudioSession.sharedInstance()
        previous = (session.category, session.mode, session.categoryOptions)
        do {
            try session.setCategory(.playback, mode: .moviePlayback, options: [])
            try session.setActive(true)
        } catch {
            NSLog("[stream_video_hls] activating the audio session failed: \(error)")
        }
    }

    func release() {
        guard let previous else { return }
        self.previous = nil
        let session = AVAudioSession.sharedInstance()
        // Another owner, such as a WebRTC call, configured it since.
        guard session.category == .playback, session.mode == .moviePlayback else { return }
        do {
            try session.setCategory(previous.category, mode: previous.mode, options: previous.options)
        } catch {
            NSLog("[stream_video_hls] restoring the audio session failed: \(error)")
        }
    }
}
#else
/// macOS has no audio session to configure.
final class HlsAudioSession {
    func activate() {}
    func release() {}
}
#endif
