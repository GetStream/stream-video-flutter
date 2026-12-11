import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/protobuf/video/sfu/models/models.pb.dart'
    as sfu_models;
import 'package:stream_video/protobuf/video/sfu/signal_rpc/signal.pb.dart'
    as sfu;
import 'package:stream_video/src/errors/stream_video_exception_composer.dart';
import 'package:stream_video/src/sfu/sfu_client.dart';
import 'package:stream_video/src/webrtc/peer_connection.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;
import 'package:tart/tart.dart' show Context, TwirpError;

import '../../test_helpers.dart';
import '../call/fixtures/data.dart';

/// Minimal fake of [rtc.RTCPeerConnection] that captures the callbacks
/// [StreamPeerConnection] wires up in its constructor. We only override the
/// setters the wiring touches; everything else falls back to the [Fake] mixin
/// (which throws if accidentally invoked).
class _FakeRtcPeerConnection extends Fake implements rtc.RTCPeerConnection {
  void Function(rtc.MediaStream)? capturedOnAddStream;
  void Function(rtc.MediaStream)? capturedOnRemoveStream;
  void Function(rtc.MediaStream, rtc.MediaStreamTrack)? capturedOnAddTrack;
  void Function(rtc.RTCTrackEvent)? capturedOnTrack;
  void Function(rtc.MediaStream, rtc.MediaStreamTrack)? capturedOnRemoveTrack;
  void Function(rtc.RTCIceCandidate)? capturedOnIceCandidate;
  void Function(rtc.RTCIceConnectionState)? capturedOnIceConnectionState;
  void Function(rtc.RTCPeerConnectionState)? capturedOnConnectionState;
  void Function()? capturedOnRenegotiationNeeded;
  void Function(rtc.RTCIceGatheringState)? capturedOnIceGatheringState;

  @override
  set onAddStream(void Function(rtc.MediaStream)? cb) =>
      capturedOnAddStream = cb;

  @override
  set onRemoveStream(void Function(rtc.MediaStream)? cb) =>
      capturedOnRemoveStream = cb;

  @override
  set onAddTrack(void Function(rtc.MediaStream, rtc.MediaStreamTrack)? cb) =>
      capturedOnAddTrack = cb;

  @override
  set onTrack(void Function(rtc.RTCTrackEvent)? cb) => capturedOnTrack = cb;

  @override
  set onRemoveTrack(void Function(rtc.MediaStream, rtc.MediaStreamTrack)? cb) =>
      capturedOnRemoveTrack = cb;

  @override
  set onIceCandidate(void Function(rtc.RTCIceCandidate)? cb) =>
      capturedOnIceCandidate = cb;

  @override
  set onIceConnectionState(void Function(rtc.RTCIceConnectionState)? cb) =>
      capturedOnIceConnectionState = cb;

  @override
  set onConnectionState(void Function(rtc.RTCPeerConnectionState)? cb) =>
      capturedOnConnectionState = cb;

  @override
  set onRenegotiationNeeded(void Function()? cb) =>
      capturedOnRenegotiationNeeded = cb;

  @override
  set onIceGatheringState(void Function(rtc.RTCIceGatheringState)? cb) =>
      capturedOnIceGatheringState = cb;

  // _dropRtcCallbacks also nulls these — accept the assignment so dispose()
  // doesn't blow up on un-overridden setters. We don't capture them because
  // _initRtcCallbacks never wires them in the first place.
  @override
  set onSignalingState(void Function(rtc.RTCSignalingState)? _) {}

  @override
  set onDataChannel(void Function(rtc.RTCDataChannel)? _) {}

  int restartIceCallCount = 0;
  int disposeCallCount = 0;

  /// Thrown by [restartIce] when set.
  Exception? restartIceError;

  @override
  Future<void> restartIce() async {
    restartIceCallCount++;
    if (restartIceError case final error?) throw error;
  }

  @override
  Future<void> dispose() async {
    disposeCallCount++;
  }

  rtc.RTCIceConnectionState? stubbedIceConnectionState;

  @override
  rtc.RTCIceConnectionState? get iceConnectionState =>
      stubbedIceConnectionState;

  rtc.RTCPeerConnectionState? stubbedConnectionState;

  @override
  rtc.RTCPeerConnectionState? get connectionState => stubbedConnectionState;

  // --- Remote description / ICE candidate plumbing ------------------------

  rtc.RTCSessionDescription? _remoteDescription;

  /// Every candidate that reached [addCandidate] successfully, in order.
  final addedCandidates = <rtc.RTCIceCandidate>[];

  /// When non-null, [addCandidate] throws for this exact candidate. Used to
  /// simulate a partial flush failure.
  rtc.RTCIceCandidate? failOnCandidate;

  /// When non-null, [setRemoteDescription] blocks on this until completed —
  /// lets a test hold the operation "in flight" while another one is issued.
  Completer<void>? setRemoteDescriptionGate;

