import Foundation
#if os(iOS)
import QuartzCore
#endif

/// Calls `onTick` on the main thread at the display rate until stopped or
/// released: from a display link on iOS, and from a timer at 60 Hz on macOS.
final class HlsFrameTicker {
    private let onTick: () -> Void
    #if os(iOS)
    private var displayLink: CADisplayLink?
    #else
    private var timer: Timer?
    #endif

    init(onTick: @escaping () -> Void) {
        self.onTick = onTick
    }

    deinit {
        stop()
    }

    func start() {
        stop()
        #if os(iOS)
        let link = CADisplayLink(target: WeakTarget(self), selector: #selector(WeakTarget.tick))
        link.add(to: .main, forMode: .common)
        displayLink = link
        #else
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.onTick()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        #endif
    }

    func stop() {
        #if os(iOS)
        displayLink?.invalidate()
        displayLink = nil
        #else
        timer?.invalidate()
        timer = nil
        #endif
    }

    #if os(iOS)
    /// Holds the ticker weakly, as a display link retains its target.
    private final class WeakTarget {
        private weak var ticker: HlsFrameTicker?

        init(_ ticker: HlsFrameTicker) {
            self.ticker = ticker
        }

        @objc func tick() {
            ticker?.onTick()
        }
    }
    #endif
}
