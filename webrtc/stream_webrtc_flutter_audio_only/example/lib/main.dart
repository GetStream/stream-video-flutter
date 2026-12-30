import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart';

void main() => runApp(const MaterialApp(home: LoopbackScreen()));

/// Calls itself: one peer connection sends the microphone to another in the
/// same app. Says how much audio went through, and what the audio-only build
/// refuses.
class LoopbackScreen extends StatefulWidget {
  const LoopbackScreen({super.key});

  @override
  State<LoopbackScreen> createState() => _LoopbackScreenState();
}

class _LoopbackScreenState extends State<LoopbackScreen> {
  final _lines = <String>[];
  Loopback? _loopback;
  Timer? _stats;

  @override
  void initState() {
    super.initState();
    _log(
      'engine: ${WebRtcEngine.instance.runtimeType} '
      '${WebRtcEngine.instance.webRtcVersion}',
    );
    if (const bool.fromEnvironment('AUTO_START')) unawaited(_autoRun());
  }

  @override
  void dispose() {
    _stats?.cancel();
    unawaited(_loopback?.stop());
    super.dispose();
  }

  Future<void> _autoRun() async {
    await _checkRefusals();
    await _start();
    await Future<void>.delayed(const Duration(seconds: 8));
    await _stop();
    _log('done');
  }

  void _log(String line) {
    // Read from the device log by whoever runs the example unattended.
    debugPrint('[loopback] $line');
    if (mounted) setState(() => _lines.add(line));
  }

  Future<void> _start() async {
    try {
      final loopback = _loopback = await Loopback.start(_log);
      _stats = Timer.periodic(const Duration(seconds: 2), (_) async {
        _log(await loopback.describe());
      });
    } catch (e, st) {
      _log('start failed: $e\n$st');
    }
  }

  Future<void> _stop() async {
    _stats?.cancel();
    await _loopback?.stop();
    _loopback = null;
    _log('stopped');
  }

  Future<void> _checkRefusals() async {
    final engine = WebRtcEngine.instance;
    final calls = <String, Future<Object?> Function()>{
      'getUserMedia(video)': () async {
        final factory = await engine.createPeerConnectionFactory();
        try {
          return await factory.getUserMedia({'audio': true, 'video': true});
        } finally {
          await factory.dispose();
        }
      },
      'camera': () async => engine.camera,
      'encryption': () async => engine.createEncryptionManager(userId: 'me'),
      'screen capture': engine.requestCapturePermission,
    };
    for (final MapEntry(:key, :value) in calls.entries) {
      try {
        await value();
        _log('$key: NOT refused');
      } catch (e) {
        _log('$key: refused, $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audio-only loopback')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final line in _lines) Text(line)],
      ),
      bottomNavigationBar: SafeArea(
        child: OverflowBar(
          alignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(onPressed: _start, child: const Text('Start')),
            TextButton(onPressed: _stop, child: const Text('Stop')),
            TextButton(
              onPressed: _checkRefusals,
              child: const Text('Refusals'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two connected peer connections in a factory of their own.
class Loopback {
  Loopback._(this._factory, this._sender, this._receiver, this._microphone);

  final PeerConnectionFactory _factory;
  final RTCPeerConnection _sender;
  final RTCPeerConnection _receiver;
  final MediaStream _microphone;

  static Future<Loopback> start(void Function(String line) log) async {
    final factory = await WebRtcEngine.instance.createPeerConnectionFactory(
      options: PeerConnectionFactoryOptions(
        androidAudioConfiguration: AndroidAudioConfiguration.communication,
        appleAudioConfiguration: AppleAudioConfiguration(
          appleAudioCategory: AppleAudioCategory.playAndRecord,
          appleAudioCategoryOptions: {
            AppleAudioCategoryOption.defaultToSpeaker,
            AppleAudioCategoryOption.allowBluetooth,
          },
          appleAudioMode: AppleAudioMode.voiceChat,
        ),
      ),
    );
    const configuration = {
      'sdpSemantics': 'unified-plan',
      'bundlePolicy': 'max-bundle',
    };
    final sender = await factory.createPeerConnection(configuration);
    final receiver = await factory.createPeerConnection(configuration);
    // Held until the other side has the description the candidate is for.
    final forReceiver = <RTCIceCandidate>[];
    final forSender = <RTCIceCandidate>[];
    var described = false;
    sender.onIceCandidate = (candidate) => described
        ? receiver.addCandidate(candidate)
        : forReceiver.add(candidate);
    receiver.onIceCandidate = (candidate) =>
        described ? sender.addCandidate(candidate) : forSender.add(candidate);
    sender.onConnectionState = (state) => log('sender: ${state.name}');
    receiver.onTrack = (event) => log('received a ${event.track.kind} track');

    final microphone = await factory.getUserMedia({'audio': true});
    log('microphone: ${microphone.getAudioTracks().length} track');
    await sender.addTransceiver(
      track: microphone.getAudioTracks().first,
      init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendOnly),
    );
    final offer = await sender.createOffer();
    await sender.setLocalDescription(offer);
    await receiver.setRemoteDescription(offer);
    final answer = await receiver.createAnswer();
    await receiver.setLocalDescription(answer);
    await sender.setRemoteDescription(answer);
    described = true;
    for (final candidate in forReceiver) {
      await receiver.addCandidate(candidate);
    }
    for (final candidate in forSender) {
      await sender.addCandidate(candidate);
    }
    final codecs = RegExp('a=rtpmap:.*').allMatches(answer.sdp ?? '');
    log('codecs: ${codecs.map((m) => m[0]!.trim()).join(', ')}');
    return Loopback._(factory, sender, receiver, microphone);
  }

  Future<String> describe() async {
    final sent = await _value(_sender, 'outbound-rtp', 'bytesSent');
    final received = await _value(_receiver, 'inbound-rtp', 'bytesReceived');
    final level = await _value(_receiver, 'inbound-rtp', 'audioLevel');
    final energy = await _value(
      _receiver,
      'inbound-rtp',
      'totalAudioEnergy',
    );
    return 'sent $sent B, received $received B, level $level, energy $energy';
  }

  static Future<Object?> _value(
    RTCPeerConnection connection,
    String type,
    String name,
  ) async {
    for (final report in await connection.getStats()) {
      if (report.type == type) return report.values[name];
    }
    return null;
  }

  Future<void> stop() async {
    for (final track in _microphone.getTracks()) {
      await track.stop();
    }
    await _microphone.dispose();
    await _sender.dispose();
    await _receiver.dispose();
    await _factory.dispose();
  }
}
