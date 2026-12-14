import Foundation
import PushKit
import UIKit

/// Receives VoIP pushes through PushKit and shows each as an incoming CallKit call.
///
/// Call `VoIPPushRegistryHandler.shared.registerForPushNotifications()` from the app delegate's
/// `application(_:didFinishLaunchingWithOptions:)`.
public class VoIPPushRegistryHandler: NSObject, PKPushRegistryDelegate {
    public static let shared = VoIPPushRegistryHandler()

    private var pushRegistry: PKPushRegistry?
    private var defaultConfiguration: StreamVideoPushConfiguration?

    private override init() {
        super.init()
    }

    @objc public func registerForPushNotifications() {
        pushRegistry = PKPushRegistry(queue: DispatchQueue.main)
        pushRegistry?.delegate = self
        pushRegistry?.desiredPushTypes = [.voIP]
    }

    func initData(data: [String: Any]) {
        defaultConfiguration = StreamVideoPushConfiguration(args: data)
    }

    /// The configuration to build the incoming call with.
    ///
    /// A VoIP push can arrive before Dart has had a chance to call `initData`, most notably on a
    /// cold start, so fall back to the copy persisted by the last run instead of silently using
    /// defaults and losing the configured ringtone and Recents behaviour.
    private func resolveConfiguration() -> StreamVideoPushConfiguration? {
        if let defaultConfiguration = defaultConfiguration {
            return defaultConfiguration
        }

        let persisted = StreamVideoPushConfiguration.loadPersisted()
        defaultConfiguration = persisted
        return persisted
    }

    // MARK: - PKPushRegistryDelegate
    @objc public func pushRegistry(
        _ registry: PKPushRegistry, didUpdate pushCredentials: PKPushCredentials,
        for type: PKPushType
    ) {
        let deviceToken = pushCredentials.token.map { String(format: "%02x", $0) }.joined()
        return StreamVideoPushNotificationPlugin.setDevicePushTokenVoIP(deviceToken: deviceToken)
    }

    @objc public func pushRegistry(
        _ registry: PKPushRegistry, didInvalidatePushTokenFor type: PKPushType
    ) {
        return StreamVideoPushNotificationPlugin.setDevicePushTokenVoIP(deviceToken: "")
    }

    @objc public func pushRegistry(
        _ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload,
        for type: PKPushType, completion: @escaping () -> Void
    ) {
        // Return if type is not voIP.
        guard type == .voIP else {
            return completion()
        }

        var streamDict = payload.dictionaryPayload["stream"] as? [String: Any]
        handleIncomingCall(
            streamDict: streamDict, state: UIApplication.shared.applicationState,
            completion: completion)
    }

    func handleIncomingCall(
        streamDict: [String: Any]?, state: UIApplication.State, completion: @escaping () -> Void
    ) {
        let data = Self.callData(
            fromVoIPPayload: streamDict,
            configuration: self.resolveConfiguration(),
            persistedIconName: UserDefaults.standard.string(forKey: "callKit_iconName"))

        // Hold PushKit's completion until CallKit has accepted or refused the call: iOS may
        // suspend a background-woken app as soon as it runs, before the incoming call has
        // reached Dart and its ring timeout has been scheduled.
        StreamVideoPushNotificationPlugin.showIncomingCall(data: data, completion: completion)
    }

    /// Builds the call to report to CallKit from the `stream` section of a VoIP push.
    ///
    /// `configuration` supplies the CallKit options; `persistedIconName` is the icon saved by the
    /// last `initData`, which wins over the configuration's.
    static func callData(
        fromVoIPPayload streamDict: [String: Any]?,
        configuration: StreamVideoPushConfiguration?,
        persistedIconName: String?,
        uuid: String = UUID().uuidString
    ) -> CallData {
        let defaultCallText = "Unknown Caller"

        let callCid = streamDict?["call_cid"] as? String ?? ""
        let ringId = streamDict?["ring_id"] as? String
        let createdByName = streamDict?["created_by_display_name"] as? String
        let callDisplayName = streamDict?["call_display_name"] as? String
        let createdById = streamDict?["created_by_id"] as? String
        let videoIncluded = streamDict?["video"] as? String
        let videoData = videoIncluded == "false" ? 0 : 1

        let data: CallData
        if let configuration = configuration {
            data = CallData.init(args: configuration.toJSON())
        } else {
            data = CallData.init(args: [String: Any]())
        }

        let nonEmptyString: (String?) -> String? = { str in
            return str?.isEmpty == false ? str : nil
        }

        data.uuid = uuid
        data.callerName =
            nonEmptyString(callDisplayName) ?? nonEmptyString(createdByName) ?? defaultCallText
        data.handle = createdById ?? defaultCallText

        data.type = videoData
        var extra: [String: Any] = ["callCid": callCid]
        // Reported back to Dart with the call's events, which send it on the accept or decline.
        if let ringId = nonEmptyString(ringId) {
            extra["ringId"] = ringId
        }
        data.extra = extra as NSDictionary
        data.iconName = persistedIconName ?? configuration?.iconName ?? data.iconName

        return data
    }

}

@available(*, deprecated, renamed: "VoIPPushRegistryHandler")
public typealias StreamVideoPKDelegateManager = VoIPPushRegistryHandler
