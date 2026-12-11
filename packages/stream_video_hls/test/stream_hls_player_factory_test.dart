import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_hls/stream_video_hls.dart';

void main() {
  test('preload does nothing outside the web', () async {
    await expectLater(StreamHlsPlayerFactory.preload(), completes);
  });
}
