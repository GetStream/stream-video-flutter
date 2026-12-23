import 'package:stream_webrtc_interface/stream_webrtc_interface.dart';

import 'native_webrtc_engine.dart';

// ignore: subtype_of_sealed_class, the plugin implements its own contract
/// The [WebRtcEngine] of the audio-only build: a [NativeWebRtcEngine] whose
/// video, screen share and encryption members throw an [UnsupportedError].
final class AudioOnlyWebRtcEngine implements WebRtcEngine {
  AudioOnlyWebRtcEngine();

  final _native = NativeWebRtcEngine();

  @override
  late final WebRtcCapabilities capabilities = _audioOnly(_native.capabilities);

  @override
  String? get webRtcVersion => _native.webRtcVersion;

  @override
  WebRtcPlatformEvents get events => _native.events;

  @override
  MediaDevices get mediaDevices => _native.mediaDevices;

  @override
  WebRtcAudio get audio => _native.audio;

  @override
  WebRtcCamera get camera => throw _unsupported('The camera');

  @override
  Future<void> configureDefaultFactory({
    PeerConnectionFactoryOptions? options,
    bool refresh = false,
  }) {
    return _native.configureDefaultFactory(options: options, refresh: refresh);
  }

  @override
  Future<RTCPeerConnection> createPeerConnection(
    Map<String, dynamic> configuration, {
    Map<String, dynamic> constraints = const {},
  }) {
    return _native.createPeerConnection(
      configuration,
      constraints: constraints,
    );
  }

  @override
  Future<PeerConnectionFactory> createPeerConnectionFactory({
    PeerConnectionFactoryOptions options = const PeerConnectionFactoryOptions(),
  }) {
    return _native.createPeerConnectionFactory(options: options);
  }

  @override
  Future<bool> requestCapturePermission({bool fullScreenOnly = false}) async {
    throw _unsupported('Screen capture');
  }

  @override
  Future<void> presentBroadcastPicker() async {
    throw _unsupported('Screen capture');
  }

  @override
  Future<void> stopBroadcast() async {
    throw _unsupported('Screen capture');
  }

  @override
  RTCAudioRenderer createAudioRenderer(
    String id, {
    AudioRendererTraceHandler? onTrace,
  }) {
    return _native.createAudioRenderer(id, onTrace: onTrace);
  }

  @override
  Future<FirstFrameWatcher> watchFirstFrame(
    MediaStream stream, {
    required void Function() onFirstFrame,
  }) async {
    throw _unsupported('Video');
  }

  @override
  EncryptionManager createEncryptionManager({
    required String userId,
    EncryptionAlgorithm algorithm = EncryptionAlgorithm.aes128Gcm,
  }) {
    throw _unsupported('End-to-end encryption');
  }

  static UnsupportedError _unsupported(String what) {
    return UnsupportedError(
      '$what is not supported by stream_webrtc_flutter_audio_only, use '
      'stream_webrtc_flutter instead',
    );
  }

  /// [native] without what the audio-only WebRTC leaves out. Encryption and
  /// video effects are off by default.
  static WebRtcCapabilities _audioOnly(WebRtcCapabilities native) {
    return WebRtcCapabilities(
      supportsPerCallFactory: native.supportsPerCallFactory,
      supportsAudioPlayoutPause: native.supportsAudioPlayoutPause,
      supportsAudioOutputSelection: native.supportsAudioOutputSelection,
      supportsCameraSwitch: false,
      supportsBroadcastExtension: false,
      supportsScreenShareSourceSelection: false,
      switchesAudioInputInPlace: native.switchesAudioInputInPlace,
      selectsAudioOutputPerElement: native.selectsAudioOutputPerElement,
      omitsEarpieceFromEnumeration: native.omitsEarpieceFromEnumeration,
      usesExactDeviceIdConstraints: native.usesExactDeviceIdConstraints,
      reportsAudioInterruptions: native.reportsAudioInterruptions,
      supportsSystemManagedAudioFocus: native.supportsSystemManagedAudioFocus,
      supportsAudioModuleMicrophoneMute:
          native.supportsAudioModuleMicrophoneMute,
      supportsAudioProcessingModule: native.supportsAudioProcessingModule,
    );
  }
}
