import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import 'fixtures/call_test_helpers.dart';

const _hifiSettings = CallSettings(
  audio: StreamAudioSettings(hifiAudioEnabled: true),
);

void main() {
  setUpAll(() {
    registerMockFallbackValues();
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  late MockCallHost streamVideo;
  late MockPermissionsManager permissionsManager;

  setUp(() {
    streamVideo = setupMockCallHost();
    permissionsManager = MockPermissionsManager();
    when(streamVideo.isAudioProcessorConfigured).thenReturn(false);
  });

  Call makeCall({
    CallSettings settings = const CallSettings(),
    bool isAudioProcessing = false,
  }) {
    return createTestCall(
      streamVideo: streamVideo,
      permissionManager: permissionsManager,
      stateManager: CallStateNotifier(
        createTestCallState().copyWith(
          settings: settings,
          isAudioProcessing: isAudioProcessing,
        ),
      ),
    );
  }

  group('setAudioBitrateProfile HiFi check', () {
    test('allows voiceStandard without HiFi', () async {
      final call = makeCall();

      final result = await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.voiceStandard,
      );

      expect(result.isSuccess, isTrue);
    });

    test('rejects the other profiles without HiFi', () async {
      final call = makeCall();

      final result = await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.musicHighQuality,
      );

      expect(result.isFailure, isTrue);
      expect(
        call.state.value.audioBitrateProfile,
        SfuAudioBitrateProfile.voiceStandard,
      );
    });

    test('applies the profile when HiFi is enabled', () async {
      final call = makeCall(settings: _hifiSettings);

      final result = await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.musicHighQuality,
      );

      expect(result.isSuccess, isTrue);
      expect(
        call.state.value.audioBitrateProfile,
        SfuAudioBitrateProfile.musicHighQuality,
      );
    });

    test('reports the new profile before the switch is done', () async {
      final stopping = Completer<Result<None>>();
      when(streamVideo.isAudioProcessorConfigured).thenReturn(true);
      when(
        () => streamVideo.setAudioProcessingEnabled(false),
      ).thenAnswer((_) => stopping.future);
      final call = makeCall(settings: _hifiSettings, isAudioProcessing: true);

      final switching = call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.musicHighQuality,
      );
      await pumpEventQueue();

      verify(() => streamVideo.setAudioProcessingEnabled(false)).called(1);
      expect(
        call.state.value.audioBitrateProfile,
        SfuAudioBitrateProfile.musicHighQuality,
      );
      stopping.complete(const Result.success(none));
      await switching;
    });
  });

  group('setAudioBitrateProfile noise cancellation', () {
    setUp(() {
      when(streamVideo.isAudioProcessorConfigured).thenReturn(true);
      when(
        () => streamVideo.setAudioProcessingEnabled(any()),
      ).thenAnswer((_) async => const Result.success(none));
      when(
        () => permissionsManager.hasPermission(
          CallPermission.enableNoiseCancellation,
        ),
      ).thenReturn(true);
    });

    test('turns it off for music and back on after, when it was on', () async {
      final call = makeCall(settings: _hifiSettings, isAudioProcessing: true);

      await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.musicHighQuality,
      );
      verify(() => streamVideo.setAudioProcessingEnabled(false)).called(1);

      await call.setAudioBitrateProfile(SfuAudioBitrateProfile.voiceStandard);
      verify(() => streamVideo.setAudioProcessingEnabled(true)).called(1);
    });

    test('leaves it off after music when it was off before', () async {
      final call = makeCall(settings: _hifiSettings);

      await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.musicHighQuality,
      );
      await call.setAudioBitrateProfile(SfuAudioBitrateProfile.voiceStandard);

      verifyNever(() => streamVideo.setAudioProcessingEnabled(true));
    });

    test('remembers the state from before the first music switch', () async {
      final call = makeCall(settings: _hifiSettings, isAudioProcessing: true);

      await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.musicHighQuality,
      );
      // A repeated music request must not overwrite "on" with the "off" that
      // music itself caused.
      await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.musicHighQuality,
      );
      await call.setAudioBitrateProfile(SfuAudioBitrateProfile.voiceStandard);

      verify(() => streamVideo.setAudioProcessingEnabled(true)).called(1);
    });

    test('does not touch it when switching between voice profiles', () async {
      final call = makeCall(settings: _hifiSettings);

      await call.setAudioBitrateProfile(
        SfuAudioBitrateProfile.voiceHighQuality,
      );
      await call.setAudioBitrateProfile(SfuAudioBitrateProfile.voiceStandard);

      verifyNever(() => streamVideo.setAudioProcessingEnabled(any()));
    });
  });
}
