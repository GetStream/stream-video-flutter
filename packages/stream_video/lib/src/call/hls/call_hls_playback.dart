import 'dart:async';

import 'package:meta/meta.dart';

import '../../logger/impl/tagged_logger.dart';
import '../../models/models.dart';
import '../call_events.dart';
import '../state/call_state_notifier.dart';
import 'hls_player.dart';
import 'hls_stats_reporter.dart';
import 'hls_stats_tracer.dart';

/// Plays a call joined over HLS: owns its [HlsPlayer], maps what the player
/// reports onto the call state and the playback stats, and follows the
/// call's end, its return to backstage and broadcast restarts.
///
/// Each player gets its own stats session, from its first `loading` until it
/// ends, fails or is released.
///
/// Created on the HLS grant and disposed when the call leaves.
@internal
class CallHlsPlayback {
  CallHlsPlayback({
    required this._stateManager,
    required this._playerFactory,
    required this._playlistUrl,
    required this._callEvents,
    required this._audioPlayoutPaused,
    this._createStatsReporter,
    this._setPlaybackBlocked,
    @visibleForTesting this.loadTimeout = defaultLoadTimeout,
  });

  /// How long a started player may take to show its first frame before the
  /// playback fails with `load_timeout`.
  static const defaultLoadTimeout = Duration(seconds: 60);

  final Duration loadTimeout;

  final CallStateNotifier _stateManager;
  final HlsPlayerFactory _playerFactory;
  final Stream<StreamCallEvent> _callEvents;
  final Stream<bool> _audioPlayoutPaused;

  /// Creates the stats reporter of a player, or returns null when the call
  /// sends no HLS stats.
  final HlsStatsReporter? Function(HlsPlayer player, HlsStatsTracer tracer)?
  _createStatsReporter;

  /// Reports whether the autoplay policy blocks the player, with what resumes
  /// it from a gesture, or null once it no longer does.
  final void Function(Future<void> Function()? resume)? _setPlaybackBlocked;
  bool _blocked = false;
  bool _sawFirstFrame = false;
  String? _audioOutputId;
  final _logger = taggedLogger(tag: 'SV:CallHlsPlayback');

  String _playlistUrl;
  HlsPlayer? _player;
  // Cancelled in _releasePlayer.
  // ignore: cancel_subscriptions
  StreamSubscription<HlsPlayerEvent>? _playerEvents;
  Timer? _loadTimer;
  HlsStatsTracer? _tracer;
  HlsStatsReporter? _reporter;

  /// The stop of a reporter whose stream ended, which reads the player's
  /// final metrics.
  Future<void>? _reporterStopping;
  bool _muted = false;
  bool _paused = false;
  bool _disposed = false;

  /// Bumped on every restart, so a restart that a newer one overtook stops.
  int _generation = 0;

  /// The egress playlist URL last seen, so only a change of it restarts the
  /// player: the granted URL can differ from the egress one, such as by a
  /// signature.
  String? _egressUrl;

  final _subscriptions = <StreamSubscription<Object?>>[];

  /// The player of the current playlist. Null once playback failed, while a
  /// broadcast restart replaces it, and once disposed.
  HlsPlayer? get player => _player;

  /// Creates the player, publishes [PlaybackType.hls] and starts following
  /// the call. Throws when the factory fails to create the player.
  void start() {
    _logger.i(() => '[start]');
    _createPlayer();
    // The participants the coordinator lists have no tracks on HLS.
    _stateManager.state = _stateManager.callState.copyWith(
      playbackType: PlaybackType.hls(playlistUrl: _playlistUrl),
      callParticipants: const [],
    );

    final initialState = _stateManager.callState;
    var wasBackstage = initialState.isBackstage;
    _egressUrl = initialState.egress.hlsPlaylistUrl;

    _subscriptions
      ..add(
        // The state emits synchronously, so the reactions that change it
        // run after the emission.
        _stateManager.callStateStream.listen((state) {
          final backToBackstage = state.isBackstage && !wasBackstage;
          wasBackstage = state.isBackstage;
          scheduleMicrotask(() {
            if (_disposed) return;
            if (backToBackstage) _onBackToBackstage();
            _followEgress(state.egress);
            _followAudioOutput(state.audioOutputDevice?.id);
          });
        }),
      )
      ..add(
        _callEvents.listen((event) {
          if (event is StreamCallSessionEndedEvent) _onSessionEnded();
        }),
      )
      ..add(
        _audioPlayoutPaused.listen((paused) {
          _muted = paused;
          final player = _player;
          if (player == null) return;
          unawaited(
            player
                .setMuted(paused)
                .catchError(
                  (Object e, StackTrace stk) => _logger.e(
                    () => '[mute] muting the player failed: $e\n$stk',
                  ),
                ),
          );
        }),
      );
  }

