import 'package:meta/meta.dart';

import '../../models/playback_type.dart';

/// Creates the HLS players of calls joined over HLS.
///
/// `stream_video_hls` provides the implementation, `StreamHlsPlayerFactory`;
/// pass it as `StreamVideoOptions.hlsPlayerFactory`. Without a factory, a
/// join never asks for HLS.
abstract interface class HlsPlayerFactory {
  /// Whether HLS can be played on this platform. When false, a join never
  /// asks for HLS.
  bool get isSupported;

  /// Creates a player for [playlistUrl]. It does not load anything until
  /// [HlsPlayer.start] is called.
  HlsPlayer create({required String playlistUrl});
}

/// Plays one HLS playlist.
///
/// A call owns one player at a time: it creates it on the HLS grant and
/// disposes of it when the call leaves or the broadcast restarts.
///
/// The player only reports what happens; the call turns that into its state
/// and the playback stats.
abstract interface class HlsPlayer {
  /// What happens to playback, from [start] on.
  Stream<HlsPlayerEvent> get events;

  /// Starts loading and playing the playlist, and reports
  /// [HlsPlaybackState.loading]. Calling it again does nothing.
  ///
  /// The first renderer of the player calls it.
  Future<void> start();

  /// Pauses playback.
  Future<void> pause();

  /// Resumes playback at the live edge.
  Future<void> resume();

  /// Mutes or unmutes the player's audio.
  Future<void> setMuted(bool muted);

  /// The numbers for the playback stats, as they are now.
  Future<HlsPlayerMetrics> metrics();

  /// Stops playback and releases the player. Nothing is reported after it.
  Future<void> dispose();
}

/// Something that happened to an [HlsPlayer]'s playback.
@immutable
sealed class HlsPlayerEvent {
  const HlsPlayerEvent();
}

/// The player moved to [state].
final class HlsPlayerStateChanged extends HlsPlayerEvent {
  const HlsPlayerStateChanged(this.state);

  final HlsPlaybackState state;

  @override
  bool operator ==(Object other) =>
      other is HlsPlayerStateChanged && other.state == state;

  @override
  int get hashCode => state.hashCode;

  @override
  String toString() => 'HlsPlayerStateChanged(${state.name})';
}

/// The player rendered its first frame.
final class HlsPlayerFirstFrame extends HlsPlayerEvent {
  const HlsPlayerFirstFrame();

  @override
  bool operator ==(Object other) => other is HlsPlayerFirstFrame;

  @override
  int get hashCode => (HlsPlayerFirstFrame).hashCode;

  @override
  String toString() => 'HlsPlayerFirstFrame()';
}

/// Playback failed, and the player stopped retrying.
final class HlsPlayerFailed extends HlsPlayerEvent {
  const HlsPlayerFailed(this.error);

  final HlsPlaybackError error;

  @override
  bool operator ==(Object other) =>
      other is HlsPlayerFailed && other.error == error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'HlsPlayerFailed($error)';
}

/// The raw numbers an [HlsPlayer] reports for the playback stats.
@immutable
class HlsPlayerMetrics {
  const HlsPlayerMetrics({
    this.width = 0,
    this.height = 0,
    this.droppedFrames = 0,
    this.bufferLengthMs = 0,
    this.playedBits = 0,
    this.playedDurationMs = 0,
    this.liveEdgeOffsetMs,
    this.programDateTime,
  });

  /// The size of the video playing, in pixels.
  final int width;
  final int height;

  /// The frames dropped since the player started.
  final int droppedFrames;

  /// The media buffered ahead of the playhead.
  final int bufferLengthMs;

  /// The video bits played, summed over what was played, and the media
  /// duration they cover. Their ratio is the measured bitrate.
  ///
  /// A player that reports bytes loaded per segment passes those bytes and
  /// the segments' duration; one that reports an average bitrate per period
  /// passes the bitrate times the period, and the period.
  final int playedBits;
  final int playedDurationMs;

  /// How far the playhead is behind the end of the seekable range, or null
  /// when the player cannot tell.
  final int? liveEdgeOffsetMs;

  /// When the frame playing was recorded, from the playlist's
  /// `EXT-X-PROGRAM-DATE-TIME`, or null when the playlist has none.
  final DateTime? programDateTime;

  @override
  bool operator ==(Object other) =>
      other is HlsPlayerMetrics &&
      other.width == width &&
      other.height == height &&
      other.droppedFrames == droppedFrames &&
      other.bufferLengthMs == bufferLengthMs &&
      other.playedBits == playedBits &&
      other.playedDurationMs == playedDurationMs &&
      other.liveEdgeOffsetMs == liveEdgeOffsetMs &&
      other.programDateTime == programDateTime;

  @override
  int get hashCode => Object.hash(
    width,
    height,
    droppedFrames,
    bufferLengthMs,
    playedBits,
    playedDurationMs,
    liveEdgeOffsetMs,
    programDateTime,
  );

  @override
  String toString() =>
      'HlsPlayerMetrics(${width}x$height, droppedFrames: $droppedFrames, '
      'bufferLengthMs: $bufferLengthMs, playedBits: $playedBits, '
      'playedDurationMs: $playedDurationMs, '
      'liveEdgeOffsetMs: $liveEdgeOffsetMs, '
      'programDateTime: $programDateTime)';
}
