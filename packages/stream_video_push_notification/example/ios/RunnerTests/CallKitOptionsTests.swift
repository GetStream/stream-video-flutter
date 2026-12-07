import XCTest

@testable import stream_video_push_notification

/// Pins the one parser `CallData` and `StreamVideoPushConfiguration` share for their CallKit
/// options.
final class CallKitOptionsTests: XCTestCase {

    private let ios: [String: Any] = [
        "iconName": "CallIcon",
        "handleType": "number",
        "useComplexHandle": true,
        "supportsVideo": false,
        "maximumCallGroups": 3,
        "supportsDTMF": true,
        "supportsHolding": true,
        "includesCallsInRecents": false,
        "ringtonePath": "ring.caf",
    ]

    private func assertMatchesIOS(_ options: CallKitOptions, line: UInt = #line) {
        XCTAssertEqual(options.iconName, "CallIcon", line: line)
        XCTAssertEqual(options.handleType, "number", line: line)
        XCTAssertTrue(options.useComplexHandle, line: line)
        XCTAssertFalse(options.supportsVideo, line: line)
        XCTAssertEqual(options.maximumCallGroups, 3, line: line)
        XCTAssertTrue(options.supportsDTMF, line: line)
        XCTAssertTrue(options.supportsHolding, line: line)
        XCTAssertFalse(options.includesCallsInRecents, line: line)
        XCTAssertEqual(options.ringtonePath, "ring.caf", line: line)
    }

    func testReadsEveryOptionFromTheIOSSubMap() {
        let args: [String: Any?] = ["ios": ios]
        assertMatchesIOS(CallKitOptions(args: args))
    }

    func testReadsEveryOptionFromTheTopLevelWithoutASubMap() {
        let args: [String: Any?] = ios
        assertMatchesIOS(CallKitOptions(args: args))
    }

    func testTheSubMapWinsAndTopLevelKeysAreIgnoredWhenItIsThere() {
        var args: [String: Any?] = ["ios": ["iconName": "FromSubMap"]]
        args["ringtonePath"] = "top-level.caf"

        let options = CallKitOptions(args: args)

        XCTAssertEqual(options.iconName, "FromSubMap")
        XCTAssertEqual(options.ringtonePath, "")
    }

    func testTheDefaultIconIsCallKitLogo() {
        let options = CallKitOptions(args: [:])

        XCTAssertEqual(options.iconName, "CallKitLogo")
    }

    /// The defaults of Dart's `IOSPushConfiguration`, which a call reported before Dart sent its
    /// configuration, or from native code with only some keys, must not exceed.
    func testDefaultsOfferNoHoldNoKeypadAndOneCallGroupAsDartDoes() {
        let options = CallKitOptions(args: [:])

        XCTAssertEqual(options.maximumCallGroups, 1)
        XCTAssertFalse(options.supportsHolding)
        XCTAssertFalse(options.supportsDTMF)
        XCTAssertTrue(options.supportsVideo)
        XCTAssertTrue(options.includesCallsInRecents)
    }

    func testCallDataAndTheConfigurationReadTheSameOptions() {
        let args: [String: Any?] = ["ios": ios]
        let data = CallData(args: args)
        let configuration = StreamVideoPushConfiguration(args: args)

        XCTAssertEqual(
            NSDictionary(dictionary: data.toJSON()["ios"] as! [String: Any]),
            NSDictionary(dictionary: configuration.toJSON()["ios"] as! [String: Any]))
    }

    func testCallDataAndTheConfigurationDefaultToTheSameIcon() {
        let empty: [String: Any?] = [:]
        XCTAssertEqual(CallData(args: empty).iconName, "CallKitLogo")
        XCTAssertEqual(StreamVideoPushConfiguration(args: empty).iconName, "CallKitLogo")
    }

    func testTheIconIsTheImageOfItsName() {
        let logo = UIImage()
        let images = ["CallKitLogo": logo, "AppLogo": UIImage(), "IconMask": UIImage()]

        XCTAssertIdentical(CallKitOptions.iconImage(named: "CallKitLogo") { images[$0] }, logo)
        XCTAssertIdentical(
            CallKitOptions.iconImage(named: "IconMask") { images[$0] }, images["IconMask"]
        )
    }

    func testTheDefaultIconFallsBackToAppLogo() {
        let appLogo = UIImage()

        let image = CallKitOptions.iconImage(named: "CallKitLogo") { $0 == "AppLogo" ? appLogo : nil }

        XCTAssertIdentical(image, appLogo)
    }

    func testAnotherIconHasNoFallback() {
        let image = CallKitOptions.iconImage(named: "IconMask") { $0 == "AppLogo" ? UIImage() : nil }

        XCTAssertNil(image)
    }
}
