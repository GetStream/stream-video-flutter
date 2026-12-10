import 'package:flutter/widgets.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

void migrate(Call call, Widget child) {
  LivestreamSpeakerphoneOption(
    call: call,
    enabledSpeakerphoneIconTheme: const IconThemeData(),
    disabledSpeakerphoneIconTheme: const IconThemeData(),
  );

  final player = LivestreamPlayer(call: call, showSpeakerphoneToggle: true);
  player.showSpeakerphoneToggle;

  StreamLivestreamTile(call: call, showSpeakerphoneToggle: true, child: child);

  final props = StreamLivestreamTileProps(
    call: call,
    showSpeakerphoneToggle: true,
    child: child,
  );
  props.showSpeakerphoneToggle;
  props.copyWith(showSpeakerphoneToggle: false);

  const style = StreamLivestreamTileStyle(showSpeakerphoneToggle: true);
  style.showSpeakerphoneToggle;
}
