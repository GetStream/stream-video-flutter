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
  /// playback fails with `load_timeout`. Time spent paused does not count.
  static const defaultLoadTimeout = Duration(seconds: 60);

  final Duration loadTimeout;

  final CallStateNotifier _stateManager;
  final HlsPlayerFactory _playerFactory;
  final Stream<StreamCallEvent> _callEvents;
  final Stream<bool> _audioPlayoutPaused;

  final HlsStatsReporterFactory? _createStatsReporter;

  /// Reports whether the autoplay policy blocks the player, with what resumes
  /// it from a gesture, or null once it no longer does.
  final void Function(Future<void> Function()? resume)? _setPlaybackBlocked;
  String? _audioOutputId;
  final _logger = taggedLogger(tag: 'SV:CallHlsPlayback');

  String _playlistUrl;
  _HlsPlayerSession? _session;
  bool _muted = false;
  bool _paused = false;
  bool _disposed = false;

  /// Whether any player of the call started, so a restarted one starts at
  /// once.
  bool _hasStarted = false;

  /// Bumped on every restart, so a restart that a newer one overtook stops.
  int _generation = 0;

  /// The egress playlist URL last seen, so only a change of it restarts the
  /// player: the granted URL can differ from the egress one, such as by a
  /// signature.
  String? _egressUrl;

  final _subscriptions = <StreamSubscription<Object?>>[];

  /// The player of the current playlist. Null once playback failed, while a
  /// broadcast restart replaces it, and once disposed.
  HlsPlayer? get player => _session?.player;

  /// Creates the player, publishes [PlaybackType.hls] and starts following
  /// the call. Throws when the factory fails to create the player.
  void start() {
    _logger.i(() => '[start]');
    _createSession();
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
          final player = this.player;
          if (player != null) _run('mute', player.setMuted(paused));
        }),
      );
  }

  /// Pauses or resumes playback. Resuming jumps to the live edge. Throws,
  /// and keeps the previous intent, when the player fails to.
  Future<void> setPaused(bool paused) async {
    final previous = _paused;
    _paused = paused;
    final session = _session;
    if (session == null) return;
    // A paused player shows no frame, which is not a slow load.
    _updateLoadTimer(session);
    try {
      if (paused) {
        await session.player.pause();
      } else {
        await session.player.resume();
      }
    } catch (_) {
      if (_paused == paused) {
        _paused = previous;
        if (identical(session, _session)) _updateLoadTimer(session);
      }
      rethrow;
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
    await _releaseSession();

    _stateManager.state = _stateManager.callState.copyWith(
      playbackType: const PlaybackType.webRtc(),
    );
  }

  void _createSession() {
    final player = _playerFactory.create(playlistUrl: _playlistUrl);
    final tracer = HlsStatsTracer();
    HlsStatsReporter? reporter;
    try {
      reporter = _createStatsReporter?.call(
        HlsStatsSource(player: player, tracer: tracer),
      );
    } catch (e, stk) {
      _logger.e(() => '[stats] creating the stats reporter failed: $e\n$stk');
    }
    final session = _session = _HlsPlayerSession(
      player,
      tracer: tracer,
      reporter: reporter,
    );
    session.listen(
      (event) => _onPlayerEvent(session, event),
      onError: (Object error, StackTrace stackTrace) {
        _logger.e(() => '[player] event stream failed: $error\n$stackTrace');
        _fail(session, _playerError(error));
      },
    );
    if (_audioOutputId case final deviceId?) {
      _run('audioOutput', player.setAudioOutput(deviceId));
    }
    if (_muted) _run('mute', player.setMuted(true));
  }

  Future<void> _releaseSession() async {
    final session = _session;
    _session = null;
    if (session != null) _setBlocked(session, false);
    // Events the player reports while it stops are dropped: the session is
    // released.
    await session?.release(
      onDisposeError: (e, stk) =>
          _logger.w(() => '[release] disposing the player failed: $e\n$stk'),
    );
  }

  void _onPlayerEvent(_HlsPlayerSession session, HlsPlayerEvent event) {
    _logger.v(() => '[onPlayerEvent] $event');

    if (event case HlsPlayerStateChanged(:final state)) {
      session.tracer.onState(state);
    }
    switch (event) {
      case HlsPlayerStateChanged(state: HlsPlaybackState.loading)
          when session.stage == _HlsLoadStage.created:
        session.stage = _HlsLoadStage.loading;
        _hasStarted = true;
        _updateLoadTimer(session);
        session.reporter?.start();
        _setStatus(const HlsPlaybackActive(HlsPlaybackState.loading));
        if (_paused) _run('pause', session.player.pause());
      case HlsPlayerStateChanged(state: HlsPlaybackState.playing):
        session.stage = _HlsLoadStage.loaded;
        _setBlocked(session, false);
        _updateLoadTimer(session);
        _setStatus(const HlsPlaybackActive(HlsPlaybackState.playing));
      case HlsPlayerStateChanged(state: HlsPlaybackState.ended):
        _setStatus(const HlsPlaybackActive(HlsPlaybackState.ended));
        // The stats session ends with the stream; the release waits for it.
        unawaited(session.reporter?.stop());
      case HlsPlayerStateChanged(:final state):
        _setStatus(HlsPlaybackActive(state));
      case HlsPlayerFirstFrame():
        session.stage = _HlsLoadStage.loaded;
        _updateLoadTimer(session);
        session.tracer.onFirstFrame();
      case HlsPlayerRecoverableError(:final code):
        session.tracer.onError(code);
      case HlsPlayerAutoplayBlocked():
        _setBlocked(session, true);
        _updateLoadTimer(session);
      case HlsPlayerFailed(:final error):
        _fail(session, error);
    }
  }

  /// Runs the load timer of [session] while it loads, is not paused and does
  /// not wait for a gesture: neither is a slow load.
  void _updateLoadTimer(_HlsPlayerSession session) {
    final loading =
        session.stage == _HlsLoadStage.loading && !_paused && !session.blocked;
    session.setLoadTimer(
      loading ? loadTimeout : null,
      onTimeout: () {
        _logger.e(() => '[loadTimeout] no first frame after $loadTimeout');
        _fail(
          session,
          const HlsPlaybackError(
            reason: HlsPlaybackErrorReason.network,
            code: 'load_timeout',
            message: 'no frame was shown in time',
          ),
        );
      },
    );
  }

  /// Reports whether the player of [session] waits for a gesture to play.
  void _setBlocked(_HlsPlayerSession session, bool blocked) {
    if (blocked == session.blocked) return;
    session.blocked = blocked;
    _setPlaybackBlocked?.call(blocked ? _resumeBlocked : null);
  }

  /// Plays the player the autoplay policy blocked, from a user gesture.
  Future<void> _resumeBlocked() async {
    final session = _session;
    if (_disposed || session == null || _paused) return;
    await session.player.resume();
    // The call left, or the player was replaced, while it resumed.
    if (_disposed || !identical(session, _session)) return;
    // The player reports a new block when the browser still refuses.
    _setBlocked(session, false);
    _updateLoadTimer(session);
  }

  void _followAudioOutput(String? deviceId) {
    if (deviceId == _audioOutputId) return;
    _audioOutputId = deviceId;
    final player = this.player;
    if (player != null) _run('audioOutput', player.setAudioOutput(deviceId));
  }

  void _setStatus(HlsPlaybackStatus status) {
    final current = _stateManager.callState;
    if (current.playbackType case final PlaybackTypeHls hls) {
      _stateManager.state = current.copyWith(
        playbackType: hls.withStatus(status),
      );
    }
  }

  /// Playback of [session] stopped for good: reports [error] and releases
  /// the player.
  void _fail(_HlsPlayerSession session, HlsPlaybackError error) {
    if (!identical(session, _session)) return;
    _logger.e(() => '[fail] playback failed: $error');
    session.tracer.fail(error.code);
    _setStatus(HlsPlaybackFailed(error));
    unawaited(_releaseSession());
  }

  /// Runs a player call without waiting for it, logging a failure.
  void _run(String tag, Future<void> call) {
    unawaited(
      call.catchError(
        (Object e, StackTrace stk) =>
            _logger.w(() => '[$tag] the player call failed: $e\n$stk'),
      ),
    );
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
    unawaited(_restart(generation));
  }

  Future<void> _restart(int generation) async {
    await _releaseSession();
    if (_disposed || generation != _generation) return;

    try {
      _createSession();
    } catch (error, stackTrace) {
      _logger.e(
        () => '[restart] creating the player failed: $error\n$stackTrace',
      );
      _stateManager.state = _stateManager.callState.copyWith(
        playbackType: PlaybackType.hls(
          playlistUrl: _playlistUrl,
          status: HlsPlaybackFailed(_playerError(error)),
        ),
      );
      return;
    }
    _stateManager.state = _stateManager.callState.copyWith(
      playbackType: PlaybackType.hls(playlistUrl: _playlistUrl),
    );

    // A renderer shows the new player once the playback type changes; a
    // player that had started starts at once, so the audio goes on.
    final session = _session;
    if (!_hasStarted || session == null) return;
    try {
      await session.player.start();
    } catch (error, stackTrace) {
      _logger.e(
        () => '[restart] starting the player failed: $error\n$stackTrace',
      );
      _fail(session, _playerError(error));
    }
  }
}

