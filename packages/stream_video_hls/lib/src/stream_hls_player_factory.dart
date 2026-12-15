import 'package:flutter/foundation.dart';
import 'package:stream_video/hls.dart';

import 'method_channel_hls_player.dart';
import 'stream_hls_player.dart';
import 'web/web_hls_player_factory.dart';

// ignore: subtype_of_sealed_class
/// Plays the livestreams the backend sends to HLS.
///
/// Pass it as `StreamVideoOptions.hlsPlayerFactory` and join with
/// `call.join(enableHlsPlayback: true)`. On a platform without an HLS player
/// the join stays on WebRTC.
final class StreamHlsPlayerFactory extends HlsPlayerFactory {
  /// Creates the factory.
  const StreamHlsPlayerFactory();

  // The platforms other than the web an HLS player is available on.
  static const _supportedPlatforms = {
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  };

  /// Downloads what the player needs ahead of its first use, so an HLS
  /// livestream starts faster.
  ///
  /// On web, loads hls.js, about 160 KB compressed, where the browser plays
  /// HLS through it; it runs once, and a failure is logged. Elsewhere it does
  /// nothing.
  static Future<void> preload() async {
    if (kIsWeb) await preloadWebHls();
  }

  @override
  bool get isSupported => kIsWeb
      ? isWebHlsSupported
      : _supportedPlatforms.contains(defaultTargetPlatform);

  /// Only the web player chooses its audio output; the native players follow
  /// the system's route.
  @override
  bool get choosesAudioOutput => kIsWeb;

  @override
  StreamHlsPlayer create({required String playlistUrl}) {
    if (kIsWeb) return createWebHlsPlayer(playlistUrl);
    return MethodChannelHlsPlayer(playlistUrl: playlistUrl);
  }
}
