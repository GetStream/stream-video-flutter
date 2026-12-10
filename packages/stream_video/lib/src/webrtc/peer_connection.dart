import 'dart:async';

import 'package:meta/meta.dart';
import 'package:stream_core/stream_core.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;
import 'package:synchronized/synchronized.dart';

import '../../protobuf/video/sfu/models/models.pbenum.dart';
import '../../protobuf/video/sfu/signal_rpc/signal.pb.dart';
import '../errors/stream_video_exception.dart';
import '../errors/stream_video_exception_composer.dart';
import '../logger/impl/tagged_logger.dart';
import '../models/call_cid.dart';
import '../sfu/data/models/sfu_error.dart';
import '../sfu/sfu_client.dart';
import '../utils/result.dart';
import 'model/stats/rtc_printable_stats.dart';
import 'model/stats/rtc_stats.dart';
import 'model/stats/rtc_stats_mapper.dart';
import 'peer_type.dart';
import 'sdp/editor/sdp_editor.dart';
import 'sdp/sdp.dart';

/// {@template onStreamAdded}
/// Handler when a new [rtc.MediaStream] gets added.
/// {@endtemplate}
typedef OnStreamAdded = void Function(StreamPeerConnection, rtc.MediaStream);

/// {@template onRenegotiationNeeded}
/// Handler when there's a new negotiation.
/// {@endtemplate}
typedef OnRenegotiationNeeded = void Function(StreamPeerConnection);

/// Why a peer connection asks for a reconnect.
@internal
enum ReconnectionNeededReason {
  /// The connection failed: its state turned failed, or an ICE restart did
  /// not bring it back. Once it is connected again, it no longer needs the
  /// reconnect.
  connectionFailed,

  /// The connection cannot recover by itself even though its state may look
  /// connected, such as a negotiation that failed or a publisher that never
  /// connected.
  stuck,

  /// ICE never connected: the connection or ICE failed, or ICE stayed
  /// disconnected, before ICE had connected even once.
  iceNeverConnected,

  /// ICE gathering completed without a single local candidate before ICE had
  /// connected even once, so nothing can connect.
  noLocalCandidates,
}

/// {@template onReconnectionNeeded}
/// Handler when a reconnection is needed.
/// The [SfuReconnectionStrategy] indicates how the reconnection should be
/// handled, and the [ReconnectionNeededReason] why it is needed.
/// {@endtemplate}
typedef OnReconnectionNeeded =
    void Function(
      StreamPeerConnection,
      SfuReconnectionStrategy,
      ReconnectionNeededReason,
    );

/// {@template onIceConnected}
/// Handler for the first time ICE of a peer connection connects.
/// {@endtemplate}
typedef OnIceConnected = void Function(StreamPeerConnection);

/// {@template onIceCandidate}
/// Handler whenever we receive [rtc.RTCIceCandidate]s.
/// {@endtemplate}
typedef OnIceCandidate =
    void Function(
      StreamPeerConnection,
      rtc.RTCIceCandidate,
    );

/// {@template onTrack}
/// Handler whenever we receive [rtc.RTCTrackEvent]s.
/// {@endtemplate}
typedef OnTrack =
    void Function(
      StreamPeerConnection,
      rtc.RTCTrackEvent,
    );

enum AddIceCandidateResult {
  /// The candidate was applied to the peer connection immediately.
  added,

  /// The remote description was not set yet, so the candidate was buffered
  /// and will be applied when [StreamPeerConnection.setRemoteDescription]
  /// completes. This is a normal, deferred-success outcome — not a drop.
  buffered,
}

/// Wrapper around the WebRTC connection that contains tracks.
class StreamPeerConnection extends Disposable {
  /// Creates [StreamPeerConnection] instance.
  StreamPeerConnection({
    required this.sfuClient,
    required this.sessionId,
    required this.callCid,
    required this.type,
    required this.pc,
    required this.sdpEditor,
    this.iceRestartDelay = const Duration(milliseconds: 2500),
  }) {
    _initRtcCallbacks();
  }

  final _logger = taggedLogger(tag: 'SV:PeerConnection');

