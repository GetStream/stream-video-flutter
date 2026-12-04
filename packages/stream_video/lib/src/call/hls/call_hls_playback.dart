import 'dart:async';

import 'package:meta/meta.dart';

import '../../logger/impl/tagged_logger.dart';
import '../../models/models.dart';
import '../call_events.dart';
import '../state/call_state_notifier.dart';
import 'hls_player.dart';

/// Plays a call joined over HLS: owns its [HlsPlayer], maps what the player
/// reports onto the call state, and follows the call's end, its return to
/// backstage and broadcast restarts.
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
  final _logger = taggedLogger(tag: 'SV:CallHlsPlayback');

  String _playlistUrl;
  HlsPlayer? _player;
  // Cancelled in _releasePlayer.
  // ignore: cancel_subscriptions
  StreamSubscription<HlsPlayerEvent>? _playerEvents;
  Timer? _loadTimer;
  bool _muted = false;
  bool _paused = false;
  bool _disposed = false;

  final _subscriptions = <StreamSubscription<Object?>>[];

  /// The player of the current playlist, or null once disposed.
  HlsPlayer? get player => _player;

  /// Creates the player, publishes [PlaybackType.hls] and starts following
  /// the call.
  void start() {
    _logger.i(() => '[start]');
    _publishPlaybackType();
    _createPlayer();

    final initialState = _stateManager.callState;
    var wasBackstage = initialState.isBackstage;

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
          unawaited(_player?.setMuted(paused).catchError(_logError));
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

    _stateManager.state = _stateManager.callState
        .copyWith(playbackType: const PlaybackType.webRtc())
        .copyWithHlsPlayback(state: null, error: null);
  }

  void _publishPlaybackType() {
    _stateManager.state = _stateManager.callState.copyWith(
      playbackType: PlaybackType.hls(playlistUrl: _playlistUrl),
    );
  }

  void _createPlayer() {
    final player = _playerFactory.create(playlistUrl: _playlistUrl);
    _player = player;
    _playerEvents = player.events.listen(
      (event) => _onPlayerEvent(player, event),
    );
    if (_muted) unawaited(player.setMuted(true).catchError(_logError));
  }

  Future<void> _releasePlayer() async {
    _loadTimer?.cancel();
    _loadTimer = null;
    final player = _player;
    final playerEvents = _playerEvents;
    _player = null;
    _playerEvents = null;
    // Events the player reports while it stops are dropped: it is no longer
    // the current player.
    await player?.dispose().catchError(_logError);
    await playerEvents?.cancel();
  }

  void _onPlayerEvent(HlsPlayer player, HlsPlayerEvent event) {
    if (!identical(player, _player)) return;
    _logger.v(() => '[onPlayerEvent] $event');

    final state = _stateManager.callState;
    switch (event) {
      case HlsPlayerStateChanged(state: HlsPlaybackState.loading)
          when state.hlsPlaybackState == null:
        _startLoadTimer(player);
        _setPlayback(HlsPlaybackState.loading, state.hlsPlaybackError);
        if (_paused) unawaited(player.pause().catchError(_logError));
      case HlsPlayerStateChanged(state: HlsPlaybackState.playing):
        _loadTimer?.cancel();
        _setPlayback(HlsPlaybackState.playing, null);
      case HlsPlayerStateChanged(:final state):
        _setPlayback(state, _stateManager.callState.hlsPlaybackError);
      case HlsPlayerFirstFrame():
        _loadTimer?.cancel();
      case HlsPlayerFailed(:final error):
        _loadTimer?.cancel();
        _logger.e(() => '[onPlayerEvent] playback failed: $error');
        _setPlayback(state.hlsPlaybackState, error);
    }
  }

  void _setPlayback(HlsPlaybackState? state, HlsPlaybackError? error) {
    _stateManager.state = _stateManager.callState.copyWithHlsPlayback(
      state: state,
      error: error,
    );
  }

  void _startLoadTimer(HlsPlayer player) {
    _loadTimer?.cancel();
    _loadTimer = Timer(loadTimeout, () {
      if (!identical(player, _player)) return;
      _logger.e(() => '[loadTimeout] no first frame after $loadTimeout');
      _setPlayback(
        _stateManager.callState.hlsPlaybackState,
        const HlsPlaybackError(
          reason: HlsPlaybackErrorReason.network,
          code: 'load_timeout',
          message: 'no frame was shown in time',
        ),
      );
      unawaited(_releasePlayer());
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
    if (_disposed ||
        egress.hlsStatus != 'running' ||
        url == null ||
        url == _playlistUrl ||
        !isHttpsUrl(url)) {
      return;
    }

    _logger.i(() => '[followEgress] the broadcast restarted');
    _playlistUrl = url;
    final hadRenderer = _stateManager.callState.hlsPlaybackState != null;
    unawaited(
      _releasePlayer().then((_) {
        if (_disposed) return;
        _setPlayback(null, null);
        _publishPlaybackType();
        _createPlayer();
        // A renderer shows the new player once the playback type changes; a
        // player that already played starts at once so the audio goes on.
        if (hadRenderer) unawaited(_player?.start().catchError(_logError));
      }),
    );
  }

  void _logError(Object error, StackTrace stackTrace) {
    _logger.w(() => '[hls] player call failed: $error\n$stackTrace');
  }
}

/// Whether [url] is an absolute https URL.
@internal
bool isHttpsUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}
