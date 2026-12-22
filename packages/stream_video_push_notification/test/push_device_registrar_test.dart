// ignore_for_file: unawaited_futures

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_video_push_notification/src/manager/push_device_registrar.dart';
import 'package:stream_video_push_notification/src/manager/push_token_source.dart';
import 'package:stream_video_push_notification/stream_video_push_notification.dart';

const _voipToken = 'voip-token';
const _fcmToken = 'fcm-token';
const _apnToken = 'apn-token';

class _MockCoordinatorClient extends Mock implements CoordinatorClient {}

/// A token source scripted by the test.
class _FakeTokenSource extends PushTokenSource {
  _FakeTokenSource(this._token);

  String? _token;
  final _refreshes = StreamController<String>.broadcast();

  /// How many times the token was read.
  int reads = 0;

  /// When set, a read waits for it.
  Completer<void>? readGate;

  Future<void> close() => _refreshes.close();

  set current(String? token) => _token = token;

  void refresh(String token) => _refreshes.add(token);

  @override
  Future<String?> token() async {
    reads++;
    await readGate?.future;
    return _token;
  }

  @override
  Stream<String> get onRefresh => _refreshes.stream;
}

/// A token source whose reads wait until the test completes or fails them.
class _PendingTokenSource extends PushTokenSource {
  var _read = Completer<String?>();

  void fail(Object error) => _read.completeError(error);

  /// Completes the pending read, if it is still pending, and answers later
  /// reads with [token].
  void succeed(String token) {
    if (!_read.isCompleted) _read.complete(token);
    _read = Completer<String?>()..complete(token);
  }

  @override
  Future<String?> token() => _read.future;

  @override
  Stream<String> get onRefresh => const Stream.empty();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockCoordinatorClient client;
  late _FakeTokenSource voipTokens;
  late _FakeTokenSource fcmTokens;
  late _FakeTokenSource apnsTokens;

  setUpAll(() {
    registerFallbackValue(PushProvider.apn);
  });

  setUp(() {
    CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;

    client = _MockCoordinatorClient();
    when(
      () => client.createDevice(
        id: any(named: 'id'),
        pushProvider: any(named: 'pushProvider'),
        pushProviderName: any(named: 'pushProviderName'),
        voipToken: any(named: 'voipToken'),
      ),
    ).thenAnswer((_) async => const Result.success(none));
    when(
      () => client.deleteDevice(id: any(named: 'id')),
    ).thenAnswer((_) async => const Result.success(none));

    voipTokens = _FakeTokenSource(_voipToken);
    fcmTokens = _FakeTokenSource(_fcmToken);
    apnsTokens = _FakeTokenSource(_apnToken);
  });

  tearDown(() async {
    CurrentPlatform.debugCurrentPlatformOverride = null;
    await voipTokens.close();
    await fcmTokens.close();
    await apnsTokens.close();
  });

  /// A registrar over the fake sources, with [storedValues] already in the
  /// preferences. The platform's own token is what the manager would hand it:
  /// the VoIP token on iOS, the Firebase token on Android.
  PushDeviceRegistrar registrar({
    bool registerApnDeviceToken = false,
    Map<String, Object> storedValues = const {},
    Stream<String> Function()? iosTokens,
  }) {
    SharedPreferences.setMockInitialValues(storedValues);
    final instance = PushDeviceRegistrar(
      client: client,
      iosPushProvider: StreamVideoPushProvider.apn(
        name: 'apn',
        tokenStreamProvider: iosTokens ?? () => voipTokens.tokens,
      ),
      androidPushProvider: StreamVideoPushProvider.firebase(
        name: 'fcm',
        tokenStreamProvider: () => fcmTokens.tokens,
      ),
      registerApnDeviceToken: registerApnDeviceToken,
      // What the manager's getDevicePushTokenVoIP answers per platform.
      currentDeviceToken: () async => switch (CurrentPlatform.type) {
        PlatformType.ios => voipTokens.token(),
        PlatformType.android => fcmTokens.token(),
        _ => null,
      },
      apnsTokenSource: apnsTokens,
    );
    addTearDown(instance.dispose);
    return instance;
  }