  final SfuClient sfuClient;
  final String sessionId;
  final StreamCallCid callCid;
  final StreamPeerType type;
  final rtc.RTCPeerConnection pc;
  final SdpEditor sdpEditor;
  final Duration iceRestartDelay;

  Timer? iceRestartTimeout;

  /// Flag to indicate that a reconnect is in progress.
  bool _isReconnecting = false;

  /// Whether a reconnect is currently in progress for this peer connection.
  bool get isReconnecting => _isReconnecting;

  bool _iceHasEverConnected = false;

  /// Whether ICE has been connected or completed at least once.
  bool get hasIceEverConnected => _iceHasEverConnected;

  /// How long a gathering round that completed without a local candidate
  /// waits for a late one before it asks for a rejoin. WebRTC can report
  /// gathering complete before the network list is known, and then gather
  /// candidates a few milliseconds later.
  static const noLocalCandidatesGracePeriod = Duration(seconds: 2);

  /// The local candidates of the current ICE gathering round.
  int _localCandidatesGathered = 0;

  bool _iceGatheringComplete = false;

  Timer? _noLocalCandidatesTimer;

  /// Whether the latest ICE gathering round completed without a single local
  /// candidate, including during [noLocalCandidatesGracePeriod].
  bool get hasNoLocalCandidates =>
      _iceGatheringComplete && _localCandidatesGathered == 0;

  void setReconnecting(bool value) {
    _logger.v(() => '[setReconnecting] #$type; value: $value');
    _isReconnecting = value;

    if (value) {
      iceRestartTimeout?.cancel();
      iceRestartTimeout = null;
    }
  }

  bool _recoveryStopped = false;

  /// Stops restarting ICE and asking for reconnects for good, because the
  /// session is leaving. The connection drops while it is torn down, and a
  /// recovery could only race the teardown.
  void stopRecovery() {
    _logger.v(() => '[stopRecovery] #$type');
    _recoveryStopped = true;
    iceRestartTimeout?.cancel();
    iceRestartTimeout = null;
    _cancelNoLocalCandidatesTimer();
  }

  /// {@macro onStreamAdded}
  OnStreamAdded? onStreamAdded;

  /// {@macro onRenegotiationNeeded}
  OnRenegotiationNeeded? onRenegotiationNeeded;

  /// {@macro onReconnectionNeeded}
  OnReconnectionNeeded? onReconnectionNeeded;

  /// {@macro onIceConnected}
  OnIceConnected? onIceConnected;

  /// {@macro onIceCandidate}
  OnIceCandidate? onIceCandidate;

  /// {@macro onTrack}
  OnTrack? onTrack;

  /// Telemetry hook: fires on every raw ICE connection-state change.
  void Function(rtc.RTCIceConnectionState state)? onIceConnectionStateUpdated;

  /// Telemetry hook: fires on every raw PC connection-state change.
  void Function(rtc.RTCPeerConnectionState state)? onConnectionStateUpdated;

  final _pendingCandidates = <rtc.RTCIceCandidate>[];

  /// Serializes [setRemoteDescription] and [addIceCandidate]
  final _candidateLock = Lock();

  /// Attempts to restart ICE on the `RTCPeerConnection`. A failed restart asks
  /// for the reconnect [_strategyAfterFailedIceRestart] picks, if any, unless a
  /// fast reconnect started while it was in flight.
  void _tryRestartIce() {
    _logger.v(
      () => '[_tryRestartIce] #$type; isReconnecting: $_isReconnecting',
    );

    if (_recoveryStopped) return;

    // Skip automatic ICE restart if a reconnect is in progress.
    if (_isReconnecting) {
      _logger.i(
        () => '[_tryRestartIce] #$type; skipping - reconnect in progress',
      );
      return;
    }

    restartIce().then((result) {
      if (result is! Failure || _recoveryStopped) return;

      // A fast reconnect that started while the restart was in flight
      // restarts ICE itself.
      if (_isReconnecting) {
        _logger.i(
          () => '[_tryRestartIce] #$type; restart failed during a reconnect',
        );
        return;
      }

      final error = result.videoError;
      final strategy = _strategyAfterFailedIceRestart(error);
      _logger.w(
        () =>
            '[_tryRestartIce] #$type; restart failed: $error, '
            'asking for ${strategy?.name ?? 'no reconnect'}',
      );
      if (strategy == null) return;
      onReconnectionNeeded?.call(
        this,
        strategy,
        ReconnectionNeededReason.connectionFailed,
      );
    });
  }

