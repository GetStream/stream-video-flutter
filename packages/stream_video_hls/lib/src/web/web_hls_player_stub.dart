import '../stream_hls_player.dart';

/// Whether this browser can play HLS. Never outside the web.
bool get isWebHlsSupported => false;

/// Creates the web player for [playlistUrl]. Only on the web.
StreamHlsPlayer createWebHlsPlayer(String playlistUrl) =>
    throw UnsupportedError('The web HLS player runs on the web only.');

/// Downloads hls.js ahead of playback. Does nothing outside the web.
Future<void> preloadWebHls() async {}
