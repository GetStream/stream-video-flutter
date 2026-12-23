import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../fixtures/data.dart';

const _endedBy = CallUser(id: 'host', name: 'Host', roles: [], image: '');
const _member = CallMember(userId: 'member', roles: ['user'], custom: {});

CallMetadata _metadata({
  StreamCallCid? cid,
  DateTime? endedAt,
  Map<String, CallMember> members = const {},
}) {
  return CallMetadata(
    cid: cid ?? SampleCallData.defaultCid,
    details: CallDetails(
      createdBy: const CallUser(
        id: 'host',
        name: 'host',
        roles: ['host'],
        image: '',
      ),
      team: '',
      ownCapabilities: const [],
      blockedUserIds: const [],
      broadcasting: false,
      recording: false,
      backstage: false,
      transcribing: false,
      captioning: false,
      egress: const CallEgress(),
      custom: const {},
      rtmpIngress: '',
      endedAt: endedAt,
    ),
    settings: const CallSettings(),
    session: const CallSessionData(),
    users: const {},
    members: members,
  );
}

StreamCallEndedEvent _callEnded({
  StreamCallCid? cid,
  DateTime? endedAt,
  DateTime? createdAt,
  CallUser? endedBy,
}) {
  final callCid = cid ?? SampleCallData.defaultCid;
  return StreamCallEndedEvent(
    callCid,
    endedBy: endedBy,
    createdAt: createdAt ?? DateTime.utc(2026, 10, 14, 12),
    metadata: _metadata(cid: callCid, endedAt: endedAt),
    type: 'call.ended',
  );
}

CallParticipantState _participant(String userId) {
  return CallParticipantState(
    userId: userId,
    roles: const [],
    name: userId,
    custom: const {},
    sessionId: '$userId-session',
    trackIdPrefix: '$userId-prefix',
  );
}

CallStateNotifier _notifier(CallStatus status) {
  return CallStateNotifier(
    CallState(
      currentUserId: 'viewer',
      callCid: SampleCallData.defaultCid,
      preferences: DefaultCallPreferences(),
    ).copyWith(
      status: status,
      callParticipants: [_participant('host'), _participant('viewer')],
    ),
  )..callMetadataChanged(_metadata(members: const {'member': _member}));
}

void main() {
  group('coordinatorCallEnded', () {
    final endedAt = DateTime.utc(2026, 10, 14, 11, 59);

    test('a joined call disconnects and takes endedAt from the event', () {
      final notifier = _notifier(CallStatus.joined());

      notifier.coordinatorCallEnded(_callEnded(endedAt: endedAt));

      final state = notifier.state;
      expect(
        state.status,
        CallStatus.disconnected(const DisconnectReason.ended()),
      );
      expect(state.callParticipants, isEmpty);
      expect(state.endedAt, endedAt);
    });

    test('falls back to the event time when the call has no endedAt', () {
      final notifier = _notifier(CallStatus.joined());
      final createdAt = DateTime.utc(2026, 10, 14, 12, 1);

      notifier.coordinatorCallEnded(_callEnded(createdAt: createdAt));

      expect(notifier.state.endedAt, createdAt);
    });

    test('takes who ended the call from the event', () {
      final notifier = _notifier(CallStatus.joined());

      notifier.coordinatorCallEnded(_callEnded(endedBy: _endedBy));

      expect(notifier.state.endedBy, _endedBy);
    });

    test('has no endedBy when the event names no user', () {
      final notifier = _notifier(CallStatus.joined());

      notifier.coordinatorCallEnded(_callEnded());

      expect(notifier.state.endedBy, isNull);
    });

    test('keeps endedBy through a later metadata update', () {
      final notifier = _notifier(CallStatus.joined())
        ..coordinatorCallEnded(_callEnded(endedBy: _endedBy))
        ..callMetadataChanged(_metadata(endedAt: endedAt));

      expect(notifier.state.endedBy, _endedBy);
    });

    test('keeps the members it already has', () {
      final notifier = _notifier(CallStatus.joined());

      notifier.coordinatorCallEnded(_callEnded(endedAt: endedAt));

      expect(
        notifier.state.callMembers.map((m) => m.userId),
        contains('member'),
      );
    });

    test('a watched call that is not joined only takes the end', () {
      final notifier = _notifier(CallStatus.idle());

      notifier.coordinatorCallEnded(
        _callEnded(endedAt: endedAt, endedBy: _endedBy),
      );

      final state = notifier.state;
      expect(state.status, CallStatus.idle());
      expect(state.callParticipants, hasLength(2));
      expect(state.endedAt, endedAt);
      expect(state.endedBy, _endedBy);
    });

    test('ignores an event for another call', () {
      final notifier = _notifier(CallStatus.joined());
      final before = notifier.state;

      notifier.coordinatorCallEnded(
        _callEnded(
          cid: StreamCallCid.from(type: StreamCallType.defaultType(), id: 'x'),
          endedAt: endedAt,
        ),
      );

      expect(notifier.state, same(before));
    });
  });

  group('lifecycleCallEndedByMe', () {
    const me = CallUser(id: 'viewer', name: 'Me', roles: [], image: '');
    final now = DateTime.utc(2026, 10, 14, 13);

    test('sets the end on a call still running', () {
      final notifier = _notifier(CallStatus.joined());

      withClock(Clock.fixed(now), () => notifier.lifecycleCallEndedByMe(me));

      expect(notifier.state.endedBy, me);
      expect(notifier.state.endedAt, now);
    });

    test('keeps the end that call.ended already reported', () {
      final endedAt = DateTime.utc(2026, 10, 14, 12, 59);
      final notifier = _notifier(CallStatus.joined())
        ..coordinatorCallEnded(_callEnded(endedAt: endedAt, endedBy: _endedBy));

      withClock(Clock.fixed(now), () => notifier.lifecycleCallEndedByMe(me));

      expect(notifier.state.endedBy, _endedBy);
      expect(notifier.state.endedAt, endedAt);
    });
  });
}