  /// Pauses or resumes playback. Resuming jumps to the live edge.
  Future<void> setPaused(bool paused) async {
    _paused = paused;
    final player = _player;
    if (player == null) return;
    if (paused) {
      await player.pause();
    } else {
      await player.resume();
    }
  }

  /// Stops playback and puts the call state back to WebRTC.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _logger.i(() => '[dispose]');

    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _releasePlayer();
    _setBlocked(false);

    _stateManager.state = _stateManager.callState
        .copyWith(playbackType: const PlaybackType.webRtc())
        .copyWithHlsPlayback(state: null, error: null);
  }

  void _createPlayer() {
    final player = _playerFactory.create(playlistUrl: _playlistUrl);
    _player = player;
    _sawFirstFrame = false;
    final tracer = _tracer = HlsStatsTracer();
    _reporterStopping = null;
    try {
      _reporter = _createStatsReporter?.call(player, tracer);
    } catch (e, stk) {
      _reporter = null;
      _logger.e(() => '[stats] creating the stats reporter failed: $e\n$stk');
    }
    _playerEvents = player.events.listen(
      (event) => _onPlayerEvent(player, event),
      onError: (Object error, StackTrace stackTrace) {
        _logger.e(() => '[player] event stream failed: $error\n$stackTrace');
        _fail(
          player,
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.other,
            code: 'player_error',
            message: '$error',
          ),
        );
      },
    );
    if (_audioOutputId case final deviceId?) {
      unawaited(
        player
            .setAudioOutput(deviceId)
            .catchError(
              (Object e, StackTrace stk) =>
                  _logger.w(() => '[audioOutput] setting it failed: $e\n$stk'),
            ),
      );
    }
    if (_muted) {
      unawaited(
        player
            .setMuted(true)
            .catchError(
              (Object e, StackTrace stk) =>
                  _logger.e(() => '[mute] muting the player failed: $e\n$stk'),
            ),
      );
    }
  }

  Future<void> _releasePlayer() async {
    _loadTimer?.cancel();
    _loadTimer = null;
    final player = _player;
    final playerEvents = _playerEvents;
    final reporter = _reporter;
    final reporterStopping = _reporterStopping;
    _player = null;
    _playerEvents = null;
    _reporter = null;
    _reporterStopping = null;
    _tracer = null;
    // The final stats are read from the player before it goes.
    await reporter?.stop();
    await reporterStopping;
    // Events the player reports while it stops are dropped: it is no longer
    // the current player.
    await player?.dispose().catchError(
      (Object e, StackTrace stk) =>
          _logger.w(() => '[release] disposing the player failed: $e\n$stk'),
    );
    await playerEvents?.cancel();
  }

  void _onPlayerEvent(HlsPlayer player, HlsPlayerEvent event) {
    if (!identical(player, _player)) return;
    _logger.v(() => '[onPlayerEvent] $event');

    final state = _stateManager.callState;
    if (event case HlsPlayerStateChanged(:final state)) {
      _tracer?.onState(state);
    }
    switch (event) {
      case HlsPlayerStateChanged(state: HlsPlaybackState.loading)
          when state.hlsPlaybackState == null:
        _startLoadTimer(player);
        _reporter?.start();
        _setPlayback(HlsPlaybackState.loading, state.hlsPlaybackError);
        if (_paused) _pauseNewPlayer(player);
      case HlsPlayerStateChanged(state: HlsPlaybackState.playing):
        _loadTimer?.cancel();
        _setBlocked(false);
        _setPlayback(HlsPlaybackState.playing, null);
      case HlsPlayerStateChanged(state: HlsPlaybackState.ended):
        _setPlayback(
          HlsPlaybackState.ended,
          _stateManager.callState.hlsPlaybackError,
        );
        final reporter = _reporter;
        _reporter = null;
        _reporterStopping = reporter?.stop();
      case HlsPlayerStateChanged(:final state):
        _setPlayback(state, _stateManager.callState.hlsPlaybackError);
      case HlsPlayerFirstFrame():
        _sawFirstFrame = true;
        _loadTimer?.cancel();
        _tracer?.onFirstFrame();
      case HlsPlayerRecoverableError(:final code):
        _tracer?.onError(code);
      case HlsPlayerAutoplayBlocked():
        // Waiting for a gesture is not a slow load.
        _loadTimer?.cancel();
        _setBlocked(true);
      case HlsPlayerFailed(:final error):
        _fail(player, error);
    }
  }

  void _pauseNewPlayer(HlsPlayer player) {
    unawaited(
      player.pause().catchError(
        (Object e, StackTrace stk) =>
            _logger.e(() => '[pause] pausing the player failed: $e\n$stk'),
      ),
    );
  }

  void _setBlocked(bool blocked) {
    if (blocked == _blocked) return;
    _blocked = blocked;
    _setPlaybackBlocked?.call(blocked ? _resumeBlocked : null);
  }

  Future<void> _resumeBlocked() async {
    final player = _player;
    if (player == null || _paused) return;
    await player.resume();
    // The load timer stopped while the player waited for the gesture.
    if (!_sawFirstFrame) _startLoadTimer(player);
  }

  void _followAudioOutput(String? deviceId) {
    if (deviceId == _audioOutputId) return;
    _audioOutputId = deviceId;
    final player = _player;
    if (player == null) return;
    unawaited(
      player
          .setAudioOutput(deviceId)
          .catchError(
            (Object e, StackTrace stk) =>
                _logger.w(() => '[audioOutput] setting it failed: $e\n$stk'),
          ),
    );
  }

  void _setPlayback(HlsPlaybackState? state, HlsPlaybackError? error) {
    _stateManager.state = _stateManager.callState.copyWithHlsPlayback(
      state: state,
      error: error,
    );
  }

  /// Playback of [player] stopped for good: reports [error] and releases the
  /// player. `CallState.hlsPlaybackState` keeps its last value.
  void _fail(HlsPlayer player, HlsPlaybackError error) {
    if (!identical(player, _player)) return;
    _logger.e(() => '[fail] playback failed: $error');
    _setBlocked(false);
    _tracer?.fail(error.code);
    _setPlayback(_stateManager.callState.hlsPlaybackState, error);
    unawaited(_releasePlayer());
  }

  void _startLoadTimer(HlsPlayer player) {
    _loadTimer?.cancel();
    _loadTimer = Timer(loadTimeout, () {
      _logger.e(() => '[loadTimeout] no first frame after $loadTimeout');
      _fail(
        player,
        const HlsPlaybackError(
          reason: HlsPlaybackErrorReason.network,
          code: 'load_timeout',
          message: 'no frame was shown in time',
        ),
      );
    });
  }

  /// Leaves as on WebRTC: a viewer who may not stay in backstage is
  /// disconnected as if the call ended.
  void _onBackToBackstage() {
    _logger.i(() => '[onBackToBackstage]');
    _stateManager.sfuLiveEnded();
  }

  void _onSessionEnded() {
    final state = _stateManager.callState;
    if (state.status is! CallStatusActive) return;
    _logger.i(() => '[onSessionEnded]');
    _stateManager.state = state.copyWith(
      status: CallStatus.disconnected(_stateManager.endedReason),
    );
  }

  /// Moves to a restarted broadcast's playlist once it runs: a starting
  /// broadcast's playlist is empty until its first segment.
  void _followEgress(CallEgress egress) {
    final url = egress.hlsPlaylistUrl;
    if (egress.hlsStatus != 'running' ||
        url == null ||
        url == _egressUrl ||
        url == _playlistUrl ||
        !isHttpsUrl(url)) {
      return;
    }

    _logger.i(() => '[followEgress] the broadcast restarted');
    _egressUrl = url;
    _playlistUrl = url;
    final generation = ++_generation;
    final hadStarted = _stateManager.callState.hlsPlaybackState != null;
    unawaited(_restart(generation, hadStarted: hadStarted));
  }

  Future<void> _restart(int generation, {required bool hadStarted}) async {
    await _releasePlayer();
    _setBlocked(false);
    if (_disposed || generation != _generation) return;

    _setPlayback(null, null);
    try {
      _createPlayer();
    } catch (error, stackTrace) {
      _logger.e(() => '[restart] creating the player failed: $error');
      _stateManager.state = _stateManager.callState.copyWithHlsPlayback(
        state: null,
        error: HlsPlaybackError(
          reason: HlsPlaybackErrorReason.other,
          code: 'player_error',
          message: '$error\n$stackTrace',
        ),
      );
      return;
    }
    _stateManager.state = _stateManager.callState.copyWith(
      playbackType: PlaybackType.hls(playlistUrl: _playlistUrl),
    );

    // A renderer shows the new player once the playback type changes; a
    // player that had started starts at once, so the audio goes on.
    final player = _player;
    if (!hadStarted || player == null) return;
    try {
      await player.start();
    } catch (error) {
      _fail(
        player,
        HlsPlaybackError(
          reason: HlsPlaybackErrorReason.other,
          code: 'player_error',
          message: '$error',
        ),
      );
    }
  }
}

/// Whether [url] is an absolute https URL.
@internal
bool isHttpsUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}
