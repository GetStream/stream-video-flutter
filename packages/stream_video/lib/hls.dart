/// The contract between `stream_video` and the HLS players of
/// `stream_video_hls`. Apps do not use it: they pass
/// `StreamHlsPlayerFactory()` as `StreamVideoOptions.hlsPlayerFactory`.
///
/// It is public, not `@internal`, because `stream_video_hls` is another
/// package; the interfaces are `@sealed`, so only that package implements
/// them.
library;

import 'src/call/call.dart';
import 'src/call/hls/hls_player.dart';

export 'src/call/hls/hls_player.dart';

/// The HLS player of [call], or null when the call is not on HLS or its
/// player was released.
///
/// It changes when the broadcast restarts and becomes null when playback
/// fails: read it again whenever `CallState.playbackType` changes, which it
/// does on both.
HlsPlayer? hlsPlayerOf(Call call) => call.hlsPlayer;
