import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'call/call_type.dart';
import 'models/models.dart';
import 'sfu/data/models/sfu_audio_bitrate.dart';
import 'utils/collection_changes.dart';
import 'webrtc/rtc_media_device/rtc_media_device.dart';

enum SuspendedTrackState {
  /// Track existed and was enabled before suspension.
  wasEnabled,

  /// Track existed but was already disabled before suspension.
  wasDisabled,

  /// Track arrived while audio was suspended and was never started.
  neverStarted,
}

// Participant views derived from `CallState.callParticipants`, computed at
// most once per participant list. `CallState` only exposes that list through
// an unmodifiable view, and callers of `copyWith` hand over a fresh list they
// never touch again, so a view never goes stale. States produced by
// `copyWith` calls that leave the participants untouched share the list and
// its views. Each view is an O(n) scan that UI selectors read on every
// emission, which adds up in large calls.
final _localParticipantCache = Expando<({CallParticipantState? value})>(
  'CallState.localParticipant',
);
final _otherParticipantsCache = Expando<List<CallParticipantState>>(
  'CallState.otherParticipants',
);
final _activeSpeakersCache = Expando<List<CallParticipantState>>(
  'CallState.activeSpeakers',
);

// The members still ringing, computed once per member list. Callers of
// `copyWith` hand over a fresh member list they never touch again, so the
// view never goes stale.
final _ringingMembersCache =
    Expando<({String currentUserId, List<CallMemberState> value})>(
      'CallState.ringingMembers',
    );

/// Represents the call's state.
@immutable
class CallState extends Equatable {
  factory CallState({
    required String currentUserId,
    required StreamCallCid callCid,
    required CallPreferences preferences,
  }) {
    return CallState._(
      preferences: preferences,
      currentUserId: currentUserId,
      callCid: callCid,
      createdByUser: CallUser.empty(),
      isRingingFlow: false,
      isRingingWithVideo: false,
      ringId: null,
      sessionId: '',
      status: CallStatus.idle(),
      isRecording: false,
      isBroadcasting: false,
      isTranscribing: false,
      isCaptioning: false,
      isBackstage: false,
      isAudioProcessing: false,
      audioBitrateProfile: SfuAudioBitrateProfile.voiceStandard,
      settings: const CallSettings(),
      egress: const CallEgress(),
      rtmpIngress: '',
      videoInputDevice: null,
      audioInputDevice: null,
      audioOutputDevice: null,
      ownCapabilities: List.unmodifiable(const []),
      callParticipants: List.unmodifiable(const []),
      callMembers: List.unmodifiable(const []),
      capabilitiesByRole: const {},
      createdAt: null,
      updatedAt: null,
      startsAt: null,
      endedAt: null,
      startedAt: null,
      liveStartedAt: null,
      liveEndedAt: null,
      timerEndsAt: null,
      blockedUserIds: const [],
      participantCount: 0,
      anonymousParticipantCount: 0,
      iOSMultitaskingCameraAccessEnabled: false,
      custom: const {},
      isVideoModerated: false,
      isAudioSuspended: false,
      isAudioInterrupted: false,
      isWebAudioPlaybackBlocked: false,
      isE2eeEnabled: false,
      playbackType: const PlaybackType.webRtc(),
    );
  }

  const CallState._({
    required this.preferences,
    required this.currentUserId,
    required this.callCid,
    required this.createdByUser,
    required this.isRingingFlow,
    required this.isRingingWithVideo,
    required this.ringId,
    required this.sessionId,
    required this.status,
    required this.isRecording,
    required this.isBroadcasting,
    required this.isTranscribing,
    required this.isCaptioning,
    required this.isBackstage,
    required this.isAudioProcessing,
    required this.audioBitrateProfile,
    required this.settings,
    required this.egress,
    required this.rtmpIngress,
    required this.ownCapabilities,
    required this.callParticipants,
    required this.callMembers,
    required this.capabilitiesByRole,
    required this.videoInputDevice,
    required this.audioInputDevice,
    required this.audioOutputDevice,
    required this.createdAt,
    required this.updatedAt,
    required this.startsAt,
    required this.endedAt,
    required this.startedAt,
    required this.liveStartedAt,
    required this.liveEndedAt,
    required this.timerEndsAt,
    required this.blockedUserIds,
    required this.participantCount,
    required this.anonymousParticipantCount,
    required this.iOSMultitaskingCameraAccessEnabled,
    required this.custom,
    required this.isVideoModerated,
    required this.isAudioSuspended,
    required this.isAudioInterrupted,
    required this.isWebAudioPlaybackBlocked,
    required this.isE2eeEnabled,
    required this.playbackType,
  });

