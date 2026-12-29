import FlutterMacOS
import XCTest

@testable import stream_video_hls

final class HlsFrameTickerTests: XCTestCase {

  func testTicksOnTheMainThreadUntilStopped() {
    var ticks = 0
    let ticked = expectation(description: "ticked")
    ticked.assertForOverFulfill = false
    let ticker = HlsFrameTicker {
      XCTAssertTrue(Thread.isMainThread)
      ticks += 1
      if ticks == 3 { ticked.fulfill() }
    }

    ticker.start()
    wait(for: [ticked], timeout: 2)
    ticker.stop()
    let stoppedAt = ticks
    RunLoop.main.run(until: Date().addingTimeInterval(0.1))

    XCTAssertEqual(ticks, stoppedAt)
  }

  func testAReleasedTickerStops() {
    var ticks = 0
    var ticker: HlsFrameTicker? = HlsFrameTicker { ticks += 1 }
    ticker?.start()
    ticker = nil

    RunLoop.main.run(until: Date().addingTimeInterval(0.1))

    XCTAssertEqual(ticks, 0)
  }
}

final class StreamVideoHlsPluginTests: XCTestCase {

  private var registrar: FlutterPluginRegistrar!
  private var plugin: StreamVideoHlsPlugin!

  override func setUpWithError() throws {
    let flutterViewController = try XCTUnwrap(
      NSApp.windows.lazy.compactMap { $0.contentViewController as? FlutterViewController }.first,
      "The example app shows no Flutter view"
    )
    registrar = flutterViewController.registrar(forPlugin: "StreamVideoHlsPluginTests")
    plugin = StreamVideoHlsPlugin(registrar: registrar)
  }

  override func tearDown() {
    if let plugin, let registrar { plugin.detachFromEngine(for: registrar) }
    plugin = nil
    registrar = nil
  }

  private func call(_ method: String, _ arguments: [String: Any]? = nil) -> Any? {
    var answer: Any?
    plugin.handle(FlutterMethodCall(methodName: method, arguments: arguments)) { answer = $0 }
    return answer
  }

  func testHasNoPictureInPicture() throws {
    XCTAssertEqual(call("isPictureInPictureSupported") as? Bool, false)

    let created = try XCTUnwrap(
      call("create", ["url": "https://example.com/live.m3u8", "isolate": 1]) as? [String: Any]
    )
    let playerId = try XCTUnwrap(created["playerId"])
    XCTAssertNotNil(created["textureId"])

    let answer = call("setPictureInPictureEnabled", ["playerId": playerId, "enabled": true])
    XCTAssertTrue(answer as AnyObject === FlutterMethodNotImplemented as AnyObject)
  }

  func testAnswersAnUnknownPlayerWithAnError() {
    let answer = call("pause", ["playerId": 99]) as? FlutterError
    XCTAssertEqual(answer?.code, "unknown_player")
  }

  func testRefusesACreateWithoutAUrl() {
    let answer = call("create", [:]) as? FlutterError
    XCTAssertEqual(answer?.code, "bad_arguments")
  }
}
