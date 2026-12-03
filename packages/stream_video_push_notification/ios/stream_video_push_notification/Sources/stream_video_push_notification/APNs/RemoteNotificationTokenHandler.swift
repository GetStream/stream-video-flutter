import Foundation
import UIKit

/// The APNs device token of this device, which Stream sends missed-call pushes to when the app
/// turns on `registerApnDeviceToken`.
///
/// The plugin forwards the app delegate's remote notification callbacks here, whoever asked iOS
/// to register: the plugin, when `registerApnDeviceToken` is on, or the app or another plugin.
/// Flutter forwards them only when the app delegate is a `FlutterAppDelegate`.
///
/// The token is only the one iOS issued to this process: it is not stored, so a token restored
/// from a backup or another device, or one from before the app lost its push entitlement, is
/// never answered. iOS issues it again on every launch that registers. Every registration of the
/// plugin, one per Flutter engine, forwards the same callback, so a token is sent to Dart once,
/// until Dart configures the plugin again or APNs refuses a registration in between. It can be
/// read at any time with `getPushToken`. A registration APNs refuses is sent to Dart too, with
/// the error in place of the token, once until a token or a new configuration arrives.
final class RemoteNotificationTokenHandler {

    static let shared = RemoteNotificationTokenHandler(
        sink: StreamVideoCallkitManager.shared.eventSink,
        registerForRemoteNotifications: {
            UIApplication.shared.registerForRemoteNotifications()
        })

    /// The token kind in `getPushToken` and in the token event's body.
    static let kind = "apns"

    private let sink: RingingEventSink
    private let registerForRemoteNotifications: () -> Void

    /// The token iOS issued to this process, or empty when it has issued none. Only touched on
    /// the main thread, where iOS calls the app delegate.
    private(set) var token = ""

    /// The last token, or failure, sent to Dart since it last configured the plugin. An event
    /// dropped because Dart had silenced events does not count, so the next callback sends it
    /// again.
    private var sentToken: String?
    private var sentFailure: String?

    init(
        sink: RingingEventSink,
        registerForRemoteNotifications: @escaping () -> Void
    ) {
        self.sink = sink
        self.registerForRemoteNotifications = registerForRemoteNotifications
    }

    /// Registers with APNs when the push configuration Dart sends in `initData` sets
    /// `ios.registerApnDeviceToken`. An app that leaves it off gets no registration from the
    /// plugin.
    ///
    /// What iOS answers is sent again even when this process sent it before, since a Dart that
    /// configures the plugin again, as after a hot restart, has not heard it.
    func configure(with arguments: [String: Any]) {
        guard Self.registersToken(arguments) else { return }
        sentToken = nil
        sentFailure = nil
        registerForRemoteNotifications()
    }

    static func registersToken(_ arguments: [String: Any]) -> Bool {
        let ios = arguments["ios"] as? [String: Any]
        return ios?["registerApnDeviceToken"] as? Bool == true
    }

    /// Keeps `deviceToken`, as uppercase hex, and tells Dart, unless it was the
    /// last thing sent. Uppercase is how Firebase Messaging reports the token,
    /// so a device registered with Firebase's token keeps the same id.
    func didRegister(deviceToken: Data) {
        token = deviceToken.map { String(format: "%02X", $0) }.joined()
        sentFailure = nil
        guard token != sentToken else { return }

        let sent = sink.send(
            StreamVideoIncomingCallConstants.ACTION_DID_UPDATE_PUSH_TOKEN,
            ["kind": Self.kind, "token": token])
        if sent { sentToken = token }
    }

    /// Tells Dart why APNs refused to register, unless it was the last thing sent.
    /// A token iOS issued before is kept. The usual cause is an app without the
    /// `aps-environment` entitlement.
    func didFailToRegister(error: Error) {
        let reason = error.localizedDescription
        NSLog("[StreamCallKit] APNs registration failed: %@", reason)
        guard reason != sentFailure else { return }

        let sent = sink.send(
            StreamVideoIncomingCallConstants.ACTION_DID_UPDATE_PUSH_TOKEN,
            ["kind": Self.kind, "error": reason])
        if sent {
            sentFailure = reason
            sentToken = nil
        }
    }
}
