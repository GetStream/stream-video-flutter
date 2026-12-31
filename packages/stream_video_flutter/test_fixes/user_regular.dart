import 'package:stream_video_flutter/stream_video_flutter.dart';

final user = User.regular(
  userId: 'alice',
  name: 'Alice',
  image: 'https://example.com/alice.png',
  role: 'admin',
  teams: const ['red'],
  extraData: const {'level': 3},
);

User minimal(String id) => User.regular(userId: id);
