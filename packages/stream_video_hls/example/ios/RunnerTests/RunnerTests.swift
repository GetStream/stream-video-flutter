import AVFoundation
import Flutter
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

  func testTellsA404FromOtherClientErrors() {
    let wrapped = NSError(
      domain: "Unknown",
      code: 1,
      userInfo: [NSUnderlyingErrorKey: NSError(domain: NSOSStatusErrorDomain, code: -12938)]
    )
    XCTAssertTrue(HlsErrorCodes.isNotFound(wrapped))
    XCTAssertTrue(HlsErrorCodes.isNotFound(NSError(domain: NSURLErrorDomain, code: -1100)))
    XCTAssertFalse(HlsErrorCodes.isNotFound(NSError(domain: NSURLErrorDomain, code: -1102)))
    XCTAssertTrue(HlsErrorCodes.isNotFound(domain: "CoreMediaErrorDomain", code: -12938))
  }

  func testReloadsOnALogged404OnceTheStreamPlayed() {
    XCTAssertEqual(
      hlsLoggedErrorAction(isTerminal: true, notFound: true, itemLoaded: false, hasPlayed: true),
      .reload
    )
    XCTAssertEqual(
      hlsLoggedErrorAction(isTerminal: true, notFound: true, itemLoaded: false, hasPlayed: false),
      .fail
    )
    XCTAssertEqual(
      hlsLoggedErrorAction(isTerminal: true, notFound: false, itemLoaded: false, hasPlayed: true),
      .fail
    )
    XCTAssertEqual(
      hlsLoggedErrorAction(isTerminal: true, notFound: true, itemLoaded: true, hasPlayed: true),
      .report
    )
    XCTAssertEqual(
      hlsLoggedErrorAction(isTerminal: false, notFound: false, itemLoaded: false, hasPlayed: false),
      .report
    )
  }

  func testDescribesAnErrorWithoutItsUserInfo() {
    let error = NSError(
      domain: "Outer",
      code: 1,
      userInfo: [
        NSURLErrorFailingURLStringErrorKey: "https://example.com/live.m3u8?sig=secret",
        NSUnderlyingErrorKey: NSError(domain: "Inner", code: 2),
      ]
    )

    XCTAssertEqual(HlsErrorCodes.describe(error), "Outer 1 <- Inner 2")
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

    session.acquire()
    session.acquire()
    session.waitForQueuedCalls()
    XCTAssertEqual(fake.categoryChanges, 1)
    XCTAssertEqual(fake.category, .playback)
    XCTAssertEqual(fake.mode, .moviePlayback)
    XCTAssertEqual(fake.active, true)

    session.release()
    session.waitForQueuedCalls()
    XCTAssertEqual(fake.category, .playback)
    XCTAssertEqual(fake.active, true)

    session.release()
    session.waitForQueuedCalls()
    XCTAssertEqual(fake.category, .ambient)
    XCTAssertEqual(fake.mode, .default)
    XCTAssertEqual(fake.active, false)
  }

  func testLeavesASessionThatRecords() {
    let fake = FakeAudioSession(category: .playAndRecord, mode: .voiceChat)
    let session = HlsAudioSession(session: fake)

    session.acquire()
    session.release()
    session.waitForQueuedCalls()

    XCTAssertEqual(fake.categoryChanges, 0)
    XCTAssertEqual(fake.category, .playAndRecord)
    XCTAssertEqual(fake.mode, .voiceChat)
  }

  func testLeavesEveryCategoryWithInput() {
    for category in [AVAudioSession.Category.record, .multiRoute] {
      let fake = FakeAudioSession(category: category, mode: .default)
      let session = HlsAudioSession(session: fake)

      session.acquire()
      session.release()
      session.waitForQueuedCalls()

      XCTAssertEqual(fake.categoryChanges, 0)
      XCTAssertEqual(fake.category, category)
    }
  }

  func testRestoresOnlyWhileTheSessionIsStillItsOwn() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    session.acquire()
    session.waitForQueuedCalls()
    try? fake.setCategory(.playAndRecord, mode: .voiceChat, options: [])
    session.release()
    session.waitForQueuedCalls()

    XCTAssertEqual(fake.category, .playAndRecord)
    XCTAssertEqual(fake.mode, .voiceChat)
    XCTAssertEqual(fake.active, true)
  }

  func testKeepsWhatAnotherOwnerSetWhileDeactivating() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    session.acquire()
    session.waitForQueuedCalls()
    fake.onDeactivate = {
      try? fake.setCategory(.playAndRecord, mode: .voiceChat, options: [])
    }
    session.release()
    session.waitForQueuedCalls()

    XCTAssertEqual(fake.category, .playAndRecord)
    XCTAssertEqual(fake.mode, .voiceChat)
  }

  func testRestoresTheCategoryWhenDeactivatingFails() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    session.acquire()
    session.waitForQueuedCalls()
    fake.failsToDeactivate = true
    session.release()
    session.waitForQueuedCalls()

    XCTAssertEqual(fake.category, .ambient)
    XCTAssertEqual(fake.mode, .default)
  }

  func testAnExtraReleaseDoesNotUnderflow() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    let session = HlsAudioSession(session: fake)

    session.release()
    session.acquire()
    session.waitForQueuedCalls()

    XCTAssertEqual(fake.category, .playback)
  }

  func testReportsAFailedConfigurationOnTheMainThread() {
    let fake = FakeAudioSession(category: .ambient, mode: .default)
    fake.failsToSetCategory = true
    let session = HlsAudioSession(session: fake)
    let reported = expectation(description: "failure reported")

    session.acquire { _ in
      XCTAssertTrue(Thread.isMainThread)
      reported.fulfill()
    }
    wait(for: [reported], timeout: 2)
    session.release()
    session.waitForQueuedCalls()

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
  var onDeactivate: (() -> Void)?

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
    if !active { onDeactivate?() }
  }
}

