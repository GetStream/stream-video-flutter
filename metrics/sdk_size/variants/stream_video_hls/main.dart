import 'package:material_ui/material_ui.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_hls/stream_video_hls.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final client = StreamVideo(
    'api-key',
    user: User.anonymous(),
    userToken: 'user-token',
    options: StreamVideoOptions(
      hlsPlayerFactory: const StreamHlsPlayerFactory(),
    ),
  );
  await client.connect();

  final call = client.makeCall(
    callType: StreamCallType.liveStream(),
    id: 'sdk-size',
  );
  await call.join(enableHlsPlayback: true);

  runApp(
    MaterialApp(
      theme: ThemeData(extensions: [StreamVideoTheme.light()]),
      darkTheme: ThemeData(extensions: [StreamVideoTheme.dark()]),
      home: Scaffold(
        body: Stack(
          children: [
            StreamCallContainer(call: call),
            StreamHlsVideoRenderer(call: call),
          ],
        ),
      ),
    ),
  );
}
