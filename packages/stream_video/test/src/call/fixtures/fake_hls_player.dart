import 'dart:async';

import 'package:stream_video/hls.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

/// Reports a running HLS egress at [url], as a broadcast restart does.
void setRunningEgress(CallStateNotifier stateManager, String url) {
  stateManager.state = stateManager.callState.copyWith(
    egress: CallEgress(hlsPlaylistUrl: url, hlsStatus: 'running'),
  );
}

/// An [HlsPlayerFactory] that hands out [FakeHlsPlayer]s and keeps them.
// ignore: subtype_of_sealed_class
base class FakeHlsPlayerFactory extends HlsPlayerFactory {
  FakeHlsPlayerFactory({
    this.isSupported = true,
    this.choosesAudioOutput = true,
  });

  /// Thrown by [create] when set.
  Error? createError;

  /// Given to every player [create] makes from then on, which throws it
  /// from [FakeHlsPlayer.start].
  Object? startError;

  @override
  final bool isSupported;

  @override
  final bool choosesAudioOutput;

  final players = <FakeHlsPlayer>[];

  FakeHlsPlayer get last => players.last;

  @override
  HlsPlayer create({required String playlistUrl}) {
    if (createError case final error?) throw error;
    final player = FakeHlsPlayer(playlistUrl)..startError = startError;
    players.add(player);
    return player;
  }
}

/// An [HlsPlayer] that records the calls made on it and reports whatever a
/// test [emit]s.
// ignore: subtype_of_sealed_class
base class FakeHlsPlayer extends HlsPlayer {
  FakeHlsPlayer(this.playlistUrl);

  final String playlistUrl;
  final _events = StreamController<HlsPlayerEvent>.broadcast(sync: true);

  bool started = false;
  bool paused = false;
  int resumed = 0;
  bool? muted;
  bool disposed = false;
  HlsPlayerMetrics nextMetrics = const HlsPlayerMetrics();

  /// Thrown by [start] when set.
  Object? startError;

  /// Thrown by [pause] and [resume] when set.
  Error? controlError;

  /// Holds [resume] until it completes.
  Completer<void>? resumeGate;

  /// Holds [dispose] until it completes, so the events stay open.
  Completer<void>? disposeGate;

  /// Answers [metrics] instead of [nextMetrics] when set.
  Future<HlsPlayerMetrics> Function()? onMetrics;

  void emit(HlsPlayerEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  void emitError(Object error) => _events.addError(error);

  void emitState(HlsPlaybackState state) => emit(HlsPlayerStateChanged(state));

  @override
  Stream<HlsPlayerEvent> get events => _events.stream;

  @override
  Future<void> start() async {
    if (started) return;
    if (startError case final error?) throw error;
    started = true;
    emitState(HlsPlaybackState.loading);
  }

  @override
  Future<void> pause() async {
    if (controlError case final error?) throw error;
    paused = true;
  }

  @override
  Future<void> resume() async {
    if (controlError case final error?) throw error;
    paused = false;
    resumed++;
    await resumeGate?.future;
  }

  @override
  Future<void> setMuted(bool muted) async => this.muted = muted;

  String? audioOutput;

  /// Thrown by [setAudioOutput] when set.
  Error? audioOutputError;

  @override
  Future<void> setAudioOutput(String? deviceId) async {
    if (audioOutputError case final error?) throw error;
    audioOutput = deviceId;
  }

  @override
  Future<HlsPlayerMetrics> metrics() async {
    if (disposed) throw StateError('metrics read after dispose');
    if (onMetrics case final onMetrics?) return onMetrics();
    return nextMetrics;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await disposeGate?.future;
    await _events.close();
  }
}