/// Checks the channel against `test/fixtures/hls_channel_contract.json`,
/// which the Dart player is tested against too.
final class HlsChannelContractTests: XCTestCase {
  /// The simulator reads the package's sources from the host.
  private static let contract: [String: Any] = {
    let url = URL(fileURLWithPath: #filePath)
      .deletingLastPathComponent()
      .appendingPathComponent("../../../test/fixtures/hls_channel_contract.json")
      .standardized
    let data = try! Data(contentsOf: url)
    return try! JSONSerialization.jsonObject(with: data) as! [String: Any]
  }()
  private static let dartStates = Set(contract["states"] as! [String])
  private static let dartMetricKeys: Set<String> = {
    let methods = contract["methods"] as! [String: [String: [String]]]
    return Set(methods["metrics"]!["result"]!)
  }()
  private static let events = contract["events"] as! [String: [String]]
  /// The codes `hlsErrorReasonOf` maps to a reason other than `other`.
  private static let dartReasonCodes: Set<String> = [
    "TIMEOUT", "IO_UNSPECIFIED", "IO_NETWORK_CONNECTION_FAILED",
    "IO_NETWORK_CONNECTION_TIMEOUT", "IO_INVALID_HTTP_CONTENT_TYPE", "IO_BAD_HTTP_STATUS",
    "IO_FILE_NOT_FOUND", "IO_NO_PERMISSION", "IO_CLEARTEXT_NOT_PERMITTED",
    "IO_READ_POSITION_OUT_OF_RANGE", "PARSING_CONTAINER_MALFORMED",
    "PARSING_MANIFEST_MALFORMED", "PARSING_CONTAINER_UNSUPPORTED",
    "PARSING_MANIFEST_UNSUPPORTED", "DECODER_INIT_FAILED", "DECODER_QUERY_FAILED",
    "DECODING_FAILED", "DECODING_FORMAT_EXCEEDS_CAPABILITIES", "DECODING_FORMAT_UNSUPPORTED",
    "AUDIO_TRACK_INIT_FAILED", "AUDIO_TRACK_WRITE_FAILED",
  ]

  func testEveryReportedStateIsADartState() {
    let lifecycles: [HlsLifecycle] = [.created, .started, .ended, .failed, .released]
    let statuses: [AVPlayer.TimeControlStatus] = [.paused, .waitingToPlayAtSpecifiedRate, .playing]
    for lifecycle in lifecycles {
      for status in statuses {
        for flags in 0..<32 {
          let state = hlsPlaybackState(
            lifecycle: lifecycle,
            timeControlStatus: status,
            itemReady: flags & 1 != 0,
            hasPlayed: flags & 2 != 0,
            seeking: flags & 4 != 0,
            recovering: flags & 8 != 0,
            userPaused: flags & 16 != 0
          )
          if let state { XCTAssertTrue(Self.dartStates.contains(state), state) }
        }
      }
    }
  }

  func testEveryErrorCodeHasADartReason() {
    var names: Set<String> = []
    for codes in HlsErrorCodes.known.values {
      names.formUnion(codes.values.map(\.name))
    }
    XCTAssertEqual(names.subtracting(Self.dartReasonCodes), [])
    XCTAssertFalse(Self.dartReasonCodes.contains(HlsErrorCodes.unspecified))
  }

  func testUsesTheChannelNamesOfTheContract() {
    XCTAssertEqual(StreamVideoHlsPlugin.channelName, Self.contract["channel"] as? String)
    XCTAssertEqual(
      "\(StreamVideoHlsPlugin.channelName)/events/",
      Self.contract["eventChannelPrefix"] as? String
    )
  }

  func testReportsLoadingFirstAndTheMetricsDartReads() {
    let player = HlsTexturePlayer(
      url: URL(string: "https://example.invalid/live.m3u8")!,
      textures: FakeTextureRegistry(),
      eventChannel: FlutterEventChannel(name: "test", binaryMessenger: FakeBinaryMessenger())
    )
    defer { player.release() }
    XCTAssertTrue(player.metrics().isEmpty)

    player.start()
    var events: [[String: Any?]] = []
    _ = player.onListen(withArguments: nil) { event in
      if let event = event as? [String: Any?] { events.append(event) }
    }

    XCTAssertEqual(events.first?["event"] as? String, "state")
    XCTAssertEqual(events.first?["state"] as? String, "loading")
    for event in events {
      let name = event["event"] as? String ?? ""
      XCTAssertNotNil(Self.events[name], name)
      XCTAssertEqual(Set(event.keys), Set(Self.events[name] ?? []).union(["event"]), name)
    }
    let keys = Set(player.metrics().keys)
    // The live edge offset and the program date time need a loaded item.
    let required = Self.dartMetricKeys.subtracting(["liveEdgeOffsetMs", "programDateTimeMs"])
    XCTAssertTrue(required.isSubset(of: keys), "\(keys)")
    XCTAssertTrue(keys.isSubset(of: Self.dartMetricKeys), "\(keys)")
  }
}

private final class FakeTextureRegistry: NSObject, FlutterTextureRegistry {
  func register(_ texture: FlutterTexture) -> Int64 { 1 }
  func textureFrameAvailable(_ textureId: Int64) {}
  func unregisterTexture(_ textureId: Int64) {}
}

private final class FakeBinaryMessenger: NSObject, FlutterBinaryMessenger {
  func send(onChannel channel: String, message: Data?) {}
  func send(
    onChannel channel: String,
    message: Data?,
    binaryReply callback: FlutterBinaryReply? = nil
  ) {}
  func setMessageHandlerOnChannel(
    _ channel: String,
    binaryMessageHandler handler: FlutterBinaryMessageHandler? = nil
  ) -> FlutterBinaryMessengerConnection { 0 }
  func cleanUpConnection(_ connection: FlutterBinaryMessengerConnection) {}
}

final class HlsUserPausedTests: XCTestCase {