  final CallPreferences preferences;
  final String currentUserId;
  final StreamCallCid callCid;
  final CallUser createdByUser;
  final bool isRingingFlow;

  /// Whether the ring the current user started for this call asks the callees
  /// for video: the `video` argument of `Call.getOrCreate` or `Call.get` with
  /// `ringing: true`. False until such a call rings.
  final bool isRingingWithVideo;

  /// The id the server gave the latest ring of this call: from the ring
  /// event, the ring push, or the response to a request that rang. The call
  /// sends it back when it accepts, rejects or joins, so the server knows
  /// which ring that answers. Null while no ring of this call is known, and
  /// once the call is left.
  final String? ringId;
  final String sessionId;
  final CallStatus status;
  final CallSettings settings;
  final CallEgress egress;
  final String rtmpIngress;
  final bool isRecording;
  final bool isBroadcasting;
  final bool isTranscribing;
  final bool isCaptioning;
  final bool isBackstage;
  final bool isAudioProcessing;
  final SfuAudioBitrateProfile audioBitrateProfile;
  final RtcMediaDevice? videoInputDevice;
  final RtcMediaDevice? audioInputDevice;
  final RtcMediaDevice? audioOutputDevice;
  final List<CallPermission> ownCapabilities;
  final List<CallParticipantState> callParticipants;
  final List<CallMemberState> callMembers;
  final Map<String, List<String>> capabilitiesByRole;
  final DateTime? createdAt;
  final DateTime? startsAt;
  final DateTime? endedAt;
  final DateTime? updatedAt;
  final DateTime? startedAt;
  final DateTime? liveStartedAt;
  final DateTime? liveEndedAt;
  final DateTime? timerEndsAt;
  final List<String> blockedUserIds;

  /// How many participants are in the call, anonymous ones included.
  final int participantCount;

  /// How many of [participantCount] are anonymous.
  final int anonymousParticipantCount;
  final bool iOSMultitaskingCameraAccessEnabled;
  final Map<String, Object> custom;

  /// Whether the local user's video is currently blurred by moderation.
  final bool isVideoModerated;

  /// Whether audio tracks have been suspended for this call.
  final bool isAudioSuspended;

  /// Whether the platform is interrupting this call's audio, such as for a
  /// phone call, an alarm or another app playing audio.
  ///
  /// On Android, the call lost the audio focus it holds while its audio runs;
  /// on iOS, the audio session was interrupted. Only an interruption that
  /// starts while the call is joined, active and its audio not suspended is
  /// reported; with several active calls, each of them reports it. What the
  /// call does about it is set by `CallPreferences.audioInterruptionReaction`.
  ///
  /// On Android, a call Telecom holds reports none: Telecom manages its audio
  /// focus, and puts it on hold for a phone call, which leaves the call.
  final bool isAudioInterrupted;

  /// Whether the browser's autoplay policy is blocking playback of remote
  /// audio. Playback resumes only once
  /// `PlatformAudioController.instance.resumeWebAudioPlayback()` is called
  /// from within a user gesture, so show a "tap to enable sound"
  /// affordance while this is `true`.
  ///
  /// Web only; always `false` on every other platform.
  final bool isWebAudioPlaybackBlocked;

  /// Whether the SFU reports this call as end-to-end encrypted.
  final bool isE2eeEnabled;

