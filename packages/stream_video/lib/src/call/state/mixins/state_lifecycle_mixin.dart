import 'package:state_notifier/state_notifier.dart';

import '../../../../stream_video.dart';
import '../../../models/call_joined_data.dart';
import '../../../utils/collection_changes.dart';

final _logger = taggedLogger(tag: 'SV:CallState:Lifecycle');

mixin StateLifecycleMixin on StateNotifier<CallState> {
  void _logWithState(String methodName, [String? params]) {
    _logger.logConditional((priority) {
      switch (priority) {
        case Priority.verbose:
          final stateInfo = ', state: $state';
          return params != null
              ? '[$methodName] $params$stateInfo'
              : '[$methodName]$stateInfo';
        case Priority.debug:
          return params != null ? '[$methodName] $params' : '[$methodName]';
        default:
          return null;
      }
    });
  }

  void lifecycleUpdateUserId(
    String userId,
  ) {
    _logWithState('lifecycleUpdateUserId', 'userId: $userId');
    state = state.copyWith(
      currentUserId: userId,
      status: CallStatus.idle(),
      sessionId: '',
      callParticipants: const [],
    );
  }

  void lifecycleCallAccepted({bool accepted = true}) {
    final status = state.status;
    if (status is! CallStatusIncoming || status.acceptedByMe == accepted) {
      _logger.w(
        () => '[lifecycleCallAccepted] rejected (invalid status): $status',
      );
      return;
    }
    state = state.copyWith(
      status: CallStatus.incoming(acceptedByMe: accepted),
    );
  }

  void updateFromCallReceivedData(
    CallReceivedData data, {
    bool ringing = false,
    bool notify = false,
    bool video = false,
  }) {
    _logWithState(
      'lifecycleCallReceived',
      'ringing: $ringing, notify: $notify',
    );

    // Only update call participants if the call is not already joined
    // After joining sync participants only from SFU events
    final callParticipants = state.status.isAlreadyJoined
        ? state.callParticipants
        : data.metadata.toCallParticipants(state);

    state = state
        .copyWith(
          status: data.toCallStatus(state: state, ringing: ringing),
          isRingingWithVideo: ringing ? video : null,
          isBackstage: data.metadata.details.backstage,
          isRecording: data.metadata.details.recording,
          isTranscribing: data.metadata.details.transcribing,
          isCaptioning: data.metadata.details.captioning,
          isBroadcasting: data.metadata.details.broadcasting,
          blockedUserIds: changedOrNull(
            state.blockedUserIds,
            data.metadata.details.blockedUserIds.toList(),
          ),
          createdAt: data.metadata.details.createdAt,
          updatedAt: data.metadata.details.updatedAt,
          startsAt: data.metadata.details.startsAt,
          endedAt: data.metadata.details.endedAt,
          createdByUser: data.metadata.details.createdBy,
          custom: changedOrNull(state.custom, data.metadata.details.custom),
          egress: data.metadata.details.egress,
          rtmpIngress: data.metadata.details.rtmpIngress,
          settings: data.metadata.settings,
          ownCapabilities: changedOrNull(
            state.ownCapabilities,
            data.metadata.details.ownCapabilities.toList(),
          ),
          callParticipants: callParticipants,
          callMembers: changedOrNull(
            state.callMembers,
            data.metadata.toCallMembers(),
          ),
        )
        .copyWithSessionTimes(data.metadata.session);
  }

  void updateFromCallCreatedData(
    CallCreatedData data, {
    required CallConnectOptions callConnectOptions,
    bool ringing = false,
    bool video = false,
  }) {
    _logWithState('lifecycleCallCreated', 'ringing: $ringing');

    final newState = state.copyFromMetadata(data.metadata);

    state = newState.copyWith(
      status: data.toCallStatus(state: newState, ringing: ringing),
      callParticipants: data.metadata.toCallParticipants(newState),
      isRingingFlow: ringing,
      isRingingWithVideo: ringing ? video : null,
      audioOutputDevice: callConnectOptions.audioOutputDevice,
      audioInputDevice: callConnectOptions.audioInputDevice,
      videoInputDevice: callConnectOptions.videoInputDevice,
    );
  }

  void lifecycleCallRinging(
    CallRingingData data,
  ) {
    _logWithState('lifecycleCallRinging');

    final ringId = data.ringId;
    final newState = ringId == null
        ? state.copyFromMetadata(data.metadata)
        : state.copyWithRingId(ringId).copyFromMetadata(data.metadata);

    state = newState.copyWith(
      status: data.toCallStatus(state: newState),
      isRingingFlow: data.ringing,
      ownCapabilities: changedOrNull(
        newState.ownCapabilities,
        data.metadata.details.ownCapabilities.toList(),
      ),
      callParticipants: data.metadata.toCallParticipants(newState),
    );
  }

  /// Whether a ring event has set the ring id since it was last cleared. The
  /// native call screen's id can then be older, so it no longer fills in.
  bool _ringIdFromRingEvent = false;

  /// Takes the id of a newer ring of the call, from a ring event: it replaces
  /// the one held, and a ring that carried none clears it, since sending no id
  /// falls back safely on the server while an older ring's id does not.
  void updateRingIdFromRing(String? ringId) {
    _ringIdFromRingEvent = true;
    if (ringId == state.ringId) return;
    _logWithState('updateRingIdFromRing', 'ringId: $ringId');
    state = state.copyWithRingId(ringId);
  }

  /// Keeps [ringId], from a response to a request that rang, as the id of the
  /// call's latest ring. A response without one sent no ring and keeps it.
  void updateRingId(String? ringId) {
    if (ringId == null || ringId == state.ringId) return;
    _logWithState('updateRingId', 'ringId: $ringId');
    state = state.copyWithRingId(ringId);
  }

  /// Keeps [ringId] only when the call holds no ring id and no ring event has
  /// set one. For an id from the native call screen or a push: Android shows a
  /// cid once, so its call keeps the first ring's id, while the ring event
  /// carries the latest, or none when it cleared it.
  void fillRingId(String? ringId) {
    if (ringId == null || state.ringId != null || _ringIdFromRingEvent) return;
    _logWithState('fillRingId', 'ringId: $ringId');
    state = state.copyWithRingId(ringId);
  }

  /// Forgets the id of the call's ring, as the call is left.
  void clearRingId() {
    _ringIdFromRingEvent = false;
    if (state.ringId == null) return;
    _logWithState('clearRingId');
    state = state.copyWithRingId(null);
  }

  void lifecycleCallJoining() {
    _logWithState('lifecycleCallJoining');

    state = state.copyWith(
      status: CallStatus.joining(),
    );
  }

  void lifecycleCallJoined(
    CallJoinedData data, {
    CallConnectOptions? callConnectOptions,
  }) {
    final status = state.status.isJoining ? CallStatus.joined() : state.status;
    _logWithState('lifecycleCallJoined', 'newStatus: $status');

    final newState = state.copyFromMetadata(data.metadata);

    state = newState.copyWith(
      status: status,
      ownCapabilities: changedOrNull(
        newState.ownCapabilities,
        data.metadata.details.ownCapabilities.toList(),
      ),
      callParticipants: data.metadata.toCallParticipants(newState),
      audioOutputDevice: callConnectOptions?.audioOutputDevice,
      audioInputDevice: callConnectOptions?.audioInputDevice,
      videoInputDevice: callConnectOptions?.videoInputDevice,
    );
  }

  void lifecycleCallReconnectingFailed() {
    _logWithState('lifecycleCallReconnectingFailed');

    state = state.copyWith(
      status: CallStatus.reconnectingFailed(),
    );
  }

  void lifecycleCallDisconnected({DisconnectReason? reason}) {
    if (state.status.isDisconnected) {
      _logger.i(
        () => '[lifecycleCallDisconnected] already disconnected',
      );

      return;
    }

    _logWithState('lifecycleCallDisconnected', 'reason: $reason');

    state = state.copyWith(
      status: CallStatus.disconnected(
        reason ?? const DisconnectReason.left(),
      ),
      sessionId: '',
      callParticipants: const [],
    );
  }

  /// Reports the call connecting, or reconnecting with [strategy].
  ///
  /// [attempt] and [phase] only apply to a reconnect, the one strategy that
  /// reports them.
  void lifecycleCallConnecting({
    required int attempt,
    SfuReconnectionStrategy? strategy,
    CallReconnectPhase phase = CallReconnectPhase.joining,
  }) {
    _logWithState('lifecycleCallConnectingAction');
    final CallStatus status;

    if (strategy == SfuReconnectionStrategy.migrate) {
      status = CallStatus.migrating();
    } else if (strategy != SfuReconnectionStrategy.unspecified) {
      status = CallStatus.reconnecting(
        attempt,
        isFastReconnectAttempt: strategy == SfuReconnectionStrategy.fast,
        phase: phase,
      );
    } else {
      status = CallStatus.connecting();
    }
    state = state.copyWith(
      status: status,
    );
  }

  /// Moves a reconnect in progress to [phase], leaving its attempt and
  /// strategy as they are.
  ///
  /// Does nothing unless the call is reconnecting: what the network does after
  /// the call connected again, or left, is not the reconnect's to report.
  void lifecycleCallReconnectPhase(CallReconnectPhase phase) {
    final status = state.status;
    if (status is! CallStatusReconnecting || status.phase == phase) return;

    _logWithState('lifecycleCallReconnectPhase', 'phase: ${phase.name}');
    state = state.copyWith(
      status: CallStatus.reconnecting(
        status.attempt,
        isFastReconnectAttempt: status.isFastReconnectAttempt,
        phase: phase,
      ),
    );
  }

  void lifecycleCallSessionStart({
    required String sessionId,
  }) {
    _logWithState('lifecycleCallSessionStart');
    state = state.copyWith(
      sessionId: sessionId,
    );
  }

  void lifecycleCallConnected() {
    if (state.status.isDisconnected) {
      _logger.w(
        () => '[lifecycleCallConnected] rejected (call is disconnected)',
      );
      return;
    }

    _logWithState('lifecycleCallConnected');
    state = state.copyWith(
      status: CallStatus.connected(),
    );
  }

  Future<Result<None>> validateUserId(String currentUserId) async {
    final stateUserId = state.currentUserId;
    if (currentUserId.isEmpty) {
      return failureWithError('no userId');
    }

    if (stateUserId.isEmpty || stateUserId != currentUserId) {
      lifecycleUpdateUserId(currentUserId);
    }

    return const Result.success(none);
  }
}