  /// A registrar whose iOS provider reads its tokens from [source], while the
  /// device token it deletes is the plain VoIP one.
  PushDeviceRegistrar registrarReading(_PendingTokenSource source) {
    SharedPreferences.setMockInitialValues({});
    final instance = PushDeviceRegistrar(
      client: client,
      iosPushProvider: StreamVideoPushProvider.apn(
        name: 'apn',
        tokenStreamProvider: () => source.tokens,
      ),
      androidPushProvider: StreamVideoPushProvider.firebase(
        name: 'fcm',
        tokenStreamProvider: () => fcmTokens.tokens,
      ),
      registerApnDeviceToken: false,
      currentDeviceToken: () async => _voipToken,
      apnsTokenSource: apnsTokens,
    );
    addTearDown(instance.dispose);
    return instance;
  }

  /// A registrar that registers the APNs token, read from [apns].
  PushDeviceRegistrar registrarWithApns(PushTokenSource apns) {
    SharedPreferences.setMockInitialValues({});
    final instance = PushDeviceRegistrar(
      client: client,
      iosPushProvider: StreamVideoPushProvider.apn(
        name: 'apn',
        tokenStreamProvider: () => voipTokens.tokens,
      ),
      androidPushProvider: StreamVideoPushProvider.firebase(
        name: 'fcm',
        tokenStreamProvider: () => fcmTokens.tokens,
      ),
      registerApnDeviceToken: true,
      currentDeviceToken: () async => _voipToken,
      apnsTokenSource: apns,
    );
    addTearDown(instance.dispose);
    return instance;
  }

  void createDeviceAnswers(
    Future<Result<None>> Function(Invocation invocation) answer,
  ) {
    when(
      () => client.createDevice(
        id: any(named: 'id'),
        pushProvider: any(named: 'pushProvider'),
        pushProviderName: any(named: 'pushProviderName'),
        voipToken: any(named: 'voipToken'),
      ),
    ).thenAnswer(answer);
  }

  List<String> createdIds() => verify(
    () => client.createDevice(
      id: captureAny(named: 'id'),
      pushProvider: any(named: 'pushProvider'),
      pushProviderName: any(named: 'pushProviderName'),
      voipToken: any(named: 'voipToken'),
    ),
  ).captured.cast<String>();

  List<String> deletedIds() => verify(
    () => client.deleteDevice(id: captureAny(named: 'id')),
  ).captured.cast<String>();

  Future<SharedPreferences> prefs() => SharedPreferences.getInstance();

  group('registerDevice', () {
    test('registers the VoIP token with the APN provider on iOS', () async {
      registrar().registerDevice();
      await pumpEventQueue();

      verify(
        () => client.createDevice(
          id: _voipToken,
          pushProvider: PushProvider.apn,
          pushProviderName: 'apn',
          voipToken: true,
        ),
      ).called(1);
      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        _voipToken,
      );
    });

    test(
      'registers the Firebase token with the Firebase provider on Android',
      () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;

        registrar().registerDevice();
        await pumpEventQueue();

        // Current behaviour, pinned: the Firebase token is sent as a VoIP token
        // too (bug 3 on FLU-1197; a change needs a backend check first).
        verify(
          () => client.createDevice(
            id: _fcmToken,
            pushProvider: PushProvider.firebase,
            pushProviderName: 'fcm',
            voipToken: true,
          ),
        ).called(1);
      },
    );