  /// How the call's media reaches this viewer: over WebRTC, or through an
  /// HLS playlist the coordinator granted at join. Back to
  /// [PlaybackType.webRtc] once the call is left.
  ///
  /// On HLS, [callParticipants] stays empty: show the HLS video instead.
  final PlaybackType playbackType;

  /// What the HLS player is doing, while the call is on HLS and its player
  /// has started; null otherwise, and once playback failed.
  HlsPlaybackState? get hlsPlaybackState => switch (playbackType) {
    PlaybackTypeHls(status: HlsPlaybackActive(:final state)) => state,
    _ => null,
  };

  /// The failure that stopped HLS playback, and null while the call is not
  /// on HLS. The failed player is released; `Call.retryHlsPlayback` and a
  /// broadcast restart clear the error and play again.
  ///
  /// The call stays joined after a failure; leaving is up to the app.
  HlsPlaybackError? get hlsPlaybackError => switch (playbackType) {
    PlaybackTypeHls(status: HlsPlaybackFailed(:final error)) => error,
    _ => null,
  };

  String get callId => callCid.id;

  StreamCallType get callType => callCid.type;

  CallParticipantState? get localParticipant {
    return (_localParticipantCache[callParticipants] ??= (
      value: callParticipants.firstWhereOrNull((element) => element.isLocal),
    )).value;
  }

  /// All participants except the local one.
  ///
  /// The list is unmodifiable and shared by every state with the same
  /// [callParticipants] list.
  List<CallParticipantState> get otherParticipants {
    return _otherParticipantsCache[callParticipants] ??= List.unmodifiable(
      callParticipants.where((element) => !element.isLocal),
    );
  }

  /// The participants currently speaking.
  ///
  /// The list is unmodifiable and shared by every state with the same
  /// [callParticipants] list.
  List<CallParticipantState> get activeSpeakers {
    return _activeSpeakersCache[callParticipants] ??= List.unmodifiable(
      callParticipants.where((element) => element.isSpeaking),
    );
  }

  bool get createdByMe => createdByUserId == currentUserId;

  String get createdByUserId => createdByUser.id;

  /// The members, other than the current user, who have neither accepted nor
  /// rejected the call.
  ///
  /// The list is unmodifiable and shared by every state with the same
  /// [callMembers] list and [currentUserId].
  List<CallMemberState> get ringingMembers {
    final cached = _ringingMembersCache[callMembers];
    if (cached != null && cached.currentUserId == currentUserId) {
      return cached.value;
    }

    final value = List<CallMemberState>.unmodifiable(
      callMembers.where(
        (member) =>
            member.callAcceptedAt == null &&
            member.callRejectedAt == null &&
            member.userId != currentUserId,
      ),
    );
    _ringingMembersCache[callMembers] = (
      currentUserId: currentUserId,
      value: value,
    );
    return value;
  }

