import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/call/call.dart' show CallConnectionCoordinator;
import 'package:stream_video/src/sfu/data/events/sfu_events.dart';
import 'package:stream_video/src/sfu/data/models/sfu_call_ended_reason.dart';
import 'package:stream_video/src/telemetry/client_event_types.dart';
import 'package:stream_video/stream_video.dart';

import '../fixtures/call_test_helpers.dart';
import '../fixtures/connection_harness.dart';
import '../fixtures/data.dart';

/// Pins what `Call.leave` and `Call.end` report and tear down today, so moving
/// the connection code out of `Call` cannot change it unnoticed.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerMockFallbackValues();
  });

  late ConnectionHarness harness;

  setUp(() {
    harness = ConnectionHarness();
    when(
      () => harness.permissionsManager.endCall(),
    ).thenAnswer((_) async => const Result.success(none));
  });
  tearDown(() => harness.dispose());

  group('telemetry abort reported by leave', () {
    test('a plain leave reports one client abort', () async {
      final call = harness.buildCall();
      await call.join();

      await call.leave();

      expect(harness.reporter.aborts, [ClientEventStandardCode.clientAborted]);
    });

    test('a second leave reports no other abort', () async {
      final call = harness.buildCall();
      await call.join();

      await call.leave();
      await call.leave();

      expect(harness.reporter.aborts, [ClientEventStandardCode.clientAborted]);
    });

    test('a leave with an ended reason reports a backend leave', () async {
      final call = harness.buildCall();
      await call.join();

      await call.leave(reason: const DisconnectReason.ended());

      expect(harness.reporter.aborts, [ClientEventStandardCode.backendLeave]);
    });
  });

  group('SFU leave reason', () {
    test('a plain leave tells the SFU the user is leaving', () async {
      final call = harness.buildCall();
      await call.join();

      await call.leave();

      verify(
        () => harness.session.leave(reason: 'user is leaving the call'),
      ).called(1);
    });

    final currentUserId = SampleCallData.defaultUserInfo.id;
    final pinned =
        <
          ({
            String name,
            DisconnectReason reason,
            String message,
            ClientEventStandardCode abortCode,
            LeaveInitiator initiator,
            String code,
          })
        >[
          (
            name: 'ended',
            reason: const DisconnectReason.ended(),
            message: 'call ended',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.ended',
          ),
          (
            name: 'native call ended',
            reason: DisconnectReason.nativeCallEnded(),
            message: 'call ended externally',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.callkit,
            code: 'native.call_ended',
          ),
          (
            name: 'a reject by another user',
            reason: DisconnectReason.rejected(
              byUserId: 'someone',
              reason: CallRejectReason.decline(),
            ),
            message: 'rejected: decline',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.rejected:decline',
          ),
          (
            name: 'a reject by another user without a reason',
            reason: const DisconnectReason.rejected(byUserId: 'someone'),
            message: 'rejected: unspecified',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.rejected',
          ),
          (
            name: 'a decline by this user',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.decline(),
            ),
            message: 'rejected: decline',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.user,
            code: 'call.rejected:decline',
          ),
          (
            name: 'a ring timeout',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.timeout(),
            ),
            message: 'rejected: timeout',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.sdkError,
            code: 'call.rejected:timeout',
          ),
          (
            name: 'an answer on another device',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.userRespondedElsewhere(),
            ),
            message: 'rejected: user-responded-elsewhere',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.rejected:user-responded-elsewhere',
          ),
          (
            name: 'a local end brought back in sync',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.callEndedLocally(),
            ),
            message: 'rejected: call-ended-locally',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.app,
            code: 'call.rejected:call-ended-locally',
          ),
          (
            name: 'a reject by this user without a reason',
            reason: DisconnectReason.rejected(byUserId: currentUserId),
            message: 'rejected: unspecified',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.user,
            code: 'call.rejected',
          ),
          (
            name: 'a stale ring the backend ended',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.callEnded(),
            ),
            message: 'rejected: call-ended',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.rejected:call-ended',
          ),
          (
            name: 'a ring the creator cancelled',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.creatorRejected(),
            ),
            message: 'rejected: ring: creator rejected',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.rejected:ring: creator rejected',
          ),
          (
            name: 'a ring everyone else rejected',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.allOtherParticipantsRejected(),
            ),
            message: 'rejected: ring: everyone rejected',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.rejected:ring: everyone rejected',
          ),
          (
            name: 'a leave the user asked for',
            reason: const DisconnectReason.left(initiator: LeaveInitiator.user),
            message: 'user is leaving the call',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.user,
            code: 'left',
          ),
          (
            name: 'a leave the app gave a reason for',
            reason: const DisconnectReason.left(
              initiator: LeaveInitiator.app,
              message: 'logged out',
            ),
            message: 'logged out',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.app,
            code: 'logged out',
          ),
          (
            name: 'a native decline',
            reason: DisconnectReason.rejected(
              byUserId: currentUserId,
              reason: CallRejectReason.decline(),
              initiator: LeaveInitiator.callkit,
            ),
            message: 'rejected: decline',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.callkit,
            code: 'call.rejected:decline',
          ),
          (
            name: 'cancelled',
            reason: const DisconnectReason.cancelled(byUserId: 'caller'),
            message: 'cancelled: caller',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'ring.cancelled',
          ),
          (
            name: 'blocked',
            reason: const DisconnectReason.blocked(),
            message: 'blocked',
            abortCode: ClientEventStandardCode.backendLeave,
            initiator: LeaveInitiator.remoteEvent,
            code: 'call.blocked',
          ),
          (
            name: 'replaced',
            reason: DisconnectReason.replaced(),
            message: 'replaced by another call',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.app,
            code: 'call.replaced',
          ),
          (
            name: 'last participant left',
            reason: DisconnectReason.lastParticipantLeft(),
            message: 'last participant left',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.app,
            code: 'call.last_participant_left',
          ),
          (
            name: 'reconnection failed',
            reason: DisconnectReason.reconnectionFailed(),
            message: 'reconnection failed',
            abortCode: ClientEventStandardCode.networkOffline,
            initiator: LeaveInitiator.sdkError,
            code: 'reconnection_failed',
          ),
          (
            name: 'failure',
            reason: const DisconnectReason.failure(
              StreamVideoException(message: 'boom'),
            ),
            message: 'failure: boom',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.sdkError,
            code: 'error',
          ),
          (
            name: 'SFU error',
            reason: const DisconnectReason.sfuError(_sfuError),
            message: 'sfu error: unspecified: kicked',
            abortCode: ClientEventStandardCode.clientAborted,
            initiator: LeaveInitiator.sdkError,
            code: 'sfu_error:unspecified',
          ),
        ];

    for (final row in pinned) {
      test(
        'a leave for ${row.name} tells the SFU "${row.message}" and reports '
        '${row.initiator.wireValue} / ${row.code}',
        () async {
          final call = harness.buildCall();
          await call.join();

          await call.leave(reason: row.reason);

          verify(() => harness.session.leave(reason: row.message)).called(1);
          final failure = harness.reporter.abortFailures.single;
          expect(failure.code, row.abortCode);
          expect(failure.reason, row.message);
          expect(failure.leaveInitiator, row.initiator);
          expect(failure.leaveReason, row.code);
        },
      );
    }

    test('the leave reason traced at teardown is the attribution', () async {
      final call = harness.buildCall();
      await call.join();

      await harness.emitSfu(
        harness.session,
        const SfuCallEndedEvent(callEndedReason: SfuCallEndedReason.ended),
      );

      verify(
        () => harness.session.trace('call.leaveReason', 'call ended'),
      ).called(1);
    });

    test('dispose reports the app', () async {
      final call = harness.buildCall();
      await call.join();

      await call.dispose();

      verify(() => harness.session.leave(reason: 'call disposed')).called(1);
      final failure = harness.reporter.abortFailures.single;
      expect(failure.leaveInitiator, LeaveInitiator.app);
      expect(failure.leaveReason, 'call disposed');
      expect(
        call.state.value.status,
        isA<CallStatusDisconnected>().having(
          (status) => status.reason,
          'reason',
          const DisconnectReason.left(
            initiator: LeaveInitiator.app,
            message: 'call disposed',
          ),
        ),
      );
    });

    test('a leave without a reason reports unknown', () async {
      final call = harness.buildCall();
      await call.join();

      await call.leave();

      final failure = harness.reporter.abortFailures.single;
      expect(failure.code, ClientEventStandardCode.clientAborted);
      expect(failure.reason, 'user is leaving the call');
      expect(failure.leaveInitiator, LeaveInitiator.unknown);
      expect(failure.leaveReason, 'left');
      expect(
        call.state.value.status,
        isA<CallStatusDisconnected>().having(
          (status) => status.reason,
          'reason',
          const DisconnectReason.left(),
        ),
      );
    });

    test('a failed SFU join tells the SFU about the failure', () async {
      harness.stubSessionStart(
        harness.session,
        () async => unrecoverableSfuFailure(),
      );
      final call = harness.buildCall();

      await call.join();

      verify(
        () => harness.session.leave(
          reason: any(named: 'reason', that: startsWith('failure: ')),
        ),
      ).called(1);
    });
  });

  group('a failed join leaves once', () {
    test(
      'an unrecoverable coordinator refusal reports one abort and returns '
      'the refusal',
      () async {
        harness.stubJoinCall(() async => unrecoverableJoinFailure());
        final call = harness.buildCall();

        final result = await call.join();

        expect(result.getErrorOrNull()?.message, 'forbidden');
        harness.verifyJoinCallCount(1);
        await harness.settleAborts(1);
        expect(harness.reporter.aborts, [
          ClientEventStandardCode.clientAborted,
        ]);
      },
    );

    test(
      'a retryable coordinator failure is retried, then reports one abort and '
      'returns the last failure',
      () async {
        harness.stubJoinCall(() async => recoverableJoinFailure());
        final call = harness.buildCall();

        final result = await call.join();

        expect(result.getErrorOrNull()?.message, 'unavailable');
        harness.verifyJoinCallCount(3);
        await harness.settleAborts(1);
        expect(harness.reporter.aborts, [
          ClientEventStandardCode.clientAborted,
        ]);
      },
    );

    test(
      'an unrecoverable SFU join error reports one abort and returns the SFU '
      'error',
      () async {
        harness.stubSessionStart(
          harness.session,
          () async => unrecoverableSfuFailure(),
        );
        final call = harness.buildCall();

        final result = await call.join();

        harness.verifyJoinCallCount(1);
        expect(result.getErrorOrNull()?.message, 'SFU disconnect');
        await harness.settleAborts(1);
        expect(harness.reporter.aborts, [
          ClientEventStandardCode.clientAborted,
        ]);
      },
    );

    test(
      'an SFU join that runs out of retries reports one abort and returns the '
      'last SFU error',
      () async {
        harness.stubSessionStart(
          harness.session,
          () async => const Result.failure(
            StreamVideoException(message: 'sfu unreachable'),
          ),
        );
        final call = harness.buildCall();

        final result = await call.join();

        // Three SFU attempts. The second reuses the first one's credentials;
        // the third asks the coordinator for another SFU after two failures
        // on the same one.
        harness
          ..verifyMakeCallSessionCount(3)
          ..verifyJoinCallCount(2);
        expect(result.getErrorOrNull()?.message, 'sfu unreachable');
        await harness.settleAborts(1);
        expect(harness.reporter.aborts, [
          ClientEventStandardCode.clientAborted,
        ]);
      },
    );
  });

  test(
    'a leave while another is tearing down waits for it, and the teardown '
    'runs once however many leaves overlap',
    () async {
      final call = harness.buildCall();
      await call.join();
      final disposeGate = Completer<void>();
      when(harness.session.dispose).thenAnswer((_) => disposeGate.future);

      final first = call.leave();
      await pumpEventQueue();
      var secondDone = false;
      final second = call.leave().whenComplete(() => secondDone = true);
      final third = call.leave();
      await pumpEventQueue();

      // Still tearing down, so the overlapping leave has not returned.
      expect(secondDone, isFalse);

      disposeGate.complete();
      await Future.wait([first, second, third]);

      verify(
        () => harness.session.leave(reason: any(named: 'reason')),
      ).called(1);
      verify(harness.session.dispose).called(1);
      expect(call.state.value.status, isA<CallStatusDisconnected>());
    },
  );

  group('end', () {
    test('ends the call on the server and settles disconnected', () async {
      final call = harness.buildCall();
      await call.join();

      final result = await call.end();

      expect(result.isSuccess, isTrue);
      verify(() => harness.permissionsManager.endCall()).called(1);
      final status = call.state.value.status;
      expect(status, isA<CallStatusDisconnected>());
      expect(
        (status as CallStatusDisconnected).reason,
        isA<DisconnectReasonEnded>(),
      );
      verify(
        () => harness.session.leave(reason: 'user is ending the call'),
      ).called(1);
    });

    test('carries who ended the call and why', () async {
      final call = harness.buildCall();
      await call.join();

      await call.end(reason: 'meeting over', initiator: LeaveInitiator.user);

      expect(
        (call.state.value.status as CallStatusDisconnected).reason,
        const DisconnectReason.ended(
          initiator: LeaveInitiator.user,
          message: 'meeting over',
        ),
      );
      verify(() => harness.session.leave(reason: 'meeting over')).called(1);
    });

    test('says this user ended it, by the time it disconnects', () async {
      final call = harness.buildCall();
      await call.join();
      final states = <CallState>[];
      final subscription = call.state.listen(states.add);
      addTearDown(subscription.cancel);

      await call.end();
      await pumpEventQueue();

      final state = states.firstWhere((s) => s.status.isDisconnected);
      expect(state.endedBy?.id, SampleCallData.defaultUserInfo.id);
    });

    test('says this user ended it when the SFU event comes first', () async {
      final call = harness.buildCall();
      await call.join();
      when(() => harness.permissionsManager.endCall()).thenAnswer((_) async {
        await harness.emitSfu(
          harness.session,
          const SfuCallEndedEvent(callEndedReason: SfuCallEndedReason.ended),
        );
        return const Result.success(none);
      });

      await call.end();
      await pumpEventQueue();

      expect(
        call.state.value.endedBy?.id,
        SampleCallData.defaultUserInfo.id,
      );
    });

    test('that fails does not say this user ended it', () async {
      when(() => harness.permissionsManager.endCall()).thenAnswer(
        (_) async => const Result.failure(
          StreamVideoException(message: 'end refused'),
        ),
      );
      final call = harness.buildCall();
      await call.join();

      await call.end();

      expect(call.state.value.endedBy, isNull);
    });

    test('without an initiator reports unknown, not a backend end', () async {
      final call = harness.buildCall();
      await call.join();

      await call.end();

      expect(
        (call.state.value.status as CallStatusDisconnected).reason,
        const DisconnectReason.ended(initiator: LeaveInitiator.unknown),
      );
    });

    test(
      'when the server refuses to end, returns the failure and the call '
      'carries on',
      () async {
        when(() => harness.permissionsManager.endCall()).thenAnswer(
          (_) async => const Result.failure(
            StreamVideoException(message: 'end refused'),
          ),
        );
        final call = harness.buildCall();
        await call.join();
        final before = call.state.value.status;

        final result = await call.end();
        await pumpEventQueue();

        expect(result.getErrorOrNull()?.message, 'end refused');
        expect(call.state.value.status, before);
        verifyNever(
          () => harness.session.leave(reason: any(named: 'reason')),
        );
        expect(harness.reporter.aborts, isEmpty);
      },
    );

    test('on a call that is not active, fails with invalid status', () async {
      final call = harness.buildCall();

      final result = await call.end();

      expect(result.getErrorOrNull()?.message, startsWith('invalid status: '));
      verifyNever(() => harness.permissionsManager.endCall());
    });

    test('disposes the SFU session once', () async {
      final call = harness.buildCall();
      await call.join();

      await call.end();
      await pumpEventQueue();

      verify(harness.session.dispose).called(1);
    });

    test('aborts and unregisters telemetry with the end', () async {
      final call = harness.buildCall();
      await call.join();

      await call.end(initiator: LeaveInitiator.user);
      await pumpEventQueue();

      final failure = harness.reporter.abortFailures.single;
      expect(failure.code, ClientEventStandardCode.clientAborted);
      expect(failure.reason, 'user is ending the call');
      expect(failure.leaveInitiator, LeaveInitiator.user);
      expect(failure.leaveReason, 'call.ended');
      expect(harness.reporter.registered, isEmpty);
    });

    test('during a join, ends it and attributes the end', () async {
      final startGate = Completer<Result<SessionStartResult>>();
      harness.stubSessionStart(harness.session, () => startGate.future);
      final call = harness.buildCall();
      final join = call.join();
      await pumpEventQueue();
      expect(call.state.value.status, isA<CallStatusActive>());

      final result = await call.end(initiator: LeaveInitiator.user);
      startGate.complete(sessionStartSuccess());
      await join;
      await pumpEventQueue();

      expect(result.isSuccess, isTrue);
      expect(
        (call.state.value.status as CallStatusDisconnected).reason,
        const DisconnectReason.ended(initiator: LeaveInitiator.user),
      );
      expect(
        harness.reporter.abortFailures.map((f) => f.leaveInitiator),
        everyElement(LeaveInitiator.user),
      );
      expect(harness.reporter.abortFailures, isNotEmpty);
      expect(harness.reporter.registered, isEmpty);
    });

    test(
      'whose own call-ended arrives before the response, disconnects once '
      "and as this side's end",
      () async {
        final call = harness.buildCall();
        await call.join();
        final statuses = recordStatuses(call);
        when(() => harness.permissionsManager.endCall()).thenAnswer((_) async {
          await harness.emitSfu(
            harness.session,
            const SfuCallEndedEvent(callEndedReason: SfuCallEndedReason.ended),
          );
          return const Result.success(none);
        });

        await call.end(reason: 'meeting over', initiator: LeaveInitiator.user);
        await pumpEventQueue();

        expect(statuses.whereType<CallStatusDisconnected>(), [
          CallStatus.disconnected(
            const DisconnectReason.ended(
              initiator: LeaveInitiator.user,
              message: 'meeting over',
            ),
          ),
        ]);
        verify(() => harness.session.leave(reason: 'meeting over')).called(1);
        expect(
          harness.reporter.abortFailures.map((f) => f.leaveInitiator),
          everyElement(LeaveInitiator.user),
        );
      },
    );

    test('a leave during the request wins, and disconnects once', () async {
      final call = harness.buildCall();
      await call.join();
      final statuses = recordStatuses(call);
      final response = Completer<Result<None>>();
      when(
        () => harness.permissionsManager.endCall(),
      ).thenAnswer((_) => response.future);

      final end = call.end(initiator: LeaveInitiator.user);
      await pumpEventQueue();
      await call.leave(
        reason: const DisconnectReason.left(initiator: LeaveInitiator.user),
      );
      response.complete(const Result.success(none));
      final result = await end;
      await pumpEventQueue();

      expect(result.isSuccess, isTrue);
      expect(statuses.whereType<CallStatusDisconnected>(), [
        CallStatus.disconnected(
          const DisconnectReason.left(initiator: LeaveInitiator.user),
        ),
      ]);
      expect(
        call.state.value.endedBy?.id,
        SampleCallData.defaultUserInfo.id,
      );
    });

    test('keeps its reason when a listener leaves on seeing the end', () async {
      final call = harness.buildCall();
      await call.join();
      final subscription = call
          .partialState((state) => state.endedBy)
          .where((endedBy) => endedBy != null)
          .listen((_) => unawaited(call.leave()));
      addTearDown(subscription.cancel);

      await call.end(initiator: LeaveInitiator.user);
      await pumpEventQueue();

      expect(
        (call.state.value.status as CallStatusDisconnected).reason,
        const DisconnectReason.ended(initiator: LeaveInitiator.user),
      );
    });

    test(
      'when the request never reaches the server, still leaves this side',
      () async {
        when(() => harness.permissionsManager.endCall()).thenAnswer(
          (_) async => Result.failure(
            StreamVideoExceptionWithCause(
              message: 'timed out',
              cause: TimeoutException('slow network'),
            ),
          ),
        );
        final call = harness.buildCall();
        await call.join();

        final result = await call.end(initiator: LeaveInitiator.user);
        await pumpEventQueue();

        expect(result.isFailure, isTrue);
        expect(
          (call.state.value.status as CallStatusDisconnected).reason,
          const DisconnectReason.left(
            initiator: LeaveInitiator.user,
            message: 'end not delivered',
          ),
        );
        verify(
          () => harness.session.leave(reason: 'end not delivered'),
        ).called(1);
      },
    );

    // The server answered, but did not decide on the end: it failed or turned
    // the request away for its rate. Only a refusal keeps the call.
    for (final (statusCode, leaves) in [
      (503, true),
      (429, true),
      (403, false),
    ]) {
      test(
        'an HTTP $statusCode answer ${leaves ? 'leaves' : 'keeps the call'}',
        () async {
          when(() => harness.permissionsManager.endCall()).thenAnswer(
            (_) async => Result.failure(
              StreamVideoExceptionWithCause(
                message: 'end failed',
                cause: StreamApiException(
                  message: 'HTTP $statusCode',
                  statusCode: statusCode,
                ),
              ),
            ),
          );
          final call = harness.buildCall();
          await call.join();

          final result = await call.end(initiator: LeaveInitiator.user);
          await pumpEventQueue();

          expect(result.isFailure, isTrue);
          if (leaves) {
            expect(
              (call.state.value.status as CallStatusDisconnected).reason,
              const DisconnectReason.left(
                initiator: LeaveInitiator.user,
                message: 'end not delivered',
              ),
            );
          } else {
            expect(
              call.state.value.status,
              isNot(isA<CallStatusDisconnected>()),
            );
            verifyNever(
              () => harness.session.leave(reason: any(named: 'reason')),
            );
          }
        },
      );
    }

    test('a request that hangs past the timeout still leaves', () async {
      final previous = CallConnectionCoordinator.endRequestTimeout;
      CallConnectionCoordinator.endRequestTimeout = const Duration(
        milliseconds: 50,
      );
      addTearDown(
        () => CallConnectionCoordinator.endRequestTimeout = previous,
      );
      when(
        () => harness.permissionsManager.endCall(),
      ).thenAnswer((_) => Completer<Result<None>>().future);
      final call = harness.buildCall();
      await call.join();

      final result = await call.end(initiator: LeaveInitiator.user);
      await pumpEventQueue();

      expect(result.getErrorOrNull()?.message, 'end request timed out');
      expect(
        (call.state.value.status as CallStatusDisconnected).reason,
        const DisconnectReason.left(
          initiator: LeaveInitiator.user,
          message: 'end not delivered',
        ),
      );
    });

    test('two ends at once ask the server once', () async {
      final call = harness.buildCall();
      await call.join();
      final response = Completer<Result<None>>();
      when(
        () => harness.permissionsManager.endCall(),
      ).thenAnswer((_) => response.future);

      final first = call.end(initiator: LeaveInitiator.user);
      final second = call.end(initiator: LeaveInitiator.user);
      response.complete(const Result.success(none));

      expect((await first).isSuccess, isTrue);
      expect((await second).isSuccess, isTrue);
      verify(() => harness.permissionsManager.endCall()).called(1);
    });

    test(
      'while a leave is disconnecting, waits for it and does not end on '
      'the server',
      () async {
        final call = harness.buildCall();
        await call.join();

        // Holds the leave inside its teardown, so end() lands mid-disconnect.
        final disposeGate = Completer<void>();
        when(harness.session.dispose).thenAnswer((_) => disposeGate.future);

        final leave = call.leave();
        await pumpEventQueue();
        var endDone = false;
        final pendingEnd = call.end().whenComplete(() => endDone = true);
        await pumpEventQueue();

        // Still tearing down, so the end has not returned.
        expect(endDone, isFalse);

        disposeGate.complete();
        await leave;
        final end = await pendingEnd;

        expect(end.isSuccess, isTrue);
        verifyNever(() => harness.permissionsManager.endCall());
        expect(call.state.value.status, isA<CallStatusDisconnected>());
      },
    );
  });

  group('client state', () {
    test('joining makes the call active and leaving removes it', () async {
      final call = harness.buildCall();
      final clientState = harness.streamVideo.state;

      await call.join();
      verify(() => clientState.setActiveCall(call)).called(1);

      await call.leave();
      verify(() => clientState.removeActiveCall(call)).called(greaterThan(0));
    });

    test('leaving the incoming call clears it', () async {
      final call = harness.buildCall();
      final clientState = harness.streamVideo.state;
      final incomingCall =
          clientState.incomingCall as MutableStateEmitter<Call?>;
      when(() => clientState.setIncomingCall(any())).thenAnswer((invocation) {
        incomingCall.value = invocation.positionalArguments.first as Call?;
        return Future.value();
      });
      incomingCall.value = call;
      await call.join();

      await call.leave();

      expect(incomingCall.value, isNull);
    });
  });
}

const _sfuError = SfuError(
  message: 'kicked',
  code: SfuErrorCode.unspecified,
  shouldRetry: false,
  reconnectStrategy: SfuReconnectionStrategy.disconnect,
);