extension on CallMetadata {
  List<CallParticipantState> toCallParticipants(CallState state) {
    final result = <CallParticipantState>[];

    final currentBySessionId = {
      for (final it in state.callParticipants) it.sessionId: it,
    };

    for (final participant in session.participants.values) {
      final userId = participant.userId;
      final sessionId = participant.userSessionId;
      final user = users[userId];
      var currentState = currentBySessionId[sessionId];
      if (currentState?.userId != userId) currentState = null;

      final isLocal =
          state.currentUserId == userId && state.sessionId == sessionId;

      result.add(
        currentState?.copyWith(
              roles: user?.roles ?? [participant.role],
              name: user?.name ?? '',
              custom: user?.custom ?? {},
              customData: user?.custom ?? {},
              image: user?.image ?? '',
              sessionId: sessionId,
              isLocal: isLocal,
              isOnline: !isLocal,
            ) ??
            CallParticipantState(
              userId: userId,
              roles: user?.roles ?? [participant.role],
              name: user?.name ?? '',
              custom: user?.custom ?? {},
              customData: user?.custom ?? {},
              image: user?.image ?? '',
              sessionId: participant.userSessionId,
              trackIdPrefix: '',
              isLocal: isLocal,
              isOnline: !isLocal,
            ),
      );
    }

    return result;
  }
}