  /// Returns a copy of this [CallState] with the given fields replaced
  /// with the new values.
  CallState copyWith({
    CallPreferences? preferences,
    String? currentUserId,
    StreamCallCid? callCid,
    CallUser? createdByUser,
    bool? isRingingFlow,
    bool? isRingingWithVideo,
    String? sessionId,
    CallStatus? status,
    bool? isRecording,
    bool? isBroadcasting,
    bool? isTranscribing,
    bool? isCaptioning,
    bool? isBackstage,
    bool? isAudioProcessing,
    SfuAudioBitrateProfile? audioBitrateProfile,
    CallSettings? settings,
    CallEgress? egress,
    String? rtmpIngress,
    RtcMediaDevice? videoInputDevice,
    RtcMediaDevice? audioInputDevice,
    RtcMediaDevice? audioOutputDevice,
    List<CallPermission>? ownCapabilities,
    List<CallParticipantState>? callParticipants,
    List<CallMemberState>? callMembers,
    Map<String, List<String>>? capabilitiesByRole,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? startsAt,
    DateTime? endedAt,
    DateTime? startedAt,
    DateTime? liveStartedAt,
    DateTime? liveEndedAt,
    DateTime? timerEndsAt,
    List<String>? blockedUserIds,
    int? participantCount,
    int? anonymousParticipantCount,
    bool? iOSMultitaskingCameraAccessEnabled,
    Map<String, Object>? custom,
    bool? isVideoModerated,
    bool? isAudioSuspended,
    bool? isAudioInterrupted,
    bool? isWebAudioPlaybackBlocked,
    bool? isE2eeEnabled,
    PlaybackType? playbackType,
  }) {
    return CallState._(
      preferences: preferences ?? this.preferences,
      currentUserId: currentUserId ?? this.currentUserId,
      callCid: callCid ?? this.callCid,
      createdByUser: createdByUser ?? this.createdByUser,
      isRingingFlow: isRingingFlow ?? this.isRingingFlow,
      isRingingWithVideo: isRingingWithVideo ?? this.isRingingWithVideo,
      ringId: ringId,
      sessionId: sessionId ?? this.sessionId,
      status: status ?? this.status,
      isRecording: isRecording ?? this.isRecording,
      isBroadcasting: isBroadcasting ?? this.isBroadcasting,
      isTranscribing: isTranscribing ?? this.isTranscribing,
      isCaptioning: isCaptioning ?? this.isCaptioning,
      isBackstage: isBackstage ?? this.isBackstage,
      isAudioProcessing: isAudioProcessing ?? this.isAudioProcessing,
      audioBitrateProfile: audioBitrateProfile ?? this.audioBitrateProfile,
      settings: settings ?? this.settings,
      egress: egress ?? this.egress,
      rtmpIngress: rtmpIngress ?? this.rtmpIngress,
      videoInputDevice: videoInputDevice ?? this.videoInputDevice,
      audioInputDevice: audioInputDevice ?? this.audioInputDevice,
      audioOutputDevice: audioOutputDevice ?? this.audioOutputDevice,
      ownCapabilities: ownCapabilities ?? this.ownCapabilities,
      callParticipants: callParticipants == null
          ? this.callParticipants
          : UnmodifiableListView(callParticipants),
      callMembers: callMembers ?? this.callMembers,
      capabilitiesByRole: capabilitiesByRole ?? this.capabilitiesByRole,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startsAt: startsAt ?? this.startsAt,
      endedAt: endedAt ?? this.endedAt,
      startedAt: startedAt ?? this.startedAt,
      liveStartedAt: liveStartedAt ?? this.liveStartedAt,
      liveEndedAt: liveEndedAt ?? this.liveEndedAt,
      timerEndsAt: timerEndsAt ?? this.timerEndsAt,
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
      participantCount: participantCount ?? this.participantCount,
      anonymousParticipantCount:
          anonymousParticipantCount ?? this.anonymousParticipantCount,
      iOSMultitaskingCameraAccessEnabled:
          iOSMultitaskingCameraAccessEnabled ??
          this.iOSMultitaskingCameraAccessEnabled,
      custom: custom ?? this.custom,
      isVideoModerated: isVideoModerated ?? this.isVideoModerated,
      isAudioSuspended: isAudioSuspended ?? this.isAudioSuspended,
      isAudioInterrupted: isAudioInterrupted ?? this.isAudioInterrupted,
      isWebAudioPlaybackBlocked:
          isWebAudioPlaybackBlocked ?? this.isWebAudioPlaybackBlocked,
      isE2eeEnabled: isE2eeEnabled ?? this.isE2eeEnabled,
      playbackType: playbackType ?? this.playbackType,
    );
  }