  /// When non-null, [getRemoteDescription] samples the current remote
  /// description immediately but only *delivers* it once this completes.
  ///
  /// This models the real platform-channel round trip: the native side answers
  /// with whatever it sees at call time, and that answer can reach Dart long
  /// after an interleaved `setRemoteDescription` has finished — so the caller
  /// resumes holding a stale `null`.
  Completer<void>? getRemoteDescriptionGate;

  @override
  Future<rtc.RTCSessionDescription?> getRemoteDescription() async {
    final sampled = _remoteDescription;
    if (getRemoteDescriptionGate != null) {
      await getRemoteDescriptionGate!.future;
    }
    return sampled;
  }

  @override
  Future<void> setRemoteDescription(
    rtc.RTCSessionDescription description,
  ) async {
    if (setRemoteDescriptionGate != null) {
      await setRemoteDescriptionGate!.future;
    }
    _remoteDescription = description;
  }

  @override
  Future<void> addCandidate(rtc.RTCIceCandidate candidate) async {
    if (failOnCandidate != null && identical(candidate, failOnCandidate)) {
      throw Exception('addCandidate failed for $candidate');
    }
    addedCandidates.add(candidate);
  }
}

/// Builds a [StreamPeerConnection] around [pc]. Unless [iceConnected] is
/// false, ICE has connected once already, so a failure afterwards takes the
/// recovery path of a connection that worked.
StreamPeerConnection _build({
  required _FakeRtcPeerConnection pc,
  required StreamPeerType type,
  SfuClient? sfuClient,
  bool iceConnected = true,
}) {
  final peerConnection = StreamPeerConnection(
    sfuClient: sfuClient ?? MockSfuClient(),
    sessionId: 'test-session',
    callCid: SampleCallData.defaultCid,
    type: type,
    pc: pc,
    sdpEditor: MockSdpEditor(),
  );
  if (iceConnected) {
    pc.capturedOnIceConnectionState!(
      rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
    );
  }
  return peerConnection;
}

