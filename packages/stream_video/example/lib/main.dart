import 'package:flutter/widgets.dart';
import 'package:stream_video/stream_video.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  StreamVideo.create(
    'api_token',
    user: const User.guest('user_id'),
  );
}
