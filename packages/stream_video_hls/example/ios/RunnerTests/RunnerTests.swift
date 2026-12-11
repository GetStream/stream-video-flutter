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

  func testLeavesEveryCategoryWithInput() {
    for category in [AVAudioSession.Category.record, .multiRoute] {
      let fake = FakeAudioSession(category: category, mode: .default)
      let session = HlsAudioSession(session: fake)

      session.acquire()
      session.release()

      XCTAssertEqual(fake.categoryChanges, 0)
      XCTAssertEqual(fake.category, category)
    }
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

/// Mirrors what the Dart side of the channel reads, in
/// `method_channel_hls_player.dart` and `HlsPlaybackState`.
final class HlsChannelContractTests: XCTestCase {
  private static let dartStates: Set<String> = [
    "loading", "playing", "buffering", "seeking", "paused", "ended",
  ]
  private static let dartMetricKeys: Set<String> = [
    "width", "height", "droppedFrames", "bufferLengthMs", "playedBits", "playedDurationMs",
  ]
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
    var names: Set<String> = [HlsErrorCodes.malformedPlaylist]
    for codes in HlsErrorCodes.known.values {
      names.formUnion(codes.values.map(\.name))
    }
    XCTAssertEqual(names.subtracting(Self.dartReasonCodes), [])
    XCTAssertFalse(Self.dartReasonCodes.contains(HlsErrorCodes.unspecified))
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
    let keys = Set(player.metrics().keys)
    XCTAssertTrue(Self.dartMetricKeys.isSubset(of: keys), "\(keys)")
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
      hlsUserPaused(false, timeControlStatus: .paused, itemReady: true, pictureInPictureActive: true)
    )
    XCTAssertFalse(
      hlsUserPaused(true, timeControlStatus: .playing, itemReady: true, pictureInPictureActive: true)
    )
    XCTAssertTrue(
      hlsUserPaused(
        true,
        timeControlStatus: .waitingToPlayAtSpecifiedRate,
        itemReady: true,
        pictureInPictureActive: true
      )
    )
  }

  func testOtherPausesAreNotTheViewers() {
    XCTAssertFalse(
      hlsUserPaused(false, timeControlStatus: .paused, itemReady: true, pictureInPictureActive: false)
    )
    XCTAssertFalse(
      hlsUserPaused(false, timeControlStatus: .paused, itemReady: false, pictureInPictureActive: true)
    )
    XCTAssertTrue(
      hlsUserPaused(true, timeControlStatus: .playing, itemReady: true, pictureInPictureActive: false)
    )
  }
}

final class HlsPictureInPictureTests: XCTestCase {

  private func rootLayer() throws -> CALayer {
    let window = try XCTUnwrap(
      UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap(\.windows)
        .first(where: \.isKeyWindow),
      "The example app has no key window"
    )
    return try XCTUnwrap(window.rootViewController?.view.layer)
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