  CallState copyFromMetadata(
    CallMetadata metadata, {
    Map<String, List<String>>? capabilitiesByRole,
    bool updateMembers = true,
  }) {
    final capabilities = metadata.details.ownCapabilities.toList();
    // Once joined, the SFU reports the counts; until then the coordinator's
    // session counts are the only source. Its count by role leaves anonymous
    // participants out, so they are added to match the SFU's total.
    // An HLS viewer has no SFU, so the coordinator stays the source.
    final countsFromSession = !status.isAlreadyJoined || playbackType.isHls;

    return copyWith(
      isBackstage: metadata.details.backstage,
      isRecording: metadata.details.recording,
      isTranscribing: metadata.details.transcribing,
      isCaptioning: metadata.details.captioning,
      isBroadcasting: metadata.details.broadcasting,
      blockedUserIds: changedOrNull(
        blockedUserIds,
        metadata.details.blockedUserIds.toList(),
      ),
      createdAt: metadata.details.createdAt,
      updatedAt: metadata.details.updatedAt,
      startsAt: metadata.details.startsAt,
      endedAt: metadata.details.endedAt,
      createdByUser: metadata.details.createdBy,
      custom: changedOrNull(custom, metadata.details.custom),
      egress: metadata.details.egress,
      rtmpIngress: metadata.details.rtmpIngress,
      settings: metadata.settings,
      ownCapabilities: capabilities.isEmpty
          ? null
          : changedOrNull(ownCapabilities, capabilities),
      participantCount: countsFromSession
          ? math.max(
                  metadata.session.participantsCountByRole.values.sum,
                  metadata.session.participants.length,
                ) +
                metadata.session.anonymousParticipantCount
          : null,
      anonymousParticipantCount: countsFromSession
          ? metadata.session.anonymousParticipantCount
          : null,
      capabilitiesByRole: changedCapabilitiesByRoleOrNull(
        this.capabilitiesByRole,
        capabilitiesByRole,
      ),
      callMembers: updateMembers
          ? changedOrNull(callMembers, metadata.toCallMembers())
          : null,
    ).copyWithSessionTimes(metadata.session);
  }

  /// This state with the times of [session] taken as they are.
  ///
  /// A call payload carries the whole session, so a null time there means the
  /// time is not set: it clears the one held here, where [copyWith] would keep
  /// it. Going live again, for one, clears `liveEndedAt`.
  @internal
  CallState copyWithSessionTimes(CallSessionData session) {
    return CallState._(
      preferences: preferences,
      currentUserId: currentUserId,
      callCid: callCid,
      createdByUser: createdByUser,
      isRingingFlow: isRingingFlow,
      isRingingWithVideo: isRingingWithVideo,
      ringId: ringId,
      sessionId: sessionId,
      status: status,
      isRecording: isRecording,
      isBroadcasting: isBroadcasting,
      isTranscribing: isTranscribing,
      isCaptioning: isCaptioning,
      isBackstage: isBackstage,
      isAudioProcessing: isAudioProcessing,
      audioBitrateProfile: audioBitrateProfile,
      settings: settings,
      egress: egress,
      rtmpIngress: rtmpIngress,
      ownCapabilities: ownCapabilities,
      callParticipants: callParticipants,
      callMembers: callMembers,
      capabilitiesByRole: capabilitiesByRole,
      videoInputDevice: videoInputDevice,
      audioInputDevice: audioInputDevice,
      audioOutputDevice: audioOutputDevice,
      createdAt: createdAt,
      updatedAt: updatedAt,
      startsAt: startsAt,
      endedAt: endedAt,
      startedAt: session.startedAt,
      liveStartedAt: session.liveStartedAt,
      liveEndedAt: session.liveEndedAt,
      timerEndsAt: session.timerEndsAt,
      blockedUserIds: blockedUserIds,
      participantCount: participantCount,
      anonymousParticipantCount: anonymousParticipantCount,
      iOSMultitaskingCameraAccessEnabled: iOSMultitaskingCameraAccessEnabled,
      custom: custom,
      isVideoModerated: isVideoModerated,
      isAudioSuspended: isAudioSuspended,
      isAudioInterrupted: isAudioInterrupted,
      isWebAudioPlaybackBlocked: isWebAudioPlaybackBlocked,
      isE2eeEnabled: isE2eeEnabled,
      playbackType: playbackType,
    );
  }

