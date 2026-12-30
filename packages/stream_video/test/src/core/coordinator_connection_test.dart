import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/core/connection_state.dart';
import 'package:stream_video/src/errors/stream_video_exception_composer.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import '../call/fixtures/data.dart';
import '../fixtures/stream_video_fixture.dart';

class _MockPushNotificationManager extends Mock
    implements PushNotificationManager {}

/// Pins connect, disconnect and dispose of the coordinator connection, and
/// how they interleave.
void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(const UserInfo(id: 'fallback'));
  });

  late _MockPushNotificationManager push;
  late StreamVideoFixture fixture;

  ConnectionState connection() => fixture.streamVideo.state.connection.value;

  void connectUserAnswers(Future<Result<None>> Function() answer) {
    when(
      () => fixture.client.connectUser(
        any(),
        includeUserDetails: any(named: 'includeUserDetails'),
      ),
    ).thenAnswer((_) => answer());
  }

  /// Fails every connect as the socket does while offline.
  void connectUserFailsOffline() => connectUserAnswers(
    () async => Result.failure(
      StreamVideoExceptions.compose(TimeoutException('offline')),
    ),
  );

  void registerDeviceAnswers(Future<Result<None>> Function() answer) {
    when(push.registerDevice).thenAnswer((_) => answer());
  }

  void unregisterDeviceAnswers(Future<Result<None>> Function() answer) {
    when(push.unregisterDevice).thenAnswer((_) => answer());
  }

  VerificationResult verifyConnectUser() => verify(
    () => fixture.client.connectUser(
      any(),
      includeUserDetails: any(named: 'includeUserDetails'),
    ),
  );

  setUp(() {
    push = _MockPushNotificationManager();
    registerDeviceAnswers(() async => const Result.success(none));
    unregisterDeviceAnswers(() async => const Result.success(none));
    when(push.dispose).thenAnswer((_) async {});
    fixture = StreamVideoFixture(
      pushNotificationManagerProvider: (_, _) => push,
    );
  });

  tearDown(() => fixture.dispose());

  test('connect connects the user and registers the push device', () async {
    final result = await fixture.streamVideo.connect();

    expect(result.isSuccess, isTrue);
    expect(connection().isConnected, isTrue);
    verifyConnectUser().called(1);
    verify(push.registerDevice).called(1);
  });

  test('connects that overlap open one connection', () async {
    final opened = Completer<Result<None>>();
    connectUserAnswers(() => opened.future);

    final first = fixture.streamVideo.connect();
    final second = fixture.streamVideo.connect(includeUserDetails: false);
    await pumpEventQueue();
    opened.complete(const Result.success(none));

    expect((await first).isSuccess, isTrue);
    expect((await second).isSuccess, isTrue);
    // The first connect opened it, with its own user details.
    verify(
      () => fixture.client.connectUser(any(), includeUserDetails: true),
    ).called(1);
    // Each connect registers the push device.
    verify(push.registerDevice).called(2);
  });

  test(
    'every connect that asks registers the push device, also while '
    'connected',
    () async {
      await fixture.streamVideo.connect(registerPushDevice: false);
      verifyNever(push.registerDevice);

      await fixture.streamVideo.connect();
      await fixture.streamVideo.connect();

      verify(push.registerDevice).called(2);
    },
  );

  test('a disconnect during a connect leaves the user disconnected', () async {
    final opened = Completer<Result<None>>();
    connectUserAnswers(() => opened.future);

    final connecting = fixture.streamVideo.connect();
    await pumpEventQueue();
    final disconnecting = fixture.streamVideo.disconnect();
    await pumpEventQueue();
    // The disconnect waits for the connect, so the socket is not closed
    // under it.
    verifyNever(fixture.client.disconnectUser);

    opened.complete(const Result.success(none));

    expect((await connecting).isSuccess, isTrue);
    expect((await disconnecting).isSuccess, isTrue);
    verify(fixture.client.disconnectUser).called(1);
    expect(connection().isDisconnected, isTrue);
  });

  test('a connect during a disconnect leaves the user connected', () async {
    await fixture.streamVideo.connect();
    final closed = Completer<Result<None>>();
    when(fixture.client.disconnectUser).thenAnswer((_) => closed.future);

    final disconnecting = fixture.streamVideo.disconnect();
    await pumpEventQueue();
    final connecting = fixture.streamVideo.connect();
    await pumpEventQueue();
    // Still the first connect only.
    verifyConnectUser().called(1);

    closed.complete(const Result.success(none));

    expect((await disconnecting).isSuccess, isTrue);
    expect((await connecting).isSuccess, isTrue);
    verifyConnectUser().called(1);
    expect(connection().isConnected, isTrue);
  });

  test('disconnect unregisters the push device', () async {
    await fixture.streamVideo.connect();

    await fixture.streamVideo.disconnect();

    verify(push.unregisterDevice).called(1);
    verify(fixture.client.disconnectUser).called(1);
    expect(connection().isDisconnected, isTrue);
  });

  test(
    'a connect after a disconnect registers the push device again',
    () async {
      await fixture.streamVideo.connect();
      await fixture.streamVideo.disconnect();

      await fixture.streamVideo.connect();

      verify(push.registerDevice).called(2);
    },
  );

  test(
    'dispose disconnects without unregistering the push device, and refuses '
    'a later connect',
    () async {
      await fixture.streamVideo.connect();

      await fixture.streamVideo.dispose();

      verify(fixture.client.disconnectUser).called(1);
      verifyNever(push.unregisterDevice);
      expect(connection().isDisconnected, isTrue);

      final result = await fixture.streamVideo.connect();
      expect(result.isFailure, isTrue);
      verifyConnectUser().called(1);
    },
  );

  test('a dispose during a connect leaves the user disconnected', () async {
    final opened = Completer<Result<None>>();
    connectUserAnswers(() => opened.future);

    final connecting = fixture.streamVideo.connect();
    await pumpEventQueue();
    final disposing = fixture.streamVideo.dispose();
    await pumpEventQueue();
    // The dispose waits for the connect, so the socket is not closed under it.
    verifyNever(fixture.client.disconnectUser);
    opened.complete(const Result.success(none));

    await connecting;
    await disposing;
    verify(fixture.client.disconnectUser).called(1);
    expect(connection().isDisconnected, isTrue);
  });

  test('a failed connect leaves the connection failed', () async {
    connectUserAnswers(
      () async => const Result.failure(
        StreamVideoException(message: 'refused'),
      ),
    );

    final result = await fixture.streamVideo.connect();

    expect(result.isFailure, isTrue);
    expect(connection().isFailed, isTrue);
    verifyNever(push.registerDevice);
  });

  test('a connect that throws leaves the connection failed', () async {
    connectUserAnswers(() async => throw StateError('socket'));

    final result = await fixture.streamVideo.connect();

    expect(result.isFailure, isTrue);
    expect(connection().isFailed, isTrue);
  });

  group('a connect that failed on the network', () {
    test('is tried again until it connects', () {
      fakeAsync((async) {
        connectUserFailsOffline();
        Result<UserToken>? result;
        fixture.streamVideo.connect().then((it) => result = it);
        async.flushMicrotasks();
        expect(result?.isFailure, isTrue);
        expect(connection().isFailed, isTrue);

        async.elapse(const Duration(minutes: 1));
        verifyConnectUser().called(greaterThan(2));
        verifyNever(push.registerDevice);

        connectUserAnswers(() async => const Result.success(none));
        async.elapse(const Duration(seconds: 25));
        expect(connection().isConnected, isTrue);
        verifyConnectUser().called(1);
        verify(push.registerDevice).called(1);

        async.elapse(const Duration(minutes: 1));
        verifyNever(
          () => fixture.client.connectUser(
            any(),
            includeUserDetails: any(named: 'includeUserDetails'),
          ),
        );
      });
    });

    test('is not tried again after a disconnect', () {
      fakeAsync((async) {
        connectUserFailsOffline();
        fixture.streamVideo.connect();
        async.flushMicrotasks();
        fixture.streamVideo.disconnect();
        async.elapse(const Duration(minutes: 1));

        verifyConnectUser().called(1);
        expect(connection().isDisconnected, isTrue);
      });
    });

    test('is not tried again after a dispose', () {
      fakeAsync((async) {
        connectUserFailsOffline();
        fixture.streamVideo.connect();
        async.flushMicrotasks();
        fixture.streamVideo.dispose();
        async.elapse(const Duration(minutes: 1));

        verifyConnectUser().called(1);
        expect(connection().isDisconnected, isTrue);
      });
    });

    test('is not tried again when it comes due behind a disconnect', () {
      fakeAsync((async) {
        connectUserFailsOffline();
        fixture.streamVideo.connect();
        async.flushMicrotasks();

        // Holds the turn while the disconnect and then the retry queue up.
        final opened = Completer<Result<None>>();
        connectUserAnswers(() => opened.future);
        fixture.streamVideo.connect();
        fixture.streamVideo.disconnect();
        async.elapse(const Duration(minutes: 1));
        opened.complete(const Result.success(none));
        async.elapse(const Duration(minutes: 1));

        verifyConnectUser().called(2);
        expect(connection().isDisconnected, isTrue);
      });
    });

    test('still registers the push device after another connect that did '
        'not ask to', () {
      fakeAsync((async) {
        connectUserFailsOffline();
        fixture.streamVideo.connect();
        fixture.streamVideo.connect(registerPushDevice: false);
        async.flushMicrotasks();

        connectUserAnswers(() async => const Result.success(none));
        async.elapse(const Duration(minutes: 1));

        expect(connection().isConnected, isTrue);
        verify(push.registerDevice).called(1);
      });
    });
  });

  test('a connect the server refuses is not tried again', () {
    fakeAsync((async) {
      connectUserAnswers(
        () async => Result.failure(
          StreamVideoExceptions.compose(
            StreamApiException.fromApiError(
              const StreamApiError(
                code: StreamErrorCode.tokenExpired,
                details: [],
                duration: '1ms',
                message: 'refused',
                moreInfo: '',
                statusCode: 401,
              ),
            ),
          ),
        ),
      );
      fixture.streamVideo.connect();
      async.elapse(const Duration(minutes: 1));

      verifyConnectUser().called(1);
      expect(connection().isFailed, isTrue);
    });
  });

  group('a connect whose token loader failed', () {
    // Fails the first load with [error].
    StreamVideo clientFailingWith(Exception error) {
      var loads = 0;
      final client = StreamVideo.forTesting(
        'test-api-key',
        user: fixture.user,
        tokenLoader: (userId) async {
          if (loads++ == 0) throw error;
          return fakeJwt(userId);
        },
        options: StreamVideoOptions(autoConnect: false),
        coordinatorClient: fixture.client,
      );
      addTearDown(client.dispose);
      return client;
    }

    test('on the network is tried again', () {
      fakeAsync((async) {
        final client = clientFailingWith(const SocketException('offline'));
        client.connect();
        async.elapse(const Duration(minutes: 1));

        expect(client.state.connection.value.isConnected, isTrue);
        verifyConnectUser().called(1);
      });
    });

    test('for another reason is not tried again', () {
      fakeAsync((async) {
        final client = clientFailingWith(Exception('refused'));
        client.connect();
        async.elapse(const Duration(minutes: 1));

        expect(client.state.connection.value.isFailed, isTrue);
      });
    });
  });

  test('the socket\'s own events move the connection state', () async {
    await fixture.streamVideo.connect();

    fixture.events.emit(
      const CoordinatorDisconnectedEvent(userId: 'test-user'),
    );
    await pumpEventQueue();
    expect(connection().isDisconnected, isTrue);

    fixture.events.emit(
      const CoordinatorConnectedEvent(
        userId: 'test-user',
        connectionId: 'connection-id',
      ),
    );
    await pumpEventQueue();
    expect(connection().isConnected, isTrue);
  });

  test('rejects a connect for an anonymous user', () async {
    final anonymous = StreamVideoFixture(user: User.anonymous());
    addTearDown(anonymous.dispose);

    final result = await anonymous.streamVideo.connect();

    expect(result.isFailure, isTrue);
    verifyNever(
      () => anonymous.client.connectUser(
        any(),
        includeUserDetails: any(named: 'includeUserDetails'),
      ),
    );
  });

  test('a token that cannot be used leaves the connection failed', () async {
    final client = StreamVideo.forTesting(
      'test-api-key',
      user: fixture.user,
      // Issued for another user, so it is refused before the socket opens.
      userToken: fakeJwt('someone-else'),
      options: StreamVideoOptions(autoConnect: false),
      coordinatorClient: fixture.client,
    );
    addTearDown(client.dispose);

    final result = await client.connect();

    expect(result.isFailure, isTrue);
    expect(client.state.connection.value.isFailed, isTrue);
    verifyNever(
      () => fixture.client.connectUser(
        any(),
        includeUserDetails: any(named: 'includeUserDetails'),
      ),
    );
  });

  test('stays connected when setting up the connection throws', () async {
    when(() => fixture.client.events).thenThrow(StateError('events'));

    final result = await fixture.streamVideo.connect();

    expect(result.isSuccess, isTrue);
    expect(connection().isConnected, isTrue);
    verify(push.registerDevice).called(1);
  });

  test('a push registration that throws is tried again', () async {
    when(push.registerDevice).thenThrow(StateError('push'));

    final result = await fixture.streamVideo.connect();
    expect(result.isSuccess, isTrue);

    registerDeviceAnswers(() async => const Result.success(none));
    await fixture.streamVideo.connect();

    verify(push.registerDevice).called(2);
  });

  test('a failed push registration does not fail the connect', () async {
    registerDeviceAnswers(() async => failureWithError('offline'));

    final result = await fixture.streamVideo.connect();

    expect(result.isSuccess, isTrue);
    expect(connection().isConnected, isTrue);
  });

  test('a pending push registration does not block a connect', () async {
    registerDeviceAnswers(() => Completer<Result<None>>().future);

    final result = await fixture.streamVideo.connect();

    expect(result.isSuccess, isTrue);
  });

  test('a disconnect after the socket dropped still closes it', () async {
    await fixture.streamVideo.connect();
    fixture.events.emit(
      const CoordinatorDisconnectedEvent(userId: 'test-user'),
    );
    await pumpEventQueue();
    expect(connection().isDisconnected, isTrue);

    await fixture.streamVideo.disconnect();

    verify(push.unregisterDevice).called(1);
    verify(fixture.client.disconnectUser).called(1);
    // The socket coming back no longer reaches the client.
    fixture.events.emit(
      const CoordinatorConnectedEvent(
        userId: 'test-user',
        connectionId: 'connection-id',
      ),
    );
    await pumpEventQueue();
    expect(connection().isDisconnected, isTrue);
  });

  test('a disconnect, connect and disconnect run in order', () async {
    await fixture.streamVideo.connect();

    final results = await Future.wait([
      fixture.streamVideo.disconnect(),
      fixture.streamVideo.connect(),
      fixture.streamVideo.disconnect(),
    ]);

    expect(results.every((result) => result.isSuccess), isTrue);
    verifyConnectUser().called(2);
    verify(fixture.client.disconnectUser).called(2);
    expect(connection().isDisconnected, isTrue);
  });

  test('disconnects that overlap unregister and close once', () async {
    await fixture.streamVideo.connect();

    final results = await Future.wait([
      fixture.streamVideo.disconnect(),
      fixture.streamVideo.disconnect(),
    ]);

    expect(results.every((result) => result.isSuccess), isTrue);
    verify(push.unregisterDevice).called(1);
    verify(fixture.client.disconnectUser).called(1);
    expect(connection().isDisconnected, isTrue);
  });

  test(
    'a disconnect after a dispose unregisters the push device without '
    'closing the socket again',
    () async {
      await fixture.streamVideo.connect();
      await fixture.streamVideo.dispose();
      verifyNever(push.unregisterDevice);

      await fixture.streamVideo.disconnect();

      verify(push.unregisterDevice).called(1);
      verify(fixture.client.disconnectUser).called(1);
    },
  );

  test('a disconnect after a failed connect closes the socket again', () async {
    await fixture.streamVideo.connect();
    await fixture.streamVideo.disconnect();
    connectUserAnswers(
      () async => const Result.failure(StreamVideoException(message: 'ws')),
    );

    expect((await fixture.streamVideo.connect()).isFailure, isTrue);
    await fixture.streamVideo.disconnect();

    verify(push.unregisterDevice).called(2);
    verify(fixture.client.disconnectUser).called(2);
  });

  test('a failed unregister is tried again by the next disconnect', () async {
    await fixture.streamVideo.connect();
    unregisterDeviceAnswers(() async => failureWithError('offline'));

    final failed = await fixture.streamVideo.disconnect();
    final failedAgain = await fixture.streamVideo.disconnect();
    unregisterDeviceAnswers(() async => const Result.success(none));
    final retried = await fixture.streamVideo.disconnect();
    await fixture.streamVideo.disconnect();

    expect(failed.getErrorOrNull()?.message, 'offline');
    expect(failedAgain.getErrorOrNull()?.message, 'offline');
    expect(retried.isSuccess, isTrue);
    verify(push.unregisterDevice).called(3);
    verify(fixture.client.disconnectUser).called(1);
  });

  test('an unregister that throws does not stop the disconnect', () async {
    await fixture.streamVideo.connect();
    when(push.unregisterDevice).thenThrow(StateError('push'));

    final result = await fixture.streamVideo.disconnect();

    expect(result.isFailure, isTrue);
    verify(fixture.client.disconnectUser).called(1);
    expect(connection().isDisconnected, isTrue);
  });

  test('returns the socket failure when unregistering fails too', () async {
    await fixture.streamVideo.connect();
    unregisterDeviceAnswers(() async => failureWithError('push'));
    when(
      fixture.client.disconnectUser,
    ).thenAnswer((_) async => failureWithError('ws'));

    final result = await fixture.streamVideo.disconnect();

    expect(result.getErrorOrNull()?.message, 'ws');
  });

  test(
    'a socket that fails to close still leaves the user disconnected',
    () async {
      await fixture.streamVideo.connect();
      when(fixture.client.disconnectUser).thenAnswer(
        (_) async => const Result.failure(StreamVideoException(message: 'ws')),
      );

      final result = await fixture.streamVideo.disconnect();

      expect(result.isFailure, isTrue);
      expect(connection().isDisconnected, isTrue);
    },
  );

  test('a connected event watches the watched calls again', () async {
    when(
      () => fixture.client.queryCalls(
        filterConditions: any(named: 'filterConditions'),
        next: any(named: 'next'),
        prev: any(named: 'prev'),
        sorts: any(named: 'sorts'),
        limit: any(named: 'limit'),
        watch: any(named: 'watch'),
      ),
    ).thenAnswer((_) async => failureWithError('offline'));
    await fixture.streamVideo.connect();
    final call = fixture.streamVideo.makeCall(
      callType: StreamCallType.defaultType(),
      id: 'watched',
    );
    fixture.streamVideo.state.setWatchedCall(call);

    fixture.events.emit(
      const CoordinatorConnectedEvent(
        userId: 'test-user',
        connectionId: 'connection-id',
      ),
    );
    await pumpEventQueue();

    verify(
      () => fixture.client.queryCalls(
        filterConditions: {
          'cid': {
            r'$in': [call.callCid.value],
          },
        },
        next: any(named: 'next'),
        prev: any(named: 'prev'),
        sorts: any(named: 'sorts'),
        limit: any(named: 'limit'),
        watch: true,
      ),
    ).called(1);
  });

  test('the watched calls take the state the re-watch returns', () async {
    final metadata = SampleCallData.defaultCallMetadata;
    when(
      () => fixture.client.queryCalls(
        filterConditions: any(named: 'filterConditions'),
        next: any(named: 'next'),
        prev: any(named: 'prev'),
        sorts: any(named: 'sorts'),
        limit: any(named: 'limit'),
        watch: any(named: 'watch'),
      ),
    ).thenAnswer(
      (_) async => Result.success(
        QueriedCalls(
          calls: [QueriedCall(call: metadata, members: const [])],
        ),
      ),
    );
    await fixture.streamVideo.connect();
    MockCall watch(StreamCallCid cid) {
      final call = MockCall();
      when(() => call.callCid).thenReturn(cid);
      when(call.dispose).thenAnswer((_) async {});
      fixture.streamVideo.state.setWatchedCall(call);
      return call;
    }

    final returned = watch(metadata.cid);
    final sameCall = watch(metadata.cid);
    final missing = watch(StreamCallCid(cid: 'livestream:not-returned'));

    fixture.events.emit(
      const CoordinatorConnectedEvent(
        userId: 'test-user',
        connectionId: 'connection-id',
      ),
    );
    await pumpEventQueue();

    verify(() => returned.onRewatched(metadata)).called(1);
    verify(() => sameCall.onRewatched(metadata)).called(1);
    verifyNever(() => missing.onRewatched(metadata));
  });
}
