// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:async';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

import '../../../call_participants/call_participants.dart';
import 'picture_in_picture_configuration.dart';

/// A widget that handles the picture-in-picture mode on iOS.
/// If you are implementing custom call content widget and want to include PiP support
/// add this widget to your widget tree.
/// ```dart
///   StreamCallContainer(
///     call: widget.call,
///     callContentBuilder: (
///         BuildContext context,
///         Call call,
///         CallState callState,
///         ) {
///       return Stack(
///         children: [
///           StreamPictureInPictureUiKitView(call: call),
///           /// YOUR CUSTOM WIDGET
///         ],
///       );
///     },
///   );
/// ```
///
/// On iOS, **multitasking camera access** must be enabled to allow the user's
/// camera to remain active while the app is in the background.
///
/// If multitasking camera access is enabled, setting `includeLocalParticipantVideo`
/// to `true` allows the local camera feed to be used in PiP mode (`true` by default).
///
/// For more details, visit:
/// https://getstream.io/video/docs/flutter/advanced/picture_in_picture/
class StreamPictureInPictureUiKitView extends StatefulWidget {
  const StreamPictureInPictureUiKitView({
    super.key,
    required this.call,
    @Deprecated(
      'Pass PictureInPictureConfiguration [pictureInPictureConfiguration] instead',
    )
    this.configuration,
    this.pictureInPictureConfiguration,
    @Deprecated(
      'Pass PictureInPictureConfiguration [pictureInPictureConfiguration] instead',
    )
    this.participantSort,
  }) : assert(
         configuration != null || pictureInPictureConfiguration != null,
         'Either configuration or pictureInPictureConfiguration must be provided',
       );

  final Call call;
  final PictureInPictureConfiguration? pictureInPictureConfiguration;
  @Deprecated('Use [pictureInPictureConfiguration.sort] instead')
  final CallParticipantSort<CallParticipantState>? participantSort;
  @Deprecated('Use [pictureInPictureConfiguration.iOSPiPConfiguration] instead')
  final IOSPictureInPictureConfiguration? configuration;

  @override
  State<StreamPictureInPictureUiKitView> createState() =>
      _StreamPictureInPictureUiKitViewState();
}