  /// This state with [ringId] as the id of the call's latest ring; null
  /// forgets it, which [copyWith] cannot do.
  @internal
  CallState copyWithRingId(String? ringId) {
    return CallState._(
      preferences: preferences,
      currentUserId: currentUserId,
      callCid: callCid,
      createdByUser: createdByUser,
      isRingingFlow: isRingingFlow,
      isRingingWithVideo: isRingingWithVideo,
      ringId: ringId,
      sessionId: sessionId,
      status: status,
      isRecording: isRecording,
      isBroadcasting: isBroadcasting,
      isTranscribing: isTranscribing,
      isCaptioning: isCaptioning,
      isBackstage: isBackstage,
      isAudioProcessing: isAudioProcessing,
      audioBitrateProfile: audioBitrateProfile,
      settings: settings,
      egress: egress,
      rtmpIngress: rtmpIngress,
      ownCapabilities: ownCapabilities,
      callParticipants: callParticipants,
      callMembers: callMembers,
      capabilitiesByRole: capabilitiesByRole,
      videoInputDevice: videoInputDevice,
      audioInputDevice: audioInputDevice,
      audioOutputDevice: audioOutputDevice,
      createdAt: createdAt,
      updatedAt: updatedAt,
      startsAt: startsAt,
      endedAt: endedAt,
      startedAt: startedAt,
      liveStartedAt: liveStartedAt,
      liveEndedAt: liveEndedAt,
      timerEndsAt: timerEndsAt,
      blockedUserIds: blockedUserIds,
      participantCount: participantCount,
      anonymousParticipantCount: anonymousParticipantCount,
      iOSMultitaskingCameraAccessEnabled: iOSMultitaskingCameraAccessEnabled,
      custom: custom,
      isVideoModerated: isVideoModerated,
      isAudioSuspended: isAudioSuspended,
      isAudioInterrupted: isAudioInterrupted,
      isWebAudioPlaybackBlocked: isWebAudioPlaybackBlocked,
      isE2eeEnabled: isE2eeEnabled,
      playbackType: playbackType,
    );
  }

  @override
  List<Object?> get props => [
    preferences,
    currentUserId,
    callCid,
    createdByUser,
    isRingingWithVideo,
    ringId,
    sessionId,
    status,
    isRecording,
    isTranscribing,
    isCaptioning,
    isBroadcasting,
    isBackstage,
    isAudioProcessing,
    audioBitrateProfile,
    settings,
    egress,
    rtmpIngress,
    videoInputDevice,
    audioInputDevice,
    audioOutputDevice,
    ownCapabilities,
    callParticipants,
    callMembers,
    capabilitiesByRole,
    createdAt,
    updatedAt,
    startsAt,
    endedAt,
    startedAt,
    liveStartedAt,
    liveEndedAt,
    timerEndsAt,
    blockedUserIds,
    participantCount,
    anonymousParticipantCount,
    iOSMultitaskingCameraAccessEnabled,
    custom,
    isVideoModerated,
    isAudioSuspended,
    isAudioInterrupted,
    isWebAudioPlaybackBlocked,
    isE2eeEnabled,
    playbackType,
  ];

  @override
  String toString() {
    return 'CallState(status: $status, currentUserId: $currentUserId,'
        ' callCid: $callCid, createdByUser: $createdByUser,'
        ' sessionId: $sessionId, ringId: $ringId,'
        ' isRecording: $isRecording,'
        ' isVideoModerated: $isVideoModerated,'
        ' isAudioSuspended: $isAudioSuspended,'
        ' isAudioInterrupted: $isAudioInterrupted,'
        ' isWebAudioPlaybackBlocked: $isWebAudioPlaybackBlocked,'
        ' isE2eeEnabled: $isE2eeEnabled,'
        ' playbackType: $playbackType,'
        ' settings: $settings, egress: $egress, '
        ' videoInputDevice: $videoInputDevice,'
        ' audioInputDevice: $audioInputDevice,'
        ' audioOutputDevice: $audioOutputDevice,'
        ' ownCapabilities: $ownCapabilities,'
        ' callParticipants: $callParticipants)';
  }
}
