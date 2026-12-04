/// The contract between `stream_video` and the HLS players of
/// `stream_video_hls`. Apps do not use it: they pass
/// `StreamHlsPlayerFactory()` as `StreamVideoOptions.hlsPlayerFactory`.
library;

import 'src/call/call.dart';
import 'src/call/hls/hls_player.dart';

export 'src/call/hls/hls_player.dart';

/// The HLS player of [call], or null when the call is not on HLS or its
/// player was released.
///
/// It changes when the broadcast restarts: read it again whenever
/// `CallState.playbackType` changes.
HlsPlayer? hlsPlayerOf(Call call) => call.hlsPlayer;
