import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../models/playback_type.dart';

/// Creates the HLS players of calls joined over HLS.
///
/// `stream_video_hls` provides the implementation, `StreamHlsPlayerFactory`;
/// pass it as `StreamVideoOptions.hlsPlayerFactory`. Without a factory, a
/// join never asks for HLS.
///
/// Only `stream_video_hls` extends it. A member added later comes with a
/// default implementation, so an older `stream_video_hls` keeps working.
@sealed
abstract base class HlsPlayerFactory {
  /// Lets `stream_video_hls` extend this class.
  const HlsPlayerFactory();

  /// Whether HLS can be played on this platform. When false, a join never
  /// asks for HLS.
  bool get isSupported;

  /// Whether its players play on the audio output the call chooses, through
  /// [HlsPlayer.setAudioOutput]. The others follow the system's route.
  bool get choosesAudioOutput => false;

  /// Creates a player for [playlistUrl]. It does not load anything until
  /// [HlsPlayer.start] is called.
  HlsPlayer create({required String playlistUrl});
}

/// Plays one HLS playlist.
///
/// A call owns one player at a time: it creates it on the HLS grant and
/// disposes of it when the call leaves, the broadcast restarts or playback
/// fails.
///
/// The player only reports what happens; the call turns that into its state
/// and the playback stats. Only `stream_video_hls` extends it, and a member
/// added later comes with a default implementation, as with
/// [HlsPlayerFactory].
@sealed
abstract base class HlsPlayer {
  /// Lets `stream_video_hls` extend this class.
  const HlsPlayer();

  /// What happens to playback, from [start] on. The call listens right
  /// after it creates the player; more listeners may follow.
  ///
  /// [HlsPlayerStateChanged] with [HlsPlaybackState.loading] comes first.
  /// [HlsPlayerFailed] is final: nothing follows it.
  Stream<HlsPlayerEvent> get events;

  /// Starts loading and playing the playlist, and reports
  /// [HlsPlaybackState.loading]. Calling it again does nothing.
  ///
  /// The first renderer of the player calls it.
  Future<void> start();

  /// Pauses playback. May be called before [start] has loaded anything.
  Future<void> pause();

  /// Resumes playback at the live edge.
  Future<void> resume();

  /// Mutes or unmutes the player's audio. May be called before [start].
  Future<void> setMuted(bool muted);

  /// Plays the audio on the output device [deviceId], or the default one
  /// when null. Throws [UnsupportedError] unless the factory
  /// [HlsPlayerFactory.choosesAudioOutput].
  Future<void> setAudioOutput(String? deviceId) async =>
      throw UnsupportedError('this HLS player follows the system audio route');

  /// The numbers for the playback stats, as they are now.
  Future<HlsPlayerMetrics> metrics();

  /// Stops playback and releases the player. Nothing is reported after it.
  Future<void> dispose();
}

/// Something that happened to an [HlsPlayer]'s playback.
@immutable
sealed class HlsPlayerEvent extends Equatable {
  const HlsPlayerEvent();
}

/// The player moved to [state].
final class HlsPlayerStateChanged extends HlsPlayerEvent {
  const HlsPlayerStateChanged(this.state);

  final HlsPlaybackState state;

  @override
  List<Object?> get props => [state];

  @override
  String toString() => 'HlsPlayerStateChanged(${state.name})';
}

/// The player rendered its first frame.
final class HlsPlayerFirstFrame extends HlsPlayerEvent {
  const HlsPlayerFirstFrame();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => 'HlsPlayerFirstFrame()';
}

/// The player hit an error it is retrying, such as a failed segment load.
/// Reported once per [code] until playback plays again. A load or stall
/// timeout names the last one in its message.
final class HlsPlayerRecoverableError extends HlsPlayerEvent {
  const HlsPlayerRecoverableError(this.code);

  /// A short code for the error, such as `IO_BAD_HTTP_STATUS`.
  final String code;

  @override
  List<Object?> get props => [code];

  @override
  String toString() => 'HlsPlayerRecoverableError($code)';
}

/// The platform did not let playback start without a user gesture, such as
/// a browser's autoplay policy. The player reports `paused`, and plays once
/// [HlsPlayer.resume] is called from a gesture.
final class HlsPlayerAutoplayBlocked extends HlsPlayerEvent {
  const HlsPlayerAutoplayBlocked();

  @override
  List<Object?> get props => const [];

  @override
  String toString() => 'HlsPlayerAutoplayBlocked()';
}

/// Playback failed, and the player stopped retrying.
///
/// The error's message is logged and shown in the call state, so it must
/// not contain the playlist URL, which may carry a signature.
final class HlsPlayerFailed extends HlsPlayerEvent {
  const HlsPlayerFailed(this.error);

  final HlsPlaybackError error;

  @override
  List<Object?> get props => [error];

  @override
  String toString() => 'HlsPlayerFailed($error)';
}

/// The raw numbers an [HlsPlayer] reports for the playback stats. The
/// counters are cumulative since the player started; a new player starts
/// from zero.
@immutable
final class HlsPlayerMetrics {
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
