import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_hls/stream_video_hls.dart';

/// Joins a livestream as a viewer, over HLS when the backend sends the
/// viewer there.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Downloads hls.js on web while the call joins.
  unawaited(StreamHlsPlayerFactory.preload());

  final client = StreamVideo(
    'api-key',
    user: const User(id: 'viewer'),
    userToken: 'user-token',
    options: StreamVideoOptions(
      hlsPlayerFactory: const StreamHlsPlayerFactory(),
    ),
  );

  final call = client.makeCall(
    callType: StreamCallType.liveStream(),
    id: 'livestream-id',
  );
  await call.join(enableHlsPlayback: true);

  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: _Viewer(call: call),
    ),
  );
}

class _Viewer extends StatelessWidget {
  const _Viewer({required this.call});

  final Call call;

  static bool _isHls(CallState state) => state.playbackType.isHls;

  @override
  Widget build(BuildContext context) {
    return PartialCallStateBuilder(
      call: call,
      selector: _isHls,
      builder: (context, isHls) => isHls
          ? StreamHlsVideoRenderer(call: call)
          : LivestreamPlayer(call: call),
    );
  }
}