  func testThePictureInPictureWindowsButtonsPauseAndPlayForTheViewer() {
    XCTAssertTrue(
      hlsUserPaused(
        false,
        timeControlStatus: .paused,
        itemReady: true,
        pictureInPictureActive: true,
        recovering: false,
        interrupted: false
      )
    )
    XCTAssertFalse(
      hlsUserPaused(
        true,
        timeControlStatus: .playing,
        itemReady: true,
        pictureInPictureActive: true,
        recovering: false,
        interrupted: false
      )
    )
    XCTAssertTrue(
      hlsUserPaused(
        true,
        timeControlStatus: .waitingToPlayAtSpecifiedRate,
        itemReady: true,
        pictureInPictureActive: true,
        recovering: false,
        interrupted: false
      )
    )
  }

  func testAPauseWhileRecoveringOrInterruptedIsNotTheViewers() {
    XCTAssertFalse(
      hlsUserPaused(
        false,
        timeControlStatus: .paused,
        itemReady: true,
        pictureInPictureActive: true,
        recovering: true,
        interrupted: false
      )
    )
    XCTAssertFalse(
      hlsUserPaused(
        false,
        timeControlStatus: .paused,
        itemReady: true,
        pictureInPictureActive: true,
        recovering: false,
        interrupted: true
      )
    )
  }

