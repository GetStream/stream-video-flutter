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
    this._callSession = const CallSessionData(),
    this._createStatsReporter,
    this._setPlaybackBlocked,
    @visibleForTesting this.loadTimeout = defaultLoadTimeout,
    @visibleForTesting this.stallTimeout = defaultStallTimeout,
  });

  /// How long a started player may take to show its first frame before the
  /// playback fails with `load_timeout`. A pause stops the timer; resuming
  /// starts it over.
  static const defaultLoadTimeout = Duration(seconds: 60);

  /// How long a player that showed a frame may wait for data without
  /// playing before the playback fails with `stall_timeout`. A pause stops
  /// the timer; resuming starts it over.
  static const defaultStallTimeout = Duration(seconds: 30);

  /// How much further behind the live edge than the closest it played to it
  /// playback may fall, such as after a stall or an interruption, before it
  /// jumps back to the live edge.
  static const liveEdgeTolerance = Duration(seconds: 6);

  final Duration loadTimeout;
  final Duration stallTimeout;

  final CallStateNotifier _stateManager;
  final HlsPlayerFactory _playerFactory;
  final Stream<StreamCallEvent> _callEvents;
  final Stream<bool> _audioPlayoutPaused;

  /// The call session at the join. Only an end that differs from its own
  /// ends the playback.
  final CallSessionData _callSession;

  /// When the call had ended at the join, if it had.
  DateTime? _callEndedAt;

  final HlsStatsReporterFactory? _createStatsReporter;

  /// Reports whether the autoplay policy blocks the player, with what resumes
  /// it from a gesture, or null once it no longer does.
  final void Function(Future<void> Function()? resume)? _setPlaybackBlocked;
  String? _audioOutputId;
  final _logger = taggedLogger(tag: 'SV:CallHlsPlayback');

  String _playlistUrl;
  _HlsPlayerSession? _session;
  bool _playoutPaused = false;
  bool _audioSuspended = false;
  bool _paused = false;
  bool _disposed = false;

  /// Whether any player of the call started, so a restarted one starts at
  /// once.
  bool _hasStarted = false;

  /// Bumped on every restart, so a restart that a newer one overtook stops.
  int _generation = 0;

  /// The release of the last player, which a new player waits for.
  Future<void>? _releasing;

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
    _callEndedAt = initialState.endedAt;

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
          _playoutPaused = paused;
          _applyMuted();
        }),
      );
  }

  /// Mutes playback while the call's audio is suspended, such as while
  /// another call is active.
  void setAudioSuspended(bool suspended) {
    if (_audioSuspended == suspended) return;
    _audioSuspended = suspended;
    _applyMuted();
  }

  bool get _muted => _playoutPaused || _audioSuspended;

  void _applyMuted() {
    final player = this.player;
    if (player != null) _run('mute', player.setMuted(_muted));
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

  /// Plays the playlist again with a new player after playback failed.
  /// Does nothing while a player is playing.
  Future<void> retry() async {
    if (_disposed || _session != null) return;
    _logger.i(() => '[retry]');
    await _restart(++_generation);
  }

  /// Plays the audio on the output device [deviceId], or the default one
  /// when null; a later player plays on it too. Throws, and keeps the
  /// previous output, when the player fails to switch, and throws
  /// [UnsupportedError] when the players follow the system's route.
  Future<void> setAudioOutput(String? deviceId) async {
    if (!_playerFactory.choosesAudioOutput) {
      throw UnsupportedError('the HLS player follows the system audio route');
    }
    final previous = _audioOutputId;
    _audioOutputId = deviceId;
    final player = this.player;
    if (player == null) return;
    try {
      await player.setAudioOutput(deviceId);
    } catch (_) {
      if (_audioOutputId == deviceId) _audioOutputId = previous;
      rethrow;
    }
  }

  /// Stops playback. The call state keeps [PlaybackType.hls] until the call is
  /// disconnected.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _logger.i(() => '[dispose]');

    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _releaseSession();
  }

  void _createSession() {
    final player = _playerFactory.create(playlistUrl: _playlistUrl);
    final tracer = HlsStatsTracer();
    final reporter = _createStatsReporter?.call(
      HlsStatsSource(player: player, tracer: tracer),
    );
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
    if (_audioOutputId case final deviceId?
        when _playerFactory.choosesAudioOutput) {
      _run('audioOutput', player.setAudioOutput(deviceId));
    }
    if (_muted) _run('mute', player.setMuted(true));
  }

  /// Releases the current player. Completes once every player released so
  /// far is disposed, so a new one never plays beside an old one.
  Future<void> _releaseSession() {
    final session = _session;
    _session = null;
    if (session != null) _setBlocked(session, false);
    // Events the player reports while it stops are dropped: the session is
    // released.
    final release = session?.release(
      onDisposeError: (e, stk) =>
          _logger.w(() => '[release] disposing the player failed: $e\n$stk'),
    );
    final previous = _releasing;
    return _releasing = Future.wait([?previous, ?release]);
  }

  void _onPlayerEvent(_HlsPlayerSession session, HlsPlayerEvent event) {
    _logger.d(() => '[onPlayerEvent] $event');

    if (event case HlsPlayerStateChanged(:final state)) {
      session.state = state;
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
        unawaited(_catchUpIfBehind(session));
      case HlsPlayerStateChanged(state: HlsPlaybackState.ended):
        _updateLoadTimer(session);
        _setStatus(const HlsPlaybackActive(HlsPlaybackState.ended));
        // The stats session ends with the stream; the release waits for it.
        unawaited(session.reporter?.stop());
      case HlsPlayerStateChanged(:final state):
        _updateLoadTimer(session);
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

  /// Jumps back to the live edge when [session] plays more than
  /// [liveEdgeTolerance] further behind it than the closest it played.
  Future<void> _catchUpIfBehind(_HlsPlayerSession session) async {
    final HlsPlayerMetrics metrics;
    try {
      metrics = await session.player.metrics();
    } catch (e) {
      _logger.w(() => '[catchUp] reading the metrics failed: $e');
      return;
    }
    if (!identical(session, _session) ||
        _paused ||
        session.state != HlsPlaybackState.playing) {
      return;
    }
    final offsetMs = metrics.liveEdgeOffsetMs;
    if (offsetMs == null) return;
    final closestMs = session.closestLiveEdgeOffsetMs;
    if (closestMs == null || offsetMs < closestMs) {
      session.closestLiveEdgeOffsetMs = offsetMs;
      return;
    }
    if (offsetMs - closestMs <= liveEdgeTolerance.inMilliseconds) return;
    _logger.i(() => '[catchUp] ${offsetMs}ms behind the live edge, jumping');
    // The next play measures from where the jump lands: the offset it lands
    // at varies with the playlist's segment length.
    session.closestLiveEdgeOffsetMs = null;
    _run('catchUp', session.player.resume());
  }

  /// Runs the load timer of [session] while neither the app nor the player
  /// is paused, it does not wait for a gesture and it makes no progress:
  /// before its first frame, and while it waits for data after it.
  void _updateLoadTimer(_HlsPlayerSession session) {
    final stall = switch (session.stage) {
      _
          when _paused ||
              session.blocked ||
              session.state == HlsPlaybackState.paused =>
        null,
      _HlsLoadStage.created => null,
      _HlsLoadStage.loading => _HlsStall.load,
      _HlsLoadStage.loaded => session.isWaitingForData ? _HlsStall.data : null,
    };
    session.setLoadTimer(
      stall,
      stall == _HlsStall.load ? loadTimeout : stallTimeout,
      onTimeout: () => _onLoadTimeout(session, stall!),
    );
  }

  /// Fails playback that made no progress in time, naming the last error
  /// the player retried, if any.
  void _onLoadTimeout(_HlsPlayerSession session, _HlsStall stall) {
    final (code, message) = switch (stall) {
      _HlsStall.load => ('load_timeout', 'no frame was shown in $loadTimeout'),
      _HlsStall.data => ('stall_timeout', 'no data came for $stallTimeout'),
    };
    final lastError = session.tracer.errorCode;
    _logger.e(() => '[loadTimeout] $message, last error: $lastError');
    _fail(
      session,
      HlsPlaybackError(
        reason: HlsPlaybackErrorReason.network,
        code: code,
        message: lastError == null
            ? message
            : '$message; last error: $lastError',
      ),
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
    try {
      await session.player.resume();
    } catch (error, stackTrace) {
      // Other blocked sources resume from the same gesture.
      _logger.e(
        () => '[resumeBlocked] resuming the player failed: $error\n$stackTrace',
      );
      return;
    }
    // The call left, or the player was replaced, while it resumed.
    if (_disposed || !identical(session, _session)) return;
    // The player reports a new block when the browser still refuses.
    _setBlocked(session, false);
    _updateLoadTimer(session);
  }

  void _followAudioOutput(String? deviceId) {
    if (!_playerFactory.choosesAudioOutput || deviceId == _audioOutputId) {
      return;
    }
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
    // Released first, so a listener of the failed status no longer finds
    // the player.
    unawaited(_releaseSession());
    _setStatus(HlsPlaybackFailed(error));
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
    final state = _stateManager.callState;
    final staysInBackstage =
        state.settings.backstage.enabled &&
        state.ownCapabilities.contains(CallPermission.joinBackstage);
    _logger.i(
      () => '[onBackToBackstage] staysInBackstage: $staysInBackstage',
    );
    if (!staysInBackstage) _end();
  }

  /// Ends the playback when [metadata] shows that the call or its session
  /// ended since the join. A call without a session, when the join had one,
  /// counts as ended. A session that a new one already replaced does not: the
  /// viewer stays for the broadcast that goes on.
  void endIfEnded(CallMetadata metadata) {
    final callEndedAt = metadata.details.endedAt;
    final sessionEndedAt = metadata.session.endedAt;
    final sessionGone =
        _callSession.id.isNotEmpty && metadata.session.id.isEmpty;
    final ended =
        (callEndedAt != null && callEndedAt != _callEndedAt) ||
        (sessionEndedAt != null && sessionEndedAt != _callSession.endedAt) ||
        sessionGone;
    if (ended) _onSessionEnded();
  }

  void _onSessionEnded() {
    _logger.i(() => '[onSessionEnded]');
    _end();
  }

  void _end() {
    final state = _stateManager.callState;
    if (state.status is! CallStatusActive) return;
    _stateManager.state = state.copyWith(
      status: CallStatus.disconnected(DisconnectReason.ended()),
    );
  }

  /// Moves to a restarted broadcast's playlist once it runs: a starting
  /// broadcast's playlist is empty until its first segment.
  void _followEgress(CallEgress egress) {
    final url = egress.hlsPlaylistUrl;
    if (egress.hlsStatus != 'running' ||
        url == null ||
        url == _egressUrl ||
        url == _playlistUrl) {
      return;
    }
    // The URL may carry a signature, so it is not logged.
    if (!isHttpsUrl(url)) {
      _logger.w(() => '[followEgress] ignored a restart without an https URL');
      _egressUrl = url;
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

/// A failure the player threw or reported outside its events. URLs are
/// left out of the message: a playlist URL may carry a signature.
HlsPlaybackError _playerError(Object error) => HlsPlaybackError(
  reason: HlsPlaybackErrorReason.other,
  code: 'player_error',
  message: redactUrls(error),
);

/// [error] as text, with every URL replaced by `<url>`: a playlist URL may
/// carry a signature.
@internal
String redactUrls(Object error) => '$error'.replaceAll(_url, '<url>');

final _url = RegExp(r'\b[a-z][a-z0-9+.-]*://\S+', caseSensitive: false);

/// How far a player got towards showing the stream.
enum _HlsLoadStage {
  /// Reported nothing yet.
  created,

  /// Reported its first `loading`, and showed nothing yet.
  loading,

  /// Showed a frame or played.
  loaded,
}

/// What a running load timer waits for.
enum _HlsStall {
  /// The first frame.
  load,

  /// Data, after a frame showed.
  data,
}

/// One player and what is tied to it, from its creation until [release].
class _HlsPlayerSession {
  _HlsPlayerSession(this.player, {required this.tracer, this.reporter});

  final HlsPlayer player;
  final HlsStatsTracer tracer;
  final HlsStatsReporter? reporter;

  _HlsLoadStage stage = _HlsLoadStage.created;

  /// The state the player last reported.
  HlsPlaybackState? state;

  /// The closest to the live edge the player played, the reference for
  /// falling behind. A player can start far behind it, and seek closer.
  int? closestLiveEdgeOffsetMs;

  /// Whether the autoplay policy keeps the player from playing until a
  /// gesture.
  bool blocked = false;

  // Cancelled in release.
  // ignore: cancel_subscriptions
  StreamSubscription<HlsPlayerEvent>? _events;
  Timer? _loadTimer;
  _HlsStall? _loadTimerStall;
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

  /// Whether the player waits for data instead of playing.
  bool get isWaitingForData => switch (state) {
    HlsPlaybackState.loading ||
    HlsPlaybackState.buffering ||
    HlsPlaybackState.seeking => true,
    _ => false,
  };

  /// Runs [onTimeout] after [timeout] while the player waits for [stall], or
  /// stops the timer when [stall] is null. A running timer keeps going while
  /// [stall] stays the same.
  void setLoadTimer(
    _HlsStall? stall,
    Duration timeout, {
    required void Function() onTimeout,
  }) {
    if (stall == _loadTimerStall && (_loadTimer != null || stall == null)) {
      return;
    }
    _loadTimer?.cancel();
    _loadTimer = null;
    _loadTimerStall = null;
    if (stall == null || isReleased) return;
    _loadTimerStall = stall;
    _loadTimer = Timer(timeout, () {
      _loadTimer = null;
      _loadTimerStall = null;
      onTimeout();
    });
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