/// A failure the player threw or reported outside its events.
HlsPlaybackError _playerError(Object error) => HlsPlaybackError(
  reason: HlsPlaybackErrorReason.other,
  code: 'player_error',
  message: '$error',
);

/// How far a player got towards showing the stream.
enum _HlsLoadStage {
  /// Reported nothing yet.
  created,

  /// Reported its first `loading`, and showed nothing yet.
  loading,

  /// Showed a frame or played.
  loaded,
}

/// One player and what is tied to it, from its creation until [release].
class _HlsPlayerSession {
  _HlsPlayerSession(this.player, {required this.tracer, this.reporter});

  final HlsPlayer player;
  final HlsStatsTracer tracer;
  final HlsStatsReporter? reporter;

  _HlsLoadStage stage = _HlsLoadStage.created;

  /// Whether the autoplay policy keeps the player from playing until a
  /// gesture.
  bool blocked = false;

  // Cancelled in release.
  // ignore: cancel_subscriptions
  StreamSubscription<HlsPlayerEvent>? _events;
  Timer? _loadTimer;
  Future<void>? _released;

  bool get isReleased => _released != null;

  /// Passes the player's events on until the session is released.
  void listen(
    void Function(HlsPlayerEvent event) onEvent, {
    required void Function(Object error, StackTrace stackTrace) onError,
  }) {
    _events = player.events.listen(
      (event) {
        if (!isReleased) onEvent(event);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!isReleased) onError(error, stackTrace);
      },
    );
  }

  /// Runs [onTimeout] after [timeout], or stops the timer when it is null.
  /// A running timer keeps going when [timeout] is given again.
  void setLoadTimer(Duration? timeout, {required void Function() onTimeout}) {
    if (timeout == null || isReleased) {
      _loadTimer?.cancel();
      _loadTimer = null;
    } else {
      _loadTimer ??= Timer(timeout, () {
        _loadTimer = null;
        onTimeout();
      });
    }
  }

  /// Stops the timer, the stats and the events and disposes the player,
  /// once.
  Future<void> release({
    required void Function(Object error, StackTrace stackTrace) onDisposeError,
  }) {
    return _released ??= () async {
      _loadTimer?.cancel();
      _loadTimer = null;
      // The final stats are read from the player before it goes.
      await reporter?.stop();
      try {
        await player.dispose();
      } catch (e, stk) {
        onDisposeError(e, stk);
      }
      await _events?.cancel();
    }();
  }
}

/// Whether [url] is an absolute https URL.
@internal
bool isHttpsUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}
