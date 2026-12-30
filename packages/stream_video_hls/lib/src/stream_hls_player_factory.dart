import 'package:flutter/foundation.dart';
import 'package:stream_video/hls.dart';

import 'method_channel_hls_player.dart';
import 'stream_hls_player.dart';

// ignore: subtype_of_sealed_class
/// Plays the livestreams the backend sends to HLS.
///
/// Pass it as `StreamVideoOptions.hlsPlayerFactory` and join with
/// `call.join(enableHlsPlayback: true)`. On a platform without an HLS player
/// the join stays on WebRTC.
final class StreamHlsPlayerFactory extends HlsPlayerFactory {
  /// Creates the factory.
  const StreamHlsPlayerFactory();

  // The platforms an HLS player is available on.
  static const _supportedPlatforms = {
    TargetPlatform.android,
    TargetPlatform.iOS,
  };

  @override
  bool get isSupported =>
      !kIsWeb && _supportedPlatforms.contains(defaultTargetPlatform);

  @override
  StreamHlsPlayer create({required String playlistUrl}) =>
      MethodChannelHlsPlayer(playlistUrl: playlistUrl);
}
