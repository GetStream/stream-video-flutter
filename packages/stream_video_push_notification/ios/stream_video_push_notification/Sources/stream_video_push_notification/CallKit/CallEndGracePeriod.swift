import Foundation
import UIKit

/// Starts and ends background tasks.
protocol BackgroundTasks {
    func begin(name: String, expiration: @escaping () -> Void) -> UIBackgroundTaskIdentifier
    func end(_ task: UIBackgroundTaskIdentifier)
}

final class ApplicationBackgroundTasks: BackgroundTasks {
    func begin(name: String, expiration: @escaping () -> Void) -> UIBackgroundTaskIdentifier {
        UIApplication.shared.beginBackgroundTask(withName: name, expirationHandler: expiration)
    }

    func end(_ task: UIBackgroundTaskIdentifier) {
        UIApplication.shared.endBackgroundTask(task)
    }
}

/// Keeps the app running for a while after CallKit ends a call.
///
/// The end of a call reaches Dart as an event, and Dart then tells the backend: it leaves the
/// call, or cancels the ring of a call the user started. Once CallKit has no call left, nothing
/// keeps an app in the background or behind the lock screen running, and iOS suspends it before
/// Dart gets to send anything. The callee then keeps ringing until the caller opens the app.
///
/// A background task covers that. Each end restarts the grace period in a task of its own, begun
/// before the previous one is ended, so the app is never without one in between. No task outlives
/// its grace period, however many calls end back to back: UIKit warns about a task older than
/// 30 s, and iOS can terminate an app in the background for keeping one. A task ends when its
/// grace period runs out, when a later end replaces it, or when iOS expires it.
final class CallEndGracePeriod {
    static let defaultDuration: TimeInterval = 10

    init(
        duration: TimeInterval = CallEndGracePeriod.defaultDuration,
        tasks: BackgroundTasks = ApplicationBackgroundTasks(),
        scheduler: Scheduler = MainQueueScheduler()
    ) {
        self.duration = duration
        self.tasks = tasks
        self.scheduler = scheduler
    }

    private let duration: TimeInterval
    private let tasks: BackgroundTasks
    private let scheduler: Scheduler

    private var task = UIBackgroundTaskIdentifier.invalid
    private var timer: ScheduledWork?

    var isRunning: Bool { task != .invalid }

    /// CallKit ended a call: Dart gets `duration` to act on it.
    func callEnded() {
        var begun = UIBackgroundTaskIdentifier.invalid
        begun = tasks.begin(name: "StreamCallKitCallEnded") { [weak self] in
            self?.expire(begun)
        }
        // Without a new task, because iOS has no background time left to give, the one already
        // running is all the app has: keep it, and let it run out or expire.
        guard begun != .invalid else { return }

        let previous = task
        task = begun
        if previous != .invalid {
            tasks.end(previous)
        }
        timer?.cancel()
        timer = scheduler.schedule(after: duration) { [weak self] in
            self?.finish()
        }
    }

    /// iOS expired `expired`. A task a later end replaced is already ended, and the expiry of one
    /// must not end the task that replaced it.
    private func expire(_ expired: UIBackgroundTaskIdentifier) {
        guard expired == task else { return }
        finish()
    }

    private func finish() {
        timer?.cancel()
        timer = nil
        guard task != .invalid else { return }
        tasks.end(task)
        task = .invalid
    }
}
