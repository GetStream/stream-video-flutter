import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// How the call's media reaches this viewer.
///
/// The coordinator picks it once, when the call is joined: a join passes
/// `enableHlsPlayback` to allow HLS. The call never switches between WebRTC
/// and HLS while it is joined.
///
/// More types may be added; keep a default branch when switching on it.
@immutable
sealed class PlaybackType extends Equatable {
  const PlaybackType();

  /// The call is connected to an SFU over WebRTC. The default.
  const factory PlaybackType.webRtc() = PlaybackTypeWebRtc;

  /// The call plays the HLS playlist at [playlistUrl]. There is no SFU
  /// connection: the participant list stays empty and no local media is
  /// published.
  const factory PlaybackType.hls({
    required String playlistUrl,
    HlsPlaybackState? state,
    HlsPlaybackError? error,
  }) = PlaybackTypeHls;

  /// Whether this is [PlaybackTypeHls].
  bool get isHls => this is PlaybackTypeHls;
}

/// The call is connected to an SFU over WebRTC.
final class PlaybackTypeWebRtc extends PlaybackType {
  const PlaybackTypeWebRtc();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => 'PlaybackType.webRtc';
}

/// The call plays an HLS playlist instead of connecting to an SFU.
final class PlaybackTypeHls extends PlaybackType {
  const PlaybackTypeHls({required this.playlistUrl, this.state, this.error});

  /// The playlist the call plays, always https. It changes when the
  /// broadcast restarts.
  ///
  /// It may carry a signature, so it is left out of [toString].
  final String playlistUrl;

  /// What the player is doing once it has started; null before that. When
  /// playback fails it keeps its last value: check [error] first.
  final HlsPlaybackState? state;

  /// The failure that stopped playback. A broadcast restart clears it.
  final HlsPlaybackError? error;

  /// This playlist with the player's [state] and [error], null included.
  @internal
  PlaybackTypeHls withPlayback({
    required HlsPlaybackState? state,
    required HlsPlaybackError? error,
  }) => PlaybackTypeHls(playlistUrl: playlistUrl, state: state, error: error);

  @override
  List<Object?> get props => [playlistUrl, state, error];

  @override
  String toString() =>
      'PlaybackType.hls(state: ${state?.name}'
      '${error == null ? '' : ', error: $error'})';
}

/// What the HLS player of a call is doing.
///
/// More states may be added; keep a default branch when switching on it.
enum HlsPlaybackState {
  /// Loading the stream, before the first frame plays.
  loading,

  /// The stream is playing.
  playing,

  /// Waiting for data after the stream played.
  buffering,

  /// Loading after a seek, such as the jump to the live edge.
  seeking,

  /// Paused, by `Call.setHlsPlaybackPaused` or because the platform did not
  /// let playback start.
  paused,

  /// The stream ended.
  ended,
}

/// What kind of failure stopped HLS playback. Players may report reasons
/// not listed here.
extension type const HlsPlaybackErrorReason(String value) implements String {
  /// The playlist or its segments could not be loaded.
  static const network = HlsPlaybackErrorReason('network');

  /// The playlist or its media is invalid or unsupported.
  static const source = HlsPlaybackErrorReason('source');

  /// The media could not be decoded.
  static const decoder = HlsPlaybackErrorReason('decoder');

  /// Any other failure.
  static const other = HlsPlaybackErrorReason('other');
}

/// The failure that stopped HLS playback. The player has given up retrying
/// and is released; a broadcast restart starts a new one.
@immutable
final class HlsPlaybackError extends Equatable {
  const HlsPlaybackError({
    required this.reason,
    required this.code,
    this.message,
  });

  /// What kind of failure it is.
  final HlsPlaybackErrorReason reason;

  /// A short code for the failure, such as `load_timeout` or `http_404`. It
  /// is sent with the playback stats.
  final String code;

  /// A description of the failure, for logs.
  final String? message;

  @override
  List<Object?> get props => [reason, code, message];

  @override
  String toString() =>
      'HlsPlaybackError(reason: $reason, code: $code'
      '${message == null ? '' : ', message: $message'})';
}