rtc.RTCIceCandidate _localCandidate() => rtc.RTCIceCandidate(
  'candidate:1 1 udp 2122260223 192.168.1.2 54321 typ host',
  '0',
  0,
);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(sfu.ICERestartRequest());
  });

  group('StreamPeerConnection.onRenegotiationNeeded', () {
    test(
      'forwards to the public onRenegotiationNeeded callback when not '
      'reconnecting',
      () {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher);

        final invocations = <StreamPeerConnection>[];
        sp.onRenegotiationNeeded = invocations.add;

        // Sanity: the constructor wired the rtc-side callback.
        expect(pc.capturedOnRenegotiationNeeded, isNotNull);

        pc.capturedOnRenegotiationNeeded!();

        expect(invocations, hasLength(1));
        expect(invocations.single, same(sp));
      },
    );

    test(
      'suppresses the callback while setReconnecting(true) is in effect',
      () {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher);

        var calls = 0;
        sp.onRenegotiationNeeded = (_) => calls++;

        sp.setReconnecting(true);

        pc.capturedOnRenegotiationNeeded!();

        expect(
          calls,
          0,
          reason:
              'Renegotiation requests during reconnect must be deferred; '
              'the session will renegotiate explicitly once reconnect '
              'completes.',
        );
      },
    );

    test(
      'resumes forwarding after setReconnecting(false)',
      () {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher);

        var calls = 0;
        sp.onRenegotiationNeeded = (_) => calls++;

        sp.setReconnecting(true);
        pc.capturedOnRenegotiationNeeded!();
        expect(calls, 0);

        sp.setReconnecting(false);
        pc.capturedOnRenegotiationNeeded!();
        expect(calls, 1);
      },
    );

    test('is a no-op when no public callback is attached', () {
      final pc = _FakeRtcPeerConnection();
      _build(pc: pc, type: StreamPeerType.publisher);

      // onRenegotiationNeeded is null by default — must not throw.
      expect(pc.capturedOnRenegotiationNeeded, isA<void Function()>());
      expect(() => pc.capturedOnRenegotiationNeeded!(), returnsNormally);
    });
  });

  group('StreamPeerConnection.isHealthy', () {
    bool isHealthy(
      rtc.RTCIceConnectionState? ice,
      rtc.RTCPeerConnectionState? connection,
    ) {
      final pc = _FakeRtcPeerConnection()
        ..stubbedIceConnectionState = ice
        ..stubbedConnectionState = connection;
      return _build(pc: pc, type: StreamPeerType.publisher).isHealthy();
    }

    test('is false when ICE or the connection has failed or closed', () {
      for (final (ice, connection) in [
        (
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected,
        ),
        (
          rtc.RTCIceConnectionState.RTCIceConnectionStateClosed,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected,
        ),
        (
          rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed,
        ),
        (
          rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateClosed,
        ),
      ]) {
        expect(isHealthy(ice, connection), isFalse, reason: '$ice $connection');
      }
    });

    test('is true while disconnected, checking or not yet known', () {
      for (final (ice, connection) in [
        (
          rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateDisconnected,
        ),
        (
          rtc.RTCIceConnectionState.RTCIceConnectionStateChecking,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnecting,
        ),
        (null, null),
      ]) {
        expect(isHealthy(ice, connection), isTrue, reason: '$ice $connection');
      }
    });
  });

  group('StreamPeerConnection.isConnected', () {
    bool isConnected(
      rtc.RTCIceConnectionState ice,
      rtc.RTCPeerConnectionState connection,
    ) {
      final pc = _FakeRtcPeerConnection()
        ..stubbedIceConnectionState = ice
        ..stubbedConnectionState = connection;
      return _build(pc: pc, type: StreamPeerType.publisher).isConnected();
    }

    test('is true once ICE and the connection are both connected', () {
      expect(
        isConnected(
          rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected,
        ),
        isTrue,
      );
      expect(
        isConnected(
          rtc.RTCIceConnectionState.RTCIceConnectionStateCompleted,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected,
        ),
        isTrue,
      );
    });

    test('is false while the connection is still connecting', () {
      expect(
        isConnected(
          rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnecting,
        ),
        isFalse,
      );
    });

    test('is false while ICE is still checking', () {
      expect(
        isConnected(
          rtc.RTCIceConnectionState.RTCIceConnectionStateChecking,
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected,
        ),
        isFalse,
      );
    });
  });

  group('StreamPeerConnection.onConnectionState', () {
    test(
      'fires onReconnectionNeeded with rejoin when the peer enters Failed',
      () {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher);

        final calls =
            <
              (
                StreamPeerConnection,
                SfuReconnectionStrategy,
                ReconnectionNeededReason,
              )
            >[];
        sp.onReconnectionNeeded = (peer, strategy, reason) =>
            calls.add((peer, strategy, reason));

        pc.capturedOnConnectionState!(
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed,
        );

        expect(calls, hasLength(1));
        expect(calls.single.$1, same(sp));
        expect(calls.single.$2, SfuReconnectionStrategy.rejoin);
        expect(calls.single.$3, ReconnectionNeededReason.connectionFailed);
      },
    );

    test(
      'fires onReconnectionNeeded with rejoin when the SFU refuses its ICE '
      'restart',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sfuClient = MockSfuClient();
        when(() => sfuClient.restartIce(any())).thenAnswer(
          (_) async => Result.failure(
            _sfuRefusal(
              sfu_models
                  .ErrorCode
                  .ERROR_CODE_PARTICIPANT_MEDIA_TRANSPORT_FAILURE,
            ),
          ),
        );
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          sfuClient: sfuClient,
        );

        final calls = <(SfuReconnectionStrategy, ReconnectionNeededReason)>[];
        sp.onReconnectionNeeded = (_, strategy, reason) =>
            calls.add((strategy, reason));

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );
        await Future<void>.delayed(Duration.zero);

        expect(calls, [
          (
            SfuReconnectionStrategy.rejoin,
            ReconnectionNeededReason.connectionFailed,
          ),
        ]);
      },
    );

    test(
      'fires onReconnectionNeeded with fast when the SFU reports the '
      'participant signal lost',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sfuClient = MockSfuClient();
        when(() => sfuClient.restartIce(any())).thenAnswer(
          (_) async => Result.failure(
            _sfuRefusal(
              sfu_models.ErrorCode.ERROR_CODE_PARTICIPANT_SIGNAL_LOST,
            ),
          ),
        );
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          sfuClient: sfuClient,
        );

        final calls = <(SfuReconnectionStrategy, ReconnectionNeededReason)>[];
        sp.onReconnectionNeeded = (_, strategy, reason) =>
            calls.add((strategy, reason));

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );
        await Future<void>.delayed(Duration.zero);

        expect(calls, [
          (
            SfuReconnectionStrategy.fast,
            ReconnectionNeededReason.connectionFailed,
          ),
        ]);
      },
    );

    test(
      'does not fire onReconnectionNeeded when its ICE restart times out '
      'without an answer from the SFU',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sfuClient = MockSfuClient();
        when(() => sfuClient.restartIce(any())).thenAnswer(
          (_) async => Result.failure(
            StreamVideoExceptions.compose(TimeoutException('offline')),
          ),
        );
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          sfuClient: sfuClient,
        );

        final strategies = <SfuReconnectionStrategy>[];
        sp.onReconnectionNeeded = (_, strategy, _) => strategies.add(strategy);

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );
        await Future<void>.delayed(Duration.zero);

        expect(strategies, isEmpty);
        verify(() => sfuClient.restartIce(any())).called(1);
      },
    );

    test(
      'does not fire onReconnectionNeeded when its ICE restart fails '
      'offline, as a connection error',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sfuClient = MockSfuClient();
        // How the generated SFU client reports a request it could not send.
        when(() => sfuClient.restartIce(any())).thenAnswer(
          (_) async => Result.failure(
            StreamVideoExceptions.compose(
              TwirpError.fromConnectionError(
                'SocketException: Failed host lookup',
                Context(),
              ),
            ),
          ),
        );
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          sfuClient: sfuClient,
        );

        final strategies = <SfuReconnectionStrategy>[];
        sp.onReconnectionNeeded = (_, strategy, _) => strategies.add(strategy);

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );
        await Future<void>.delayed(Duration.zero);

        expect(strategies, isEmpty);
        verify(() => sfuClient.restartIce(any())).called(1);
      },
    );

    test(
      'fires onReconnectionNeeded with rejoin when the publisher fails to '
      'restart ICE locally',
      () async {
        final pc = _FakeRtcPeerConnection()
          ..restartIceError = Exception('restart failed');
        final sp = _build(pc: pc, type: StreamPeerType.publisher);

        final strategies = <SfuReconnectionStrategy>[];
        sp.onReconnectionNeeded = (_, strategy, _) => strategies.add(strategy);

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );
        await Future<void>.delayed(Duration.zero);

        expect(strategies, [SfuReconnectionStrategy.rejoin]);
      },
    );

    test(
      'does not fire onReconnectionNeeded when a reconnect started while the '
      'ICE restart was in flight',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sfuClient = MockSfuClient();
        final response = Completer<Result<sfu.ICERestartResponse>>();
        when(
          () => sfuClient.restartIce(any()),
        ).thenAnswer((_) => response.future);
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          sfuClient: sfuClient,
        );

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );
        await Future<void>.delayed(Duration.zero);
        sp.setReconnecting(true);
        response.complete(
          Result.failure(
            _sfuRefusal(
              sfu_models
                  .ErrorCode
                  .ERROR_CODE_PARTICIPANT_MEDIA_TRANSPORT_FAILURE,
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(calls, 0);
      },
    );

    test('does not fire onReconnectionNeeded for non-Failed states', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(pc: pc, type: StreamPeerType.publisher);

      var calls = 0;
      sp.onReconnectionNeeded = (_, __, ___) => calls++;

      [
        rtc.RTCPeerConnectionState.RTCPeerConnectionStateNew,
        rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnecting,
        rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected,
        rtc.RTCPeerConnectionState.RTCPeerConnectionStateDisconnected,
        rtc.RTCPeerConnectionState.RTCPeerConnectionStateClosed,
      ].forEach(pc.capturedOnConnectionState!);

      expect(calls, 0);
    });
  });

  group('StreamPeerConnection ICE-restart on iceConnectionState changes', () {
    test(
      'publisher restartIce is called immediately on ICE Failed when not '
      'reconnecting',
      () {
        final pc = _FakeRtcPeerConnection();
        _build(pc: pc, type: StreamPeerType.publisher);

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );

        // restartIce is async-chained through `.then(...)` — the fake's
        // counter increments synchronously the moment the future is awaited.
        expect(pc.restartIceCallCount, 1);
      },
    );

    test(
      'subscriber routes ICE-Failed through sfuClient.restartIce, not pc',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sfuClient = MockSfuClient();
        when(() => sfuClient.restartIce(any())).thenAnswer(
          (_) async => Result.success(sfu.ICERestartResponse()),
        );

        _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          sfuClient: sfuClient,
        );

        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );

        // Let the restartIce microtasks settle.
        await Future<void>.delayed(Duration.zero);

        verify(() => sfuClient.restartIce(any())).called(1);
        expect(
          pc.restartIceCallCount,
          0,
          reason: 'subscriber-side restart goes through SFU, not the PC',
        );
      },
    );

    test('publisher restartIce is suppressed during reconnect', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(pc: pc, type: StreamPeerType.publisher);

      sp.setReconnecting(true);
      pc.capturedOnIceConnectionState!(
        rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
      );

      expect(
        pc.restartIceCallCount,
        0,
        reason: 'reconnect is owning the recovery flow',
      );
    });

    test(
      'ICE Disconnected schedules a deferred restart that runs after '
      'iceRestartDelay if the connection is still bad',
      () {
        fakeAsync((async) {
          final pc = _FakeRtcPeerConnection();
          _build(pc: pc, type: StreamPeerType.publisher);

          pc.stubbedIceConnectionState =
              rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
          pc.capturedOnIceConnectionState!(
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
          );

          // Default iceRestartDelay is 2500ms; before that no restart yet.
          async.elapse(const Duration(milliseconds: 2000));
          expect(pc.restartIceCallCount, 0);

          // Cross the deadline — still disconnected, so restartIce fires.
          async.elapse(const Duration(milliseconds: 600));
          expect(pc.restartIceCallCount, 1);
        });
      },
    );

    test(
      'ICE Disconnected → deferred restart is skipped if the peer has '
      'recovered to Connected before the delay elapses',
      () {
        fakeAsync((async) {
          final pc = _FakeRtcPeerConnection();
          _build(pc: pc, type: StreamPeerType.publisher);

          pc.stubbedIceConnectionState =
              rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
          pc.capturedOnIceConnectionState!(
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
          );

          // ICE recovers — Connected handler cancels the pending timer.
          pc.stubbedIceConnectionState =
              rtc.RTCIceConnectionState.RTCIceConnectionStateConnected;
          pc.capturedOnIceConnectionState!(
            rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
          );

          async.elapse(const Duration(seconds: 10));
          expect(pc.restartIceCallCount, 0);
        });
      },
    );

    test(
      'setReconnecting(true) cancels a pending ICE-Disconnected restart',
      () {
        fakeAsync((async) {
          final pc = _FakeRtcPeerConnection();
          final sp = _build(pc: pc, type: StreamPeerType.publisher);

          pc.stubbedIceConnectionState =
              rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
          pc.capturedOnIceConnectionState!(
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
          );

          sp.setReconnecting(true);

          async.elapse(const Duration(seconds: 10));
          expect(pc.restartIceCallCount, 0);
        });
      },
    );

    test('stopRecovery cancels a pending ICE-Disconnected restart', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher);

        pc.stubbedIceConnectionState =
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
        );

        sp.stopRecovery();

        async.elapse(const Duration(seconds: 10));
        expect(pc.restartIceCallCount, 0);
        expect(sp.iceRestartTimeout, isNull);
      });
    });

    test('after stopRecovery, a drop or failure restarts nothing', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher)
          ..stopRecovery();

        pc.stubbedIceConnectionState =
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
        );
        expect(
          sp.iceRestartTimeout,
          isNull,
          reason: 'a leaving session schedules no restart',
        );

        pc.stubbedIceConnectionState =
            rtc.RTCIceConnectionState.RTCIceConnectionStateFailed;
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
        );

        async.elapse(const Duration(seconds: 10));
        expect(pc.restartIceCallCount, 0);
      });
    });
  });

  group('StreamPeerConnection before ICE has connected', () {
    test('a failed connection asks for a rejoin as never connected', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(
        pc: pc,
        type: StreamPeerType.publisher,
        iceConnected: false,
      );

      final calls = <(SfuReconnectionStrategy, ReconnectionNeededReason)>[];
      sp.onReconnectionNeeded = (_, strategy, reason) =>
          calls.add((strategy, reason));

      pc.capturedOnConnectionState!(
        rtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed,
      );

      expect(calls, [
        (
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.iceNeverConnected,
        ),
      ]);
    });

    test('failed ICE asks for a rejoin instead of restarting ICE', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(
        pc: pc,
        type: StreamPeerType.publisher,
        iceConnected: false,
      );

      final calls = <(SfuReconnectionStrategy, ReconnectionNeededReason)>[];
      sp.onReconnectionNeeded = (_, strategy, reason) =>
          calls.add((strategy, reason));

      pc.capturedOnIceConnectionState!(
        rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
      );

      expect(pc.restartIceCallCount, 0);
      expect(calls, [
        (
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.iceNeverConnected,
        ),
      ]);
    });

    test('ICE still disconnected after twice iceRestartDelay asks for a '
        'rejoin', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.publisher,
          iceConnected: false,
        );

        final reasons = <ReconnectionNeededReason>[];
        sp.onReconnectionNeeded = (_, _, reason) => reasons.add(reason);

        pc.stubbedIceConnectionState =
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
        );

        async.elapse(const Duration(milliseconds: 4900));
        expect(reasons, isEmpty);

        async.elapse(const Duration(milliseconds: 200));
        expect(reasons, [ReconnectionNeededReason.iceNeverConnected]);
        expect(pc.restartIceCallCount, 0);
      });
    });

    test('ICE that connects while disconnected asks for nothing', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.publisher,
          iceConnected: false,
        );

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.stubbedIceConnectionState =
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
        );
        pc.stubbedIceConnectionState =
            rtc.RTCIceConnectionState.RTCIceConnectionStateConnected;
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
        );

        async.elapse(const Duration(seconds: 10));
        expect(calls, 0);
      });
    });

    test('after stopRecovery, a drop, failure or missing candidates asks for '
        'nothing', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.publisher,
          iceConnected: false,
        )..stopRecovery();

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.stubbedIceConnectionState =
            rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected;
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        pc.capturedOnConnectionState!(
          rtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed,
        );

        async.elapse(const Duration(seconds: 10));
        expect(calls, 0);
        expect(pc.restartIceCallCount, 0);
      });
    });

    test('reports the first ICE connection once', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(
        pc: pc,
        type: StreamPeerType.publisher,
        iceConnected: false,
      );

      final connected = <StreamPeerConnection>[];
      sp.onIceConnected = connected.add;

      expect(sp.hasIceEverConnected, isFalse);
      [
        rtc.RTCIceConnectionState.RTCIceConnectionStateChecking,
        rtc.RTCIceConnectionState.RTCIceConnectionStateCompleted,
        rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected,
        rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
      ].forEach(pc.capturedOnIceConnectionState!);

      expect(connected, [same(sp)]);
      expect(sp.hasIceEverConnected, isTrue);
    });

    const gracePeriod = StreamPeerConnection.noLocalCandidatesGracePeriod;
    final justBeforeGrace = gracePeriod - const Duration(milliseconds: 1);

    test('gathering that completes without a local candidate asks for a '
        'rejoin after the grace period', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          iceConnected: false,
        );

        final calls = <(SfuReconnectionStrategy, ReconnectionNeededReason)>[];
        sp.onReconnectionNeeded = (_, strategy, reason) =>
            calls.add((strategy, reason));

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        // The end-of-candidates marker carries no candidate.
        pc.capturedOnIceCandidate!(rtc.RTCIceCandidate('', '0', 0));
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );

        expect(sp.hasNoLocalCandidates, isTrue);
        async.elapse(justBeforeGrace);
        expect(calls, isEmpty);

        async.elapse(gracePeriod - justBeforeGrace);
        expect(sp.hasNoLocalCandidates, isTrue);
        expect(calls, [
          (
            SfuReconnectionStrategy.rejoin,
            ReconnectionNeededReason.noLocalCandidates,
          ),
        ]);
      });
    });

    test('a candidate after gathering completed asks for nothing', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.publisher,
          iceConnected: false,
        );

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        async.elapse(const Duration(milliseconds: 50));
        pc.capturedOnIceCandidate!(_localCandidate());
        expect(async.pendingTimers, isEmpty);
        async.elapse(gracePeriod * 2);

        expect(sp.hasNoLocalCandidates, isFalse);
        expect(calls, 0);
      });
    });

    test('ICE connecting after gathering completed asks for nothing', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        _build(
          pc: pc,
          type: StreamPeerType.publisher,
          iceConnected: false,
        ).onReconnectionNeeded = (_, _, _) =>
            fail('no rejoin expected');

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        pc.capturedOnIceConnectionState!(
          rtc.RTCIceConnectionState.RTCIceConnectionStateConnected,
        );
        expect(async.pendingTimers, isEmpty);
        async.elapse(gracePeriod * 2);
      });
    });

    test('a new round that completes empty rejoins once, a grace period '
        'after its own completion', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          iceConnected: false,
        );

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        async.elapse(justBeforeGrace);
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        async.elapse(justBeforeGrace);
        expect(calls, 0);

        async.elapse(gracePeriod);
        expect(calls, 1);
      });
    });

    test('a second completion without a new round rejoins once', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          iceConnected: false,
        );

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        async.elapse(gracePeriod * 2);

        expect(calls, 1);
      });
    });

    test('an end-of-candidates marker after completion still rejoins', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          iceConnected: false,
        );

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        pc.capturedOnIceCandidate!(rtc.RTCIceCandidate('', '0', 0));
        async.elapse(gracePeriod);

        expect(calls, 1);
      });
    });

    test('dispose during the grace period cancels the pending rejoin', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.publisher,
          iceConnected: false,
        );

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        expect(async.pendingTimers, isNotEmpty);

        sp.dispose();
        async.flushMicrotasks();

        expect(async.pendingTimers, isEmpty);
      });
    });

    test('leaving during the grace period asks for nothing', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.publisher,
          iceConnected: false,
        )..onReconnectionNeeded = (_, _, _) => fail('no rejoin expected');

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        sp.stopRecovery();
        expect(async.pendingTimers, isEmpty);
        async.elapse(gracePeriod * 2);
      });
    });

    test('gathering that finds a local candidate asks for nothing', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(
        pc: pc,
        type: StreamPeerType.subscriber,
        iceConnected: false,
      );

      var calls = 0;
      sp.onReconnectionNeeded = (_, _, _) => calls++;

      pc.capturedOnIceGatheringState!(
        rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
      );
      pc.capturedOnIceCandidate!(_localCandidate());
      pc.capturedOnIceGatheringState!(
        rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
      );

      expect(sp.hasNoLocalCandidates, isFalse);
      expect(calls, 0);
    });

    test('a new gathering round counts its candidates afresh', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          iceConnected: false,
        );

        final reasons = <ReconnectionNeededReason>[];
        sp.onReconnectionNeeded = (_, _, reason) => reasons.add(reason);

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceCandidate!(_localCandidate());
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        expect(sp.hasNoLocalCandidates, isFalse);
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        async.elapse(gracePeriod);

        expect(reasons, [ReconnectionNeededReason.noLocalCandidates]);
      });
    });

    test('a new gathering round cancels the pending rejoin', () {
      fakeAsync((async) {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(
          pc: pc,
          type: StreamPeerType.subscriber,
          iceConnected: false,
        );

        var calls = 0;
        sp.onReconnectionNeeded = (_, _, _) => calls++;

        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
        );
        async.elapse(justBeforeGrace);
        pc.capturedOnIceGatheringState!(
          rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
        );
        expect(async.pendingTimers, isEmpty);
        async.elapse(gracePeriod * 2);
        expect(calls, 0);
      });
    });
  });

  group('StreamPeerConnection after ICE has connected', () {
    test('gathering without a local candidate asks for nothing', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(pc: pc, type: StreamPeerType.subscriber);

      var calls = 0;
      sp.onReconnectionNeeded = (_, _, _) => calls++;

      pc.capturedOnIceGatheringState!(
        rtc.RTCIceGatheringState.RTCIceGatheringStateGathering,
      );
      pc.capturedOnIceGatheringState!(
        rtc.RTCIceGatheringState.RTCIceGatheringStateComplete,
      );

      expect(calls, 0);
    });
  });

  group('StreamPeerConnection event forwarding', () {
    test(
      'onAddStream forwards to onStreamAdded with the same peer + stream',
      () {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher);
        final fakeStream = _FakeMediaStream();

        final received = <(StreamPeerConnection, rtc.MediaStream)>[];
        sp.onStreamAdded = (peer, stream) => received.add((peer, stream));

        pc.capturedOnAddStream!(fakeStream);

        expect(received, hasLength(1));
        expect(received.single.$1, same(sp));
        expect(received.single.$2, same(fakeStream));
      },
    );

    test('onTrack forwards to public onTrack', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(pc: pc, type: StreamPeerType.publisher);
      final event = _FakeTrackEvent();

      final received = <(StreamPeerConnection, rtc.RTCTrackEvent)>[];
      sp.onTrack = (peer, e) => received.add((peer, e));

      pc.capturedOnTrack!(event);

      expect(received.single.$1, same(sp));
      expect(received.single.$2, same(event));
    });

    test('onIceCandidate forwards to public onIceCandidate', () {
      final pc = _FakeRtcPeerConnection();
      final sp = _build(pc: pc, type: StreamPeerType.publisher);
      final candidate = rtc.RTCIceCandidate('cand', 'mid', 0);

      final received = <(StreamPeerConnection, rtc.RTCIceCandidate)>[];
      sp.onIceCandidate = (peer, c) => received.add((peer, c));

      pc.capturedOnIceCandidate!(candidate);

      expect(received.single.$1, same(sp));
      expect(received.single.$2, same(candidate));
    });
  });

  group('StreamPeerConnection ICE candidate buffering', () {
    rtc.RTCSessionDescription offer() =>
        rtc.RTCSessionDescription('sdp', 'offer');

    test(
      'a candidate issued while setRemoteDescription is in flight waits for it '
      'and is then applied directly, exactly once',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.subscriber);

        // Hold setRemoteDescription open so addIceCandidate is issued while it
        // is still in flight, then release it.
        final gate = Completer<void>();
        pc.setRemoteDescriptionGate = gate;

        final candidate = rtc.RTCIceCandidate('cand', 'mid', 0);

        final setFuture = sp.setRemoteDescription(offer());
        final addFuture = sp.addIceCandidate(candidate);

        gate.complete();
        final setResult = await setFuture;
        final addResult = await addFuture;

        expect(setResult.isSuccess, isTrue);
        expect(
          addResult.getDataOrNull(),
          AddIceCandidateResult.added,
          reason:
              'setRemoteDescription was issued first, so it runs first: by the '
              'time the candidate is handled the remote description exists and '
              'it needs no buffering',
        );
        expect(pc.addedCandidates, [candidate]);
      },
    );

    test(
      'a candidate whose remote-description read resolves after the flush is '
      'not stranded',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.subscriber);

        // This is the stall: addIceCandidate samples a null remote description,
        // and that answer only comes back after setRemoteDescription has
        // already drained the buffer. Unserialized, the candidate lands in a
        // buffer nobody will flush again and the subscriber never connects.
        final gate = Completer<void>();
        pc.getRemoteDescriptionGate = gate;

        final candidate = rtc.RTCIceCandidate('cand', 'mid', 0);

        final addFuture = sp.addIceCandidate(candidate);
        // Let the read actually be issued (and sample null) before the remote
        // description is set.
        await pumpEventQueue();

        final setFuture = sp.setRemoteDescription(offer());
        // Give setRemoteDescription every chance to run to completion while the
        // candidate is still parked on the read.
        await pumpEventQueue();

        gate.complete();
        final addResult = await addFuture;
        final setResult = await setFuture;

        expect(setResult.isSuccess, isTrue);
        expect(
          addResult.getDataOrNull(),
          AddIceCandidateResult.buffered,
          reason: 'the read returned null, so the candidate had to be buffered',
        );
        expect(
          pc.addedCandidates,
          [candidate],
          reason:
              'a candidate buffered on a stale null read must still reach the '
              'peer connection — setRemoteDescription and addIceCandidate are '
              'serialized so the flush cannot run past it',
        );
      },
    );

    test(
      'a candidate that fails to apply during the flush does not fail '
      'setRemoteDescription, and the rest of the buffer still applies',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.subscriber);

        final c1 = rtc.RTCIceCandidate('c1', 'mid', 0);
        final c2 = rtc.RTCIceCandidate('c2', 'mid', 0);
        final c3 = rtc.RTCIceCandidate('c3', 'mid', 0);

        // Remote description not set yet -> all three buffer.
        for (final c in [c1, c2, c3]) {
          final r = await sp.addIceCandidate(c);
          expect(r.getDataOrNull(), AddIceCandidateResult.buffered);
        }
        expect(pc.addedCandidates, isEmpty);

        // c2 is permanently invalid: it throws on every addCandidate attempt.
        pc.failOnCandidate = c2;
        final flush = await sp.setRemoteDescription(offer());

        expect(
          flush.isSuccess,
          isTrue,
          reason:
              'the remote description was applied — a bad candidate must not '
              'turn that into a Failure, or onSubscriberOffer skips the answer '
              'and negotiation stalls',
        );
        expect(
          pc.addedCandidates,
          [c1, c3],
          reason: 'c2 failing must not stop c3 from being applied',
        );
      },
    );

    test(
      'a candidate that failed the flush is dropped, so it cannot poison '
      'later renegotiations',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.subscriber);

        final bad = rtc.RTCIceCandidate('bad', 'mid', 0);
        await sp.addIceCandidate(bad);

        // `bad` keeps throwing for the whole lifetime of the connection.
        pc.failOnCandidate = bad;

        expect((await sp.setRemoteDescription(offer())).isSuccess, isTrue);
        expect(pc.addedCandidates, isEmpty);

        // Renegotiation: the dropped candidate must not be retried, so nothing
        // throws and the answer path stays healthy.
        expect((await sp.setRemoteDescription(offer())).isSuccess, isTrue);
        expect((await sp.setRemoteDescription(offer())).isSuccess, isTrue);
        expect(pc.addedCandidates, isEmpty);
      },
    );

    test(
      'candidates buffered before the remote description are each applied '
      'exactly once',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.subscriber);

        final c1 = rtc.RTCIceCandidate('c1', 'mid', 0);
        final c2 = rtc.RTCIceCandidate('c2', 'mid', 0);

        await sp.addIceCandidate(c1);
        await sp.addIceCandidate(c2);

        await sp.setRemoteDescription(offer());
        expect(pc.addedCandidates, [c1, c2]);

        // A later renegotiation must not re-flush an already-drained buffer.
        await sp.setRemoteDescription(offer());
        expect(pc.addedCandidates, [c1, c2]);
      },
    );
  });

  group('StreamPeerConnection.dispose', () {
    test(
      'drops every rtc-side callback and disposes the underlying pc',
      () async {
        final pc = _FakeRtcPeerConnection();
        final sp = _build(pc: pc, type: StreamPeerType.publisher);

        // Sanity: callbacks were wired by the ctor.
        expect(pc.capturedOnRenegotiationNeeded, isNotNull);

        await sp.dispose();

        expect(pc.capturedOnAddStream, isNull);
        expect(pc.capturedOnRemoveStream, isNull);
        expect(pc.capturedOnAddTrack, isNull);
        expect(pc.capturedOnTrack, isNull);
        expect(pc.capturedOnRemoveTrack, isNull);
        expect(pc.capturedOnIceCandidate, isNull);
        expect(pc.capturedOnIceConnectionState, isNull);
        expect(pc.capturedOnConnectionState, isNull);
        expect(pc.capturedOnRenegotiationNeeded, isNull);
        expect(
          pc.disposeCallCount,
          1,
          reason: 'StreamPeerConnection.dispose must dispose the underlying pc',
        );
      },
    );
  });
}

class _FakeMediaStream extends Fake implements rtc.MediaStream {
  @override
  String get id => 'fake-stream-id';
}

class _FakeTrackEvent extends Fake implements rtc.RTCTrackEvent {}

/// An SFU error the way the SFU client turns one into a failure.
StreamVideoException _sfuRefusal(sfu_models.ErrorCode code) {
  return StreamVideoExceptions.compose(
    sfu_models.Error(code: code, message: code.name),
  );
}
