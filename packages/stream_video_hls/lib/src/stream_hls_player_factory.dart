import 'package:flutter/foundation.dart';
import 'package:stream_video/hls.dart';

import 'method_channel_hls_player.dart';
import 'web/web_hls_player_factory.dart';

// ignore: subtype_of_sealed_class
/// Plays the livestreams the backend sends to HLS.
///
/// Pass it as `StreamVideoOptions.hlsPlayerFactory` and join with
/// `call.join(enableHlsPlayback: true)`. On a platform without an HLS player
/// the join stays on WebRTC.
final class StreamHlsPlayerFactory implements HlsPlayerFactory {
  /// Creates the factory.
  const StreamHlsPlayerFactory();

  /// The platforms other than the web an HLS player is available on.
  @visibleForTesting
  @internal
  static Set<TargetPlatform> supportedPlatforms = const {
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  };

  @override
  bool get isSupported => kIsWeb
      ? isWebHlsSupported
      : supportedPlatforms.contains(defaultTargetPlatform);

  @override
  HlsPlayer create({required String playlistUrl}) {
    if (kIsWeb) return createWebHlsPlayer(playlistUrl);
    return MethodChannelHlsPlayer(playlistUrl: playlistUrl);
  }
}