  /// The reconnect to ask for after an ICE restart failed with [error], or
  /// null for none.
  ///
  /// Fast when the SFU reports the signal lost. Rejoin when the SFU refused
  /// the restart, or when the publisher's local restart failed. None when the
  /// subscriber's restart request got no answer from the SFU, such as while
  /// offline.
  SfuReconnectionStrategy? _strategyAfterFailedIceRestart(
    StreamVideoException error,
  ) {
    final sfuError = error.sfuError;
    if (sfuError != null) {
      // The restart is answered by an RPC error, which carries no reconnect
      // strategy, so the code decides.
      return sfuError.code == SfuErrorCode.participantSignalLost
          ? SfuReconnectionStrategy.fast
          : SfuReconnectionStrategy.rejoin;
    }

    return type == StreamPeerType.subscriber
        ? null
        : SfuReconnectionStrategy.rejoin;
  }

  Future<Result<void>> restartIce() async {
    _logger.v(() => '[restartIce] #$type; no args');
    try {
      if (type == StreamPeerType.publisher) {
        try {
          await pc.restartIce();
        } catch (e, stk) {
          return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
        }
        return const Result.success(null);
      } else {
        return await sfuClient.restartIce(
          ICERestartRequest(
            sessionId: sessionId,
            peerType: PeerType.PEER_TYPE_SUBSCRIBER,
          ),
        );
      }
    } catch (e, stk) {
      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }

  /// Creates an offer and sets it as the local description.
  Future<Result<rtc.RTCSessionDescription>> createOffer([
    Map<String, dynamic> mediaConstraints = const {},
  ]) async {
    try {
      final localOffer = await pc.createOffer(mediaConstraints);
      final modifiedSdp = sdpEditor.edit(localOffer.sdp?.let(Sdp.localOffer));

      if (modifiedSdp == null || modifiedSdp.isEmpty) {
        _logger.w(() => '[createOffer] rejected (SDP is null/empty)');
        return failureWithError('createOffer produced null/empty SDP');
      }

      final modifiedOffer = localOffer.copyWith(sdp: modifiedSdp);

      final setResult = await setLocalDescription(modifiedOffer);
      if (setResult is Failure) {
        return setResult;
      }

      return Result.success(modifiedOffer);
    } catch (e, stk) {
      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }

  /// Creates an answer and sets it as the local description.
  ///
  /// The [offerSdp] is the remote offer that prompted this answer. It is
  /// passed through to the SDP editor so rules (e.g. stereo mirroring) can
  /// inspect the offer when processing the local answer.
  ///
  /// The remote description must be set before calling this method.
  Future<Result<rtc.RTCSessionDescription>> createAnswer(
    String offerSdp, [
    Map<String, dynamic> mediaConstraints = const {},
  ]) async {
    try {
      _logger.v(
        () => '[createLocalAnswer] #$type; mediaConstraints: $mediaConstraints',
      );
      final localAnswer = await pc.createAnswer(mediaConstraints);
      final sdp = localAnswer.sdp;

      final modifiedSdp = sdp != null
          ? sdpEditor.edit(Sdp.localAnswer(sdp, offerSdp: offerSdp))
          : null;

      if (modifiedSdp == null || modifiedSdp.isEmpty) {
        _logger.w(
          () => '[createLocalAnswer] #$type; rejected (SDP is null/empty)',
        );
        return failureWithError('createAnswer produced null/empty SDP');
      }

      final modifiedAnswer = localAnswer.copyWith(sdp: modifiedSdp);

      _logger.v(
        () => '[createLocalAnswer] #$type; sdp:\n${modifiedAnswer.sdp}',
      );

      final setResult = await setLocalDescription(modifiedAnswer);
      if (setResult is Failure) {
        return setResult;
      }
      return Result.success(modifiedAnswer);
    } catch (e, stk) {
      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }

  /// Sets the offer session description.
  Future<Result<void>> setRemoteOffer(
    String remoteOfferSdp,
  ) async {
    final modifiedSdp = sdpEditor.edit(Sdp.remoteOffer(remoteOfferSdp));
    _logger.v(() => '[setRemoteOffer] #$type; sdp:\n$modifiedSdp');
    return setRemoteDescription(
      rtc.RTCSessionDescription(modifiedSdp, 'offer'),
    );
  }

  /// Sets the answer session description.
  Future<Result<void>> setRemoteAnswer(
    String remoteAnswerSdp,
  ) async {
    final modifiedSdp = sdpEditor.edit(Sdp.remoteAnswer(remoteAnswerSdp));
    _logger.v(() => '[setRemoteAnswer] #$type; sdp:\n$modifiedSdp');
    return setRemoteDescription(
      rtc.RTCSessionDescription(modifiedSdp, 'answer'),
    );
  }

  /// Sets the remote description and adds any pending ice candidates.
  Future<Result<void>> setRemoteDescription(
    rtc.RTCSessionDescription sd,
  ) {
    return _candidateLock.synchronized(() async {
      try {
        await pc.setRemoteDescription(sd);
      } catch (e, stk) {
        return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
      }

      final pending = List<rtc.RTCIceCandidate>.of(_pendingCandidates);
      _pendingCandidates.clear();
      for (final candidate in pending) {
        try {
          await pc.addCandidate(candidate);
        } catch (e) {
          _logger.w(
            () =>
                '[setRemoteDescription] #$type; dropping candidate '
                '${candidate.candidate}; failed: $e',
          );
        }
      }

      return const Result.success(null);
    });
  }

  //Sets the local description
  Future<Result<void>> setLocalDescription(
    rtc.RTCSessionDescription description,
  ) async {
    try {
      final result = await pc.setLocalDescription(description);
      return Result.success(result);
    } catch (e, stk) {
      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }

  /// Rolls back the local description to the stable state if the peer
  /// connection is currently in the `have-local-offer` signaling state.
  Future<Result<void>> rollbackLocalDescription() async {
    try {
      final state = pc.signalingState;
      if (state != rtc.RTCSignalingState.RTCSignalingStateHaveLocalOffer) {
        return const Result.success(null);
      }

      await pc.setLocalDescription(
        rtc.RTCSessionDescription('', 'rollback'),
      );

      return const Result.success(null);
    } catch (e, stk) {
      _logger.w(
        () => '[rollbackLocalDescription] #$type; failed: $e',
      );

      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }

  /// Adds an ice candidate to the peer connection.
  ///
  /// If the remote description has not been set yet, the candidate cannot be
  /// applied immediately, so it is buffered in [_pendingCandidates] and flushed
  /// by [setRemoteDescription].
  Future<Result<AddIceCandidateResult>> addIceCandidate(
    rtc.RTCIceCandidate candidate,
  ) {
    return _candidateLock.synchronized(() async {
      try {
        final remoteDescription = await pc.getRemoteDescription();
        if (remoteDescription == null) {
          _pendingCandidates.add(candidate);
          return const Result.success(AddIceCandidateResult.buffered);
        }
        await pc.addCandidate(candidate);
        return const Result.success(AddIceCandidateResult.added);
      } catch (e, stk) {
        return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
      }
    });
  }

  /// Adds a local [rtc.MediaStreamTrack] with audio to the current connection.
  Future<Result<rtc.RTCRtpTransceiver>> addAudioTransceiver({
    required rtc.MediaStreamTrack track,
    List<rtc.RTCRtpEncoding>? encodings,
  }) async {
    try {
      final transceiver = await pc.addTransceiver(
        track: track,
        kind: rtc.RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: rtc.RTCRtpTransceiverInit(
          direction: rtc.TransceiverDirection.SendOnly,
          sendEncodings: encodings,
        ),
      );

      return Result.success(transceiver);
    } catch (e, stk) {
      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }

  /// Adds a local [rtc.MediaStreamTrack] with video to a given connection.
  ///
  /// The video is then sent in three different resolutions using simulcast.
  Future<Result<rtc.RTCRtpTransceiver>> addVideoTransceiver({
    required rtc.MediaStreamTrack track,
    List<rtc.RTCRtpEncoding>? encodings,
    rtc.RTCDegradationPreference? degradationPreference,
  }) async {
    try {
      final transceiver = await pc.addTransceiver(
        track: track,
        kind: rtc.RTCRtpMediaType.RTCRtpMediaTypeVideo,
        init: rtc.RTCRtpTransceiverInit(
          direction: rtc.TransceiverDirection.SendOnly,
          sendEncodings: encodings,
        ),
      );

      final params = transceiver.sender.parameters;
      params.degradationPreference =
          degradationPreference ??
          rtc.RTCDegradationPreference.MAINTAIN_FRAMERATE;
      await transceiver.sender.setParameters(params);

      return Result.success(transceiver);
    } catch (e, stk) {
      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }

  /// Checks if the `RTCPeerConnection` is healthy.
  /// It checks the ICE connection state and the peer connection state.
  /// A `failed` or `closed` state is considered unhealthy.
  bool isHealthy() {
    const failedStates = {
      rtc.RTCIceConnectionState.RTCIceConnectionStateFailed,
      rtc.RTCIceConnectionState.RTCIceConnectionStateClosed,
      rtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed,
      rtc.RTCPeerConnectionState.RTCPeerConnectionStateClosed,
    };

    final iceState = pc.iceConnectionState;
    final connectionState = pc.connectionState;
    return !failedStates.contains(iceState) &&
        !failedStates.contains(connectionState);
  }

  /// Whether both ICE and the connection itself are connected.
  bool isConnected() {
    final iceState = pc.iceConnectionState;
    return (iceState ==
                rtc.RTCIceConnectionState.RTCIceConnectionStateConnected ||
            iceState ==
                rtc.RTCIceConnectionState.RTCIceConnectionStateCompleted) &&
        pc.connectionState ==
            rtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected;
  }

  void _initRtcCallbacks() {
    pc
      ..onAddStream = _onAddStream
      ..onRemoveStream = _onRemoveStream
      ..onAddTrack = _onAddTrack
      ..onTrack = _onTrack
      ..onRemoveTrack = _onRemoveTrack
      ..onIceCandidate = _onIceCandidate
      ..onIceConnectionState = _onIceConnectionState
      ..onIceGatheringState = _onIceGatheringState
      ..onConnectionState = _onConnectionState
      ..onRenegotiationNeeded = _onRenegotiationNeeded;
  }

  void _dropRtcCallbacks() {
    pc
      ..onAddStream = null
      ..onRemoveStream = null
      ..onAddTrack = null
      ..onTrack = null
      ..onRemoveTrack = null
      ..onIceCandidate = null
      ..onIceConnectionState = null
      ..onRenegotiationNeeded = null
      ..onIceGatheringState = null
      ..onSignalingState = null
      ..onConnectionState = null
      ..onDataChannel = null;
  }

  void _onAddStream(rtc.MediaStream stream) {
    _logger.v(() => '[onAddStream] stream.id: ${stream.id}');
    onStreamAdded?.call(this, stream);
  }

  void _onRemoveStream(rtc.MediaStream stream) {
    _logger.v(() => '[onRemoveStream] stream.id: ${stream.id}');
  }

  void _onAddTrack(rtc.MediaStream stream, rtc.MediaStreamTrack track) {
    _logger.v(
      () =>
          '[onAddTrack] stream.id: ${stream.id}, track.id: ${track.id}, '
          'track.kind: ${track.kind}',
    );
  }

  void _onTrack(rtc.RTCTrackEvent event) {
    _logger.v(
      () => '[onTrack] event: $event',
    );
    onTrack?.call(this, event);
  }

  void _onRemoveTrack(rtc.MediaStream stream, rtc.MediaStreamTrack track) {
    _logger.v(
      () =>
          '[onRemoveTrack] stream.id: ${stream.id}, track.id: ${track.id}, '
          'track.kind: ${track.kind}',
    );
  }

  void _onIceCandidate(rtc.RTCIceCandidate iceCandidate) {
    if (iceCandidate.candidate?.isNotEmpty ?? false) {
      _localCandidatesGathered++;
      _cancelNoLocalCandidatesTimer();
    }
    onIceCandidate?.call(this, iceCandidate);
  }

  void _onIceGatheringState(rtc.RTCIceGatheringState state) {
    _logger.v(() => '[onIceGatheringState] #$type; state: $state');

    switch (state) {
      case rtc.RTCIceGatheringState.RTCIceGatheringStateGathering:
        _localCandidatesGathered = 0;
        _iceGatheringComplete = false;
        _cancelNoLocalCandidatesTimer();
      case rtc.RTCIceGatheringState.RTCIceGatheringStateComplete:
        _iceGatheringComplete = true;
        if (_localCandidatesGathered > 0 || _iceHasEverConnected) return;
        if (_recoveryStopped) return;

        _logger.v(
          () =>
              '[onIceGatheringState] #$type; complete without local '
              'candidates, waiting for a late one',
        );
        _noLocalCandidatesTimer?.cancel();
        _noLocalCandidatesTimer = Timer(
          noLocalCandidatesGracePeriod,
          _onNoLocalCandidatesTimeout,
        );
      case rtc.RTCIceGatheringState.RTCIceGatheringStateNew:
        break;
    }
  }

  void _onNoLocalCandidatesTimeout() {
    _noLocalCandidatesTimer = null;
    if (!hasNoLocalCandidates || _iceHasEverConnected || _recoveryStopped) {
      return;
    }

    _logger.w(
      () => '[onIceGatheringState] #$type; no local candidates gathered',
    );
    onReconnectionNeeded?.call(
      this,
      SfuReconnectionStrategy.rejoin,
      ReconnectionNeededReason.noLocalCandidates,
    );
  }

  void _cancelNoLocalCandidatesTimer() {
    _noLocalCandidatesTimer?.cancel();
    _noLocalCandidatesTimer = null;
  }

  void _onIceConnectionState(rtc.RTCIceConnectionState state) {
    _logger.v(() => '[onIceConnectionState] state: $state');

    onIceConnectionStateUpdated?.call(state);

    final isConnected =
        state == rtc.RTCIceConnectionState.RTCIceConnectionStateConnected ||
        state == rtc.RTCIceConnectionState.RTCIceConnectionStateCompleted;
    if (isConnected && !_iceHasEverConnected) {
      _iceHasEverConnected = true;
      _cancelNoLocalCandidatesTimer();
      onIceConnected?.call(this);
    }

    if (_recoveryStopped) {
      _logger.v(
        () => '[onIceConnectionState] #$type; $state ignored, leaving',
      );
      return;
    }

    if (!_iceHasEverConnected && _onIceStateBeforeConnected(state)) return;

    switch (state) {
      case rtc.RTCIceConnectionState.RTCIceConnectionStateFailed:
        // in the `failed` state, we try to restart ICE immediately
        _logger.i(() => 'restartICE due to failed connection');
        _tryRestartIce();
        break;
      case rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected:
        // in the `disconnected` state, we schedule a restartICE() after a delay
        // as the pc might recover the connection in the meantime
        _logger.i(() => 'disconnected connection, scheduling restartICE');
        iceRestartTimeout?.cancel();
        iceRestartTimeout = Timer(iceRestartDelay, () {
          final currentState = pc.iceConnectionState;
          if (currentState ==
                  rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected ||
              currentState ==
                  rtc.RTCIceConnectionState.RTCIceConnectionStateFailed) {
            _tryRestartIce();
          }
        });
        break;
      case rtc.RTCIceConnectionState.RTCIceConnectionStateConnected:
      case rtc.RTCIceConnectionState.RTCIceConnectionStateCompleted:
        // in the `connected` state, we clear the ice restart timeout if it exists
        _logger.i(() => 'connected connection, canceling restartICE');
        iceRestartTimeout?.cancel();
        iceRestartTimeout = null;
      default:
        break;
    }
  }

  /// Handles [state] while ICE has never connected, and returns whether it
  /// did. An ICE restart cannot help a connection that was never made, so a
  /// failure asks for a rejoin instead. A disconnect may still recover, so it
  /// asks for one only if ICE is still disconnected after twice
  /// [iceRestartDelay].
  bool _onIceStateBeforeConnected(rtc.RTCIceConnectionState state) {
    switch (state) {
      case rtc.RTCIceConnectionState.RTCIceConnectionStateFailed:
        _logger.i(
          () => '[onIceConnectionState] #$type; failed before connected',
        );
        iceRestartTimeout?.cancel();
        iceRestartTimeout = null;
        onReconnectionNeeded?.call(
          this,
          SfuReconnectionStrategy.rejoin,
          ReconnectionNeededReason.iceNeverConnected,
        );
        return true;
      case rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected:
        _logger.i(
          () => '[onIceConnectionState] #$type; disconnected before connected',
        );
        iceRestartTimeout?.cancel();
        iceRestartTimeout = Timer(iceRestartDelay * 2, () {
          if (_iceHasEverConnected ||
              pc.iceConnectionState !=
                  rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected) {
            return;
          }
          onReconnectionNeeded?.call(
            this,
            SfuReconnectionStrategy.rejoin,
            ReconnectionNeededReason.iceNeverConnected,
          );
        });
        return true;
      default:
        return false;
    }
  }

  void _onConnectionState(rtc.RTCPeerConnectionState state) {
    onConnectionStateUpdated?.call(state);

    if (state == rtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed &&
        _recoveryStopped) {
      _logger.v(() => '[onConnectionState] state: $state, leaving');
    } else if (state ==
        rtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
      _logger.w(() => '[onConnectionState] state: $state');
      if (!_iceHasEverConnected) {
        // The failure is reported here; the disconnected watchdog would
        // report it again.
        iceRestartTimeout?.cancel();
        iceRestartTimeout = null;
      }
      // A failed connection asks for new peer connections.
      onReconnectionNeeded?.call(
        this,
        SfuReconnectionStrategy.rejoin,
        _iceHasEverConnected
            ? ReconnectionNeededReason.connectionFailed
            : ReconnectionNeededReason.iceNeverConnected,
      );
    } else {
      _logger.v(() => '[onConnectionState] state: $state');
    }
  }

  void _onRenegotiationNeeded() {
    if (_isReconnecting) {
      _logger.i(
        () =>
            '[onRenegotiationNeeded] suppressed — reconnect in progress for '
            '$type, will renegotiate explicitly after reconnect',
      );
      return;
    }

    _logger.v(() => '[onRenegotiationNeeded] no args');
    onRenegotiationNeeded?.call(this);
  }

  Future<
    ({
      List<RtcStats> rtcStats,
      RtcPrintableStats printable,
      List<Map<String, dynamic>> rawStats,
    })
  >
  getStats() async {
    final stats = await pc.getStats();

    final rtcPrintableStats = stats.toPrintableRtcStats();
    final rawStats = stats.toRawStats();
    final rtcStats = stats
        .map((report) => report.toRtcStats())
        .where((element) => element != null)
        .cast<RtcStats>()
        .toList();

    return (
      rtcStats: rtcStats,
      printable: rtcPrintableStats,
      rawStats: rawStats,
    );
  }

  @override
  Future<void> dispose() async {
    _logger.d(() => '[dispose] no args');
    _dropRtcCallbacks();
    iceRestartTimeout?.cancel();
    iceRestartTimeout = null;
    _cancelNoLocalCandidatesTimer();
    onStreamAdded = null;
    onRenegotiationNeeded = null;
    onReconnectionNeeded = null;
    onIceConnected = null;
    onIceCandidate = null;
    onTrack = null;
    onIceConnectionStateUpdated = null;
    onConnectionStateUpdated = null;
    _pendingCandidates.clear();
    await pc.dispose();
    return await super.dispose();
  }
}

extension on rtc.RTCSessionDescription {
  rtc.RTCSessionDescription copyWith({
    String? type,
    String? sdp,
  }) {
    return rtc.RTCSessionDescription(
      sdp ?? this.sdp,
      type ?? this.type,
    );
  }
}
