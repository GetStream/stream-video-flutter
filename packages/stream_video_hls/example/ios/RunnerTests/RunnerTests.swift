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
    recovering: Bool = false,
    userPaused: Bool = false
  ) -> String? {
    hlsPlaybackState(
      lifecycle: lifecycle,
      timeControlStatus: timeControlStatus,
      itemReady: itemReady,
      hasPlayed: hasPlayed,
      seeking: seeking,
      recovering: recovering,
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

  func testAPauseWhileRecoveringFromAnErrorIsBufferingUnlessTheViewerPaused() {
    XCTAssertEqual(state(.paused, itemReady: true, hasPlayed: true, recovering: true), "buffering")
    XCTAssertEqual(state(.paused, recovering: true), "loading")
    XCTAssertEqual(
      state(.paused, hasPlayed: true, recovering: true, userPaused: true),
      "paused"
    )
    XCTAssertEqual(state(.playing, hasPlayed: true, recovering: true), "playing")
  }
}

final class HlsAccessLogTotalsTests: XCTestCase {

  func testSumsTheWatchedSamplesAndEveryDroppedFrame() {
    let totals = HlsAccessLogTotals(samples: [
      (bitrate: 1000, watchedSeconds: 2, droppedFrames: 3),
      (bitrate: -1, watchedSeconds: 4, droppedFrames: 1),
      (bitrate: 500, watchedSeconds: 0, droppedFrames: -1),
    ])

    XCTAssertEqual(totals.playedBits, 2000)
    XCTAssertEqual(totals.playedSeconds, 2)
    XCTAssertEqual(totals.droppedFrames, 4)
  }

  func testAddsTheTotalsOfReplacedItems() {
    let first = HlsAccessLogTotals(samples: [(bitrate: 1000, watchedSeconds: 2, droppedFrames: 1)])
    let second = HlsAccessLogTotals(samples: [(bitrate: 2000, watchedSeconds: 1, droppedFrames: 2)])

    let sum = HlsAccessLogTotals() + first + second

    XCTAssertEqual(sum.playedBits, 4000)
    XCTAssertEqual(sum.playedSeconds, 3)
    XCTAssertEqual(sum.droppedFrames, 3)
  }
}

final class HlsAudioSessionTests: XCTestCase {

  func testConfiguresForPlaybackOnceAndRestoresAfterTheLastRelease() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    XCTAssertNil(session.acquire())
    session.acquire()
    XCTAssertEqual(fake.categoryChanges, 1)
    XCTAssertEqual(fake.category, .playback)
    XCTAssertEqual(fake.mode, .moviePlayback)
    XCTAssertEqual(fake.active, true)

    session.release()
    XCTAssertEqual(fake.category, .playback)
    XCTAssertEqual(fake.active, true)

    session.release()
    XCTAssertEqual(fake.category, .ambient)
    XCTAssertEqual(fake.mode, .default)
    XCTAssertEqual(fake.active, false)
  }

  func testLeavesASessionThatRecords() {
    let fake = FakeAudioSession(category: .playAndRecord, mode: .voiceChat)
    let session = HlsAudioSession(session: fake)

    session.acquire()
    session.release()

    XCTAssertEqual(fake.categoryChanges, 0)
    XCTAssertEqual(fake.category, .playAndRecord)
    XCTAssertEqual(fake.mode, .voiceChat)
  }

  func testRestoresOnlyWhileTheSessionIsStillItsOwn() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    session.acquire()
    try? fake.setCategory(.playAndRecord, mode: .voiceChat, options: [])
    session.release()

    XCTAssertEqual(fake.category, .playAndRecord)
    XCTAssertEqual(fake.mode, .voiceChat)
    XCTAssertEqual(fake.active, true)
  }

  func testRestoresTheCategoryWhenDeactivatingFails() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    session.acquire()
    fake.failsToDeactivate = true
    session.release()

    XCTAssertEqual(fake.category, .ambient)
    XCTAssertEqual(fake.mode, .default)
  }

  func testAnExtraReleaseDoesNotUnderflow() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    session.release()
    session.acquire()

    XCTAssertEqual(fake.category, .playback)
  }

  func testReportsAFailedConfiguration() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    fake.failsToSetCategory = true
    let session = HlsAudioSession(session: fake)

    XCTAssertNotNil(session.acquire())
    session.release()

    XCTAssertEqual(fake.category, .ambient)
  }

  func testConfiguresAgainAfterAMediaServicesResetWhileAPlayerPlays() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    XCTAssertNil(session.mediaServicesWereReset())
    XCTAssertEqual(fake.category, .ambient)

    session.acquire()
    fake.category = .soloAmbient
    fake.mode = .default
    fake.active = false
    XCTAssertNil(session.mediaServicesWereReset())
    XCTAssertEqual(fake.category, .playback)
    XCTAssertEqual(fake.active, true)

    session.release()
    XCTAssertEqual(fake.category, .ambient)
  }
}

private final class FakeAudioSession: HlsAudioSessionControl {
  var category: AVAudioSession.Category
  var mode: AVAudioSession.Mode
  var categoryOptions: AVAudioSession.CategoryOptions = []
  var active = false
  var categoryChanges = 0
  var failsToSetCategory = false
  var failsToDeactivate = false

  init(category: AVAudioSession.Category, mode: AVAudioSession.Mode) {
    self.category = category
    self.mode = mode
  }

  func setCategory(
    _ category: AVAudioSession.Category,
    mode: AVAudioSession.Mode,
    options: AVAudioSession.CategoryOptions
  ) throws {
    if failsToSetCategory { throw NSError(domain: "test", code: 1) }
    categoryChanges += 1
    self.category = category
    self.mode = mode
    categoryOptions = options
  }

  func setActive(_ active: Bool, options: AVAudioSession.SetActiveOptions) throws {
    if !active && failsToDeactivate { throw NSError(domain: "test", code: 2) }
    self.active = active
  }
}
