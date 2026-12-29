import 'package:flutter/widgets.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

void migrate(Call call) {
  LivestreamSpeakerphoneOption(
    call: call,
    enabledSpeakerphoneIconTheme: const IconThemeData(),
    disabledSpeakerphoneIconTheme: const IconThemeData(),
  );
}
