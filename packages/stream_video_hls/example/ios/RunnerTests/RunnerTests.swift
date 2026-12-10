import AVFoundation
import XCTest

@testable import stream_video_hls

final class HlsErrorCodesTests: XCTestCase {

  func testNamesAKnownErrorAndWhetherItIsTerminal() {
    let notFound = HlsErrorCodes.entry(domain: NSURLErrorDomain, code: -1100)
    XCTAssertEqual(notFound?.name, "IO_BAD_HTTP_STATUS")
    XCTAssertEqual(notFound?.isTerminal, true)

    let serverError = HlsErrorCodes.entry(domain: "CoreMediaErrorDomain", code: -16846)
    XCTAssertEqual(serverError?.name, "IO_BAD_HTTP_STATUS")
    XCTAssertEqual(serverError?.isTerminal, false)
  }

  func testReadsAnOSStatusErrorAsACoreMediaError() {
    let entry = HlsErrorCodes.entry(domain: NSOSStatusErrorDomain, code: -12938)
    XCTAssertEqual(entry?.name, "IO_BAD_HTTP_STATUS")
    XCTAssertEqual(entry?.isTerminal, true)
  }

  func testFollowsTheUnderlyingErrors() {
    let underlying = NSError(domain: NSURLErrorDomain, code: -1009)
    let error = NSError(
      domain: "Unknown",
      code: 1,
      userInfo: [NSUnderlyingErrorKey: underlying]
    )

    let entry = HlsErrorCodes.entry(for: error)
    XCTAssertEqual(entry?.name, "IO_NETWORK_CONNECTION_FAILED")
    XCTAssertEqual(entry?.isTerminal, false)
  }

  func testKnowsNothingOfAnUnknownError() {
    XCTAssertNil(HlsErrorCodes.entry(domain: NSURLErrorDomain, code: 1))
    XCTAssertNil(HlsErrorCodes.entry(for: NSError(domain: "Unknown", code: 1)))
  }
}

final class HlsLifecycleTests: XCTestCase {

  func testOnlyAStartedPlayerStillPlays() {
    XCTAssertTrue(HlsLifecycle.started.isPlaying)
    for lifecycle in [HlsLifecycle.created, .ended, .failed, .released] {
      XCTAssertFalse(lifecycle.isPlaying, "\(lifecycle)")
    }
  }

  func testAPlayerThatEndedOrFailedHasStarted() {
    for lifecycle in [HlsLifecycle.started, .ended, .failed] {
      XCTAssertTrue(lifecycle.hasStarted, "\(lifecycle)")
    }
    XCTAssertFalse(HlsLifecycle.created.hasStarted)
    XCTAssertFalse(HlsLifecycle.released.hasStarted)
  }
}

final class HlsPlaybackStateTests: XCTestCase {

  private func state(
    _ timeControlStatus: AVPlayer.TimeControlStatus,
    lifecycle: HlsLifecycle = .started,
    itemReady: Bool = false,
    hasPlayed: Bool = false,
    seeking: Bool = false,
    userPaused: Bool = false
  ) -> String? {
    hlsPlaybackState(
      lifecycle: lifecycle,
      timeControlStatus: timeControlStatus,
      itemReady: itemReady,
      hasPlayed: hasPlayed,
      seeking: seeking,
      userPaused: userPaused
    )
  }

  func testReportsNothingBeforeTheStartAndAfterAFailureOrRelease() {
    for lifecycle in [HlsLifecycle.created, .failed, .released] {
      XCTAssertNil(state(.playing, lifecycle: lifecycle), "\(lifecycle)")
    }
    XCTAssertEqual(state(.paused, lifecycle: .ended), "ended")
  }

  func testWaitingIsLoadingBeforeTheFirstPlayThenSeekingOrBuffering() {
    XCTAssertEqual(state(.waitingToPlayAtSpecifiedRate), "loading")
    XCTAssertEqual(
      state(.waitingToPlayAtSpecifiedRate, hasPlayed: true, seeking: true),
      "seeking"
    )
    XCTAssertEqual(state(.waitingToPlayAtSpecifiedRate, hasPlayed: true), "buffering")
  }

  func testAPauseIsLoadingUntilTheItemIsReadyOrThePauseWasAskedFor() {
    XCTAssertEqual(state(.playing), "playing")
    XCTAssertEqual(state(.paused), "loading")
    XCTAssertEqual(state(.paused, itemReady: true), "paused")
    XCTAssertEqual(state(.paused, userPaused: true), "paused")
    XCTAssertEqual(state(.paused, hasPlayed: true), "paused")
  }
}