    test('sends nothing on an unsupported platform', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.web;

      registrar().registerDevice();
      await pumpEventQueue();

      verifyNever(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      );
    });

    test('registers the APNs token as well when asked to', () async {
      registrar(registerApnDeviceToken: true).registerDevice();
      await pumpEventQueue();

      verify(
        () => client.createDevice(
          id: _apnToken,
          pushProvider: PushProvider.apn,
          pushProviderName: 'apn',
          voipToken: false,
        ),
      ).called(1);
      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenKey),
        _apnToken,
      );
    });

    test('skips the APNs token when the platform has none', () async {
      apnsTokens.current = null;

      registrar(registerApnDeviceToken: true).registerDevice();
      await pumpEventQueue();

      expect(createdIds(), [_voipToken]);
    });

    test(
      'registers an APNs token issued after the registration started',
      () async {
        apnsTokens.current = null;

        registrar(registerApnDeviceToken: true).registerDevice();
        await pumpEventQueue();
        apnsTokens.refresh(_apnToken);
        await pumpEventQueue();

        expect(createdIds(), unorderedEquals([_voipToken, _apnToken]));
        expect(
          (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenKey),
          _apnToken,
        );
      },
    );

    test('an APNs refresh carrying the token just read is not registered '
        'again', () async {
      // The backend answers once both copies could have been sent.
      final backend = Completer<void>();
      when(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      ).thenAnswer((_) async {
        await backend.future;
        return const Result.success(none);
      });
      apnsTokens.readGate = Completer<void>();
      registrar(registerApnDeviceToken: true).registerDevice();
      await pumpEventQueue();

      // iOS stored the token and sent it while it was being read.
      apnsTokens.refresh(_apnToken);
      apnsTokens.readGate!.complete();
      await pumpEventQueue();
      backend.complete();
      await pumpEventQueue();

      expect(createdIds(), unorderedEquals([_voipToken, _apnToken]));
    });

    test(
      'reads the APNs token again on each call, and follows it once',
      () async {
        final instance = registrar(registerApnDeviceToken: true);
        instance
          ..registerDevice()
          ..registerDevice();
        await pumpEventQueue();
        apnsTokens.refresh('apn-token-2');
        await pumpEventQueue();

        expect(apnsTokens.reads, 2);
        expect(
          createdIds(),
          unorderedEquals([_voipToken, _apnToken, 'apn-token-2']),
        );
      },
    );

    test('a refresh that never reached the stream is registered by the next '
        'call', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
      final instance = registrar()..registerDevice();
      await pumpEventQueue();

      // Firebase rotated the token while nothing listened.
      fcmTokens.current = 'fcm-token-2';
      instance.registerDevice();
      await pumpEventQueue();

      expect(createdIds(), [_fcmToken, 'fcm-token-2']);
      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        'fcm-token-2',
      );
    });

    test('does not resend a token it registered before', () async {
      registrar(
        storedValues: {PushDeviceRegistrar.userDeviceTokenVoIPKey: _voipToken},
      ).registerDevice();
      await pumpEventQueue();

      verifyNever(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      );
    });

    test('registers every refreshed token', () async {
      registrar().registerDevice();
      await pumpEventQueue();
      voipTokens.refresh('voip-token-2');
      await pumpEventQueue();

      expect(createdIds(), [_voipToken, 'voip-token-2']);
      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        'voip-token-2',
      );
    });

    test('does not remember a token the backend refused', () async {
      when(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      ).thenAnswer((_) async => failureWithError('nope'));

      registrar().registerDevice();
      await pumpEventQueue();

      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        isNull,
      );
    });

    test('a token the backend refused is registered again by the next call '
        'while its stream goes on', () async {
      var calls = 0;
      when(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      ).thenAnswer(
        (_) async => calls++ == 0
            ? failureWithError('offline')
            : const Result.success(none),
      );

      final instance = registrar()..registerDevice();
      await pumpEventQueue();
      instance.registerDevice();
      await pumpEventQueue();

      expect(createdIds(), [_voipToken, _voipToken]);
      expect(voipTokens.reads, 2);
      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        _voipToken,
      );
    });

    test('an APNs token the backend refused is registered again by the next '
        'call while its stream goes on', () async {
      var apnsCalls = 0;
      when(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      ).thenAnswer(
        (invocation) async =>
            invocation.namedArguments[#voipToken] == false && apnsCalls++ == 0
            ? failureWithError('offline')
            : const Result.success(none),
      );

      final instance = registrar(registerApnDeviceToken: true)
        ..registerDevice();
      await pumpEventQueue();
      instance.registerDevice();
      await pumpEventQueue();

      expect(
        createdIds().where((id) => id == _apnToken),
        [_apnToken, _apnToken],
      );
      expect(apnsTokens.reads, 2);
      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenKey),
        _apnToken,
      );
    });

    test('a registered token is not sent again by the next call', () async {
      final instance = registrar()..registerDevice();
      await pumpEventQueue();

      instance.registerDevice();
      await pumpEventQueue();

      expect(createdIds(), [_voipToken]);
    });

    test('a token still being registered is not sent twice', () async {
      final answer = Completer<Result<None>>();
      when(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      ).thenAnswer((_) => answer.future);

      final instance = registrar()..registerDevice();
      await pumpEventQueue();
      instance.registerDevice();
      await pumpEventQueue();
      answer.complete(const Result.success(none));
      await pumpEventQueue();

      expect(createdIds(), [_voipToken]);
    });

    test(
      'a second call does not subscribe to the token stream twice',
      () async {
        final instance = registrar();
        instance.registerDevice();
        instance.registerDevice();
        await pumpEventQueue();
        voipTokens.refresh('voip-token-2');
        await pumpEventQueue();

        expect(createdIds(), [_voipToken, 'voip-token-2']);
      },
    );

    test(
      'an APNs token read after the device was unregistered is not registered',
      () async {
        final apns = _PendingTokenSource();
        final instance = registrarWithApns(apns);
        instance.registerDevice();
        await pumpEventQueue();

        final unregistered = instance.unregisterDevice();
        apns.succeed(_apnToken);
        await unregistered;
        await pumpEventQueue();

        expect(createdIds(), [_voipToken]);
      },
    );

    test('a failing APNs token read registers the provider token', () async {
      final apns = _PendingTokenSource();
      final instance = registrarWithApns(apns);

      instance.registerDevice();
      apns.fail(StateError('offline'));
      await pumpEventQueue();

      expect(createdIds(), [_voipToken]);
    });

    test(
      'a failed APNs token read is retried by the next registration',
      () async {
        final apns = _PendingTokenSource();
        final instance = registrarWithApns(apns);

        instance.registerDevice();
        apns.fail(StateError('offline'));
        await pumpEventQueue();

        apns.succeed(_apnToken);
        instance.registerDevice();
        await pumpEventQueue();

        expect(createdIds(), unorderedEquals([_voipToken, _apnToken]));
      },
    );

    test('works before the preferences have loaded', () async {
      // Registration waits for the preferences to load.
      final completer = Completer<SharedPreferences>();
      SharedPreferences.setMockInitialValues({});
      final instance = PushDeviceRegistrar(
        client: client,
        iosPushProvider: StreamVideoPushProvider.apn(
          name: 'apn',
          tokenStreamProvider: () => voipTokens.tokens,
        ),
        androidPushProvider: const StreamVideoPushProvider.firebase(
          name: 'fcm',
        ),
        registerApnDeviceToken: false,
        currentDeviceToken: voipTokens.token,
        preferences: completer.future,
      );
      addTearDown(instance.dispose);

      instance.registerDevice();
      await pumpEventQueue();
      verifyNever(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      );

      completer.complete(await SharedPreferences.getInstance());
      await pumpEventQueue();
      expect(createdIds(), [_voipToken]);
    });

    test('completes once the token is registered', () async {
      final answer = Completer<Result<None>>();
      createDeviceAnswers((_) => answer.future);
      var completed = false;

      final result = registrar().registerDevice().whenComplete(
        () => completed = true,
      );
      await pumpEventQueue();
      expect(completed, isFalse);
      answer.complete(const Result.success(none));

      expect((await result).isSuccess, isTrue);
    });

    test('waits for the APNs token too', () async {
      final apnsAnswer = Completer<Result<None>>();
      createDeviceAnswers(
        (invocation) async => invocation.namedArguments[#voipToken] == false
            ? apnsAnswer.future
            : const Result.success(none),
      );
      var completed = false;

      final result = registrar(
        registerApnDeviceToken: true,
      ).registerDevice().whenComplete(() => completed = true);
      await pumpEventQueue();
      expect(completed, isFalse);
      apnsAnswer.complete(const Result.success(none));

      expect((await result).isSuccess, isTrue);
    });

    test('succeeds for an already registered token', () async {
      createDeviceAnswers((_) async => failureWithError('offline'));

      final result = await registrar(
        storedValues: {PushDeviceRegistrar.userDeviceTokenVoIPKey: _voipToken},
      ).registerDevice();

      expect(result.isSuccess, isTrue);
    });

    test('returns the failure of createDevice', () async {
      createDeviceAnswers((_) async => failureWithError('offline'));

      final result = await registrar().registerDevice();

      expect(result.getErrorOrNull()?.message, 'offline');
    });

    test('retries the last token when its stream stays silent', () async {
      final tokens = StreamController<String>.broadcast();
      addTearDown(tokens.close);
      final instance = registrar(iosTokens: () => tokens.stream);
      createDeviceAnswers((_) async => failureWithError('offline'));
      final failed = instance.registerDevice();
      tokens.add(_voipToken);
      await failed;
      createDeviceAnswers((_) async => const Result.success(none));

      final retried = await instance.registerDevice();

      expect(retried.isSuccess, isTrue);
      expect(createdIds(), [_voipToken, _voipToken]);
    });

    test('fails when createDevice throws', () async {
      createDeviceAnswers((_) async => throw StateError('offline'));

      final result = await registrar().registerDevice();

      expect(result.getErrorOrNull()?.message, 'Bad state: offline');
    });

    test('fails when only the APNs token fails', () async {
      createDeviceAnswers(
        (invocation) async => invocation.namedArguments[#voipToken] == false
            ? failureWithError('apns')
            : const Result.success(none),
      );

      final result = await registrar(
        registerApnDeviceToken: true,
      ).registerDevice();

      expect(result.getErrorOrNull()?.message, 'apns');
    });

    test('fails when the token cannot be read', () async {
      final source = _PendingTokenSource();
      final instance = registrar(iosTokens: () => source.tokens);

      final registration = instance.registerDevice();
      source.fail(StateError('offline'));
      final result = await registration;

      expect(result.getErrorOrNull()?.message, 'Bad state: offline');
    });

    test('fails when the token stream is empty', () async {
      final instance = registrar(iosTokens: () => const Stream.empty());

      final result = await instance.registerDevice();

      expect(result.getErrorOrNull()?.message, 'No push token was issued');
    });

    test('fails on an unsupported platform', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.web;

      final result = await registrar().registerDevice();

      expect(
        result.getErrorOrNull()?.message,
        'Cannot register device: unsupported platform',
      );
    });

    test('overlapping calls share one registration', () async {
      final answer = Completer<Result<None>>();
      createDeviceAnswers((_) => answer.future);
      final instance = registrar();

      final first = instance.registerDevice();
      await pumpEventQueue();
      final second = instance.registerDevice();
      await pumpEventQueue();
      answer.complete(failureWithError('offline'));
      final results = await Future.wait([first, second]);

      expect(
        results.map((result) => result.getErrorOrNull()?.message),
        everyElement('offline'),
      );
      expect(createdIds(), [_voipToken]);
    });

    test('fails when unregistered before a token is issued', () {
      fakeAsync((async) {
        voipTokens.current = null;
        final instance = registrar();
        Result<None>? result;

        instance.registerDevice().then((value) => result = value);
        instance.unregisterDevice();
        async.elapse(nativeTokenReadTimeout);

        expect(result?.getErrorOrNull()?.message, 'No push token was issued');
      });
    });

    test('fails when unregistered during the registration', () async {
      final answer = Completer<Result<None>>();
      createDeviceAnswers((_) => answer.future);
      final instance = registrar();

      final registration = instance.registerDevice();
      await pumpEventQueue();
      await instance.unregisterDevice();
      answer.complete(const Result.success(none));
      final result = await registration;

      expect(result.getErrorOrNull()?.message, 'The device was unregistered');
    });

    test('fails when no token is issued in time', () {
      fakeAsync((async) {
        voipTokens.current = null;
        Result<None>? result;

        registrar().registerDevice().then((value) => result = value);
        async.elapse(nativeTokenReadTimeout - const Duration(seconds: 1));
        expect(result, isNull);
        async.elapse(const Duration(seconds: 1));

        expect(result?.getErrorOrNull()?.message, 'No push token was issued');
      });
    });

    test('fails when no APNs token is issued in time', () {
      fakeAsync((async) {
        apnsTokens.current = null;
        Result<None>? result;

        registrar(
          registerApnDeviceToken: true,
        ).registerDevice().then((value) => result = value);
        async.elapse(nativeTokenReadTimeout);

        expect(result?.getErrorOrNull()?.message, 'No push token was issued');
        expect(createdIds(), [_voipToken]);
      });
    });

    test('registers a token issued after the timeout', () {
      fakeAsync((async) {
        voipTokens.current = null;
        registrar().registerDevice();
        async.elapse(nativeTokenReadTimeout);

        voipTokens.refresh(_voipToken);
        async.flushMicrotasks();

        expect(createdIds(), [_voipToken]);
      });
    });

    test('does not time out during the registration', () {
      fakeAsync((async) {
        final answer = Completer<Result<None>>();
        createDeviceAnswers((_) => answer.future);
        Result<None>? result;

        registrar().registerDevice().then((value) => result = value);
        async.elapse(nativeTokenReadTimeout * 2);
        expect(result, isNull);
        answer.complete(const Result.success(none));
        async.flushMicrotasks();

        expect(result?.isSuccess, isTrue);
      });
    });
  });

  group('unregisterDevice', () {
    test('succeeds once the tokens are deleted', () async {
      final result = await registrar().unregisterDevice();

      expect(result.isSuccess, isTrue);
      expect(deletedIds(), [_voipToken]);
    });

    test('deletes every token and returns the first failure', () async {
      when(
        () => client.deleteDevice(id: _voipToken),
      ).thenAnswer((_) async => failureWithError('offline'));

      final result = await registrar(
        registerApnDeviceToken: true,
      ).unregisterDevice();

      expect(result.getErrorOrNull()?.message, 'offline');
      expect(deletedIds(), [_voipToken, _apnToken]);
    });

    test('succeeds for a token the backend does not know', () async {
      when(() => client.deleteDevice(id: _voipToken)).thenAnswer(
        (_) async => const Result.failure(
          StreamVideoExceptionWithCause(
            cause: StreamApiException(
              message: 'not found',
              statusCode: 404,
            ),
          ),
        ),
      );

      final result = await registrar().unregisterDevice();

      expect(result.isSuccess, isTrue);
    });

    test('forgets the tokens when deleting them fails', () async {
      when(
        () => client.deleteDevice(id: _voipToken),
      ).thenAnswer((_) async => failureWithError('offline'));

      await registrar(
        storedValues: {PushDeviceRegistrar.userDeviceTokenVoIPKey: _voipToken},
      ).unregisterDevice();

      expect((await prefs()).getKeys(), isEmpty);
    });

    test(
      'does not delete the APN token when registerApnDeviceToken is false',
      () async {
        // The APN token was never registered, so only the VoIP token goes.
        await registrar().unregisterDevice();

        expect(deletedIds(), [_voipToken]);
      },
    );

    test(
      'deletes the current APN token when registerApnDeviceToken is true',
      () async {
        await registrar(registerApnDeviceToken: true).unregisterDevice();

        expect(deletedIds(), [_voipToken, _apnToken]);
      },
    );

    test(
      'deletes a stored APN token after registerApnDeviceToken was disabled',
      () async {
        await registrar(
          storedValues: {PushDeviceRegistrar.userDeviceTokenKey: _apnToken},
        ).unregisterDevice();

        expect(deletedIds(), [_voipToken, _apnToken]);
      },
    );

    test(
      'deletes both the stored and the current VoIP token when they differ',
      () async {
        await registrar(
          storedValues: {
            PushDeviceRegistrar.userDeviceTokenVoIPKey: 'old-voip-token',
          },
        ).unregisterDevice();

        expect(deletedIds(), [_voipToken, 'old-voip-token']);
      },
    );

    test('deletes the same VoIP token only once', () async {
      await registrar(
        storedValues: {PushDeviceRegistrar.userDeviceTokenVoIPKey: _voipToken},
      ).unregisterDevice();

      expect(deletedIds(), [_voipToken]);
    });

    test('completes when the APNs token read fails', () async {
      final apns = _PendingTokenSource();
      final instance = registrarWithApns(apns);

      final unregistered = instance.unregisterDevice();
      await pumpEventQueue();
      apns.fail(StateError('offline'));
      await unregistered;

      expect(deletedIds(), [_voipToken]);
    });

    test(
      'deletes both the stored and the current APN token when they differ',
      () async {
        await registrar(
          registerApnDeviceToken: true,
          storedValues: {
            PushDeviceRegistrar.userDeviceTokenKey: 'old-apn-token',
          },
        ).unregisterDevice();

        expect(deletedIds(), [_voipToken, 'old-apn-token', _apnToken]);
      },
    );

    test('deletes the same APN token only once', () async {
      await registrar(
        registerApnDeviceToken: true,
        storedValues: {PushDeviceRegistrar.userDeviceTokenKey: _apnToken},
      ).unregisterDevice();

      expect(deletedIds(), [_voipToken, _apnToken]);
    });

    test('skips the APN token when the platform reports none', () async {
      apnsTokens.current = null;

      await registrar(registerApnDeviceToken: true).unregisterDevice();

      expect(deletedIds(), [_voipToken]);
    });

    test('deletes the Firebase token on Android', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;

      await registrar(registerApnDeviceToken: true).unregisterDevice();

      // No APN token off iOS, whatever the flag says.
      expect(deletedIds(), [_fcmToken]);
    });

    test('clears the stored tokens', () async {
      await registrar(
        storedValues: {
          PushDeviceRegistrar.userDeviceTokenKey: _apnToken,
          PushDeviceRegistrar.userDeviceTokenVoIPKey: _voipToken,
        },
      ).unregisterDevice();

      final preferences = await prefs();
      expect(
        preferences.getString(PushDeviceRegistrar.userDeviceTokenKey),
        isNull,
      );
      expect(
        preferences.getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        isNull,
      );
    });

    test('stops registering refreshed tokens', () async {
      final instance = registrar(registerApnDeviceToken: true);
      instance.registerDevice();
      await pumpEventQueue();

      await instance.unregisterDevice();
      voipTokens.refresh('voip-token-2');
      apnsTokens.refresh('apn-token-2');
      await pumpEventQueue();

      expect(createdIds(), unorderedEquals([_voipToken, _apnToken]));
    });

    test('works off mobile, where nothing was registered', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.web;

      await registrar(
        storedValues: {PushDeviceRegistrar.userDeviceTokenKey: _apnToken},
      ).unregisterDevice();

      // Only what the preferences remember; the platform has no token.
      expect(deletedIds(), [_apnToken]);
    });

    test(
      'stops registering refreshed tokens when no token can be read',
      () async {
        final instance = registrar();
        instance.registerDevice();
        await pumpEventQueue();
        voipTokens.current = null;

        await instance.unregisterDevice();
        voipTokens.refresh('voip-token-2');
        await pumpEventQueue();

        expect(createdIds(), [_voipToken]);
      },
    );

    test(
      'deletes the stored VoIP token when the current token read fails',
      () async {
        SharedPreferences.setMockInitialValues({
          PushDeviceRegistrar.userDeviceTokenKey: _apnToken,
          PushDeviceRegistrar.userDeviceTokenVoIPKey: _voipToken,
        });
        final instance = PushDeviceRegistrar(
          client: client,
          iosPushProvider: StreamVideoPushProvider.apn(
            name: 'apn',
            tokenStreamProvider: () => voipTokens.tokens,
          ),
          androidPushProvider: StreamVideoPushProvider.firebase(
            name: 'fcm',
            tokenStreamProvider: () => fcmTokens.tokens,
          ),
          registerApnDeviceToken: false,
          currentDeviceToken: () async => throw StateError('offline'),
          apnsTokenSource: apnsTokens,
        );
        addTearDown(instance.dispose);

        await instance.unregisterDevice();

        expect(deletedIds(), [_voipToken, _apnToken]);
        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getKeys(), isEmpty);
      },
    );

    test('a registration still in flight does not store its token', () async {
      final created = Completer<Result<None>>();
      when(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      ).thenAnswer((_) => created.future);
      final instance = registrar();
      instance.registerDevice();
      await pumpEventQueue();

      await instance.unregisterDevice();
      created.complete(const Result.success(none));
      await pumpEventQueue();

      final preferences = await SharedPreferences.getInstance();
      expect(
        preferences.getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        isNull,
      );
    });

    test('completes while the first token read is still pending', () async {
      final pending = _PendingTokenSource();
      final instance = registrarReading(pending);
      instance.registerDevice();
      await pumpEventQueue();

      await instance.unregisterDevice().timeout(const Duration(seconds: 1));

      expect(deletedIds(), [_voipToken]);
    });

    test('completes when the pending first token read fails', () async {
      final pending = _PendingTokenSource();
      final instance = registrarReading(pending);
      instance.registerDevice();
      await pumpEventQueue();

      final unregistered = instance.unregisterDevice();
      pending.fail(StateError('offline'));

      await expectLater(unregistered, completes);
    });

    test('a registration after it subscribes to the tokens again', () async {
      final instance = registrar();
      instance.registerDevice();
      await pumpEventQueue();
      await instance.unregisterDevice();

      instance.registerDevice();
      await pumpEventQueue();
      voipTokens.refresh('voip-token-2');
      await pumpEventQueue();

      // The stored token was forgotten by the unregister, so the current one
      // is sent again, then the refreshed one.
      expect(createdIds(), [_voipToken, _voipToken, 'voip-token-2']);
    });

    test('a registration still in flight does not hold up the same token '
        'registered after it', () async {
      final firstAnswer = Completer<Result<None>>();
      var calls = 0;
      when(
        () => client.createDevice(
          id: any(named: 'id'),
          pushProvider: any(named: 'pushProvider'),
          pushProviderName: any(named: 'pushProviderName'),
          voipToken: any(named: 'voipToken'),
        ),
      ).thenAnswer(
        (_) async =>
            calls++ == 0 ? firstAnswer.future : const Result.success(none),
      );

      final instance = registrar();
      instance.registerDevice();
      await pumpEventQueue();
      await instance.unregisterDevice();

      instance.registerDevice();
      await pumpEventQueue();
      firstAnswer.complete(const Result.success(none));
      await pumpEventQueue();

      expect(createdIds(), [_voipToken, _voipToken]);
      expect(
        (await prefs()).getString(PushDeviceRegistrar.userDeviceTokenVoIPKey),
        _voipToken,
      );
    });

    test('a registration after it follows the APNs token again', () async {
      final instance = registrar(registerApnDeviceToken: true);
      instance.registerDevice();
      await pumpEventQueue();
      await instance.unregisterDevice();

      instance.registerDevice();
      await pumpEventQueue();
      apnsTokens.refresh('apn-token-2');
      await pumpEventQueue();

      expect(createdIds().where((id) => id != _voipToken), [
        _apnToken,
        _apnToken,
        'apn-token-2',
      ]);
      expect(apnsTokens.reads, greaterThanOrEqualTo(2));
    });
  });

  group('dispose', () {
    test('stops registering refreshed tokens', () async {
      final instance = registrar();
      instance.registerDevice();
      await pumpEventQueue();

      await instance.dispose();
      voipTokens.refresh('voip-token-2');
      await pumpEventQueue();

      expect(createdIds(), [_voipToken]);
    });

    test('stops registering refreshed APNs tokens', () async {
      final instance = registrar(registerApnDeviceToken: true);
      instance.registerDevice();
      await pumpEventQueue();

      await instance.dispose();
      apnsTokens.refresh('apn-token-2');
      await pumpEventQueue();

      expect(createdIds(), unorderedEquals([_voipToken, _apnToken]));
    });

    test('completes while the first token read is still pending', () async {
      final instance = registrarReading(_PendingTokenSource());
      instance.registerDevice();
      await pumpEventQueue();

      await instance.dispose().timeout(const Duration(seconds: 1));
    });
  });

  group('a failing token stream', () {
    test('is subscribed to again by the next registration', () async {
      final failing = _PendingTokenSource();
      final instance = registrarReading(failing);
      instance.registerDevice();
      failing.fail(StateError('offline'));
      await pumpEventQueue();

      instance.registerDevice();
      failing.succeed(_voipToken);
      await pumpEventQueue();

      expect(createdIds(), [_voipToken]);
    });
  });
}