extension on CallCreatedData {
  CallStatus toCallStatus({
    required CallState state,
    required bool ringing,
  }) {
    final status = state.status;
    final createdByMe = state.currentUserId == metadata.details.createdBy.id;

    if (ringing && !status.isOutgoing && createdByMe) {
      return CallStatus.outgoing();
    } else if (ringing && !status.isIncoming && !createdByMe) {
      return CallStatus.incoming();
    } else {
      return status;
    }
  }
}

extension on CallReceivedData {
  CallStatus toCallStatus({
    required CallState state,
    required bool ringing,
  }) {
    final status = state.status;
    final createdByMe = state.currentUserId == metadata.details.createdBy.id;

    if (ringing && !status.isOutgoing && createdByMe) {
      return CallStatus.outgoing();
    } else if (ringing && !status.isIncoming && !createdByMe) {
      return CallStatus.incoming();
    } else {
      return status;
    }
  }
}

extension on CallRingingData {
  CallStatus toCallStatus({
    required CallState state,
  }) {
    final status = state.status;
    final createdByMe = state.currentUserId == metadata.details.createdBy.id;
    if (ringing && !status.isOutgoing && createdByMe) {
      return CallStatus.outgoing();
    } else if (ringing && !status.isIncoming && !createdByMe) {
      return CallStatus.incoming();
    } else {
      return status;
    }
  }
}
