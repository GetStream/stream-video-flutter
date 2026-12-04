import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/webrtc/peer_connection_factory.dart';
import 'package:stream_video/src/webrtc/rtc_manager_factory.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;

import '../../fixtures/fake_webrtc_engine.dart';
import '../../fixtures/webrtc_capabilities.dart';
import '../../test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('FlutterWebRTC.Method');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  /// The options passed to the last `createPeerConnectionFactory` call.
  Map<Object?, Object?>? factoryOptions;

  setUp(() {
    factoryOptions = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'createPeerConnectionFactory') {
        final arguments = call.arguments as Map<Object?, Object?>;
        factoryOptions = arguments['options'] as Map<Object?, Object?>?;
        return {'factoryId': 'factory-1'};
      }
      return null;
    });
    CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
    overrideWebRtcCapabilities(platform: PlatformType.ios);
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    CurrentPlatform.debugCurrentPlatformOverride = null;
  });

  /// The Apple category options the factory is built with under [policy].
  Future<List<Object?>> appleCategoryOptions(
    AudioConfigurationPolicy policy,
  ) async {
    final factory = StreamPeerConnectionFactory(
      callCid: StreamCallCid(cid: 'default:test'),
      audioConfigurationPolicy: policy,
    );

    final nativeFactory = await factory.ensureNativeFactory();
    expect(nativeFactory, isNotNull);

    final appleConfiguration =
        factoryOptions!['appleAudioConfiguration']! as Map<Object?, Object?>;
    return appleConfiguration['appleAudioCategoryOptions']! as List<Object?>;
  }

  group('StreamPeerConnectionFactory.ensureNativeFactory on iOS', () {
    test('asks for the loudspeaker under the viewer policy', () async {
      expect(
        await appleCategoryOptions(const AudioConfigurationPolicy.viewer()),
        contains('defaultToSpeaker'),
      );
    });

    test('asks for the loudspeaker under a custom policy based on the viewer '
        'policy', () async {
      expect(
        await appleCategoryOptions(
          const AudioConfigurationPolicy.custom(
            basePolicy: AudioConfigurationPolicy.viewer(),
          ),
        ),
        contains('defaultToSpeaker'),
      );
    });

    test(
      'does not ask for the loudspeaker under the broadcaster and HiFi '
      'policies, or a custom policy that opts out',
      () async {
        for (final policy in const [
          AudioConfigurationPolicy.broadcaster(),
          AudioConfigurationPolicy.hiFi(),
          AudioConfigurationPolicy.custom(
            basePolicy: AudioConfigurationPolicy.viewer(),
            defaultsToSpeaker: false,
          ),
        ]) {
          expect(
            await appleCategoryOptions(policy),
            isNot(contains('defaultToSpeaker')),
            reason: '${policy.runtimeType}',
          );
        }
      },
    );
  });

  group('StreamPeerConnectionFactory.makePeerConnection', () {
    /// The configuration of the peer connection [create] makes, on an engine
    /// that does or does not need encoded insertable streams.
    Future<Map<String, dynamic>> configurationOf(
      Future<void> Function(StreamPeerConnectionFactory factory) create, {
      bool needsEncodedInsertableStreams = true,
    }) async {
      final engine = _ConfigurationRecordingEngine(
        webRtcCapabilitiesOf(PlatformType.web).copyWith(
          needsEncodedInsertableStreams: needsEncodedInsertableStreams,
        ),
      );
      registerWebRtcEngine(engine);

      final factory = StreamPeerConnectionFactory(
        callCid: StreamCallCid(cid: 'default:test'),
      );
      await expectLater(create(factory), throwsA(same(_stopped)));
      return engine.configuration!;
    }

    Future<Map<String, dynamic>> configurationFor({
      required bool encrypted,
      required bool needsEncodedInsertableStreams,
    }) => configurationOf(
      (factory) => factory.makePeerConnection(
        sessionId: 'session',
        sdpEditor: MockSdpEditor(),
        sfuClient: MockSfuClient(),
        type: StreamPeerType.subscriber,
        configuration: const RTCConfiguration(),
        clientDetails: null,
        encrypted: encrypted,
      ),
      needsEncodedInsertableStreams: needsEncodedInsertableStreams,
    );

    /// The configuration of the publisher, or with no [publisherId] the
    /// subscriber, an [RtcManagerFactory] makes for a call with [e2eeManager].
    Future<Map<String, dynamic>> rtcManagerConfiguration({
      String? publisherId,
      EncryptionManager? e2eeManager,
    }) => configurationOf(
      (factory) =>
          RtcManagerFactory(
            sessionId: 'session',
            callCid: StreamCallCid(cid: 'default:test'),
            configuration: const RTCConfiguration(),
            sdpEditor: MockSdpEditor(),
            pcFactory: factory,
          ).makeRtcManager(
            sfuClient: MockSfuClient(),
            stateManager: MockCallStateNotifier(),
            host: MockCallHost(),
            publisherId: publisherId,
            e2eeManager: e2eeManager,
          ),
    );

    test(
      'an encrypted call asks for them on its publisher and subscriber',
      () async {
        final e2eeManager = _MockEncryptionManager();

        expect(
          (await rtcManagerConfiguration(
            publisherId: 'publisher',
            e2eeManager: e2eeManager,
          ))['encodedInsertableStreams'],
          isTrue,
        );
        expect(
          (await rtcManagerConfiguration(
            e2eeManager: e2eeManager,
          ))['encodedInsertableStreams'],
          isTrue,
        );
      },
    );

    test('a call without encryption asks for them on neither', () async {
      expect(
        await rtcManagerConfiguration(publisherId: 'publisher'),
        isNot(contains('encodedInsertableStreams')),
      );
      expect(
        await rtcManagerConfiguration(),
        isNot(contains('encodedInsertableStreams')),
      );
    });

    test('asks for encoded insertable streams for an encrypted call where '
        'the browser needs them', () async {
      final configuration = await configurationFor(
        encrypted: true,
        needsEncodedInsertableStreams: true,
      );

      expect(configuration['encodedInsertableStreams'], isTrue);
    });

    test('leaves them out of a call without encryption', () async {
      final configuration = await configurationFor(
        encrypted: false,
        needsEncodedInsertableStreams: true,
      );

      expect(configuration, isNot(contains('encodedInsertableStreams')));
    });

    test('leaves them out where the browser does not need them', () async {
      final configuration = await configurationFor(
        encrypted: true,
        needsEncodedInsertableStreams: false,
      );

      expect(configuration, isNot(contains('encodedInsertableStreams')));
    });
  });
}

class _MockEncryptionManager extends Mock implements EncryptionManager {}

/// Thrown once the peer connection's configuration is recorded.
final _stopped = StateError('stopped');

// ignore: subtype_of_sealed_class, a fake for the tests
class _ConfigurationRecordingEngine extends FakeWebRtcEngine {
  _ConfigurationRecordingEngine(rtc.WebRtcCapabilities capabilities)
    : super(fixedCapabilities: capabilities);

  Map<String, dynamic>? configuration;

  @override
  Future<rtc.RTCPeerConnection> createPeerConnection(
    Map<String, dynamic> configuration, {
    Map<String, dynamic> constraints = const {},
  }) async {
    this.configuration = configuration;
    throw _stopped;
  }
}