class _StreamPictureInPictureUiKitViewState
    extends State<StreamPictureInPictureUiKitView>
    with WidgetsBindingObserver {
  static const _idCallState = 2;
  static const _idCallEnded = 3;

  static const MethodChannel _channel = MethodChannel(
    'stream_video_flutter_pip',
  );

  late final _logger = taggedLogger(tag: 'SV:PictureInPictureUiKitView');

  final Subscriptions _subscriptions = Subscriptions();

  // The native side handles the channel only once the platform view is
  // created, which happens after the first participants have been emitted.
  // Until then the participant to send waits in [_pendingParticipant].
  bool _isViewCreated = false;

  ({Map<String, Object?> arguments, rtc.MediaStreamTrack? mediaTrack})?
  _pendingParticipant;

  /// The native window's place in the call's viewport registry.
  ///
  /// It draws one participant's track at a time, like any other viewport, and
  /// is the one still drawing once the app is backgrounded.
  late ViewportHandle _viewport = widget.call.viewportVisibility.attach();

  bool _isInBackground = false;

  // What the last `updateParticipant` sent, so an unchanged participant is not
  // sent again on every emission. The track is compared by identity: one
  // rebuilt by a rejoin or a migration keeps its id, and the native side only
  // swaps to it when sent again.
  ({Map<String, Object?> arguments, rtc.MediaStreamTrack? mediaTrack})?
  _lastSentParticipant;

  // The tracks [_disableTracksInBackground] turned off, so the same ones are
  // turned back on. The participants can look different by the time the app
  // is back: one whose subscription lapsed in the background, or who turned
  // their camera off and on again, would otherwise be left with a disabled
  // track and a black tile.
  final _tracksDisabledInBackground =
      <({String trackIdPrefix, SfuTrackTypeVideo trackType})>{};

  // The tracks the window was given while the app was not active. The native
  // side turns off the one picture-in-picture moves away from and leaves
  // turning it back on to this widget, which does it with the app rather than
  // when the window closes: closed in the background, it would decode with
  // nobody watching.
  final _tracksShownInPictureInPicture =
      <({String trackIdPrefix, SfuTrackTypeVideo trackType})>{};

  // The track the window holds. The native side keeps it until the call ends,
  // across trips to the foreground and through updates without a track, and
  // turns it off once given another one while picture-in-picture is open.
  // Kept past resuming so a track shown in an earlier trip is turned back on
  // when the window moves away from it.
  ({String trackIdPrefix, SfuTrackTypeVideo trackType})?
  _trackInPictureInPicture;

  Future<void> _handleParticipantsChange(
    List<CallParticipantState> callParticipants,
    bool includeLocalParticipantVideo,
  ) async {
    final pipParticipant = _selectPipParticipant(
      callParticipants,
      includeLocalParticipantVideo,
    );
    if (pipParticipant == null) {
      // Nobody to draw, so nothing to hold a track for, nor anyone left to
      // give the window once it exists.
      _viewport.release();
      _pendingParticipant = null;
      return;
    }

    final trackType = _pipTrackType(pipParticipant);
    final videoTrack = widget.call.getTrack(
      pipParticipant.trackIdPrefix,
      trackType,
    );

    // Reported while hidden only: the Flutter tiles go off screen when the app
    // is backgrounded, which is exactly when this window is the one watched.
    if (_isInBackground) _reportViewport(pipParticipant, trackType);

    if (videoTrack == null &&
        (pipParticipant.isVideoEnabled ||
            pipParticipant.isScreenShareEnabled)) {
      // The track has not arrived yet. In the background the report above is
      // what asks for it; the state change it causes comes back through here.
      return;
    }

    // Without a track the native side keeps drawing the one it holds.
    if (videoTrack != null) {
      final shownTrack = (
        trackIdPrefix: pipParticipant.trackIdPrefix,
        trackType: trackType,
      );
      // Picture-in-picture can be open from as soon as the app is not active.
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        _tracksShownInPictureInPicture.add(shownTrack);
        // The one the window moves away from, which the native side turns off.
        if (_trackInPictureInPicture case final previous?
            when previous != shownTrack) {
          _tracksShownInPictureInPicture.add(previous);
        }
      }
      _trackInPictureInPicture = shownTrack;
    }

    final arguments = _participantArguments(
      pipParticipant,
      videoTrack,
      trackType,
    );
    final mediaTrack = videoTrack?.mediaTrack;
    if (_lastSentParticipant case final last?
        when identical(last.mediaTrack, mediaTrack) &&
            const MapEquality<String, Object?>().equals(
              last.arguments,
              arguments,
            )) {
      _pendingParticipant = null;
      return;
    }

    _pendingParticipant = (arguments: arguments, mediaTrack: mediaTrack);
    await _sendPendingParticipant();
  }

  Future<void> _sendPendingParticipant() async {
    final participant = _pendingParticipant;
    if (!_isViewCreated || participant == null) return;
    _pendingParticipant = null;

    final call = widget.call;
    try {
      await _channel.invokeMethod('updateParticipant', participant.arguments);
    } on Exception catch (e) {
      // Left unrecorded, so the next emission sends it again.
      _logger.w(() => '[updateParticipant] failed: $e');
      return;
    }

    // Recorded only once delivered: one recorded before would not be sent
    // again until it changed, leaving the window without a participant.
    // Not once the call has ended meanwhile: the native side let go of it.
    if (!mounted ||
        call != widget.call ||
        call.state.value.status is CallStatusDisconnected) {
      return;
    }
    _lastSentParticipant = participant;
  }

  void _onPlatformViewCreated(int id) {
    _isViewCreated = true;
    unawaited(_sendPendingParticipant());
  }

  // Before the platform view exists the native side has no window to close.
  Future<void> _sendCallEnded() async {
    if (!_isViewCreated) return;
    try {
      await _channel.invokeMethod('callEnded');
    } on Exception catch (e) {
      _logger.w(() => '[callEnded] failed: $e');
    }
  }

  CallParticipantState? _selectPipParticipant(
    List<CallParticipantState> callParticipants,
    bool includeLocalParticipantVideo,
  ) {
    final participants = includeLocalParticipantVideo
        ? callParticipants
        : callParticipants.where((element) => !element.isLocal).toList();
    if (participants.isEmpty) return null;

    final sorted = List<CallParticipantState>.from(participants);
    final sort =
        widget.pictureInPictureConfiguration?.sort ??
        widget.participantSort ??
        CallParticipantSorts.pictureInPicture;
    mergeSort(sorted, compare: sort.compare);
    return sorted.first;
  }

  SfuTrackTypeVideo _pipTrackType(CallParticipantState participant) {
    final hasScreenShare =
        participant.isScreenShareEnabled &&
        participant.screenShareTrack != null;

    // Show screen share if:
    // 1. prioritise is true and screen share is available, OR
    // 2. video is disabled but screen share is available (fallback)
    final shouldShowScreenShare =
        hasScreenShare &&
        (widget.pictureInPictureConfiguration?.pipTrackPriority !=
                PipTrackPriority.camera ||
            !participant.isVideoEnabled);

    return shouldShowScreenShare
        ? SfuTrackType.screenShare
        : SfuTrackType.video;
  }

  void _reportViewport(
    CallParticipantState participant,
    SfuTrackTypeVideo trackType,
  ) {
    _viewport.report(
      ViewportTrack(
        userId: participant.userId,
        sessionId: participant.sessionId,
        trackIdPrefix: participant.trackIdPrefix,
        trackType: trackType,
      ),
      const ViewportMeasurement(
        visibility: ViewportVisibility.visible,
        dimension: RtcVideoDimensionPresets.h360_169,
        persistWhenHidden: true,
      ),
    );
  }

  Map<String, Object?> _participantArguments(
    CallParticipantState participant,
    RtcTrack? videoTrack,
    SfuTrackTypeVideo trackType,
  ) {
    final iOSConfiguration =
        widget.pictureInPictureConfiguration?.iOSPiPConfiguration;
    final legacyConfiguration = widget.configuration;

    return {
      'trackId': videoTrack?.mediaTrack.id,
      'name': participant.name.isEmpty ? participant.userId : participant.name,
      'imageUrl': participant.image,
      'isAudioEnabled': participant.isAudioEnabled,
      'isVideoEnabled':
          videoTrack != null && _isPublishing(participant, trackType),
      'connectionQuality': participant.connectionQuality.name,
      'showParticipantName':
          iOSConfiguration?.showParticipantName ??
          legacyConfiguration?.showParticipantName,
      'showMicrophoneIndicator':
          iOSConfiguration?.showMicrophoneIndicator ??
          legacyConfiguration?.showMicrophoneIndicator,
      'showConnectionQualityIndicator':
          iOSConfiguration?.showConnectionQualityIndicator ??
          legacyConfiguration?.showConnectionQualityIndicator,
    };
  }

  void _subscribeToCallEvents() {
    if (widget.call.state.value.status is CallStatusDisconnected) {
      return;
    }

    // Follows the participant list, so a status-only state change does not
    // re-run the sort.
    _subscriptions.add(
      _idCallState,
      widget.call.participantsStream.listen(
        (callParticipants) {
          if (widget.call.state.value.status is CallStatusDisconnected) {
            return;
          }

          _handleParticipantsChange(
            callParticipants,
            (widget
                        .pictureInPictureConfiguration
                        ?.iOSPiPConfiguration
                        .includeLocalParticipantVideo ??
                    widget.configuration?.includeLocalParticipantVideo ??
                    true) &&
                widget.call.state.value.iOSMultitaskingCameraAccessEnabled,
          );
        },
      ),
    );
  }

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);

    _listenForCallEnded();
    // Picture-in-picture can start from inline before the app is paused, so
    // the window is given its participant in the foreground too. It then
    // opens in the shape of that participant's video.
    _subscribeToCallEvents();

    super.initState();
  }

  @override
  void didUpdateWidget(covariant StreamPictureInPictureUiKitView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.call == oldWidget.call) return;

    // The tracks turned off in the background belong to the previous call.
    _restoreTracksFromBackground(oldWidget.call);
    _trackInPictureInPicture = null;

    // Everything here was taken from the call it was given: the handle belongs
    // to that call's registry, and the listeners to its state.
    _viewport.dispose();
    _viewport = widget.call.viewportVisibility.attach();

    // The platform view stays, so [_isViewCreated] does too.
    _lastSentParticipant = null;
    _pendingParticipant = null;
    _subscriptions.cancelAll();
    _listenForCallEnded();
    _subscribeToCallEvents();
  }

  void _listenForCallEnded() {
    _subscriptions.add(
      _idCallEnded,
      widget.call.state.listen(
        (state) async {
          if (state.status is CallStatusDisconnected) {
            // The native side lets go of its track when the call ends.
            _lastSentParticipant = null;
            _pendingParticipant = null;
            _trackInPictureInPicture = null;
            await _sendCallEnded();
          }
        },
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        _isInBackground = false;
        // The tiles are back on screen and ask for what they draw.
        _viewport.release();
        _restoreTracksFromBackground(widget.call);
        break;
      case AppLifecycleState.paused:
        _isInBackground = true;
        _disableTracksInBackground();
        // Subscribed again so the participants are replayed, and the window
        // reports its participant as a viewport now that the tiles are hidden.
        _subscribeToCallEvents();

        // Check status with a small delay to catch the race condition where
        // the call disconnects at nearly the same time as backgrounding
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!mounted) return;
          if (widget.call.state.value.status is CallStatusDisconnected) {
            unawaited(_sendCallEnded());
          }
        });
        break;
      default:
        break;
    }
  }

  // When app goes to background disable video tracks of all participants
  // except speaking ones to save bandwidth and resources. The one shown in
  // PiP is kept enabled by the native side.
  void _disableTracksInBackground() {
    for (final participant in widget.call.state.value.callParticipants) {
      // Do not disable video track of speaking participant
      if (participant.isSpeaking) continue;

      _disableTrackInBackground(participant, SfuTrackType.video);
      _disableTrackInBackground(participant, SfuTrackType.screenShare);
    }
  }

  void _disableTrackInBackground(
    CallParticipantState participant,
    SfuTrackTypeVideo trackType,
  ) {
    if (!_isPublishing(participant, trackType)) return;

    final trackState = participant.publishedTracks[trackType];
    final isSubscribed =
        trackState is RemoteTrackState && trackState.subscribed;
    if (!isSubscribed && !participant.isLocal) return;

    final track = widget.call.getTrack(participant.trackIdPrefix, trackType);
    if (track == null || !track.mediaTrack.enabled) return;

    track.mediaTrack.enabled = false;
    _tracksDisabledInBackground.add((
      trackIdPrefix: participant.trackIdPrefix,
      trackType: trackType,
    ));
  }

  // Re-enable the tracks disabled in background when app comes back to
  // foreground, looked up again in case a track was replaced meanwhile.
  void _restoreTracksFromBackground(Call call) {
    final localParticipant = call.state.value.localParticipant;

    for (final (:trackIdPrefix, :trackType) in {
      ..._tracksDisabledInBackground,
      ..._tracksShownInPictureInPicture,
    }) {
      // A local track turned off meanwhile, such as the camera the LLC stops
      // in the background, is left to the LLC: it only recreates a stopped
      // track it finds disabled.
      if (localParticipant case final local?
          when local.trackIdPrefix == trackIdPrefix &&
              !_isPublishing(local, trackType)) {
        continue;
      }

      call.getTrack(trackIdPrefix, trackType)?.mediaTrack.enabled = true;
    }
    _tracksDisabledInBackground.clear();
    _tracksShownInPictureInPicture.clear();
  }

  static bool _isPublishing(
    CallParticipantState participant,
    SfuTrackTypeVideo trackType,
  ) => trackType.isScreenShare
      ? participant.isScreenShareEnabled
      : participant.isVideoEnabled;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _restoreTracksFromBackground(widget.call);
    _subscriptions.cancelAll();
    _viewport.dispose();
    _pendingParticipant = null;
    unawaited(_sendCallEnded());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UiKitView(
      viewType: 'stream-pip-view',
      onPlatformViewCreated: _onPlatformViewCreated,
    );
  }
}
