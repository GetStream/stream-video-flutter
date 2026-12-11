// ignore_for_file: avoid_redundant_argument_values

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/debug.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/models/call_joined_data.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';
import 'fixtures/connection_harness.dart' show waitUntil;
import 'fixtures/data.dart';

CallMetadata _metadataWithSettings(CallSettings settings) {
  return CallMetadata(
    cid: SampleCallData.defaultCid,
    details: SampleCallData.defaultCallMetadata.details,
    settings: settings,
    session: const CallSessionData(),
    users: const {},
    members: const {},
  );
}

CoordinatorJoined _joinedWithSettings(
  CallSettings settings, {
  List<CallPermission> ownCapabilities = const [],
}) {
  return CoordinatorJoined(
    wasCreated: true,
    members: const {},
    users: const {},
    duration: '0',
    statsOptions: const StatsOptions(
      enableRtcStats: true,
      reportingIntervalMs: 5000,
    ),
    ownCapabilities: ownCapabilities,
    metadata: _metadataWithSettings(settings),
    transport: CallJoinTransportSfu(SampleCallData.defaultCredentials),
  );
}

/// Polls until [mockCall] has been invoked at least once, or fails after
/// [timeout]. This avoids fragile fixed-duration sleeps by yielding the
/// event loop in a tight retry loop until the async reconnect chain completes.
Future<void> _waitForMockCall(
  dynamic Function() mockCall, {
  Duration timeout = const Duration(seconds: 2),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    try {
      verify(mockCall).called(greaterThanOrEqualTo(1));
      return;
    } on TestFailure {
      // Not yet — yield and retry.
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }
  // Final attempt — let it throw if still not called.
  verify(mockCall).called(greaterThanOrEqualTo(1));
}

/// Has [call] rejoin, as an SFU error asking for it would, and waits until
/// the rejoin has started [callSession] a second time and the call is
/// connected again.
Future<void> _rejoin(Call call, MockCallSession callSession) async {
  var starts = 1;
  when(
    () => callSession.start(
      reconnectDetails: any(named: 'reconnectDetails'),
      onRtcManagerCreatedCallback: any(named: 'onRtcManagerCreatedCallback'),
      isAnonymousUser: any(named: 'isAnonymousUser'),
      capabilities: any(named: 'capabilities'),
      unifiedSessionId: any(named: 'unifiedSessionId'),
      clientEventRetryCount: any(named: 'clientEventRetryCount'),
    ),
  ).thenAnswer((_) async {
    starts++;
    return Result.success(
      (
        callState: createTestSfuCallState(),
        fastReconnectDeadline: Duration.zero,
      ),
    );
  });

  call.debugReceiveSfuError(SfuReconnectionStrategy.rejoin);

  await waitUntil(
    () => starts >= 2 && call.state.value.status is CallStatusConnected,
  );
  await pumpEventQueue();
}

void main() {
  setUpAll(() {
    registerMockFallbackValues();
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('Call audio processing', () {
    late BehaviorSubject<InternetStatus> internetStatusController;
    late MockCoordinatorClient coordinatorClient;
    late MockCallSession callSession;
    late MockCallHost mockStreamVideo;
    late MockPermissionsManager mockPermissionsManager;

    setUp(() {
      internetStatusController = BehaviorSubject<InternetStatus>.seeded(
        InternetStatus.connected,
      );
      coordinatorClient = setupMockCoordinatorClient();
      callSession = setupMockCallSession();
      mockStreamVideo = setupMockCallHost();
      mockPermissionsManager = MockPermissionsManager();
    });

    tearDown(() async {
      await internetStatusController.close();
    });

    // ---------------------------------------------------------------
    // startAudioProcessing
    // ---------------------------------------------------------------
    group('startAudioProcessing', () {
      test('returns error when audio processor is not configured', () async {
        when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(false);

        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(callSession: callSession),
          streamVideo: mockStreamVideo,
        );

        await call.join();

        final result = await call.startAudioProcessing();

        expect(result.isFailure, isTrue);
      });

      test(
        'returns error when user lacks enableNoiseCancellation permission',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(false);

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          final result = await call.startAudioProcessing();

          expect(result.isFailure, isTrue);
        },
      );

      test(
        'returns failure when device does not support advanced audio processing',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            mockStreamVideo.deviceSupportsAdvancedAudioProcessing,
          ).thenAnswer((_) async => const Result.success(false));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          final result = await call.startAudioProcessing(
            requireAdvancedAudioProcessingSupport: true,
          );

          expect(result.isFailure, isTrue);
        },
      );

      test(
        'returns error when advanced audio processing check itself fails',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            mockStreamVideo.deviceSupportsAdvancedAudioProcessing,
          ).thenAnswer(
            (_) async => const Result.failure(
              StreamVideoException(message: 'check failed'),
            ),
          );

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          final result = await call.startAudioProcessing(
            requireAdvancedAudioProcessingSupport: true,
          );

          expect(result.isFailure, isTrue);
        },
      );

      test(
        'enables audio processing and notifies SFU on success',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          final result = await call.startAudioProcessing();

          expect(result.isSuccess, isTrue);
          expect(call.state.value.isAudioProcessing, isTrue);
          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(1);
          await pumpEventQueue();
          verify(callSession.notifyNoiseCancellationStarted).called(1);
        },
      );

      test(
        'does not notify SFU or update state when setAudioProcessingEnabled fails',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer(
            (_) async => const Result.failure(
              StreamVideoException(message: 'enable failed'),
            ),
          );

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          final result = await call.startAudioProcessing();

          expect(result.isFailure, isTrue);
          expect(call.state.value.isAudioProcessing, isFalse);
          verifyNever(callSession.notifyNoiseCancellationStarted);
        },
      );

      test(
        'succeeds without advanced-support check when requireAdvanced is false',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          final result = await call.startAudioProcessing(
            requireAdvancedAudioProcessingSupport: false,
          );

          expect(result.isSuccess, isTrue);
          verifyNever(mockStreamVideo.deviceSupportsAdvancedAudioProcessing);
        },
      );
    });

    // ---------------------------------------------------------------
    // stopAudioProcessing
    // ---------------------------------------------------------------
    group('stopAudioProcessing', () {
      test('returns error when audio processor is not configured', () async {
        when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(false);

        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(callSession: callSession),
          streamVideo: mockStreamVideo,
        );

        await call.join();

        final result = await call.stopAudioProcessing();

        expect(result.isFailure, isTrue);
      });

      test('disables audio processing and notifies SFU on success', () async {
        when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
        when(
          () => mockPermissionsManager.hasPermission(
            CallPermission.enableNoiseCancellation,
          ),
        ).thenReturn(true);
        when(
          () => mockStreamVideo.setAudioProcessingEnabled(true),
        ).thenAnswer((_) async => const Result.success(none));
        when(
          () => mockStreamVideo.setAudioProcessingEnabled(false),
        ).thenAnswer((_) async => const Result.success(none));
        when(
          callSession.notifyNoiseCancellationStarted,
        ).thenAnswer((_) async => const Result.success(none));
        when(
          callSession.notifyNoiseCancellationStopped,
        ).thenAnswer((_) async => const Result.success(none));

        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(callSession: callSession),
          streamVideo: mockStreamVideo,
          permissionManager: mockPermissionsManager,
        );

        await call.join();

        await call.startAudioProcessing();
        expect(call.state.value.isAudioProcessing, isTrue);

        final result = await call.stopAudioProcessing();

        expect(result.isSuccess, isTrue);
        expect(call.state.value.isAudioProcessing, isFalse);
        verify(
          () => mockStreamVideo.setAudioProcessingEnabled(false),
        ).called(1);
        await pumpEventQueue();
        verify(callSession.notifyNoiseCancellationStopped).called(1);
      });

      test(
        'notifies SFU when it stops during a start that is running',
        () async {
          final enabling = Completer<Result<None>>();
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) => enabling.future);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(false),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStopped,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          final start = call.startAudioProcessing();
          await pumpEventQueue();
          final stop = call.stopAudioProcessing();
          enabling.complete(const Result.success(none));
          await start;
          await stop;
          await pumpEventQueue();

          expect(call.state.value.isAudioProcessing, isFalse);
          verify(callSession.notifyNoiseCancellationStarted).called(1);
          verify(callSession.notifyNoiseCancellationStopped).called(1);
        },
      );

      test(
        'tells the SFU about a stop only after the start before it',
        () async {
          final started = Completer<Result<None>>();
          final notified = <String>[];
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(any()),
          ).thenAnswer((_) async => const Result.success(none));
          when(callSession.notifyNoiseCancellationStarted).thenAnswer((_) {
            notified.add('started');
            return started.future;
          });
          when(callSession.notifyNoiseCancellationStopped).thenAnswer((
            _,
          ) async {
            notified.add('stopped');
            return const Result.success(none);
          });

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          await call.startAudioProcessing();
          await call.stopAudioProcessing();
          await pumpEventQueue();
          expect(notified, ['started']);

          started.complete(const Result.success(none));
          await pumpEventQueue();
          expect(notified, ['started', 'stopped']);
        },
      );

      test('does not notify SFU when audio processing never started', () async {
        when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
        when(
          () => mockStreamVideo.setAudioProcessingEnabled(false),
        ).thenAnswer((_) async => const Result.success(none));

        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(callSession: callSession),
          streamVideo: mockStreamVideo,
        );

        await call.join();

        final result = await call.stopAudioProcessing();

        expect(result.isSuccess, isTrue);
        expect(call.state.value.isAudioProcessing, isFalse);
        verifyNever(callSession.notifyNoiseCancellationStopped);
      });

      test(
        'does not notify SFU or update state when disable fails',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(false),
          ).thenAnswer(
            (_) async => const Result.failure(
              StreamVideoException(message: 'disable failed'),
            ),
          );
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();
          await call.startAudioProcessing();
          expect(call.state.value.isAudioProcessing, isTrue);

          final result = await call.stopAudioProcessing();

          expect(result.isFailure, isTrue);
          expect(call.state.value.isAudioProcessing, isTrue);
          verifyNever(callSession.notifyNoiseCancellationStopped);
        },
      );
    });

    // ---------------------------------------------------------------
    // Auto-on noise cancellation on join
    // ---------------------------------------------------------------
    group('setAudioConfigurationPolicy', () {
      test('is rejected while a join is pending', () async {
        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(callSession: callSession),
          streamVideo: mockStreamVideo,
        );

        // join() records itself as pending before its first await, while the
        // status has not moved on yet.
        final join = call.join();
        final result = call.setAudioConfigurationPolicy(
          const AudioConfigurationPolicy.hiFi(),
        );

        expect(result.isFailure, isTrue);
        expect(call.state.value.preferences.audioConfigurationPolicy, isNull);

        await join;
      });
    });

    group('auto-on noise cancellation on join', () {
      test(
        'starts audio processing when call settings have autoOn mode',
        () async {
          const autoOnSettings = CallSettings(
            audio: StreamAudioSettings(
              noiseCancellation: StreamNoiceCancellingSettings(
                mode: FeatureActivationMode.autoOn,
              ),
            ),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(
                autoOnSettings,
                ownCapabilities: [CallPermission.enableNoiseCancellation],
              ),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            mockStreamVideo.deviceSupportsAdvancedAudioProcessing,
          ).thenAnswer((_) async => const Result.success(true));
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();

          // startAudioProcessing is called via unawaited, pump microtask queue
          await Future<void>.delayed(Duration.zero);

          verify(
            mockStreamVideo.deviceSupportsAdvancedAudioProcessing,
          ).called(1);
          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(1);
        },
      );

      test(
        'defers autoOn while the microphone uses musicHighQuality, and '
        'starts it when leaving music',
        () async {
          const settings = CallSettings(
            audio: StreamAudioSettings(
              hifiAudioEnabled: true,
              noiseCancellation: StreamNoiceCancellingSettings(
                mode: FeatureActivationMode.autoOn,
              ),
            ),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(
                settings,
                ownCapabilities: [CallPermission.enableNoiseCancellation],
              ),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            mockStreamVideo.deviceSupportsAdvancedAudioProcessing,
          ).thenAnswer((_) async => const Result.success(true));
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(any()),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
            stateManager: CallStateNotifier(
              createTestCallState(
                currentUserId: SampleCallData.defaultUserInfo.id,
              ).copyWith(settings: settings),
            ),
          );

          // Chosen before joining, while noise cancellation is still off.
          final switched = await call.setAudioBitrateProfile(
            SfuAudioBitrateProfile.musicHighQuality,
          );
          expect(switched.isSuccess, isTrue);

          await call.join();
          await Future<void>.delayed(Duration.zero);

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(true));

          call.setAudioBitrateProfile(SfuAudioBitrateProfile.voiceStandard);
          await Future<void>.delayed(Duration.zero);

          // The deferred start keeps autoOn's device-capability check.
          verify(
            mockStreamVideo.deviceSupportsAdvancedAudioProcessing,
          ).called(1);
          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(1);
        },
      );

      test(
        'a rejoin in musicHighQuality keeps noise cancellation off when it '
        'was off before music',
        () async {
          const settings = CallSettings(
            audio: StreamAudioSettings(
              hifiAudioEnabled: true,
              noiseCancellation: StreamNoiceCancellingSettings(
                mode: FeatureActivationMode.autoOn,
              ),
            ),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(
                settings,
                ownCapabilities: [CallPermission.enableNoiseCancellation],
              ),
            ),
          );
          // Fast reconnect fails, so the reconnect falls back to a rejoin.
          when(
            () => callSession.fastReconnect(
              reconnectDetails: any(named: 'reconnectDetails'),
              capabilities: any(named: 'capabilities'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => const Result.failure(
              VideoError(message: 'fast reconnect failed'),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            mockStreamVideo.deviceSupportsAdvancedAudioProcessing,
          ).thenAnswer((_) async => const Result.success(true));
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(any()),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStopped,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();
          await Future<void>.delayed(Duration.zero);
          // autoOn started it; the user turns it off, then switches to music.
          await call.stopAudioProcessing();
          call.setAudioBitrateProfile(SfuAudioBitrateProfile.musicHighQuality);
          await Future<void>.delayed(Duration.zero);
          clearInteractions(mockStreamVideo);
          clearInteractions(coordinatorClient);

          internetStatusController.add(InternetStatus.disconnected);
          await Future<void>.delayed(Duration.zero);
          internetStatusController.add(InternetStatus.connected);

          // The rejoin runs after a 3-second stability window.
          await _waitForMockCall(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
            timeout: const Duration(seconds: 5),
          );
          await Future<void>.delayed(const Duration(milliseconds: 50));

          call.setAudioBitrateProfile(SfuAudioBitrateProfile.voiceStandard);
          await Future<void>.delayed(Duration.zero);

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(true));
        },
      );

      test(
        'does not start audio processing when noiseCancellation is null',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
          );

          await call.join();
          await Future<void>.delayed(Duration.zero);

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(any()));
        },
      );

      test(
        'does not start audio processing when mode is available (not autoOn)',
        () async {
          const availableSettings = CallSettings(
            audio: StreamAudioSettings(
              noiseCancellation: StreamNoiceCancellingSettings(
                mode: FeatureActivationMode.available,
              ),
            ),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(availableSettings),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
          );

          await call.join();
          await Future<void>.delayed(Duration.zero);

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(any()));
        },
      );

      test(
        'does not start audio processing when processor is not configured',
        () async {
          const autoOnSettings = CallSettings(
            audio: StreamAudioSettings(
              noiseCancellation: StreamNoiceCancellingSettings(
                mode: FeatureActivationMode.autoOn,
              ),
            ),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(autoOnSettings),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(false);

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
          );

          await call.join();
          await Future<void>.delayed(Duration.zero);

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(any()));
        },
      );
    });

    // ---------------------------------------------------------------
    // Re-bind audio filter after rejoin / migrate
    // ---------------------------------------------------------------
    group('re-bind audio filter after rejoin/migrate', () {
      test(
        'rebinds audio processing after rejoin when processing was active',
        () async {
          // Make fast reconnect fail so the system falls back to rejoin,
          // which is the code path that re-binds the audio filter.
          when(
            () => callSession.fastReconnect(
              reconnectDetails: any(named: 'reconnectDetails'),
              capabilities: any(named: 'capabilities'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => const Result.failure(
              StreamVideoException(message: 'fast reconnect failed'),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          final joinResult = await call.join();
          expect(joinResult.isSuccess, isTrue);

          await call.startAudioProcessing();
          expect(call.state.value.isAudioProcessing, isTrue);

          // 1 call so far from startAudioProcessing
          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(1);

          // Trigger network reconnection — fast reconnect will fail,
          // causing a fallback to rejoin which hits the rebind path.
          internetStatusController.add(InternetStatus.disconnected);
          await Future<void>.delayed(Duration.zero);
          internetStatusController.add(InternetStatus.connected);

          // Fast reconnect failure now correctly propagates to the outer
          // reconnect loop, which runs a 3-second stability window before
          // attempting REJOIN. Allow 5 seconds total for the rejoin + rebind.
          await _waitForMockCall(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
            timeout: const Duration(seconds: 5),
          );
        },
      );

      test(
        'rebinds after a rejoin once the rejoin has completed',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(any()),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();
          await call.startAudioProcessing();
          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(1);

          await _rejoin(call, callSession);

          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(1);
        },
        timeout: const Timeout(Duration(seconds: 20)),
      );

      test(
        'does not rebind when audio processing was stopped before a rejoin',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(any()),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStopped,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();
          await call.startAudioProcessing();
          await call.stopAudioProcessing();
          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(1);

          await _rejoin(call, callSession);

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(true));
        },
        timeout: const Timeout(Duration(seconds: 20)),
      );

      test(
        'does not rebind when processor is not configured',
        () async {
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(false);

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
          );

          final joinResult = await call.join();
          expect(joinResult.isSuccess, isTrue);

          await _rejoin(call, callSession);

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(any()));
        },
        timeout: const Timeout(Duration(seconds: 20)),
      );
    });

    // ---------------------------------------------------------------
    // clear() audio processing teardown
    // ---------------------------------------------------------------
    group('clear() audio processing teardown', () {
      test('stops audio processing on leave after a manual start', () async {
        final activeCallsEmitter = MutableStateEmitter<List<Call>>(
          [],
          sync: true,
        );
        final clientState = setupMockClientState();
        when(
          () => clientState.activeCalls,
        ).thenAnswer((_) => activeCallsEmitter);

        final streamVideo = setupMockCallHost(clientState: clientState);
        when(streamVideo.isAudioProcessorConfigured).thenReturn(true);
        when(
          () => streamVideo.setAudioProcessingEnabled(any()),
        ).thenAnswer((_) async => const Result.success(none));
        when(
          () => mockPermissionsManager.hasPermission(
            CallPermission.enableNoiseCancellation,
          ),
        ).thenReturn(true);
        when(
          callSession.notifyNoiseCancellationStarted,
        ).thenAnswer((_) async => const Result.success(none));
        when(
          callSession.notifyNoiseCancellationStopped,
        ).thenAnswer((_) async => const Result.success(none));

        final call = createTestCall(
          networkMonitor: setupMockInternetConnection(
            statusStream: internetStatusController,
          ),
          coordinatorClient: coordinatorClient,
          sessionFactory: setupMockSessionFactory(callSession: callSession),
          streamVideo: streamVideo,
          permissionManager: mockPermissionsManager,
        );

        await call.join();
        await call.startAudioProcessing();
        activeCallsEmitter.value = [call];

        await call.leave();
        await Future<void>.delayed(Duration.zero);

        verify(() => streamVideo.setAudioProcessingEnabled(false)).called(1);
      });

      test(
        'stops audio processing on leave when autoOn and no other call needs it',
        () async {
          const autoOnSettings = CallSettings(
            audio: StreamAudioSettings(
              noiseCancellation: StreamNoiceCancellingSettings(
                mode: FeatureActivationMode.autoOn,
              ),
            ),
          );

          final activeCallsEmitter = MutableStateEmitter<List<Call>>(
            [],
            sync: true,
          );

          final clientState = setupMockClientState();
          when(
            () => clientState.activeCalls,
          ).thenAnswer((_) => activeCallsEmitter);

          final streamVideo = setupMockCallHost(clientState: clientState);
          when(streamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => streamVideo.setAudioProcessingEnabled(false),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            () => streamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) async => const Result.success(none));

          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStopped,
          ).thenAnswer((_) async => const Result.success(none));

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(
                autoOnSettings,
                ownCapabilities: [CallPermission.enableNoiseCancellation],
              ),
            ),
          );

          when(
            streamVideo.deviceSupportsAdvancedAudioProcessing,
          ).thenAnswer((_) async => const Result.success(true));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: streamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();
          await Future<void>.delayed(Duration.zero);

          await call.leave();
          await Future<void>.delayed(Duration.zero);

          verify(
            () => streamVideo.setAudioProcessingEnabled(false),
          ).called(greaterThanOrEqualTo(1));
        },
      );

      test(
        'keeps audio processing on leave while another call is processing audio',
        () async {
          const autoOnSettings = CallSettings(
            audio: StreamAudioSettings(
              noiseCancellation: StreamNoiceCancellingSettings(
                mode: FeatureActivationMode.autoOn,
              ),
            ),
          );

          final activeCallsEmitter = MutableStateEmitter<List<Call>>(
            [],
            sync: true,
          );

          final clientState = setupMockClientState();
          when(
            () => clientState.activeCalls,
          ).thenAnswer((_) => activeCallsEmitter);

          final streamVideo = setupMockCallHost(clientState: clientState);
          when(streamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => streamVideo.setAudioProcessingEnabled(false),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            () => streamVideo.setAudioProcessingEnabled(true),
          ).thenAnswer((_) async => const Result.success(none));

          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStopped,
          ).thenAnswer((_) async => const Result.success(none));

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(
                autoOnSettings,
                ownCapabilities: [CallPermission.enableNoiseCancellation],
              ),
            ),
          );

          when(
            streamVideo.deviceSupportsAdvancedAudioProcessing,
          ).thenAnswer((_) async => const Result.success(true));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: streamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();
          await Future<void>.delayed(Duration.zero);

          // Started by hand in the other call, which is not set to autoOn.
          final other = MockCall();
          when(
            () => other.callCid,
          ).thenReturn(StreamCallCid(cid: 'default:other'));
          final otherState = MutableStateEmitter(
            createActiveCallState().copyWith(isAudioProcessing: true),
          );
          when(() => other.state).thenAnswer((_) => otherState);
          activeCallsEmitter.value = [call, other];

          await call.leave();
          await Future<void>.delayed(Duration.zero);

          verifyNever(() => streamVideo.setAudioProcessingEnabled(false));
        },
      );
    });

    // ---------------------------------------------------------------
    // setAudioBitrateProfile and audio processing interaction
    // ---------------------------------------------------------------
    group('setAudioBitrateProfile and audio processing interaction', () {
      test(
        'returns error when hifi audio is not enabled',
        () async {
          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
          );

          await call.join();

          final result = await call.setAudioBitrateProfile(
            SfuAudioBitrateProfile.musicHighQuality,
          );

          expect(result.isFailure, isTrue);
        },
      );

      test(
        'stops audio processing when switching to musicHighQuality profile',
        () async {
          const hifiSettings = CallSettings(
            audio: StreamAudioSettings(hifiAudioEnabled: true),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(
                hifiSettings,
                ownCapabilities: [CallPermission.enableNoiseCancellation],
              ),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(false),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStopped,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
          );

          await call.join();

          final result = await call.setAudioBitrateProfile(
            SfuAudioBitrateProfile.musicHighQuality,
          );

          expect(result.isSuccess, isTrue);

          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(false),
          ).called(1);
        },
      );

      test(
        'restores audio processing when switching away from musicHighQuality',
        () async {
          const hifiSettings = CallSettings(
            audio: StreamAudioSettings(hifiAudioEnabled: true),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(
                hifiSettings,
                ownCapabilities: [CallPermission.enableNoiseCancellation],
              ),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
          when(
            () => mockPermissionsManager.hasPermission(
              CallPermission.enableNoiseCancellation,
            ),
          ).thenReturn(true);
          when(
            () => mockStreamVideo.setAudioProcessingEnabled(any()),
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStarted,
          ).thenAnswer((_) async => const Result.success(none));
          when(
            callSession.notifyNoiseCancellationStopped,
          ).thenAnswer((_) async => const Result.success(none));

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );

          await call.join();
          await call.startAudioProcessing();

          call.setAudioBitrateProfile(SfuAudioBitrateProfile.musicHighQuality);
          await Future<void>.delayed(Duration.zero);

          final result = await call.setAudioBitrateProfile(
            SfuAudioBitrateProfile.voiceStandard,
          );

          expect(result.isSuccess, isTrue);

          // Once to start it, once to restore it after music.
          verify(
            () => mockStreamVideo.setAudioProcessingEnabled(true),
          ).called(2);
        },
      );

      test(
        'does not toggle audio processing when processor is not configured',
        () async {
          const hifiSettings = CallSettings(
            audio: StreamAudioSettings(hifiAudioEnabled: true),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              _joinedWithSettings(hifiSettings),
            ),
          );

          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(false);

          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
          );

          await call.join();

          await call.setAudioBitrateProfile(
            SfuAudioBitrateProfile.musicHighQuality,
          );

          verifyNever(() => mockStreamVideo.setAudioProcessingEnabled(any()));
        },
      );

      group('microphone recapture', () {
        late MockRtcManager rtcManager;

        setUpAll(() {
          registerFallbackValue(const AudioConstraints());
        });

        setUp(() {
          const hifiSettings = CallSettings(
            audio: StreamAudioSettings(hifiAudioEnabled: true),
          );

          when(
            () => coordinatorClient.joinCall(
              callCid: any(named: 'callCid'),
              create: any(named: 'create'),
              migratingFrom: any(named: 'migratingFrom'),
              migratingFromList: any(named: 'migratingFromList'),
              video: any(named: 'video'),
              membersLimit: any(named: 'membersLimit'),
              e2ee: any(named: 'e2ee'),
              enableHlsPlayback: any(named: 'enableHlsPlayback'),
              unifiedSessionId: any(named: 'unifiedSessionId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(_joinedWithSettings(hifiSettings)),
          );
          when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(false);

          rtcManager = MockRtcManager();
          when(() => callSession.rtcManager).thenReturn(rtcManager);
        });

        Future<Call> joinedCall() async {
          final call = createTestCall(
            networkMonitor: setupMockInternetConnection(
              statusStream: internetStatusController,
            ),
            coordinatorClient: coordinatorClient,
            sessionFactory: setupMockSessionFactory(callSession: callSession),
            streamVideo: mockStreamVideo,
            permissionManager: mockPermissionsManager,
          );
          await call.join();
          return call;
        }

        test(
          'captures the microphone in stereo without voice processing for '
          'musicHighQuality',
          () async {
            when(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).thenAnswer((_) async => const Result.success(none));
            final call = await joinedCall();

            final result = await call.setAudioBitrateProfile(
              SfuAudioBitrateProfile.musicHighQuality,
            );

            expect(result.isSuccess, isTrue);
            final constraints =
                verify(
                      () => rtcManager.changeDefaultAudioConstraints(
                        captureAny(),
                      ),
                    ).captured.single
                    as AudioConstraints;
            expect(constraints.channelCount, 2);
            expect(constraints.noiseSuppression, isFalse);
            expect(constraints.echoCancellation, isFalse);
            expect(constraints.autoGainControl, isFalse);
          },
        );

        test(
          'captures the microphone in mono with voice processing for '
          'voiceStandard',
          () async {
            when(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).thenAnswer((_) async => const Result.success(none));
            final call = await joinedCall();

            await call.setAudioBitrateProfile(
              SfuAudioBitrateProfile.voiceStandard,
            );

            final constraints =
                verify(
                      () => rtcManager.changeDefaultAudioConstraints(
                        captureAny(),
                      ),
                    ).captured.single
                    as AudioConstraints;
            expect(constraints.channelCount, 1);
            expect(constraints.noiseSuppression, isTrue);
            expect(constraints.echoCancellation, isTrue);
            expect(constraints.autoGainControl, isTrue);
          },
        );

        test(
          'still captures the microphone again when audio processing could '
          'not be toggled',
          () async {
            when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
            when(
              () => mockStreamVideo.setAudioProcessingEnabled(false),
            ).thenAnswer((_) async => failureWithError('toggle failed'));
            when(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).thenAnswer((_) async => const Result.success(none));
            final call = await joinedCall();

            final result = await call.setAudioBitrateProfile(
              SfuAudioBitrateProfile.musicHighQuality,
            );

            expect(result.isSuccess, isTrue);
            verify(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).called(1);
          },
        );

        test(
          'a switch made while one is running is applied after it',
          () async {
            final processingStopped = Completer<Result<None>>();
            when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
            when(
              () => mockStreamVideo.setAudioProcessingEnabled(false),
            ).thenAnswer((_) => processingStopped.future);
            when(
              () => mockPermissionsManager.hasPermission(
                CallPermission.enableNoiseCancellation,
              ),
            ).thenReturn(false);
            when(
              callSession.notifyNoiseCancellationStopped,
            ).thenAnswer((_) async => const Result.success(none));
            when(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).thenAnswer((_) async => const Result.success(none));
            final call = await joinedCall();

            // Stopping audio processing is slow; starting it fails at once
            // (no permission).
            final music = call.setAudioBitrateProfile(
              SfuAudioBitrateProfile.musicHighQuality,
            );
            final voice = call.setAudioBitrateProfile(
              SfuAudioBitrateProfile.voiceStandard,
            );
            await pumpEventQueue();
            processingStopped.complete(const Result.success(none));
            await Future.wait([music, voice]);

            final applied = verify(
              () => rtcManager.changeDefaultAudioConstraints(captureAny()),
            ).captured.cast<AudioConstraints>();
            expect(applied.map((c) => c.channelCount), [2, 1]);
            expect(
              call.state.value.audioBitrateProfile,
              SfuAudioBitrateProfile.voiceStandard,
            );
          },
        );

        test(
          'does not wait for the SFU to confirm the audio processing toggle',
          () async {
            when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
            when(
              () => mockPermissionsManager.hasPermission(
                CallPermission.enableNoiseCancellation,
              ),
            ).thenReturn(true);
            when(
              () => mockStreamVideo.setAudioProcessingEnabled(any()),
            ).thenAnswer((_) async => const Result.success(none));
            when(
              callSession.notifyNoiseCancellationStopped,
            ).thenAnswer((_) => Completer<Result<None>>().future);
            when(
              callSession.notifyNoiseCancellationStarted,
            ).thenAnswer((_) => Completer<Result<None>>().future);
            when(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).thenAnswer((_) async => const Result.success(none));
            final call = await joinedCall();
            await call.startAudioProcessing();

            final results = await Future.wait([
              call.setAudioBitrateProfile(
                SfuAudioBitrateProfile.musicHighQuality,
              ),
              call.setAudioBitrateProfile(SfuAudioBitrateProfile.voiceStandard),
            ]).timeout(const Duration(seconds: 1));

            expect(results.every((r) => r.isSuccess), isTrue);
            final applied = verify(
              () => rtcManager.changeDefaultAudioConstraints(captureAny()),
            ).captured.cast<AudioConstraints>();
            expect(applied.map((c) => c.channelCount), [2, 1]);
            expect(call.state.value.isAudioProcessing, isTrue);
          },
        );

        test(
          'stops a switch that is running when the call is left',
          () async {
            final processingStopped = Completer<Result<None>>();
            when(mockStreamVideo.isAudioProcessorConfigured).thenReturn(true);
            when(
              () => mockStreamVideo.setAudioProcessingEnabled(false),
            ).thenAnswer((_) => processingStopped.future);
            when(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).thenAnswer((_) async => const Result.success(none));
            final call = await joinedCall();

            final music = call.setAudioBitrateProfile(
              SfuAudioBitrateProfile.musicHighQuality,
            );
            await pumpEventQueue();
            final leaving = call.leave();
            processingStopped.complete(const Result.success(none));
            await leaving;

            expect((await music).isSuccess, isTrue);
            verifyNever(() => rtcManager.changeDefaultAudioConstraints(any()));
          },
        );

        test(
          'fails and keeps the new profile when the microphone could not be '
          'captured again',
          () async {
            when(
              () => rtcManager.changeDefaultAudioConstraints(any()),
            ).thenAnswer((_) async => failureWithError('capture failed'));
            final call = await joinedCall();

            final result = await call.setAudioBitrateProfile(
              SfuAudioBitrateProfile.musicHighQuality,
            );

            expect(result.isFailure, isTrue);
            expect(
              call.state.value.audioBitrateProfile,
              SfuAudioBitrateProfile.musicHighQuality,
            );
          },
        );
      });
    });
  });
}
