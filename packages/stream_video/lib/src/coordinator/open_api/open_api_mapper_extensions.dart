// ignore_for_file: unused_local_variable

import '../../models/call_cid.dart';
import '../../models/call_created_data.dart';
import '../../models/call_permission.dart';
import '../../models/call_ringing_data.dart';
import '../../models/call_settings.dart';
import '../models/coordinator_events.dart';
import 'event/event_type.dart';
import 'event/open_api_event.dart';
import 'open_api_extensions.dart';

extension WebsocketEventMapperExt on OpenApiEvent {
  /// Returns [CoordinatorEvent].
  CoordinatorEvent? toCoordinatorEvent() {
    switch (type) {
      case EventType.connectionOk:
        final event = connected!;
        return CoordinatorConnectedEvent(
          connectionId: event.connectionId,
          userId: event.me.id,
        );
      case EventType.healthCheck:
        return CoordinatorHealthCheckEvent(
          clientId: healthCheck!.connectionId,
        );
      case EventType.callCreated:
        final event = callCreated!;
        final call = event.call;
        return CoordinatorCallCreatedEvent(
          data: CallCreatedData(
            callCid: StreamCallCid(cid: call.cid),
            metadata: call.toCallMetadata(members: event.members),
          ),
          createdAt: event.createdAt,
        );
      case EventType.callMissed:
        final event = callMissed!;
        final call = event.call;
        return CoordinatorCallMissedEvent(
          callCid: StreamCallCid(cid: call.cid),
          sessionId: event.sessionId,
          createdAt: event.createdAt,
          members: event.members.map((it) => it.toCallMember()).toList(),
          metadata: call.toCallMetadata(members: event.members),
          callUser: event.user.toCallUser(),
        );
      case EventType.callRing:
        final event = callRing!;
        final call = event.call;
        return CoordinatorCallRingingEvent(
          data: CallRingingData(
            callCid: StreamCallCid(cid: call.cid),
            ringing: true,
            metadata: call.toCallMetadata(members: event.members),
            ringId: event.ringId,
          ),
          video: event.video,
          sessionId: event.sessionId,
          createdAt: event.createdAt,
        );
      case EventType.callAccepted:
        final event = callAccepted!;
        final acceptedBy = event.user.toCallUser();
        return CoordinatorCallAcceptedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          acceptedBy: acceptedBy,
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          user: event.user.toCallUser(),
        );
      case EventType.callRejected:
        final event = callRejected!;
        return CoordinatorCallRejectedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          rejectedBy: event.user.toCallUser(),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          user: event.user.toCallUser(),
        );
      case EventType.callUpdated:
        final event = callUpdated!;
        return CoordinatorCallUpdatedEvent(
          callCid: StreamCallCid(cid: event.call.cid),
          capabilitiesByRole: event.capabilitiesByRole,
          metadata: event.call.toCallMetadata(),
          createdAt: event.createdAt,
        );
      case EventType.callEnded:
        final event = callEnded!;
        final endedBy = event.user?.toCallUser();
        return CoordinatorCallEndedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          endedBy: endedBy,
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          type: event.type,
          reason: event.reason,
          members: event.members.map((it) => it.toCallMember()).toList(),
        );
      case EventType.callSessionStarted:
        final event = callSessionStarted!;

        return CoordinatorCallSessionStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          sessionId: event.sessionId,
          metadata: event.call.toCallMetadata(),
        );
      case EventType.callSessionEnded:
        final event = callSessionEnded!;

        return CoordinatorCallSessionEndedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          sessionId: event.sessionId,
          metadata: event.call.toCallMetadata(),
        );
      case EventType.callSessionParticipantJoined:
        final event = callSessionParticipantJoined!;

        return CoordinatorCallSessionParticipantJoinedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          sessionId: event.sessionId,
          user: event.participant.user.toCallUser(),
          participant: event.participant.toCallParticipant(),
        );
      case EventType.callSessionParticipantLeft:
        final event = callSessionParticipantLeft!;

        return CoordinatorCallSessionParticipantLeftEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          sessionId: event.sessionId,
          user: event.participant.user.toCallUser(),
          participant: event.participant.toCallParticipant(),
          duration: Duration(seconds: event.durationSeconds),
          reason: event.reason,
        );
      case EventType.callSessionParticipantCountUpdated:
        final event = callSessionParticipantCountUpdated!;

        return CoordinatorCallSessionParticipantCountUpdatedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          sessionId: event.sessionId,
          anonymousParticipantCount: event.anonymousParticipantCount,
          participantsCountByRole: event.participantsCountByRole,
        );
      case EventType.callPermissionRequest:
        final event = callPermissionRequest!;
        return CoordinatorCallPermissionRequestEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          permissions: event.permissions.map(CallPermission.fromAlias).toList(),
          user: event.user.toCallUser(),
        );
      case EventType.callPermissionsUpdated:
        final event = callPermissionsUpdated!;
        return CoordinatorCallPermissionsUpdatedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          ownCapabilities: event.ownCapabilities.map(
            (it) => CallPermission.fromAlias(it.value),
          ),
          user: event.user.toCallUser(),
        );
      case EventType.callRecordingStarted:
        final event = callRecordingStarted!;

        return CoordinatorCallRecordingStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          recordingType: RecordingType.fromString(event.recordingType.value),
        );
      case EventType.callRecordingStopped:
        final event = callRecordingStopped!;

        return CoordinatorCallRecordingStoppedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          recordingType: RecordingType.fromString(event.recordingType.value),
        );
      case EventType.callRecordingFailed:
        final event = callRecordingFailed!;

        return CoordinatorCallRecordingFailedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          recordingType: RecordingType.fromString(event.recordingType.value),
        );
      case EventType.callBroadcastingStarted:
        final event = callBroadcastingStarted!;
        return CoordinatorCallBroadcastingStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          hlsPlaylistUrl: event.hlsPlaylistUrl,
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
        );
      case EventType.callBroadcastingStopped:
        final event = callBroadcastingStopped!;
        return CoordinatorCallBroadcastingStoppedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
        );
      case EventType.callBroadcastingFailed:
        final event = callBroadcastingFailed!;
        return CoordinatorCallBroadcastingFailedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
        );
      case EventType.callRtmpBroadcastStarted:
        final event = callRtmpBroadcastStarted!;
        return CoordinatorCallRtmpBroadcastStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          name: event.name,
        );
      case EventType.callRtmpBroadcastStopped:
        final event = callRtmpBroadcastStopped!;
        return CoordinatorCallRtmpBroadcastStoppedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          name: event.name,
        );
      case EventType.callRtmpBroadcastFailed:
        final event = callRtmpBroadcastFailed!;
        return CoordinatorCallRtmpBroadcastFailedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          name: event.name,
        );
      case EventType.callLiveStarted:
        final event = callLiveStarted!;
        return CoordinatorCallLiveStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
        );
      case EventType.callMemberAdded:
        final event = callMemberAdded!;
        return CoordinatorCallMemberAddedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          members: event.members.map((it) => it.toCallMember()).toList(),
        );
      case EventType.callMemberRemoved:
        final event = callMemberRemoved!;
        final member = event.members.first;
        return CoordinatorCallMemberRemovedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          removedMemberIds: event.members,
        );
      case EventType.callMemberUpdated:
        final event = callMemberUpdated!;
        return CoordinatorCallMemberUpdatedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          members: event.members.map((it) => it.toCallMember()).toList(),
        );
      case EventType.callMemberUpdatedPermission:
        final event = callMemberUpdatedPermission!;
        return CoordinatorCallMemberUpdatedPermissionEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          updatedMembers: event.members.map((it) => it.toCallMember()).toList(),
          capabilitiesByRole: event.capabilitiesByRole,
        );
      case EventType.callUserBlocked:
        final event = callUserBlocked!;

        return CoordinatorCallUserBlockedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          user: event.user.toCallUser(),
        );
      case EventType.callUserUnblocked:
        final event = callUserUnblocked!;

        return CoordinatorCallUserUnblockedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          user: event.user.toCallUser(),
        );
      case EventType.callUserKicked:
        final event = callUserKicked!;

        return CoordinatorCallUserKickedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          user: event.user.toCallUser(),
          kickedByUser: event.kickedByUser?.toCallUser(),
        );
      case EventType.callReaction:
        final event = callReaction!;

        return CoordinatorCallReactionEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          reactionType: event.reaction.type,
          user: event.reaction.user.toCallUser(),
          emojiCode: event.reaction.emojiCode,
          custom: event.reaction.custom,
        );
      case EventType.callTranscriptionStarted:
        final event = callTranscriptionStarted!;
        return CoordinatorCallTranscriptionStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
        );
      case EventType.callTranscriptionStopped:
        final event = callTranscriptionStopped!;
        return CoordinatorCallTranscriptionStoppedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
        );
      case EventType.callTranscriptionFailed:
        final event = callTranscriptionFailed!;
        return CoordinatorCallTranscriptionFailedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          error: event.error,
        );
      case EventType.callClosedCaptionStarted:
        final event = callClosedCaptionsStarted!;
        return CoordinatorCallClosedCaptionStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
        );
      case EventType.callClosedCaptionStopped:
        final event = callClosedCaptionsStopped!;
        return CoordinatorCallClosedCaptionStoppedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
        );
      case EventType.callClosedCaptionFailed:
        final event = callClosedCaptionsFailed!;
        return CoordinatorCallClosedCaptionFailedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
        );
      case EventType.callClosedCaption:
        final event = callClosedCaption!;
        return CoordinatorCallClosedCaptionEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          startTime: event.closedCaption.startTime,
          endTime: event.closedCaption.endTime,
          speakerId: event.closedCaption.speakerId,
          text: event.closedCaption.text,
          user: event.closedCaption.user.toCallUser(),
          language: event.closedCaption.language,
          translated: event.closedCaption.translated,
          service: event.closedCaption.service,
        );
      case EventType.callFrameRecordingStarted:
        final event = callFrameRecordingStarted!;
        return CoordinatorCallFrameRecordingStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          egressId: event.egressId,
        );
      case EventType.callFrameRecordingStopped:
        final event = callFrameRecordingStopped!;
        return CoordinatorCallFrameRecordingStoppedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          egressId: event.egressId,
        );
      case EventType.callFrameRecordingFailed:
        final event = callFrameRecordingFailed!;
        return CoordinatorCallFrameRecordingFailedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
          egressId: event.egressId,
        );
      case EventType.callFrameRecordingReady:
        final event = callFrameRecordingFrameReady!;
        return CoordinatorCallFrameRecordingReadyEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          url: event.url,
          capturedAt: event.capturedAt,
          egressId: event.egressId,
          sessionId: event.sessionId,
          trackType: event.trackType,
          usersInFrame: event.users.map(
            (key, value) => MapEntry(key, value.toCallUser()),
          ),
        );
      case EventType.callNotification:
        final event = callNotification!;
        return CoordinatorCallNotificationEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          user: event.user.toCallUser(),
          members: event.members.map((it) => it.toCallMember()).toList(),
          metadata: event.call.toCallMetadata(),
        );
      case EventType.callUserMuted:
        final event = callUserMuted!;
        return CoordinatorCallUserMutedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          fromUserId: event.fromUserId,
          mutedUserIds: event.mutedUserIds,
          reason: event.reason,
        );
      case EventType.callRecordingReady:
        final event = callRecordingReady!;
        return CoordinatorCallRecordingReadyEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          url: event.callRecording.url,
          endTime: event.callRecording.endTime,
          filename: event.callRecording.filename,
          recordingType: RecordingType.fromString(event.recordingType.value),
          sessionId: event.callRecording.sessionId,
          startTime: event.callRecording.startTime,
          egressId: event.egressId,
        );
      case EventType.callModerationBlur:
        final event = callModerationBlur!;
        return CoordinatorCallModerationBlurEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          userId: event.userId,
          custom: event.custom,
        );
      case EventType.callModerationWarning:
        final event = callModerationWarning!;
        return CoordinatorCallModerationWarningEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          userId: event.userId,
          message: event.message,
          custom: event.custom,
        );
      case EventType.callDeleted:
        final event = callDeleted!;
        return CoordinatorCallDeletedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          metadata: event.call.toCallMetadata(),
        );
      case EventType.callUserFeedbackSubmitted:
        final event = callUserFeedbackSubmitted!;
        return CoordinatorCallUserFeedbackSubmittedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          sessionId: event.sessionId,
          rating: event.rating,
          reason: event.reason,
          sdk: event.sdk,
          sdkVersion: event.sdkVersion,
          user: event.user.toCallUser(),
          custom: event.custom,
        );
      case EventType.callTranscriptionReady:
        final event = callTranscriptionReady!;
        return CoordinatorCallTranscriptionReadyEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          egressId: event.egressId,
          url: event.callTranscription.url,
          filename: event.callTranscription.filename,
          startTime: event.callTranscription.startTime,
          endTime: event.callTranscription.endTime,
          sessionId: event.callTranscription.sessionId,
        );
      case EventType.ingressStarted:
        final event = ingressStarted!;
        return CoordinatorIngressStartedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          ingressStreamId: event.ingressStreamId,
          publisherType: event.publisherType,
          userId: event.userId,
          clientIp: event.clientIp,
          clientName: event.clientName,
          version: event.version,
        );
      case EventType.ingressStopped:
        final event = ingressStopped!;
        return CoordinatorIngressStoppedEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          ingressStreamId: event.ingressStreamId,
          userId: event.userId,
        );
      case EventType.ingressError:
        final event = ingressError!;
        return CoordinatorIngressErrorEvent(
          callCid: StreamCallCid(cid: event.callCid),
          createdAt: event.createdAt,
          ingressStreamId: event.ingressStreamId,
          userId: event.userId,
          error: event.error,
          code: event.code,
        );
      case EventType.custom:
        final event = custom!;

        return CoordinatorCallCustomEvent(
          callCid: StreamCallCid(cid: event.callCid),
          senderUserId: event.user.id,
          createdAt: event.createdAt,
          eventType: event.type,
          custom: event.custom,
          users: {event.user.id: event.user.toCallUser()},
        );
      case EventType.unknown:
        return const CoordinatorUnknownEvent();
    }
  }
}
