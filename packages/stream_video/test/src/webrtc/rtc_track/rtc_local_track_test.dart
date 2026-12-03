import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart' as rtc;

class _FakeMediaStreamTrack extends Fake implements rtc.MediaStreamTrack {
  _FakeMediaStreamTrack({required this.id, required this.kind});

  @override
  final String id;

  @override
  final String kind;

  @override
  bool enabled = true;

  int stopCallCount = 0;
  bool throwOnStop = false;

  @override
  Future<void> stop() async {
    stopCallCount++;
    if (throwOnStop) throw StateError('stop failed');
  }
}

class _FakeMediaStream extends Fake implements rtc.MediaStream {
  _FakeMediaStream(this.tracks);

  final List<rtc.MediaStreamTrack> tracks;

  @override
  String get id => 'stream';

  @override
  List<rtc.MediaStreamTrack> getTracks() => tracks;

  @override
  Future<void> dispose() async {}
}

void main() {
  test('stop also stops the other tracks of its media stream', () async {
    final video = _FakeMediaStreamTrack(id: 'video', kind: 'video');
    final tabAudio = _FakeMediaStreamTrack(id: 'audio', kind: 'audio');

    final track = RtcLocalTrack(
      trackIdPrefix: 'local',
      trackType: SfuTrackType.screenShare,
      mediaStream: _FakeMediaStream([video, tabAudio]),
      mediaTrack: video,
      mediaConstraints: const ScreenShareConstraints(),
    );

    await track.stop();

    expect(video.stopCallCount, 1);
    expect(tabAudio.stopCallCount, 1);
  });

  test(
    'a track that fails to stop does not keep the others capturing',
    () async {
      final video = _FakeMediaStreamTrack(id: 'video', kind: 'video');
      final failing = _FakeMediaStreamTrack(id: 'failing', kind: 'audio')
        ..throwOnStop = true;
      final tabAudio = _FakeMediaStreamTrack(id: 'audio', kind: 'audio');

      final track = RtcLocalTrack(
        trackIdPrefix: 'local',
        trackType: SfuTrackType.screenShare,
        mediaStream: _FakeMediaStream([video, failing, tabAudio]),
        mediaTrack: video,
        mediaConstraints: const ScreenShareConstraints(),
      );

      await track.stop();

      expect(failing.stopCallCount, 1);
      expect(tabAudio.stopCallCount, 1);
    },
  );
}
