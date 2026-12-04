import 'dart:async';

import 'package:stream_video/hls.dart';
import 'package:stream_video/stream_video.dart';

/// An [HlsPlayerFactory] that hands out [FakeHlsPlayer]s and keeps them.
// ignore: subtype_of_sealed_class
class FakeHlsPlayerFactory implements HlsPlayerFactory {
  FakeHlsPlayerFactory({this.isSupported = true});

  /// Thrown by [create] when set.
  Error? createError;

  @override
  final bool isSupported;

  final players = <FakeHlsPlayer>[];

  FakeHlsPlayer get last => players.last;

  @override
  HlsPlayer create({required String playlistUrl}) {
    if (createError case final error?) throw error;
    final player = FakeHlsPlayer(playlistUrl);
    players.add(player);
    return player;
  }
}

/// An [HlsPlayer] that records the calls made on it and reports whatever a
/// test [emit]s.
// ignore: subtype_of_sealed_class
class FakeHlsPlayer implements HlsPlayer {
  FakeHlsPlayer(this.playlistUrl);

  final String playlistUrl;
  final _events = StreamController<HlsPlayerEvent>.broadcast(sync: true);

  bool started = false;
  bool paused = false;
  int resumed = 0;
  bool? muted;
  bool disposed = false;
  HlsPlayerMetrics nextMetrics = const HlsPlayerMetrics();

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
    started = true;
    emitState(HlsPlaybackState.loading);
  }

  @override
  Future<void> pause() async => paused = true;

  @override
  Future<void> resume() async {
    paused = false;
    resumed++;
  }

  @override
  Future<void> setMuted(bool muted) async => this.muted = muted;

  String? audioOutput;

  @override
  Future<void> setAudioOutput(String? deviceId) async => audioOutput = deviceId;

  @override
  Future<HlsPlayerMetrics> metrics() async {
    if (disposed) throw StateError('metrics read after dispose');
    if (onMetrics case final onMetrics?) return onMetrics();
    return nextMetrics;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _events.close();
  }
}
