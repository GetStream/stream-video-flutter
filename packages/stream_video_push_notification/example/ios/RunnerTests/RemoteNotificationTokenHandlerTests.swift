import Flutter
import XCTest

@testable import stream_video_push_notification

/// Pins when the plugin registers with APNs, and how it keeps and reports the token APNs
/// issues, or its refusal.
///
/// Run with the example's other RunnerTests by `melos run test:native:ios`.
final class RemoteNotificationTokenHandlerTests: XCTestCase {

    private var suite: String!
    private var defaults: UserDefaults!
    private var sink: RingingEventSink!
    private var registrations = 0
    private var handler: RemoteNotificationTokenHandler!

    override func setUp() {
        super.setUp()
        suite = "RemoteNotificationTokenHandlerTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        sink = RingingEventSink()
        registrations = 0
        handler = RemoteNotificationTokenHandler(
            sink: sink,
            registerForRemoteNotifications: { [unowned self] in self.registrations += 1 })
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    /// The events the sink delivers to a Dart listener attached now.
    private func listen() -> () -> [[String: Any]] {
        var received: [[String: Any]] = []
        let eventHandler = EventCallbackHandler(sink: sink)
        sink.attach(eventHandler)
        _ = eventHandler.onListen(withArguments: nil) { event in
            if let event = event as? [String: Any] { received.append(event) }
        }
        return { received }
    }

    /// Lets the events `send` queued on the main queue run.
    private func drainMainQueue() {
        let drained = expectation(description: "main queue drained")
        DispatchQueue.main.async { drained.fulfill() }
        wait(for: [drained], timeout: 1)
    }

    private func bodies(_ events: [[String: Any]]) -> [[String: String]] {
        events.map { ($0["body"] as? [String: String]) ?? [:] }
    }

    // MARK: - Registering

    func testRegistersWhenInitDataAsksForTheAPNsToken() {
        handler.configure(with: ["ios": ["registerApnDeviceToken": true]])

        XCTAssertEqual(registrations, 1)
    }

    func testDoesNotRegisterOtherwise() {
        handler.configure(with: [:])
        handler.configure(with: ["ios": [:]])
        handler.configure(with: ["ios": ["registerApnDeviceToken": false]])
        handler.configure(with: ["ios": ["registerApnDeviceToken": "true"]])
        handler.configure(with: ["registerApnDeviceToken": true])

        XCTAssertEqual(registrations, 0)
    }

    // MARK: - The token

    func testHasNoTokenBeforeAPNsIssuesOne() {
        XCTAssertEqual(handler.token, "")
    }

    func testAnIssuedTokenIsKeptAsUppercaseHexAndSentToDart() {
        // Sent before Dart listens, as when APNs answers during launch: held until it does.
        handler.didRegister(deviceToken: Data([0x0a, 0xbc, 0xff]))
        drainMainQueue()
        let received = listen()

        XCTAssertEqual(handler.token, "0ABCFF")
        XCTAssertEqual(
            received().map { $0["event"] as? String },
            ["io.getstream.video.DID_UPDATE_PUSH_TOKEN"])
        XCTAssertEqual(bodies(received()), [["kind": "apns", "token": "0ABCFF"]])
    }

    func testTheSameTokenAgainIsNotSentAgain() {
        let received = listen()

        // Every plugin registration, one per Flutter engine, forwards the same callback.
        handler.didRegister(deviceToken: Data([0x01]))
        handler.didRegister(deviceToken: Data([0x01]))
        drainMainQueue()

        XCTAssertEqual(bodies(received()), [["kind": "apns", "token": "01"]])
    }

    func testATokenSentWhileEventsAreSilencedIsSentAgainByTheNextCallback() {
        let received = listen()

        sink.isSilenced = true
        handler.didRegister(deviceToken: Data([0x01]))
        sink.isSilenced = false
        handler.didRegister(deviceToken: Data([0x01]))
        drainMainQueue()

        XCTAssertEqual(bodies(received()), [["kind": "apns", "token": "01"]])
    }

    func testATokenOfAnEarlierProcessIsNotAnswered() {
        // As after a restore from a backup or another device: nothing iOS issued to this
        // process yet.
        handler.didRegister(deviceToken: Data([0x01]))
        let nextLaunch = RemoteNotificationTokenHandler(
            sink: sink, registerForRemoteNotifications: {})

        XCTAssertEqual(nextLaunch.token, "")
    }

    func testATokenIsKeptWhoeverRegistered() {
        // Registered by the app or another plugin, with `registerApnDeviceToken` off.
        handler.configure(with: [:])
        handler.didRegister(deviceToken: Data([0x01]))

        XCTAssertEqual(registrations, 0)
        XCTAssertEqual(handler.token, "01")
    }

    func testANewTokenReplacesTheLastOne() {
        let received = listen()

        handler.didRegister(deviceToken: Data([0x01]))
        handler.didRegister(deviceToken: Data([0x02]))
        drainMainQueue()

        XCTAssertEqual(handler.token, "02")
        XCTAssertEqual(bodies(received()).map { $0["token"] }, ["01", "02"])
    }

    func testAFailedRegistrationIsSentToDartOnceAndKeepsTheToken() {
        let received = listen()
        handler.didRegister(deviceToken: Data([0x01]))
        let error = NSError(
            domain: "APNs", code: 3000,
            userInfo: [NSLocalizedDescriptionKey: "no valid aps-environment entitlement"])

        // Every plugin registration forwards the same callback.
        handler.didFailToRegister(error: error)
        handler.didFailToRegister(error: error)
        drainMainQueue()

        XCTAssertEqual(handler.token, "01")
        XCTAssertEqual(
            bodies(received()),
            [
                ["kind": "apns", "token": "01"],
                ["kind": "apns", "error": "no valid aps-environment entitlement"],
            ])
    }

    func testAFailureAfterATokenIsSentAgainAfterTheNextFailure() {
        let received = listen()
        let error = NSError(domain: "APNs", code: 3000)

        handler.didFailToRegister(error: error)
        handler.didRegister(deviceToken: Data([0x01]))
        handler.didFailToRegister(error: error)
        drainMainQueue()

        XCTAssertEqual(bodies(received()).map { $0["error"] != nil }, [true, false, true])
    }

    func testATokenAfterAFailureIsSentAgain() {
        let received = listen()

        handler.didRegister(deviceToken: Data([0x01]))
        handler.didFailToRegister(error: NSError(domain: "APNs", code: 3000))
        handler.didRegister(deviceToken: Data([0x01]))
        drainMainQueue()

        XCTAssertEqual(bodies(received()).map { $0["token"] }, ["01", nil, "01"])
    }

    func testConfiguringAgainSendsWhatAPNsAnswersAgain() {
        // As after a hot restart: the new Dart has not heard what the last one did.
        let received = listen()
        let error = NSError(domain: "APNs", code: 3000)
        let configuration: [String: Any] = ["ios": ["registerApnDeviceToken": true]]

        handler.configure(with: configuration)
        handler.didFailToRegister(error: error)
        handler.configure(with: configuration)
        handler.didFailToRegister(error: error)
        handler.didRegister(deviceToken: Data([0x01]))
        handler.configure(with: configuration)
        handler.didRegister(deviceToken: Data([0x01]))
        drainMainQueue()

        XCTAssertEqual(
            bodies(received()).map { $0["token"] ?? "error" }, ["error", "error", "01", "01"])
    }

    func testConfiguringWithoutRegisteringSendsNothingAgain() {
        let received = listen()

        handler.didRegister(deviceToken: Data([0x01]))
        handler.configure(with: [:])
        handler.didRegister(deviceToken: Data([0x01]))
        drainMainQueue()

        XCTAssertEqual(bodies(received()).map { $0["token"] }, ["01"])
    }

    // MARK: - The plugin

    /// Runs `body` with the shared plugin handing its APNs token to this test's handler.
    private func withPlugin(_ body: (StreamVideoPushNotificationPlugin) -> Void) throws {
        let plugin = try XCTUnwrap(StreamVideoPushNotificationPlugin.sharedInstance)
        let shared = plugin.apnsTokens
        plugin.apnsTokens = handler
        defer { plugin.apnsTokens = shared }
        body(plugin)
    }

    func testGetPushTokenAnswersTheTokenOfEachKind() {
        StreamVideoPushNotificationPlugin.setDevicePushTokenVoIP(
            "voip-token", in: defaults, notifying: sink)
        handler.didRegister(deviceToken: Data([0xab]))

        func token(_ kind: String) -> String? {
            StreamVideoPushNotificationPlugin.pushToken(kind: kind, voipIn: defaults, apns: handler)
        }
        XCTAssertEqual(token("apns"), "AB")
        XCTAssertEqual(token("voip"), "voip-token")
        // Known to Dart, but iOS issues none.
        XCTAssertEqual(token("fcm"), "")
        XCTAssertNil(token("unknown"))
    }

    func testThePluginAnswersGetPushTokenForTheKindAsked() throws {
        handler.didRegister(deviceToken: Data([0xab]))

        try withPlugin { plugin in
            var apns: Any?
            plugin.handle(
                FlutterMethodCall(methodName: "getPushToken", arguments: ["kind": "apns"])
            ) { apns = $0 }
            var fcm: Any?
            plugin.handle(
                FlutterMethodCall(methodName: "getPushToken", arguments: ["kind": "fcm"])
            ) { fcm = $0 }
            var unknown: Any?
            plugin.handle(
                FlutterMethodCall(methodName: "getPushToken", arguments: ["kind": "unknown"])
            ) { unknown = $0 }

            XCTAssertEqual(apns as? String, "AB")
            XCTAssertEqual(fcm as? String, "")
            XCTAssertEqual((unknown as? FlutterError)?.code, "INVALID_ARGUMENT")
        }

        var managerReply: Any?
        StreamVideoCallkitManager.shared.handle(.getPushToken(kind: "apns")) { managerReply = $0 }
        XCTAssertTrue((managerReply as? NSObject) === FlutterMethodNotImplemented)
    }

    func testThePluginForwardsTheAppDelegatesTokenAndFailure() throws {
        let received = listen()

        try withPlugin { plugin in
            plugin.application(
                UIApplication.shared, didRegisterForRemoteNotificationsWithDeviceToken: Data([0x0c]))
            plugin.application(
                UIApplication.shared,
                didFailToRegisterForRemoteNotificationsWithError: NSError(domain: "APNs", code: 1))
        }
        drainMainQueue()

        XCTAssertEqual(handler.token, "0C")
        XCTAssertEqual(bodies(received()).map { $0["error"] != nil }, [false, true])
    }

    func testInitDataFromDartRegistersWhenAskedTo() throws {
        // initData also sets up the shared manager's CallKit provider. As in the manager's own
        // tests, a provider installed here is invalidated, or CallKit resets it later, along with
        // whatever store a later test is using.
        let manager = StreamVideoCallkitManager.shared
        let savedProvider = manager.sharedProvider
        let savedConfiguration = savedProvider?.configuration
        let savedRecentsSuppressedFor = manager.recentsSuppressedFor
        let savedRingingConfiguration = manager.audio.ringingConfiguration
        // initData also persists the configuration for the next launch.
        let persistedKey = "io.getstream.callKit_configuration"
        let savedPersisted = UserDefaults.standard.object(forKey: persistedKey)
        defer {
            UserDefaults.standard.set(savedPersisted, forKey: persistedKey)
            if let installed = manager.sharedProvider, installed !== savedProvider {
                installed.setDelegate(nil, queue: nil)
                installed.invalidate()
            }
            if let savedProvider, let savedConfiguration {
                savedProvider.configuration = savedConfiguration
            }
            manager.sharedProvider = savedProvider
            manager.recentsSuppressedFor = savedRecentsSuppressedFor
            manager.audio.ringingConfiguration = savedRingingConfiguration
        }

        try withPlugin { plugin in
            var reply: Any? = "unanswered"
            plugin.handle(
                FlutterMethodCall(
                    methodName: "initData",
                    arguments: ["ios": ["registerApnDeviceToken": true]])
            ) { reply = $0 }

            XCTAssertNil(reply)
        }

        XCTAssertEqual(registrations, 1)
    }

    func testFlutterAppDelegateHandsTheTokenToThePlugin() throws {
        // The plugin registered as an application delegate, so Flutter's app delegate forwards
        // the callback iOS makes to it.
        let appDelegate = try XCTUnwrap(UIApplication.shared.delegate as? FlutterAppDelegate)

        try withPlugin { _ in
            appDelegate.application(
                UIApplication.shared, didRegisterForRemoteNotificationsWithDeviceToken: Data([0x0d]))
        }

        XCTAssertEqual(handler.token, "0D")
    }
}