  func testOtherPausesAreNotTheViewers() {
    XCTAssertFalse(
      hlsUserPaused(
        false,
        timeControlStatus: .paused,
        itemReady: true,
        pictureInPictureActive: false,
        recovering: false,
        interrupted: false
      )
    )
    XCTAssertFalse(
      hlsUserPaused(
        false,
        timeControlStatus: .paused,
        itemReady: false,
        pictureInPictureActive: true,
        recovering: false,
        interrupted: false
      )
    )
    XCTAssertTrue(
      hlsUserPaused(
        true,
        timeControlStatus: .playing,
        itemReady: true,
        pictureInPictureActive: false,
        recovering: false,
        interrupted: false
      )
    )
  }
}

final class HlsPictureInPictureTests: XCTestCase {

  private func keyWindow() throws -> UIWindow {
    try XCTUnwrap(
      UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap(\.windows)
        .first(where: \.isKeyWindow),
      "The example app has no key window"
    )
  }

  private func rootLayer() throws -> CALayer {
    try XCTUnwrap(keyWindow().rootViewController?.view.layer)
  }

  /// Runs on every simulator, unlike the tests that need picture in picture.
  func testHostsThePlayerLayerInTheRootViewAtTheHiddenSize() throws {
    let player = AVPlayer()

    let layer = HlsPictureInPicture.hostLayer(for: player, in: try keyWindow())
    defer { layer.removeFromSuperlayer() }

    XCTAssertEqual(playerLayers(on: player, in: try rootLayer()), [layer])
    XCTAssertEqual(layer.frame, CGRect(x: 0, y: 0, width: 1, height: 1))
    XCTAssertEqual(layer.videoGravity, .resizeAspect)
  }

  private func playerLayers(on player: AVPlayer, in layer: CALayer) -> [AVPlayerLayer] {
    (layer.sublayers ?? []).compactMap { $0 as? AVPlayerLayer }.filter { $0.player === player }
  }

  func testIsNotPossibleWhileDisabled() throws {
    let pictureInPicture = HlsPictureInPicture(player: AVPlayer())
    XCTAssertFalse(pictureInPicture.isPossible)

    try pictureInPicture.setEnabled(false)
    XCTAssertFalse(pictureInPicture.isPossible)
  }

  func testRefusesToEnableWithoutPictureInPicture() throws {
    try XCTSkipIf(HlsPictureInPicture.isSupported, "Picture in picture is supported here")
    let root = try rootLayer()
    let player = AVPlayer()
    let pictureInPicture = HlsPictureInPicture(player: player)

    XCTAssertThrowsError(try pictureInPicture.setEnabled(true)) { error in
      guard case HlsPictureInPicture.SetupError.unsupported = error else {
        return XCTFail("\(error)")
      }
    }
    XCTAssertTrue(playerLayers(on: player, in: root).isEmpty)
    XCTAssertFalse(pictureInPicture.isPossible)
  }

  func testHostsAPlayerLayerInTheRootViewWhileEnabled() throws {
    try XCTSkipUnless(HlsPictureInPicture.isSupported, "No picture in picture here")
    let root = try rootLayer()
    let player = AVPlayer()
    let pictureInPicture = HlsPictureInPicture(player: player)

    try pictureInPicture.setEnabled(true)
    try pictureInPicture.setEnabled(true)
    let layers = playerLayers(on: player, in: root)
    XCTAssertEqual(layers.count, 1)
    XCTAssertEqual(layers.first?.frame, CGRect(x: 0, y: 0, width: 1, height: 1))

    try pictureInPicture.setEnabled(false)
    XCTAssertTrue(playerLayers(on: player, in: root).isEmpty)
  }
}
