import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/src/livestream/livestream_hls_content.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' hide Finder;

import 'fake_livestream_call.dart';

void main() {
  final call = FakeLivestreamCall(
    CallState(
      currentUserId: 'viewer',
      callCid: StreamCallCid(cid: 'livestream:test'),
      preferences: DefaultCallPreferences(),
    ),
  );

  Widget hlsVideo(BuildContext context, LivestreamHlsVideoProperties p) =>
      Text('hls ${p.videoFit.name}');

  testWidgets('shows the HLS video, contained, in the Android window', (
    tester,
  ) async {
    const configuration = PictureInPictureConfiguration(
      enablePictureInPicture: true,
      pipTrackPriority: PipTrackPriority.camera,
    );

    final result = hlsPictureInPictureConfiguration(configuration, hlsVideo);

    expect(result.enablePictureInPicture, isTrue);
    expect(result.pipTrackPriority, PipTrackPriority.camera);
    final builder =
        result.androidPiPConfiguration.callPictureInPictureWidgetBuilder!;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(builder: (context) => builder(context, call)),
      ),
    );
    expect(find.text('hls contain'), findsOneWidget);
  });

  test('a window builder of the app wins', () {
    Widget own(BuildContext context, Call call) => const SizedBox();
    final configuration = PictureInPictureConfiguration(
      enablePictureInPicture: true,
      androidPiPConfiguration: AndroidPictureInPictureConfiguration(
        callPictureInPictureWidgetBuilder: own,
      ),
    );

    final result = hlsPictureInPictureConfiguration(configuration, hlsVideo);

    expect(
      result.androidPiPConfiguration.callPictureInPictureWidgetBuilder,
      same(own),
    );
  });

  test('without a video builder the configuration is kept', () {
    const configuration = PictureInPictureConfiguration(
      enablePictureInPicture: true,
    );

    expect(
      hlsPictureInPictureConfiguration(configuration, null),
      same(configuration),
    );
  });
}
