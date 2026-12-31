part of '../call.dart';

/// Joins, reconnects and leaves a [Call], and owns its SFU session.
@internal
class CallConnectionCoordinator {
  CallConnectionCoordinator(this._call);

  /// How long the network has to stay up before a rejoin or migrate starts.
  @visibleForTesting
  static Duration rejoinStabilityWindow = const Duration(seconds: 3);

  final Call _call;

  late final _cancelables = Cancelables();
  final _executor = ConnectionExecutor();
  CallCredentials? _credentials;
  CallSession? _session;

  /// Sessions a newer session has replaced and that are not released yet.
  final _supersededSessions = <CallSession>{};

  /// The replaced sessions, which keep sending until they are released.
  Iterable<CallSession> get supersededSessions => _supersededSessions;
  StreamPeerConnectionFactory? _pcFactory;

  StatsOptions? _sfuStatsOptions;
  SfuStatsReporter? _sfuStatsReporter;
  String? _unifiedSessionId;

  CallHlsPlayback? _hls;

  /// The HLS playback of a call the coordinator sent to HLS at join.
  CallHlsPlayback? get hlsPlayback => _hls;

  /// Whether the call's audio is suspended, such as while another call is
  /// active. Kept apart from the call state, which only records a suspension
  /// once WebRTC is set up, so an HLS player created later starts muted.
  bool _audioSuspended = false;

  void setAudioSuspended(bool suspended) {
    _audioSuspended = suspended;
    _hls?.setAudioSuspended(suspended);
  }

  /// How long a lost SFU socket waits for its stats to go out before the
  /// reconnect starts. The stats keep going out after that.
  @visibleForTesting
  static Duration statsBeforeReconnectTimeout = const Duration(seconds: 2);

  /// How long `end()` waits for the server before leaving anyway. The client
  /// sets no timeout of its own, so a stalled connection would otherwise keep
  /// the call up until the socket gives up.
  @visibleForTesting
  static Duration endRequestTimeout = const Duration(seconds: 10);

  Duration _fastReconnectDeadline = Duration.zero;

  // Separate limits. The rejoin windows count across reconnects. The short
  // window counts rejoins and migrations. The long window counts only
  // rejoins. The attempt cap counts every attempt within one reconnect,
  // whatever its strategy.

  /// The rejoins and migrations allowed within [_rejoinWindow].
  static const _maxRejoinsPerWindow = 10;

  /// The rolling window [_maxRejoinsPerWindow] applies to.
  static const _rejoinWindow = Duration(seconds: 120);

  /// How long the leave waits for the HLS player to be released.
  static const _hlsDisposeTimeout = Duration(seconds: 5);

  /// The rejoins allowed within [_longRejoinWindow].
  static const _maxRejoinsPerLongWindow = 20;

  /// The rolling window [_maxRejoinsPerLongWindow] applies to. It catches
  /// rejoins that each succeed but come too far apart for [_rejoinWindow].
  static const _longRejoinWindow = Duration(minutes: 30);

  /// The attempts one reconnect makes, any strategy, before it fails.
  static const _maxReconnectAttempts = 10;

  /// Reconnects whose session never connected ICE, since ICE of any peer
  /// connection last connected. Once it reaches
  /// [CallPreferences.maxIceFailuresWithoutConnect], the call leaves with
  /// [DisconnectReasonUnsupportedNetwork] instead of reconnecting.
  var _iceFailuresWithoutConnect = 0;

  /// Rejoins and migrations, across reconnects. Fast reconnects are not
  /// counted.
  final _rejoinRateLimiter = RejoinRateLimiter(
    maxAttempts: _maxRejoinsPerWindow,
    window: _rejoinWindow,
  );

  /// Rejoins, across reconnects. Migrations and fast reconnects are not
  /// counted.
  final _longRejoinRateLimiter = RejoinRateLimiter(
    maxAttempts: _maxRejoinsPerLongWindow,
    window: _longRejoinWindow,
  );

  /// Where the connection is. [_publishStatus] writes the connection status
  /// it projects to; a disconnect written into the state elsewhere moves it to
  /// [ConnectionDisconnected] through [_onStateChanged].
  final _phase = MutableStateEmitter<ConnectionPhase>(
    const ConnectionIdle(),
    sync: true,
  );

  bool get _isLeftOrLeaving => _phase.value.isLeftOrLeaving;

  // Whether a leave has started, also before it reaches the disconnect: it
  // has unregistered the call's telemetry already, so a join must not
  // register it again.
  bool get _leaveStarted => _leaveSettled != null || _isLeftOrLeaving;

  // The end this side is asking the server for, so a second end() joins it
  // rather than asking again.
  Future<Result<None>>? _endInFlight;

  // Completes, without an error, when the first leave of this call has
  // finished, so a later leave waits for it rather than leaving again.
  Future<void>? _leaveSettled;
  // Whether that first leave has finished, also when it failed.
  var _leaveFinished = false;

  /// Runs [body] with a future that completes once the call is leaving.
  Future<T> _whileJoined<T>(Future<T> Function(Future<void> left) body) async {
    final left = Completer<void>();
    final subscription = _phase.where((phase) => phase.isLeftOrLeaving).listen((
      _,
    ) {
      if (!left.isCompleted) left.complete();
    });

    try {
      return await body(left.future);
    } finally {
      await subscription.cancel();
    }
  }

  /// Waits for [future], or returns null as soon as the call is leaving.
  Future<T?> _untilLeft<T>(Future<T> future) {
    return _whileJoined(
      (left) => Future.any<T?>([future, left.then((_) => null)]),
    );
  }

  /// Waits [duration], or less if the call starts leaving first.
  Future<void> _delayUnlessLeft(Duration duration) {
    return _untilLeft(Future<void>.delayed(duration));
  }

  /// Runs [task] once the join and reconnect work before it has finished.
  /// A reconnect asked for meanwhile, and not taken by [task], starts once
  /// it is done, if the call is still connected.
  ///
  /// Every task goes through here: whichever finishes last is the one that
  /// starts the held reconnect.
  Future<T> _serially<T>(Future<T> Function() task) async {
    try {
      return await _executor.run(task);
    } finally {
      try {
        _startHeldReconnect();
      } catch (error, stackTrace) {
        _call._logger.e(
          () =>
              '[reconnect] starting a held reconnect failed: $error, '
              'stackTrace: $stackTrace',
        );
      }
    }
  }

  /// Starts the strongest reconnect that was asked for while a join or
  /// reconnect ran, once that work has finished. Called from [_serially]
  /// after every task.
  ///
  /// A request is held whatever raised it: a socket or peer connection of the
  /// current session, a network drop, or the SFU. The work can still end
  /// connected after it arrived, so the reconnect starts only while the call
  /// is Connected. In any other phase the call is leaving, has left, or its
  /// join or reconnect failed and it leaves next. [_takeHeldReconnect] has
  /// already dropped requests whose session was replaced or whose cause has
  /// cleared.
  void _startHeldReconnect() {
    final held = _takeHeldReconnect();
    if (held == null) return;

    final phase = _phase.value;
    if (phase is! ConnectionConnected) {
      _call._logger.w(() => '[reconnect] dropped held $held (phase: $phase)');
      return;
    }

    _call._logger.d(() => '[reconnect] starting held $held');
    unawaited(
      _reconnect(
        held.strategy,
        reconnectReason: held.reason,
        trigger: held.trigger,
      ).catchError((Object error, StackTrace stackTrace) {
        _call._logger.e(
          () =>
              '[reconnect] held reconnect failed: $error, '
              'stackTrace: $stackTrace',
        );
      }),
    );
  }

  /// The strongest held reconnect that still applies. A request is dropped
  /// when the session it was asked for has been replaced, or when its
  /// trigger shows the cause has cleared.
  ReconnectRequest? _takeHeldReconnect() {
    final applicable = <ReconnectRequest>[];
    for (final held in _executor.takeHeld()) {
      if (!identical(held.session, _session)) {
        _call._logger.d(
          () => '[reconnect] dropped held $held (session replaced)',
        );
      } else if (!held.trigger.isStillNeeded) {
        _call._logger.d(() => '[reconnect] dropped held $held (cleared)');
      } else {
        applicable.add(held);
      }
    }
    return ReconnectRequest.strongest(applicable);
  }

  /// The strategy of the running reconnect, or
  /// [SfuReconnectionStrategy.unspecified] outside one.
  SfuReconnectionStrategy get _reconnectStrategy => switch (_phase.value) {
    ConnectionReconnecting(:final strategy) => strategy,
    _ => SfuReconnectionStrategy.unspecified,
  };

  /// Rejoin and migrate attempts of the running reconnect.
  int get _reconnectAttempts => switch (_phase.value) {
    ConnectionReconnecting(:final rejoinAttempts) => rejoinAttempts,
    _ => 0,
  };

  /// The attempt [CallStatusReconnecting.attempt] reports.
  int get _reconnectStatusAttempt => switch (_phase.value) {
    ConnectionReconnecting(:final attempt) => attempt,
    _ => 0,
  };

  /// Moves to [next], unless the call is leaving or has left: from
  /// [ConnectionLeaving] only [ConnectionDisconnected] follows, and nothing
  /// follows that.
  void _setPhase(ConnectionPhase next) {
    final current = _phase.value;
    final allowed = switch (current) {
      ConnectionLeaving() => next is ConnectionDisconnected,
      ConnectionDisconnected() => false,
      _ => true,
    };

    if (!allowed) {
      _call._logger.v(() => '[phase] rejected $next (phase: $current)');
      return;
    }

    _call._logger.v(() => '[phase] $current -> $next');
    _phase.value = next;
  }

  /// Updates the running reconnect, if there is one.
  void _updateReconnect(
    ConnectionReconnecting Function(ConnectionReconnecting phase) update,
  ) {
    final phase = _phase.value;
    if (phase is ConnectionReconnecting) _setPhase(update(phase));
  }

  /// Moves the running reconnect, if there is one, to [step] and reports it.
  void _setReconnectStep(CallReconnectPhase step) {
    if (_phase.value is! ConnectionReconnecting) return;
    _updateReconnect((phase) => phase.copyWith(step: step));
    _publishStatus();
  }

  /// Writes the call status the current phase projects to.
  void _publishStatus() {
    final stateManager = _call._stateManager;
    switch (_phase.value) {
      case ConnectionJoining():
        stateManager.lifecycleCallConnecting(
          attempt: 0,
          strategy: SfuReconnectionStrategy.unspecified,
        );
      case ConnectionConnected():
        stateManager.lifecycleCallConnected();
      case ConnectionReconnecting(:final strategy, :final attempt, :final step):
        stateManager.lifecycleCallConnecting(
          attempt: attempt,
          strategy: strategy,
          phase: step,
        );
      case ConnectionReconnectFailed():
        stateManager.lifecycleCallReconnectingFailed();
      case ConnectionDisconnected(:final reason):
        stateManager.lifecycleCallDisconnected(reason: reason);
      case ConnectionIdle():
      case ConnectionLeaving():
        break;
    }
  }

  final Set<SfuClientCapability> _sfuClientCapabilities = {
    SfuClientCapability.subscriberVideoPause, // on by default
  };

  void _observeState() {
    _call._subscriptions.add(
      _idState,
      _call._stateManager.callStateStream.listen(
        (state) async => _onStateChanged(state),
      ),
    );
  }

  void _observeReconnectEvents() {
    _call._subscriptions.add(
      _idReconnect,
      _call.networkMonitor.onStatusChange.listen(
        (status) {
          if (status == InternetStatus.disconnected) {
            _call._logger.d(
              () => '[observeReconnectEvents] network disconnected',
            );
            _reconnect(
              SfuReconnectionStrategy.fast,
              reconnectReason: 'network disconnected',
              trigger: const NetworkLost(),
            );
          }
        },
      ),
    );
  }

  Future<void> _onStateChanged(CallState state) async {
    final status = state.status;

    if (status is CallStatusReconnectionFailed) {
      await leave(reason: DisconnectReason.reconnectionFailed());
    }

    // A disconnect this coordinator did not start: the call ended remotely,
    // was deleted, or the user was blocked. It leaves like a local leave. A
    // leave already running settles the phase itself.
    if (status is CallStatusDisconnected && !_isLeftOrLeaving) {
      try {
        await _leave(reason: status.reason, remote: true);
      } catch (error, stackTrace) {
        _call._logger.e(
          () => '[leave] remote leave failed: $error, stackTrace: $stackTrace',
        );
      }
    }
  }

  Future<Result<None>> join({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    int maxJoinRetries = 3,
    bool? hintHighScaleLivestreamPublisher,
    bool enableHlsPlayback = false,
  }) {
    final phase = _phase.value;
    if (phase is ConnectionJoining) {
      _call._logger.d(() => '[join] awaiting the join already in progress');
      return phase.request;
    }

    if (enableHlsPlayback) _warnIfHlsUnavailable();
    final request = _joinOnce(
      connectOptions: connectOptions,
      membersLimit: membersLimit,
      maxJoinRetries: maxJoinRetries,
      hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
      enableHlsPlayback: enableHlsPlayback,
    );

    // Only a first join counts as joining. From any other phase _joinOnce
    // settles on its own: connected, left, or a reconnect in progress.
    if (phase is! ConnectionIdle) return request;

    final joining = ConnectionJoining(request);
    _setPhase(joining);
    return request.whenComplete(() {
      if (identical(_phase.value, joining)) _setPhase(const ConnectionIdle());
    });
  }

  /// Logs that a join asking for HLS will stay on WebRTC: there is no
  /// supported HLS player.
  void _warnIfHlsUnavailable() {
    final factory = _call._host.options.hlsPlayerFactory;
    if (factory == null) {
      _call._logger.w(
        () => '[join] enableHlsPlayback is ignored: no hlsPlayerFactory',
      );
    } else if (!factory.isSupported) {
      _call._logger.w(
        () =>
            '[join] enableHlsPlayback is ignored: the hlsPlayerFactory does '
            'not support this platform',
      );
    }
  }

  /// The answer to a join on a call that is left or leaving.
  Result<None> _rejectJoinOfLeftCall() {
    _call._logger.d(() => '[join] rejected (call was left)');
    return const Result.failure(CallLeftException());
  }

  Future<Result<None>> _joinOnce({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    int maxJoinRetries = 3,
    bool? hintHighScaleLivestreamPublisher,
    bool enableHlsPlayback = false,
  }) async {
    // Before init, so a left call does not observe anything again.
    if (_leaveStarted) return _rejectJoinOfLeftCall();

    await _call._init();

    if (_leaveStarted) return _rejectJoinOfLeftCall();

    if (_call.state.value.status is CallStatusConnected) {
      // Expected when a widget that joins on mount mounts again.
      _call._logger.d(() => '[join] rejected (connected)');
      return const Result.success(none);
    }

    // A reconnecting call is already the active call, so this comes before
    // the check for one.
    if (_phase.value is ConnectionReconnecting) {
      _call._logger.v(() => '[join] await the running reconnect');

      final ConnectionPhase settled;
      try {
        // Queued behind the reconnect, so it reads the phase the reconnect
        // ended on. Through _serially, so a reconnect held meanwhile starts
        // after that read.
        settled = await _serially(
          () async => _phase.value,
        ).timeout(_call._stateManager.callState.preferences.connectTimeout);
      } on TimeoutException {
        _call._logger.e(() => '[join] timed out waiting for ongoing connect');
        return failureWithError('timed out waiting for ongoing connect');
      }

      if (settled is ConnectionConnected) {
        _call._logger.v(() => '[join] ongoing connect succeeded');
        return const Result.success(none);
      }

      final status = _call.state.value.status;
      _call._logger.e(() => '[join] ongoing connect failed: $status');
      return failureWithError('ongoing connect failed: $status');
    }

    // Before the call is marked active, which can leave the call the user is
    // in. An incoming ring does not replace anything until it is accepted.
    final unanswered = await _awaitIncomingAccepted();
    if (unanswered != null) return _settleJoin(unanswered);

    if (_call._host.state.activeCalls.value.any(
      (call) => call.callCid == _call.callCid,
    )) {
      _call._logger.w(
        () => '[join] rejected (a call with the same cid is in progress)',
      );

      return failureWithError('a call with the same cid is in progress');
    }

    // Before the call is marked active, because a call that cannot get its key
    // is not going to be joined and should not look like it is being.
    final e2eeResult = await _call._e2ee.resolve();
    if (e2eeResult is Failure) {
      _call._logger.e(
        () => '[join] rejected: ${e2eeResult.videoError.message}',
      );
      return e2eeResult;
    }

    if (_leaveStarted) return _rejectJoinOfLeftCall();

    await _call._host.state.setActiveCall(_call);

    // Marking the call active can wait on another call leaving. A leave of
    // this call in that time has already unregistered its telemetry, so undo
    // the marking rather than register a call nothing would unregister.
    if (_leaveStarted) {
      await _call._host.state.removeActiveCall(_call);
      return _rejectJoinOfLeftCall();
    }

    _call._host.clientEventReporter
      ..registerCall(_call.callCid)
      ..reportEvent(_call.callCid, ClientEventStage.joinInitiated);

    _call._media.onJoinStarted();

    final outcome =
        await _serially(
              () => _join(
                connectOptions: connectOptions,
                membersLimit: membersLimit,
                maxJoinRetries: maxJoinRetries,
                hintHighScaleLivestreamPublisher:
                    hintHighScaleLivestreamPublisher,
                enableHlsPlayback: enableHlsPlayback,
              ),
            )
            .asCancelable()
            .storeIn(_idConnect, _cancelables)
            .valueOrDefault(const JoinCancelled());

    return _settleJoin(outcome);
  }

  // Waits for the user to accept the call when it is an incoming ring that
  // is not accepted yet.
  //
  // Accepting is what replaces the call the user is in or cancels their own
  // outgoing ring (see `RingingFlowCoordinatorImpl.prepareToAccept`), so the
  // ring is not marked active before then. Returns `null` once accepted, or
  // at once when the call is not such a ring, and otherwise the outcome the
  // join ends with.
  Future<JoinOutcome?> _awaitIncomingAccepted() async {
    final status = _call.state.value.status;
    if (status is! CallStatusIncoming || status.acceptedByMe) return null;

    _call._logger.d(
      () => '[join] waiting for the incoming ring to be accepted',
    );
    // Cancelable like the join after it, so a leave ends the wait at once.
    final result = await _awaitAnswer()
        .asCancelable()
        .storeIn(_idConnect, _cancelables)
        .valueOrCancellation();
    // The leave that ended the wait tells the native call UI its ring is
    // over.
    if (result == null || _isLeftOrLeaving) return const JoinCancelled();

    if (result is Failure) {
      return JoinRingUnanswered(result.videoError, result.stackTrace);
    }

    return null;
  }

  // The join's leave decision on [outcome]; the reconnect loop makes its own.
  Future<Result<None>> _settleJoin(JoinOutcome outcome) async {
    switch (outcome) {
      case JoinSucceeded():
        _call._logger.v(() => '[join] finished');
        return const Result.success(none);
      case JoinCancelled():
        _call._logger.d(() => '[join] cancelled (call was left)');
        // The cause says why: a local leave, or a remote end or rejection.
        final status = _call.state.value.status;
        return failureWithError(
          'connect cancelled',
          cause: status is CallStatusDisconnected ? status.reason : null,
        );
      case JoinRingUnanswered(:final error, :final stackTrace):
        _call._logger.e(() => '[join] ring not answered: $error');
        await _call.reject(reason: CallRejectReason.timeout());
        return Result.failure(error, stackTrace);
      case JoinFailed(:final error, :final stackTrace):
        _call._logger.e(() => '[join] failed: $error');
        await leave(reason: DisconnectReason.failure(error));
        return Result.failure(error, stackTrace);
    }
  }

  /// Runs up to [maxJoinRetries] join attempts. Never leaves the call; the
  /// caller decides from the outcome.
  ///
  /// [migratingFrom] is the session a migration moves off, which keeps that
  /// role across attempts even after a failed attempt has replaced `_session`.
  Future<JoinOutcome> _join({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    int maxJoinRetries = 3,
    String? reconnectReason,
    bool? hintHighScaleLivestreamPublisher,
    CallSession? migratingFrom,
    bool enableHlsPlayback = false,
  }) async {
    final sfuJoinFailures = <String, int>{};
    String? sfuToForceExclude;
    final sfusToExclude = <String>[];

    // What the last attempt failed with, so an exhausted budget reports the
    // verdict rather than only the fact that it ran out.
    StreamVideoException? lastError;
    StackTrace? lastStackTrace;

    for (var attempt = 0; attempt < max(maxJoinRetries, 1); attempt++) {
      final outcome = await _doJoinCatching(
        connectOptions: connectOptions,
        membersLimit: membersLimit,
        sfuToForceExclude: sfuToForceExclude,
        sfusToExclude: List.unmodifiable(sfusToExclude),
        reconnectReason: reconnectReason,
        hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
        joinAttempt: attempt,
        migratingFrom: migratingFrom,
        enableHlsPlayback: enableHlsPlayback,
      );

      if (outcome is! JoinRetry) {
        _call._logger.v(
          () =>
              '[join] attempt $attempt, cid: ${_call.callCid}, '
              'outcome: ${outcome.runtimeType}',
        );
        return outcome;
      } else {
        final error = outcome.error;
        _call._logger.e(
          () =>
              '[join] attempt $attempt, cid: ${_call.callCid}, failed: $error',
        );

        lastError = error;
        lastStackTrace = outcome.stackTrace;

        if (_isUnrecoverableCoordinatorError(error)) {
          _call._logger.e(
            () => '[join] unrecoverable coordinator error, not retrying',
          );
          return JoinGiveUp(error, outcome.stackTrace);
        }

        final joinCause = error.rawCause;
        if (joinCause is SessionConnectionFailure) {
          final connectionFailure = joinCause;

          if (_isUnrecoverableSfuError(connectionFailure)) {
            _call._logger.e(
              () => '[join] unrecoverable SFU error, not retrying',
            );
            return JoinGiveUp(error, outcome.stackTrace);
          }

          final switchSfu = _isJoinErrorCode(connectionFailure);
          final sfuName = _credentials?.sfuServer.name ?? '';

          sfuJoinFailures.update(
            sfuName,
            (value) => value + 1,
            ifAbsent: () => 1,
          );

          if (switchSfu || sfuJoinFailures[sfuName]! >= 2) {
            final sfuMigrateReason = switchSfu
                ? 'join error code'
                : 'too many failures';

            _call._logger.e(
              () => '[join] $sfuMigrateReason for SFU: $sfuName, migrating...',
            );

            _session?.trace(TraceTag.callJoinMigrate, {
              'migrateFrom': sfuName,
              'reason': sfuMigrateReason,
            });

            sfuToForceExclude = sfuName;
            sfusToExclude
              ..clear()
              ..addAll(sfuJoinFailures.keys);
          }
        }
      }

      await _delayUnlessLeft(_call._retryPolicy.backoff(attempt));
      if (_isLeftOrLeaving) return const JoinCancelled();
    }

    final failure =
        lastError ??
        StreamVideoException(
          message: 'failed to join after $maxJoinRetries attempts',
        );

    return JoinRetry(failure, lastStackTrace);
  }

  /// Runs [_doJoin], turning a thrown error into [JoinRetry]. [_join] then
  /// decides whether the error is worth retrying.
  Future<JoinOutcome> _doJoinCatching({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    String? sfuToForceExclude,
    List<String> sfusToExclude = const [],
    String? reconnectReason,
    bool? hintHighScaleLivestreamPublisher,
    int joinAttempt = 0,
    CallSession? migratingFrom,
    bool enableHlsPlayback = false,
  }) async {
    try {
      return await _doJoin(
        connectOptions: connectOptions,
        membersLimit: membersLimit,
        sfuToForceExclude: sfuToForceExclude,
        sfusToExclude: sfusToExclude,
        reconnectReason: reconnectReason,
        hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
        joinAttempt: joinAttempt,
        migratingFrom: migratingFrom,
        enableHlsPlayback: enableHlsPlayback,
      );
    } catch (error, stackTrace) {
      return JoinRetry(
        StreamVideoExceptionWithCause(
          message: error.toString(),
          cause: error,
          stackTrace: stackTrace,
        ),
        stackTrace,
      );
    }
  }

  SfuError? _extractSfuError(SessionConnectionFailure failure) {
    return failure.error.sfuError;
  }

  bool _isJoinErrorCode(SessionConnectionFailure failure) {
    return _extractSfuError(failure)?.code.isJoinErrorCode ?? false;
  }

  bool _isUnrecoverableSfuError(SessionConnectionFailure failure) {
    return _extractSfuError(failure)?.reconnectStrategy ==
        SfuReconnectionStrategy.disconnect;
  }

  /// Whether the coordinator API refused the join in a way that will not
  /// change, or granted a playback this join cannot use.
  bool _isUnrecoverableCoordinatorError(StreamVideoException? error) {
    if (error == null) return false;
    if (error is UnsupportedPlaybackException) return true;

    // The server can declare that retrying will not help, which settles it.
    if (error.isUnrecoverable) return true;

    // No status means the join never reached a server verdict, so the refusal
    // is not the coordinator API's — a reconnect can still get through.
    final status = error.apiStatusCode;
    if (status == null) return false;
    if (status < 400 || status >= 500) return false;

    return status != 401 && status != 408 && status != 429;
  }

  /// Retry count attached to client-event stage completions.
  int _clientEventRetryCount(int joinAttempt) {
    return _reconnectStrategy == SfuReconnectionStrategy.unspecified
        ? joinAttempt
        : _reconnectAttempts;
  }

  Future<JoinOutcome> _doJoin({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    String? sfuToForceExclude,
    List<String> sfusToExclude = const [],
    String? reconnectReason,
    bool? hintHighScaleLivestreamPublisher,
    int joinAttempt = 0,
    CallSession? migratingFrom,
    bool enableHlsPlayback = false,
  }) async {
    _call._logger.d(() => '[join] options: ${_call.connectOptions}');
    final connectionTimeStopwatch = Stopwatch()..start();

    final validation = await _call._stateManager.validateUserId(
      _call._host.currentUser.id,
    );

    if (validation is Failure) {
      _call._logger.w(() => '[join] rejected (validation): $validation');
      return JoinRetry(validation.videoError, validation.stackTrace);
    }

    _call._logger.v(() => '[join] validated');

    final performingMigration =
        _reconnectStrategy == SfuReconnectionStrategy.migrate;
    final performingRejoin =
        _reconnectStrategy == SfuReconnectionStrategy.rejoin;
    final performingFastReconnect =
        _reconnectStrategy == SfuReconnectionStrategy.fast;

    final ringing =
        _call.state.value.status is CallStatusOutgoing ||
        _call.state.value.status is CallStatusIncoming;
    final result = await _awaitAnswer();
    if (result == null || _isLeftOrLeaving) {
      _call._logger.d(() => '[join] rejected (call was left)');
      return const JoinCancelled();
    }

    if (result is Failure) {
      _call._logger.e(() => '[join] waiting failed: $result');
      return ringing
          ? JoinRingUnanswered(result.videoError, result.stackTrace)
          : JoinGiveUp(result.videoError, result.stackTrace);
    }

    // Within a reconnect this restates the joining status the loop set just
    // before dispatching the attempt, and so changes nothing.
    _publishStatus();

    final clientEventRetryCount = _clientEventRetryCount(joinAttempt);

    final joinedResult = await _joinIfNeeded(
      connectOptions: connectOptions,
      membersLimit: membersLimit,
      forceMigratingFrom: sfuToForceExclude,
      migratingFromList: sfusToExclude,
      hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
      clientEventRetryCount: clientEventRetryCount,
      enableHlsPlayback: enableHlsPlayback,
    );

    if (_isLeftOrLeaving) {
      _call._logger.w(() => '[join] rejected (call was left during joining)');
      return const JoinCancelled();
    }

    final notOnSfu = _takeCoordinatorJoin(joinedResult);
    if (notOnSfu != null) return notOnSfu;

    final previousSession = _session;
    final sessionLeft = performingMigration
        ? migratingFrom ?? previousSession
        : previousSession;

    final reconnectDetails =
        _reconnectStrategy == SfuReconnectionStrategy.unspecified
        ? null
        : await sessionLeft?.getReconnectDetails(
            _reconnectStrategy,
            reconnectAttempts: _reconnectAttempts,
            reason: reconnectReason,
          );

    // A fast reconnect resumes the previous SFU session, so it needs both that
    // session and the details describing what to resume. A strategy set by a
    // network blip before this call ever joined has neither.
    final resumableSession = previousSession;
    final canFastReconnect =
        performingFastReconnect &&
        resumableSession != null &&
        reconnectDetails != null;

    if (performingFastReconnect && !canFastReconnect) {
      _call._logger.w(
        () =>
            '[join] fast reconnect asked for with nothing to resume '
            'creating a new sfu session instead',
      );
    }

    if (_isLeftOrLeaving) {
      _call._logger.w(
        () => '[join] rejected (call was left during reconnect details)',
      );
      return const JoinCancelled();
    }

    Future<Result<None>>? migrationComplete;
    if (!canFastReconnect) {
      _call._logger.v(
        () =>
            '[join] creating new sfu session (rejoin: $performingRejoin, migration: $performingMigration)',
      );

      // Read by the session's own callbacks, so a reconnect it asks for names
      // it rather than whichever session is current by then.
      late final CallSession session;
      session = await _call._sessionFactory.makeCallSession(
        // a new session_id is necessary for the REJOIN strategy.
        // we use the previous session_id if available
        // The first session takes the unified session id the coordinator
        // join already sent.
        sessionId: performingRejoin
            ? null
            : previousSession?.sessionId ?? _unifiedSessionId,
        sessionSeq: _reconnectAttempts,
        credentials: _credentials!,
        stateManager: _call._stateManager,
        dynascaleManager: _call.dynascaleManager,
        networkMonitor: _call.networkMonitor,
        host: _call._host,
        statsOptions: _sfuStatsOptions!,
        pcFactory: _call._ensurePcFactory(),
        e2eeManager: _call._e2ee.manager,
        leftoverTraceRecords:
            previousSession
                ?.getTrace()
                .expand((slice) => slice.snapshot)
                .toList() ??
            const [],
        onSuspendedAudioTrackRecorded: (trackId) {
          _call._suspendedTrackStates[trackId] =
              SuspendedTrackState.neverStarted;
        },
        onReconnectionNeeded: (pc, strategy, reason) =>
            _onReconnectionNeeded(pc, strategy, reason, session: session),
        onIceConnected: _onIceConnected,
        clientPublishOptions:
            _call._stateManager.callState.preferences.clientPublishOptions,
      );
      session
        ..onLocalCapture = _call._media.filters.apply
        ..onLocalCaptureReleased = _call._media.filters.release;
      // The teardown has already released the sessions it knows about.
      if (_isLeftOrLeaving) {
        _call._logger.w(
          () => '[join] rejected (call was left during session creation)',
        );
        await session.dispose().catchError((Object e, StackTrace stackTrace) {
          _call._logger.w(
            () =>
                '[join] disposing $session failed: $e, stackTrace: $stackTrace',
          );
        });
        return const JoinCancelled();
      }

      _replaceSession(session);

      // The SFU being left confirms the migration, on its own socket.
      if (performingMigration) {
        migrationComplete = sessionLeft?.waitForMigrationComplete();
      }

      _call.dynascaleManager.init(
        sfuClient: _session!.sfuClient,
        sessionId: _session!.sessionId,
      );

      _call._logger.d(() => '[join] starting sfu session');

      final sessionResult = await _startSession(
        _session!,
        reconnectDetails: reconnectDetails,
        clientEventRetryCount: clientEventRetryCount,
        // After a failed attempt the tracks are on the session the reconnect
        // started from, or on a failed attempt's session if it got as far as
        // taking them. Asking all of them is safe: a session hands its tracks
        // over only once.
        handOverFrom: {..._supersededSessions},
      );

      if (_isLeftOrLeaving) {
        _call._logger.w(
          () => '[join] rejected (call was left during session start)',
        );
        return const JoinCancelled();
      }

      if (sessionResult is! Success<None>) {
        _call._logger.e(
          () => '[join] sfu session start failed: $sessionResult',
        );

        final error = (sessionResult as Failure).videoError;
        return JoinRetry(
          StreamVideoExceptionWithCause(
            message: error.message,
            cause: SessionConnectionFailure(error: error),
          ),
        );
      }
    } else {
      _call._logger.v(
        () =>
            '[join] reusing previous sfu session (rejoin: $performingRejoin, migration: $performingMigration)',
      );

      _call._logger.d(() => '[join] fast reconnecting');
      final result = await resumableSession.fastReconnect(
        reconnectDetails: reconnectDetails,
        capabilities: _sfuClientCapabilities,
        unifiedSessionId: _unifiedSessionId,
      );

      if (result.isFailure) {
        _call._logger.e(() => '[join] fast reconnecting failed: $result');

        // The SFU dropped the session and seated this join as a new, empty
        // participant. Another fast attempt would resume that one and succeed
        // over a subscriber that never receives media, so the next attempt has
        // to be a rejoin. Raised as a hint rather than by switching strategy
        // here, so the escalation stays with the reconnect loop.
        if (result.getErrorOrNull() is SfuSessionNotResumedException) {
          _call._logger.w(
            () => '[join] sfu session not resumable, rejoin pending',
          );
          _executor.hold(
            ReconnectRequest(
              SfuReconnectionStrategy.rejoin,
              trigger: const SfuRequested(),
              reason: 'sfu session not resumed',
              session: _session,
            ),
          );
        }

        return const JoinRetry(
          StreamVideoException(message: 'fast reconnecting failed'),
        );
      }

      _call._logger.v(() => '[join] fast reconnecting success');
      _fastReconnectDeadline =
          result.getDataOrNull()?.fastReconnectDeadline ??
          _fastReconnectDeadline;
    }

    _session?.startPublisherConnectionCheck();

    // make sure we only track connection timing if we are not calling this method as part of a migration flow
    connectionTimeStopwatch.stop();
    if (!performingMigration) {
      unawaited(
        _sfuStatsReporter?.sendSfuStats(
          reconnectionStrategy: _reconnectStrategy,
          connectionTimeMs: connectionTimeStopwatch.elapsedMilliseconds,
        ),
      );
    }

    // For migration we have to wait for confirmation before we can complete the flow
    if (!performingMigration) {
      await _releaseSupersededSessions(
        leaveReason: performingRejoin
            ? 'Closing previous WS after reconnect with strategy: ${_reconnectStrategy.name}'
            : null,
      );
      _call._logger.v(() => '[join] connected');
      _setPhase(const ConnectionConnected());
      _publishStatus();
    }

    // The SFU knows this participant only now, so it is told from here
    // whether noise cancellation runs; a rejoin or migration tells the new
    // session again.
    if (!_isLeftOrLeaving) {
      if (_session case final session?) {
        _call._noiseCancellation.onSessionJoined(
          session,
          rejoinedOrMigrated: performingRejoin || performingMigration,
        );
      }
    }
    // A join response rebuilds every participant carrying no viewport
    // visibility, and viewports report only what changes about them.
    _call.viewportVisibility.reapplyAll();

    _call._logger.v(() => '[join] completed');
    return JoinSucceeded(migrationComplete: migrationComplete);
  }

  /// Takes the SFU credentials of a coordinator join and returns null, or
  /// returns how the join ends without an SFU: on HLS, or with a retry.
  JoinOutcome? _takeCoordinatorJoin(Result<_CoordinatorJoinResult> result) {
    switch (result) {
      case Success(data: _SfuJoin(:final credentials)):
        _credentials = credentials;
        return null;
      case Success(data: final _HlsGrant grant):
        return _joinHls(grant);
      case final Failure failure:
        _call._logger.e(() => '[join] coordinator joining failed: $failure');
        return JoinRetry(failure.videoError, failure.stackTrace);
    }
  }

  /// Joins on the coordinator unless the credentials can be reused.
  Future<Result<_CoordinatorJoinResult>> _joinIfNeeded({
    CallConnectOptions? connectOptions,
    int? membersLimit,
    String? forceMigratingFrom,
    List<String> migratingFromList = const [],
    bool? hintHighScaleLivestreamPublisher,
    int clientEventRetryCount = 0,
    bool enableHlsPlayback = false,
  }) async {
    _call._logger.d(
      () =>
          '[joinIfNeeded] options: $connectOptions, '
          'reconnectionStrategy: $_reconnectStrategy',
    );

    final credentials = _credentials;
    final prevState = _call._stateManager.callState;

    if (credentials == null ||
        _sfuStatsOptions == null ||
        forceMigratingFrom != null ||
        _reconnectStrategy == SfuReconnectionStrategy.rejoin ||
        _reconnectStrategy == SfuReconnectionStrategy.migrate) {
      _call._logger.d(() => '[joinIfNeeded] joining');

      final migratingFrom =
          forceMigratingFrom ??
          (_reconnectStrategy == SfuReconnectionStrategy.migrate
              ? _session?.config.sfuName
              : null);

      // When migrating, include the current SFU in the exclusion list
      // so the coordinator API picks a different SFU.
      final effectiveMigratingFromList = [
        ...migratingFromList,
        if (migratingFrom != null && !migratingFromList.contains(migratingFrom))
          migratingFrom,
      ];

      final joinedResult = await _performJoinCallRequest(
        create: true,
        connectOptions: connectOptions,
        migratingFrom: migratingFrom,
        migratingFromList: effectiveMigratingFromList,
        membersLimit: membersLimit,
        hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
        clientEventRetryCount: clientEventRetryCount,
        enableHlsPlayback: enableHlsPlayback,
      );

      if (_isLeftOrLeaving) {
        _call._logger.d(() => '[joinIfNeeded] rejected (call was left)');
        return failureWithError('call was left');
      }

      return joinedResult.foldResult(
        success: (success) {
          _sfuStatsOptions = success.data.statsOptions;

          _session?.rtcManager?.subscriber.tracer.setEnabled(
            _sfuStatsOptions!.enableRtcStats,
          );
          _session?.rtcManager?.publisher?.tracer.setEnabled(
            _sfuStatsOptions!.enableRtcStats,
          );
          _session?.setTraceEnabled(_sfuStatsOptions!.enableRtcStats);

          return Result.success(switch (success.data.transport) {
            CallJoinTransportSfu(:final credentials) => _SfuJoin(credentials),
            CallJoinTransportHls(:final playback) => _HlsGrant(
              playback: playback,
              callSession: success.data.metadata.session,
            ),
          });
        },
        failure: (failure) {
          _call._logger.e(() => '[joinIfNeeded] failed: $failure');
          _call._stateManager.state = prevState;
          return failure;
        },
      );
    }

    _call._logger.d(
      () => '[joinIfNeeded] rejected (already joined): $_credentials',
    );
    return Result.success(_SfuJoin(credentials));
  }

  Future<Result<CallJoinedData>> _performJoinCallRequest({
    bool create = false,
    bool video = false,
    String? migratingFrom,
    List<String> migratingFromList = const [],
    int? membersLimit,
    CallConnectOptions? connectOptions,
    bool? hintHighScaleLivestreamPublisher,
    int clientEventRetryCount = 0,
    bool enableHlsPlayback = false,
  }) async {
    _call._logger.d(
      () =>
          '[joinCall] cid: ${_call.callCid}, migratingFrom: $migratingFrom, migratingFromList: $migratingFromList',
    );

    if (_isLeftOrLeaving) {
      _call._logger.d(() => '[joinCall] rejected (call was left)');
      return failureWithError('call was left');
    }

    final allowHlsPlayback = _allowsHlsPlayback(enabled: enableHlsPlayback);
    _unifiedSessionId ??= const Uuid().v4();

    final reporter = _call._host.clientEventReporter;
    final joinStageId = reporter.beginStage(
      _call.callCid,
      ClientEventStage.coordinatorJoin,
    );

    final joinResult = await _call._coordinatorClient.joinCall(
      callCid: _call.callCid,
      create: create,
      migratingFrom: migratingFrom,
      migratingFromList: migratingFromList,
      video: video,
      membersLimit: membersLimit,
      hintHighScaleLivestreamPublisher: hintHighScaleLivestreamPublisher,
      e2ee: _call._e2ee.manager != null,
      enableHlsPlayback: allowHlsPlayback,
      unifiedSessionId: _unifiedSessionId,
    );

    if (joinResult is! Success<CoordinatorJoined>) {
      final failure = joinResult as Failure;
      reporter.failStageWithError(
        joinStageId,
        failure.error,
        retryCount: clientEventRetryCount,
      );
      _call._logger.e(() => '[joinCall] join failed: $joinResult');
      return failure;
    }

    // The request is not cancelled by a leave or an end, so its answer can
    // arrive after one. Both aborted the stage already, so failing it again
    // only closes it should a path ever skip the abort.
    if (_isLeftOrLeaving) {
      _call._logger.w(() => '[joinCall] rejected (call was left during join)');
      reporter.failStage(
        joinStageId,
        failure: const ClientEventFailure.clientAborted(
          'Aborted: call was left during join',
        ),
        retryCount: clientEventRetryCount,
      );
      return failureWithError('call was left');
    }

    final transport = joinResult.data.transport;
    final playbackError = _validateTransport(
      transport,
      allowHls: allowHlsPlayback,
    );
    if (playbackError != null) {
      _call._logger.e(() => '[joinCall] ${playbackError.message}');
      reporter.failStageWithError(
        joinStageId,
        playbackError,
        retryCount: clientEventRetryCount,
      );
      return Result.failure(playbackError);
    }

    // Server call_session_id is now known; stamp it on subsequent stages.
    reporter
      ..setCallSessionId(_call.callCid, joinResult.data.metadata.session.id)
      ..completeStage(
        joinStageId,
        outcome: ClientEventOutcome.success,
        retryCount: clientEventRetryCount,
      );

    final receivedOrCreated = CallReceivedOrCreatedData(
      wasCreated: joinResult.data.wasCreated,
      data: CallCreatedData(
        callCid: _call.callCid,
        metadata: joinResult.data.metadata,
      ),
    );

    if (_appliesJoinSettings(transport)) {
      await _call._media.applyJoinSettings(
        receivedOrCreated.data.metadata.settings,
        joinOptions: connectOptions,
      );

      if (_isLeftOrLeaving) {
        _call._logger.w(
          () => '[joinCall] rejected (call was left during join settings)',
        );
        return failureWithError('call was left');
      }
    }

    _call._logger.v(
      () => '[joinCall] joinedMetadata: ${joinResult.data.metadata}',
    );

    final joined = CallJoinedData(
      callCid: _call.callCid,
      wasCreated: joinResult.data.wasCreated,
      metadata: joinResult.data.metadata,
      transport: joinResult.data.transport,
      statsOptions: joinResult.data.statsOptions,
    );

    _call._stateManager.lifecycleCallJoined(
      joined,
      callConnectOptions: connectOptions,
    );

    // An HLS viewer sends no audio, so noise cancellation stays off.
    if (transport is CallJoinTransportSfu) {
      _call._noiseCancellation.onCoordinatorJoined(
        joinResult.data.metadata.settings,
        isFirstJoin: _reconnectStrategy == SfuReconnectionStrategy.unspecified,
      );
    }

    _call._logger.v(() => '[joinCall] completed: $joined');
    return Result.success(joined);
  }

  /// Whether this join may ask for HLS: when [enabled], with a supported HLS
  /// player. Only a first join may move the viewer to HLS, and only before it
  /// set up an SFU session: a retry after a failed SFU connection, a rejoin
  /// and a migration stay on WebRTC.
  bool _allowsHlsPlayback({required bool enabled}) =>
      enabled &&
      _reconnectStrategy == SfuReconnectionStrategy.unspecified &&
      _session == null &&
      (_call._host.options.hlsPlayerFactory?.isSupported ?? false);

  /// Whether the join applies the call settings to the connect options: only
  /// when not reconnecting. An HLS viewer publishes nothing, so its devices
  /// are left alone.
  bool _appliesJoinSettings(CallJoinTransport transport) =>
      _reconnectStrategy == SfuReconnectionStrategy.unspecified &&
      transport is CallJoinTransportSfu;

  /// Why the join cannot use [transport], or null when it can.
  UnsupportedPlaybackException? _validateTransport(
    CallJoinTransport transport, {
    required bool allowHls,
  }) => switch (transport) {
    CallJoinTransportSfu() => null,
    CallJoinTransportHls(:final playback) => _validatePlayback(
      playback,
      allowed: allowHls,
    ),
  };

  /// Why the join cannot use [playback], or null when it can. A grant comes
  /// without SFU credentials, so the join cannot fall back to WebRTC.
  UnsupportedPlaybackException? _validatePlayback(
    PlaybackResponse playback, {
    required bool allowed,
  }) {
    if (!allowed || playback.type != PlaybackResponseType.hls) {
      return UnsupportedPlaybackException(
        'received a ${playback.type} playback grant that this join did not '
        'ask for',
      );
    }
    // The message does not echo the URL: it may carry a signature.
    if (!isHttpsUrl(playback.playlistUrl)) {
      return const UnsupportedPlaybackException(
        'received an HLS playback grant without an https URL',
      );
    }
    return null;
  }

  /// Completes a join the coordinator sent to HLS: no SFU session, peer
  /// connections, local media or RTC stats. The coordinator socket keeps
  /// delivering the call's events.
  JoinOutcome _joinHls(_HlsGrant grant) {
    _call._logger.i(
      () => '[join] joined over HLS (reason: ${grant.playback.reason})',
    );

    final hls = CallHlsPlayback(
      stateManager: _call._stateManager,
      playerFactory: _call._host.options.hlsPlayerFactory!,
      playlistUrl: grant.playback.playlistUrl,
      callSession: grant.callSession,
      callEvents: _call._callEvents,
      audioPlayoutPaused:
          PlatformAudioController.instance.audioPlayoutPausedChanges,
      createStatsReporter: _hlsStatsReporterFactory(grant),
      setPlaybackBlocked: (resume) => RemoteAudioPlayback.instance
          .setSourceBlocked('hls:${_call.callCid}', resume: resume),
    );
    // Set before starting: the state stream is synchronous, so a listener
    // that reacts to the first status reads the player through `_hls`.
    _hls = hls;
    // A call joined while another one is active may already be suspended.
    hls.setAudioSuspended(_audioSuspended);
    try {
      hls.start();
    } catch (error, stackTrace) {
      final message = 'creating the HLS player failed: ${redactUrls(error)}';
      _call._logger.e(() => '[join] $message\n$stackTrace');
      _hls = null;
      unawaited(hls.dispose());
      // The grant comes without SFU credentials, so there is nothing to
      // retry with. No cause: the error itself may print the playlist URL.
      return JoinGiveUp(
        StreamVideoException(message: message, stackTrace: stackTrace),
        stackTrace,
      );
    }

    _setPhase(const ConnectionConnected());
    _publishStatus();
    return const JoinSucceeded();
  }

  /// Catches an HLS viewer up with [metadata], the call as the coordinator
  /// returned it once its socket connected again. Without an SFU session,
  /// nothing else tells the viewer about events missed while the socket was
  /// down.
  void onRewatched(CallMetadata metadata) {
    final hls = _hls;
    if (hls == null) return;

    _call._logger.d(() => '[onRewatched] catching up the HLS playback');
    _call._stateManager.callMetadataChanged(metadata);
    hls.endIfEnded(metadata);
  }

  /// Creates the `hls_stats` reporter of each player, or null when the call
  /// sends no HLS stats.
  HlsStatsReporterFactory? _hlsStatsReporterFactory(_HlsGrant grant) {
    final statsOptions = _sfuStatsOptions;
    final unifiedSessionId = _unifiedSessionId;
    if (statsOptions == null || unifiedSessionId == null) {
      _call._logger.w(
        () => '[join] no stats options or session id, not reporting HLS stats',
      );
      return null;
    }
    final environment = videoEnvironmentManager.environment;
    return HlsStatsReporter.factoryFor(
      send: (request) => _call._coordinatorClient.reportHlsStats(
        callCid: _call.callCid,
        request: request,
      ),
      statsOptions: statsOptions,
      statsToken: grant.playback.statsToken,
      callSessionId: grant.callSession.id,
      unifiedSessionId: unifiedSessionId,
      client: (
        sdk: streamSdkName,
        sdkVersion: environment.sdkVersion,
        os: environment.osName,
        osVersion: environment.osVersion,
        browser: environment.browserName,
        browserVersion: environment.browserVersion,
      ),
    );
  }

  /// Makes [session] the call's session; the one it replaces is superseded.
  void _replaceSession(CallSession session) {
    final replaced = _session;
    if (replaced != null && !identical(replaced, session)) {
      _supersededSessions.add(replaced);
    }
    _session = session;
  }

  /// Disposes the superseded sessions, after sending each a leave with
  /// [leaveReason] when one is given.
  Future<void> _releaseSupersededSessions({String? leaveReason}) async {
    final sessions = [..._supersededSessions];
    _supersededSessions.clear();
    for (final session in sessions) {
      _call._logger.v(() => '[releaseSupersededSessions] $session');
      if (leaveReason != null) session.leave(reason: leaveReason);
      await session.dispose().catchError((Object e, StackTrace stackTrace) {
        _call._logger.w(
          () =>
              '[releaseSupersededSessions] disposing $session failed: $e, '
              'stackTrace: $stackTrace',
        );
      });
    }
  }

  /// Starts [session]. The live local tracks of the sessions in
  /// [handOverFrom] move to it, so the camera, microphone and screen share
  /// are published again without being opened again.
  Future<Result<None>> _startSession(
    CallSession session, {
    ReconnectDetails? reconnectDetails,
    int clientEventRetryCount = 0,
    Set<CallSession?> handOverFrom = const {},
  }) async {
    _call._logger.d(
      () => '[startSession] sessionId: $session',
    );

    await _flushAndStopSfuStatsReporter();
    _call._subscriptions.cancel(_idSessionStats);
    _call._subscriptions.cancel(_idSessionEvents);

    if (_isLeftOrLeaving) {
      _call._logger.d(() => '[startSession] rejected (call was left)');
      return failureWithError('call was left');
    }

    await _call._applyStereoPlayoutPreference();

    // Checked again: the call can be left while the stereo request is
    // pending, and a torn-down session must not be started.
    if (_isLeftOrLeaving) {
      _call._logger.d(() => '[startSession] rejected (call was left)');
      return failureWithError('call was left');
    }

    _call._subscriptions.add(
      _idSessionEvents,
      session.events.listen((event) {
        event
            .mapToCallEvent(_call.state.value)
            .emitIfNotNull(_call._callEvents);
        unawaited(
          _call._onSfuEvent(event, session: session).catchError(
            (Object error, StackTrace stackTrace) {
              _call._logger.e(
                () =>
                    '[onSfuEvent] failed to handle ${event.runtimeType}: '
                    '$error, stackTrace: $stackTrace',
              );
            },
          ),
        );
      }),
    );

    _call._stateManager.lifecycleCallSessionStart(
      sessionId: session.sessionId,
    );

    final result = await session.start(
      reconnectDetails: reconnectDetails,
      capabilities: _sfuClientCapabilities,
      clientEventRetryCount: clientEventRetryCount,
      onRtcManagerCreatedCallback: (_) async {
        final inheritedTracks = [
          for (final previous in handOverFrom)
            if (previous != null && !identical(previous, session))
              ...previous.handOverLocalTracks(),
        ];
        _call._logger.v(() => '[startSession] applying connect options');
        unawaited(
          _call._media
              .applyConnectOptions(
                session: session,
                inheritedTracks: inheritedTracks,
              )
              .catchError((
                dynamic error,
                StackTrace stackTrace,
              ) {
                _call._logger.e(
                  () =>
                      '[startSession] failed to apply connect options: $error, stackTrace: $stackTrace',
                );
              }),
        );
      },
      isAnonymousUser: _call._host.state.currentUser.type == UserType.anonymous,
      unifiedSessionId: _unifiedSessionId,
    );

    final Duration fastReconnectDeadline;
    switch (result) {
      case Success(:final data):
        _call._logger.v(() => '[startSession] success: $result');
        fastReconnectDeadline = data.fastReconnectDeadline;
      case final Failure failure:
        _call._logger.e(() => '[startSession] failed: $failure');
        return failure;
    }

    if (_isLeftOrLeaving) {
      _call._logger.d(() => '[startSession] rejected (call was left)');
      return failureWithError('call was left');
    }

    if (session.statsReporter != null) {
      _call._subscriptions.add(
        _idSessionStats,
        session.statsReporter!
            .run(
              interval: _call
                  ._stateManager
                  .callState
                  .preferences
                  .callStatsReportingInterval,
            )
            .listen(
              (stats) {
                _call._stats.emit(stats);
                // Telemetry: feed subscriber stats for first-frame detection.
                session.rtcManager?.onSubscriberStats(
                  stats.subscriberStatsBundle.stats,
                );
              },
            ),
      );
    }

    if (_sfuStatsOptions != null) {
      _sfuStatsReporter =
          SfuStatsReporter(
            callSession: session,
            statsOptions: _sfuStatsOptions!,
            unifiedSessionId: _unifiedSessionId,
          )..run(
            interval: Duration(
              milliseconds: _sfuStatsOptions!.reportingIntervalMs,
            ),
          );
    }

    _fastReconnectDeadline = fastReconnectDeadline;
    return const Result.success(none);
  }

  /// Handles a reconnect that a peer connection of [session] asks for.
  void _onReconnectionNeeded(
    StreamPeerConnection pc,
    SfuReconnectionStrategy strategy,
    ReconnectionNeededReason reason, {
    required CallSession session,
  }) {
    final (ReconnectTrigger trigger, String reconnectReason) = switch (reason) {
      ReconnectionNeededReason.connectionFailed => (
        PeerConnectionFailed(pc),
        '${pc.type.name} pc disconnected',
      ),
      ReconnectionNeededReason.stuck => (
        PeerConnectionStuck(pc),
        '${pc.type.name} pc disconnected',
      ),
      // The other peer connection may have connected; then this is an
      // ordinary failure.
      ReconnectionNeededReason.iceNeverConnected => (
        session.isIceNeverConnected
            ? IceNeverConnected(session, otherwise: PeerConnectionFailed(pc))
            : PeerConnectionFailed(pc),
        '${pc.type.name} pc never connected',
      ),
      ReconnectionNeededReason.noLocalCandidates => (
        IceNeverConnected(session, otherwise: null, noLocalCandidates: true),
        '${pc.type.name} pc gathered no local candidates',
      ),
    };

    // Without a network, gathering finds no candidates either way; the
    // network monitor starts the reconnect for that.
    if (reason == ReconnectionNeededReason.noLocalCandidates &&
        (!session.isIceNeverConnected || _isOffline)) {
      _call._logger.d(
        () =>
            '[onReconnectionNeeded] ignoring no local candidates on '
            '${pc.type.name} (offline: $_isOffline)',
      );
      return;
    }

    session.trace(TraceTag.pcReconnectionNeeded, {
      'peerConnectionId': pc.type.name,
      'reconnectionStrategy': strategy.name,
    });

    _reconnect(
      strategy,
      reconnectReason: reconnectReason,
      trigger: trigger,
      source: session,
    );
  }

  /// Resets the never-connected budget: WebRTC works on this network.
  void _onIceConnected(StreamPeerConnection pc) {
    if (_iceFailuresWithoutConnect > 0) {
      _call._logger.d(
        () =>
            '[onIceConnected] ${pc.type.name} connected, resetting '
            '$_iceFailuresWithoutConnect never-connected reconnects',
      );
    }
    _iceFailuresWithoutConnect = 0;
  }

  /// Whether the network monitor last found the device offline.
  bool get _isOffline =>
      _call.networkMonitor.lastTryResults == InternetStatus.disconnected;

  /// The trigger for a reconnect that SFU [error] asks [session] for. A media
  /// transport failure on a session that never connected ICE counts towards
  /// the never-connected budget.
  ReconnectTrigger _sfuErrorTrigger(
    SfuError error, {
    required CallSession session,
  }) {
    final neverConnected =
        error.code == SfuErrorCode.participantMediaTransportFailure &&
        session.isIceNeverConnected;
    return neverConnected
        ? IceNeverConnected(session, otherwise: const SfuRequested())
        : const SfuRequested();
  }

  /// Handles the connection events of [session], the session that sent
  /// [sfuEvent]; a reconnect it asks for is for that session.
  Future<void> _onSfuConnectionEvent(
    SfuEvent sfuEvent, {
    required CallSession session,
  }) async {
    if (sfuEvent is SfuSocketDisconnected) {
      // Kept after stop, so a rejoin that stops the reporter still lets these
      // go out: they describe the drop.
      await _sfuStatsReporter
          ?.sendSfuStats(keepAfterStop: true)
          .timeout(
            statsBeforeReconnectTimeout,
            onTimeout: () => _call._logger.w(
              () => '[onSfuEvent] stats not sent in time, reconnecting anyway',
            ),
          );
      // Don't attempt reconnection if leaving the call was triggered, or if the
      // closure itself says another attempt is pointless. That verdict comes
      // from the disconnection source rather than the close code, which a
      // server can set to a normal value even when something went wrong.
      if (!_isLeftOrLeaving && sfuEvent.reason.isReconnectable) {
        _call._logger.w(() => '[onSfuEvent] socket disconnected');

        _session?.trace(TraceTag.sfuSocketDisconnected, {
          'closeCode': sfuEvent.reason.closeCode,
          'closeReason': sfuEvent.reason.closeReason,
        });
        await _reconnect(
          SfuReconnectionStrategy.fast,
          reconnectReason:
              'sfu socket disconnected, closeCode: ${sfuEvent.reason.closeCode}, closeReason: ${sfuEvent.reason.closeReason}',
          trigger: SfuSocketLost(session),
          source: session,
        );
      } else if (_isLeftOrLeaving) {
        _call._logger.d(
          () =>
              '[onSfuEvent] socket disconnected, leaving call was triggered - no reconnection',
        );
      } else {
        _call._logger.w(
          () =>
              '[onSfuEvent] socket disconnected, closure is not reconnectable '
              '(closeCode: ${sfuEvent.reason.closeCode}, '
              'closeReason: ${sfuEvent.reason.closeReason}) - leaving',
        );

        _session?.trace(TraceTag.sfuSocketDisconnected, {
          'closeCode': sfuEvent.reason.closeCode,
          'closeReason': sfuEvent.reason.closeReason,
          'isReconnectable': false,
        });

        await leave(
          reason: DisconnectReason.failure(
            StreamVideoException(
              message:
                  'SFU socket closed and cannot reconnect '
                  '(closeCode: ${sfuEvent.reason.closeCode}, '
                  'closeReason: ${sfuEvent.reason.closeReason})',
            ),
          ),
        );
      }
    } else if (sfuEvent is SfuSocketFailed) {
      _call._logger.w(() => '[onSfuEvent] socket failed');
      _session?.trace(TraceTag.sfuSocketFailed, {
        'error': sfuEvent.error.message,
      });

      if (_isLeftOrLeaving) {
        _call._logger.d(
          () =>
              '[onSfuEvent] socket failed, leaving call was triggered - no reconnection',
        );
      } else if (!sfuEvent.isReconnectable) {
        _call._logger.e(
          () =>
              '[onSfuEvent] socket failed unrecoverably: '
              '${sfuEvent.error.message}',
        );

        await leave(reason: DisconnectReason.failure(sfuEvent.error));
      } else {
        await _reconnect(
          SfuReconnectionStrategy.fast,
          reconnectReason: 'sfu socket failed: ${sfuEvent.error.message}',
          trigger: SfuSocketLost(session),
          source: session,
        );
      }
    } else if (sfuEvent is SfuGoAwayEvent) {
      _call._logger.w(() => '[onSfuEvent] go away, migrating sfu');
      _session?.trace(TraceTag.sfuSocketGoAway, {
        'reason': sfuEvent.goAwayReason.name,
      });
      await _reconnect(
        SfuReconnectionStrategy.migrate,
        reconnectReason: 'go away',
        trigger: const SfuRequested(),
        source: session,
      );
    }
    // error event
    else if (sfuEvent is SfuErrorEvent) {
      await _onSfuError(sfuEvent, session: session);
    }
  }

  /// Handles an error the SFU reports on [session]: a reconnect, a leave or
  /// nothing, as the error asks.
  Future<void> _onSfuError(
    SfuErrorEvent event, {
    required CallSession session,
  }) async {
    _session?.trace(TraceTag.sfuSocketError, {
      'code': event.error.code.name,
      'error': event.error.message,
      'strategy': event.error.reconnectStrategy.name,
    });

    // The livestream went back to backstage. Anyone who may not stay there
    // is disconnected as if the call ended; a user who stays follows the
    // strategy the error names.
    if (event.error.code == SfuErrorCode.liveEnded) {
      _call._stateManager.sfuLiveEnded();
      if (_call.state.value.status.isDisconnected) return;
    }

    // SFU_FULL, SFU_SHUTTING_DOWN, CALL_PARTICIPANT_LIMIT_REACHED are join
    // errors. Although they may specify a `migrate` strategy, they should be
    // handled by the join retry logic in the join flow with a REJOIN to a new SFU instead.
    if (event.error.code.isJoinErrorCode) {
      _call._logger.w(
        () => '[onSfuEvent] skipping join error code: ${event.error.code}',
      );
      return;
    }

    switch (event.error.reconnectStrategy) {
      case SfuReconnectionStrategy.rejoin:
      case SfuReconnectionStrategy.fast:
      case SfuReconnectionStrategy.migrate:
        _call._logger.w(
          () =>
              '[onSfuEvent] SFU error: ${event.error}, reconnect strategy: ${event.error.reconnectStrategy}',
        );

        await _reconnect(
          event.error.reconnectStrategy,
          reconnectReason: 'sfu error: ${event.error.message}',
          trigger: _sfuErrorTrigger(event.error, session: session),
          source: session,
        );
        break;
      case SfuReconnectionStrategy.disconnect:
        _call._logger.w(
          () => '[onSfuEvent] SFU error: ${event.error}, leaving call',
        );
        await leave(reason: DisconnectReason.sfuError(event.error));
        break;
      case SfuReconnectionStrategy.unspecified:
        _call._logger.w(() => '[onSfuEvent] SFU error: ${event.error}');
        break;
    }
  }

  /// Reconnects with [strategy], or, while other join or reconnect work runs,
  /// holds the request for it. [trigger] is what asked for it. [source] is
  /// the session the reconnect is for; by default the current one. A held
  /// request is always for the current session: one for a replaced session
  /// is dropped.
  ///
  /// Every reconnect starts here. The strategy each cause asks for:
  ///
  /// | Cause                                               | Strategy      |
  /// | --------------------------------------------------- | ------------- |
  /// | The SFU socket closes or fails                      | fast          |
  /// | The device goes offline                             | fast          |
  /// | A peer connection's state turns failed              | rejoin        |
  /// | The SFU refuses an ICE restart: signal lost         | fast          |
  /// | The SFU refuses an ICE restart: otherwise           | rejoin        |
  /// | An ICE restart fails without an answer from the SFU | none, logged  |
  /// | A local publisher ICE restart fails                 | rejoin        |
  /// | The publisher has not started connecting after 15 s | rejoin        |
  /// | Renegotiating a publisher stuck on its offer fails  | fast          |
  /// | A track mid that does not resolve                   | fast          |
  /// | The SFU sends a GoAway                              | migrate       |
  /// | An SFU error naming fast, rejoin or migrate         | that strategy |
  /// | A peer connection fails before ICE ever connected   | rejoin        |
  /// | ICE stays disconnected before it ever connected     | rejoin        |
  /// | Gathering finds no local candidates, never connected | rejoin       |
  ///
  /// A reconnect for a session whose peer connections never connected ICE,
  /// including an SFU media transport failure on one, counts towards
  /// [CallPreferences.maxIceFailuresWithoutConnect], once its first network
  /// wait is over. The reconnect that reaches it leaves the call with
  /// [DisconnectReasonUnsupportedNetwork] instead. ICE connecting on any peer
  /// connection starts the count again. Gathering no candidates while offline
  /// is ignored, a reconnect that found the device offline is not counted,
  /// and neither is one whose session connected while it was held.
  ///
  /// A socket closure or failure that is not reconnectable, and an SFU error
  /// naming disconnect, leave the call instead. An SFU error naming no strategy
  /// is ignored, and one with a join error code is left to the join's own
  /// retries. The SFU refusing an ICE restart because the session is migrating
  /// out counts as refusing it otherwise; that request is dropped once the
  /// migration replaces the session.
  ///
  /// An attempt that would be fast is a rejoin instead when the device was
  /// offline and the fast-reconnect deadline has passed.
  ///
  /// A failed attempt is retried as a rejoin when:
  ///
  /// - it was a rejoin;
  /// - the fast-reconnect deadline has passed;
  /// - three fast attempts have failed;
  /// - a migration has failed;
  /// - a peer connection is failed or closed;
  /// - a rejoin or migrate was asked for meanwhile, which includes the SFU not
  ///   resuming the session on a fast reconnect.
  ///
  /// Otherwise it is retried as fast.
  Future<void> _reconnect(
    SfuReconnectionStrategy strategy, {
    required ReconnectTrigger trigger,
    String? reconnectReason,
    CallSession? source,
  }) async {
    if (_isLeftOrLeaving) {
      _call._logger.d(() => '[reconnect] rejected (call was left)');
      return;
    }

    // An HLS viewer has no SFU session; its player retries on its own.
    if (_hls != null) {
      _call._logger.v(() => '[reconnect] rejected $strategy (HLS playback)');
      return;
    }

    // From a session already replaced, such as the old one during or after a
    // rejoin.
    if (source != null && !identical(source, _session)) {
      _call._logger.v(
        () => '[reconnect] dropped $strategy (session replaced)',
      );
      return;
    }

    if (_executor.isBusy) {
      _call._logger.w(
        () =>
            '[reconnect] held $strategy from $trigger (connection work running)',
      );
      final replaced = _executor.hold(
        ReconnectRequest(
          strategy,
          trigger: trigger,
          reason: reconnectReason,
          session: source ?? _session,
        ),
      );
      for (final request in replaced) {
        _call._logger.v(
          () => '[reconnect] dropped held $request (session replaced)',
        );
      }
      return;
    }

    // A call that has never established a session has nothing to reconnect to.
    if (_session == null) {
      _call._logger.w(
        () => '[reconnect] rejected $strategy (call has never been joined)',
      );
      return;
    }

    await _serially(() async {
      try {
        await _reconnectLoop(strategy, reconnectReason, trigger);
      } catch (error, stackTrace) {
        _call._logger.e(
          () =>
              '[reconnect] failed outside an attempt: $error, '
              'stackTrace: $stackTrace',
        );
        // Nothing would move the call on from Reconnecting, so give up as a
        // failed reconnect, which leaves the call.
        if (_phase.value is ConnectionReconnecting) {
          _setPhase(const ConnectionReconnectFailed());
          _publishStatus();
        }
      }
    });
  }

  /// Runs reconnect attempts with [strategy] until the call is connected, the
  /// reconnect fails, or the call is left.
  Future<void> _reconnectLoop(
    SfuReconnectionStrategy strategy,
    String? reconnectReason,
    ReconnectTrigger trigger,
  ) async {
    _setPhase(ConnectionReconnecting(strategy: strategy));

    final reconnectStartTime = clock.now();
    var fastReconnectAttemptsCount = 0;

    // Counts consecutive unexpected throws. The per-strategy counters only
    // advance when a strategy actually runs, so a throw raised before the
    // dispatch (telemetry, network wait, stats) would otherwise keep the
    // backoff pinned at zero. Reset as soon as an attempt completes without
    // throwing.
    var unexpectedErrorCount = 0;

    // Whether no attempt has got past its network wait yet.
    var isFirstAttempt = true;

    // Shared post-failure handling: back off, then decide whether to
    // escalate to `rejoin` or retry with `fast`.
    Future<void> handleReconnectFailure({required bool wasMigrating}) async {
      // The attempt is over, and the next one has not started: the backoff
      // below is waiting, not joining.
      _setReconnectStep(CallReconnectPhase.waiting);

      final strategyAttempt = _reconnectStrategy == SfuReconnectionStrategy.fast
          ? fastReconnectAttemptsCount
          : _reconnectAttempts;
      await _delayUnlessLeft(
        _call._retryPolicy.backoff(
          max(strategyAttempt, unexpectedErrorCount),
        ),
      );

      final mustPerformRejoin =
          clock.now().difference(reconnectStartTime) > _fastReconnectDeadline;

      // A rejoin or migrate asked for during the attempt or its backoff makes
      // the next attempt the same, unless something below asks for a rejoin.
      final held = _takeHeldReconnect();
      final heldStrategy = held?.strategy;
      final hasPendingRejoin = heldStrategy == SfuReconnectionStrategy.rejoin;
      final hasPendingMigrate = heldStrategy == SfuReconnectionStrategy.migrate;
      if (held != null && !hasPendingRejoin && !hasPendingMigrate) {
        _call._logger.v(() => '[reconnect] next attempt covers held $held');
      }

      // A failed or closed peer connection is not recovered by a fast
      // reconnect.
      final hasUnhealthyPeerConnection =
          !(_session?.rtcManager?.publisher?.isHealthy() ?? true) ||
          !(_session?.rtcManager?.subscriber.isHealthy() ?? true);

      final hasReachedFastReconnectLimit = fastReconnectAttemptsCount >= 2;

      final isAlreadyRejoining =
          _reconnectStrategy == SfuReconnectionStrategy.rejoin;

      final shouldRejoin =
          isAlreadyRejoining ||
          hasPendingRejoin ||
          mustPerformRejoin ||
          wasMigrating ||
          hasReachedFastReconnectLimit ||
          hasUnhealthyPeerConnection;

      final next = shouldRejoin
          ? SfuReconnectionStrategy.rejoin
          : hasPendingMigrate
          ? SfuReconnectionStrategy.migrate
          : SfuReconnectionStrategy.fast;

      if (next == SfuReconnectionStrategy.fast) {
        fastReconnectAttemptsCount++;
      }

      _updateReconnect((phase) => phase.copyWith(strategy: next));
    }

    do {
      // Wait for a stable network before reconnecting with rejoin/migrate
      // to prevent starting an SDP exchange on a transient connection that drops before the answer arrives.
      final stabilityWindow =
          (_reconnectStrategy == SfuReconnectionStrategy.rejoin ||
              _reconnectStrategy == SfuReconnectionStrategy.migrate)
          ? rejoinStabilityWindow
          : Duration.zero;

      if (_isLeftOrLeaving) {
        _call._logger.d(() => '[reconnect] rejected (call was left)');
        return;
      }

      if (_giveUpOnTimeoutOrMaxAttempts(reconnectStartTime)) return;

      _session?.trace(TraceTag.callReconnect, {
        'strategy': _reconnectStrategy.name,
        'reason': reconnectReason,
      });

      _updateReconnect(
        (phase) => phase.copyWith(
          attempt: phase.attempt + 1,
          step: CallReconnectPhase.waiting,
        ),
      );
      _publishStatus();

      var wasOffline = false;
      void onNetworkStatus(InternetStatus status) {
        if (status != InternetStatus.connected) wasOffline = true;
        _setReconnectStep(
          status == InternetStatus.connected
              ? CallReconnectPhase.waiting
              : CallReconnectPhase.offline,
        );
      }

      // Whether the loop stops after a network wait ended with [status]:
      // the call was left, or the network did not come back in time.
      bool stopsAfterNetworkWait(InternetStatus status) {
        _call._logger.v(() => '[reconnect] network: $status');

        if (_isLeftOrLeaving) {
          _call._logger.w(
            () => '[reconnect] rejected (call was left during network wait)',
          );
          _session?.trace(TraceTag.callReconnectFailed, {
            'strategy': _reconnectStrategy.name,
            'error': 'call was left',
          });
          return true;
        }

        if (status == InternetStatus.disconnected) {
          _call._logger.w(() => '[reconnect] reconnection timeout');
          _session?.trace(TraceTag.callReconnectFailed, {
            'strategy': _reconnectStrategy.name,
            'error': 'reconnection timeout',
          });
          _setPhase(const ConnectionReconnectFailed());
          _publishStatus();
          return true;
        }

        return false;
      }

      // Started only once the status says waiting, so an offline report
      // from the wait cannot be overwritten by it.
      final networkAvailable = _awaitNetworkCountingIceFailure(
        trigger,
        isFirstWait: isFirstAttempt,
        stabilityWindow: stabilityWindow,
        onStatus: onNetworkStatus,
      );

      _call._logger.d(
        () =>
            '[reconnect] strategy: $_reconnectStrategy, '
            'attempt: $_reconnectStatusAttempt',
      );

      // Captured before dispatch: a failed attempt changes the strategy.
      final wasMigrating =
          _reconnectStrategy == SfuReconnectionStrategy.migrate;

      try {
        // A spent never-connected budget leaves the call during the wait.
        if (stopsAfterNetworkWait(await networkAvailable)) return;
        isFirstAttempt = false;

        // Offline past the fast-reconnect deadline: the attempt rejoins
        // instead. The deadline runs from when the reconnect started.
        final elapsed = clock.now().difference(reconnectStartTime);
        final offlinePastDeadline =
            wasOffline &&
            _fastReconnectDeadline > Duration.zero &&
            elapsed > _fastReconnectDeadline;
        if (offlinePastDeadline &&
            _reconnectStrategy == SfuReconnectionStrategy.fast) {
          _call._logger.i(
            () =>
                '[reconnect] offline past the fast-reconnect deadline '
                '(elapsed: $elapsed, deadline: $_fastReconnectDeadline), '
                'rejoining',
          );
          _updateReconnect(
            (phase) => phase.copyWith(strategy: SfuReconnectionStrategy.rejoin),
          );
        }

        // Reconnects asked for since the loop started, such as the other
        // peer connection dropping too, are taken into this attempt.
        final held = _takeHeldReconnect();
        if (held != null) {
          _call._logger.d(() => '[reconnect] taking held $held');
          if (held.isStrongerThan(_reconnectStrategy)) {
            _updateReconnect(
              (phase) => phase.copyWith(strategy: held.strategy),
            );
          }
        }

        // An attempt that became a rejoin or migrate after a wait without a
        // stability window waits for a stable network first, like one that
        // started as either.
        final needsStableNetwork =
            _reconnectStrategy == SfuReconnectionStrategy.rejoin ||
            _reconnectStrategy == SfuReconnectionStrategy.migrate;
        if (needsStableNetwork && stabilityWindow == Duration.zero) {
          final status = await _awaitNetworkAvailable(
            stabilityWindow: rejoinStabilityWindow,
            onStatus: onNetworkStatus,
          );
          if (stopsAfterNetworkWait(status)) return;
        }

        if (needsStableNetwork && !_tryRegisterRejoin()) {
          _giveUpReconnect('rejoin_attempt_limit_exceeded');
          return;
        }

        unawaited(_sfuStatsReporter?.sendSfuStats());

        // A rejoin or migrate starts a new join attempt, also when it follows
        // an offline period; only a fast reconnect continues the last one.
        final strategyReason = _reconnectStrategy.joinReason;
        final joinReason =
            strategyReason != JoinReason.migration &&
                (trigger is NetworkLost || wasOffline)
            ? JoinReason.networkAvailable
            : strategyReason;
        if (joinReason != null) {
          final reporter = _call._host.clientEventReporter;
          if (strategyReason != null && !joinReason.mintsNewAttempt) {
            reporter.newJoinAttempt(_call.callCid, reason: joinReason);
          }
          reporter.reportJoinAttempt(_call.callCid, reason: joinReason);
        }

        _setReconnectStep(CallReconnectPhase.joining);

        final outcome = switch (_reconnectStrategy) {
          SfuReconnectionStrategy.fast => await _reconnectFast(
            reason: reconnectReason,
          ),
          SfuReconnectionStrategy.rejoin => await _reconnectRejoin(
            reason: reconnectReason,
          ),
          SfuReconnectionStrategy.migrate => await _reconnectMigrate(
            reason: reconnectReason,
          ),
          _ => const JoinSucceeded(),
        };

        // The attempt ran to completion, so the throw counter no longer
        // applies to the backoff.
        unexpectedErrorCount = 0;

        switch (outcome) {
          case JoinSucceeded():
            _session?.trace(TraceTag.callReconnectSuccess, {
              'strategy': _reconnectStrategy.name,
            });
          case JoinCancelled():
            _call._logger.d(() => '[reconnect] cancelled (call was left)');
            return;
          case JoinGiveUp(:final error) || JoinRingUnanswered(:final error):
            _call._logger.e(() => '[reconnect] giving up: $error');
            await leave(reason: DisconnectReason.failure(error));
            return;
          case JoinRetry(:final error):
            _call._logger.w(
              () =>
                  '[reconnect] failed: $error, '
                  'strategy: $_reconnectStrategy, attempt: $_reconnectAttempts',
            );

            await handleReconnectFailure(wasMigrating: wasMigrating);
        }
      } catch (error) {
        switch (error) {
          case StreamApiException(unrecoverable: true):
          case StreamApiError() when error.unrecoverable ?? false:
            _call._logger.w(() => '[reconnect] unrecoverable error');
            _setPhase(const ConnectionReconnectFailed());
            _publishStatus();

            _session?.trace(TraceTag.callReconnectFailed, {
              'strategy': _reconnectStrategy.name,
              'error': error.toString(),
            });

            return;
          default:
            _call._logger.e(
              () =>
                  '[reconnect] unexpected error: $error, strategy: $_reconnectStrategy, attempt: $_reconnectAttempts',
            );

            // Treat an unexpected throw like a failed reconnect result.
            // Without this the loop retries the same strategy with no delay
            // and no escalation, and since `reconnectTimeout` defaults to
            // zero it spins until the call is left.
            unexpectedErrorCount++;
            await handleReconnectFailure(wasMigrating: wasMigrating);
        }
      }
    } while (_phase.value is ConnectionReconnecting);
  }

  /// Waits for the network as [_awaitNetworkAvailable] does. After a
  /// reconnect's first wait, a [trigger] for a session that never connected
  /// ICE counts towards [CallPreferences.maxIceFailuresWithoutConnect], since
  /// ICE cannot connect without a network; a wait that found the device
  /// offline does not count. The reconnect that reaches the limit leaves the
  /// call before this returns.
  Future<InternetStatus> _awaitNetworkCountingIceFailure(
    ReconnectTrigger trigger, {
    required bool isFirstWait,
    required Duration stabilityWindow,
    required void Function(InternetStatus status) onStatus,
  }) async {
    var wasOffline = false;
    final status = await _awaitNetworkAvailable(
      stabilityWindow: stabilityWindow,
      onStatus: (status) {
        if (status != InternetStatus.connected) wasOffline = true;
        onStatus(status);
      },
    );

    final counts =
        isFirstWait &&
        !wasOffline &&
        status == InternetStatus.connected &&
        !_isLeftOrLeaving;
    if (counts &&
        trigger is IceNeverConnected &&
        _spendIceFailureWithoutConnect(trigger)) {
      _call._logger.w(
        () =>
            '[reconnect] giving up: ICE never connected in '
            '$_iceFailuresWithoutConnect reconnects',
      );
      _session?.trace(TraceTag.callReconnectFailed, {
        'strategy': _reconnectStrategy.name,
        'error': 'webrtc_unsupported_network',
      });
      await leave(reason: DisconnectReason.unsupportedNetwork());
    }
    return status;
  }

  /// Records a reconnect for [trigger], unless its session has connected
  /// since it was asked for. Returns whether that reached
  /// [CallPreferences.maxIceFailuresWithoutConnect].
  bool _spendIceFailureWithoutConnect(IceNeverConnected trigger) {
    if (!trigger.session.isIceNeverConnected) return false;
    _iceFailuresWithoutConnect++;
    final limit = max(
      1,
      _call.state.value.preferences.maxIceFailuresWithoutConnect,
    );
    return _iceFailuresWithoutConnect >= limit;
  }

  /// Records a rejoin or migration in the rejoin windows. Returns false when
  /// either window has no room left. Migrations only count towards the short
  /// window.
  bool _tryRegisterRejoin() {
    if (!_rejoinRateLimiter.tryRegister()) return false;
    if (_reconnectStrategy != SfuReconnectionStrategy.rejoin) return true;
    return _longRejoinRateLimiter.tryRegister();
  }

  /// Fails the running reconnect, before its next attempt, when it has run
  /// past [CallPreferences.reconnectTimeout] or made [_maxReconnectAttempts]
  /// attempts. Returns whether it did.
  bool _giveUpOnTimeoutOrMaxAttempts(DateTime reconnectStartTime) {
    final timeout = _call.state.value.preferences.reconnectTimeout;
    final elapsed = clock.now().difference(reconnectStartTime);
    if (timeout > Duration.zero && elapsed > timeout) {
      _giveUpReconnect('reconnection timeout');
      return true;
    }

    if (_reconnectStatusAttempt >= _maxReconnectAttempts) {
      _giveUpReconnect('reconnect_attempt_limit_exceeded');
      return true;
    }

    return false;
  }

  /// Fails the running reconnect for [reason], which leaves the call.
  void _giveUpReconnect(String reason) {
    _call._logger.w(() => '[reconnect] giving up: $reason');
    _session?.trace(TraceTag.callReconnectFailed, {
      'strategy': _reconnectStrategy.name,
      'error': reason,
    });
    _setPhase(const ConnectionReconnectFailed());
    _publishStatus();
  }

  Future<JoinOutcome> _reconnectFast({String? reason}) async {
    return _join(reconnectReason: reason, maxJoinRetries: 1);
  }

  Future<JoinOutcome> _reconnectRejoin({String? reason}) async {
    _updateReconnect(
      (phase) => phase.copyWith(rejoinAttempts: phase.rejoinAttempts + 1),
    );
    return _join(reconnectReason: reason);
  }

  Future<JoinOutcome> _reconnectMigrate({String? reason}) async {
    final migrateTimeStopwatch = Stopwatch()..start();

    _updateReconnect(
      (phase) => phase.copyWith(rejoinAttempts: phase.rejoinAttempts + 1),
    );
    final previousSession = _session;
    final outcome = await _join(
      reconnectReason: reason,
      migratingFrom: previousSession,
    );

    // The old session stays superseded for the rejoin that follows, which
    // takes its tracks and then releases it.
    if (outcome is! JoinSucceeded) {
      _call._logger.e(() => '[reconnectMigrate] join failed: $outcome');
      return outcome;
    }

    // The old socket carries the confirmation, so the superseded sessions
    // are released only once the wait is over. Nothing resumes them after
    // that, so each is disposed with a normal close: after a timeout that
    // lets the old SFU drop the participant at once.
    final Result<None>? migrationResult;
    try {
      final migrationComplete = outcome.migrationComplete;
      if (migrationComplete == null) {
        _call._logger.e(() => '[reconnectMigrate] migration failed');
        return const JoinRetry(
          StreamVideoException(message: 'migration failed'),
        );
      }

      migrationResult = await _untilLeft(migrationComplete);
    } finally {
      await _releaseSupersededSessions();
    }

    if (migrationResult == null) {
      _call._logger.d(() => '[reconnectMigrate] cancelled (call was left)');
      return const JoinCancelled();
    }

    return migrationResult.foldResult(
      success: (_) {
        _setPhase(const ConnectionConnected());
        _publishStatus();
        migrateTimeStopwatch.stop();
        unawaited(
          _sfuStatsReporter?.sendSfuStats(
            connectionTimeMs: migrateTimeStopwatch.elapsedMilliseconds,
            reconnectionStrategy: SfuReconnectionStrategy.migrate,
          ),
        );
        return const JoinSucceeded();
      },
      failure: (_) {
        _call._logger.e(
          () => '[reconnectMigrate] migration did not complete correctly',
        );
        return const JoinRetry(
          StreamVideoException(
            message: 'migration did not complete correctly',
          ),
        );
      },
    );
  }

  /// Waits until the network becomes available **and** stays connected for
  /// [stabilityWindow]. When [stabilityWindow] is [Duration.zero] (the
  /// default), the method returns as soon as connectivity is detected.
  ///
  /// The total time spent in this method is bounded by
  /// [CallPreferences.networkAvailabilityTimeout]. If the network keeps
  /// flickering (connecting then dropping within the stability window),
  /// the remaining budget shrinks on each iteration until it is exhausted.
  ///
  /// [onStatus] hears every network status the wait sees, so the reconnect can
  /// tell being offline from waiting on a network that is up.
  Future<InternetStatus> _awaitNetworkAvailable({
    Duration stabilityWindow = Duration.zero,
    void Function(InternetStatus status)? onStatus,
  }) async {
    final previousCheckInterval = _call.networkMonitor.checkInterval;
    final budget = _call.state.value.preferences.networkAvailabilityTimeout;
    final deadline = Stopwatch()..start();

    try {
      _call.networkMonitor.setIntervalAndResetTimer(
        _call._host.options.networkMonitorSettings.offlineCheckInterval,
      );

      while (true) {
        final remaining = budget - deadline.elapsed;
        if (remaining <= Duration.zero) {
          _call._logger.w(
            () => '[_awaitNetworkAvailable] total budget exhausted',
          );
          return InternetStatus.disconnected;
        }

        final networkFuture = _call.networkMonitor.onStatusChange
            .startWithFuture(_call.networkMonitor.internetStatus)
            .doOnData((status) => onStatus?.call(status))
            .firstWhere((status) => status == InternetStatus.connected)
            .timeout(
              remaining,
              onTimeout: () {
                _call._logger.w(() => '[_awaitNetworkAvailable] timeout');
                return InternetStatus.disconnected;
              },
            );

        final connectionStatus = await _untilLeft(networkFuture);
        if (connectionStatus == null) {
          _call._logger.w(() => '[_awaitNetworkAvailable] call was left');
          return InternetStatus.disconnected;
        }

        if (connectionStatus == InternetStatus.disconnected) {
          return connectionStatus;
        }

        if (stabilityWindow <= Duration.zero) {
          return connectionStatus;
        }

        // Verify the connection holds for the full stability window.
        try {
          await _call.networkMonitor.onStatusChange
              .where((s) => s == InternetStatus.disconnected)
              .first
              .timeout(stabilityWindow);

          // Stream emitted before timeout → network dropped during window.
          onStatus?.call(InternetStatus.disconnected);
          _call._logger.w(
            () =>
                '[_awaitNetworkAvailable] network dropped during '
                '${stabilityWindow.inSeconds}s stability window, retrying',
          );
          _session?.trace(TraceTag.awaitNetworkUnstable, {
            'stabilityWindowSeconds': stabilityWindow.inSeconds,
          });

          // Wait out one check interval before looking again. The monitor
          // cannot report anything new before its next probe, so retrying
          // sooner only spins — a flapping monitor otherwise drives this loop
          // thousands of times a minute for as long as the budget lasts.
          final checkInterval =
              _call._host.options.networkMonitorSettings.offlineCheckInterval;
          final left = budget - deadline.elapsed;
          final settleDelay = left < checkInterval ? left : checkInterval;

          if (settleDelay > Duration.zero) {
            await _delayUnlessLeft(settleDelay);
          }
        } on TimeoutException {
          // No drop detected within the window — network is stable.
          _call._logger.v(
            () =>
                '[_awaitNetworkAvailable] network stable for '
                '${stabilityWindow.inSeconds}s',
          );
          return InternetStatus.connected;
        } catch (_) {
          // Stream closed or unexpected error — treat as disconnected so the
          // reconnect loop exits rather than spinning on a dead stream.
          return InternetStatus.disconnected;
        }
      }
    } finally {
      _call.networkMonitor.setIntervalAndResetTimer(previousCheckInterval);
    }
  }

  /// Waits for a ringing call to be answered; `null` when the call is left
  /// first.
  Future<Result<None>?> _awaitAnswer() {
    return _whileJoined((left) => _call._ringing.awaitAnswer(left: left));
  }

  Future<Result<None>> leave({DisconnectReason? reason}) {
    return _leave(reason: reason ?? const DisconnectReason.left());
  }

  /// The reason a call leaves with when the app disposes it.
  static const _disposed = DisconnectReason.left(
    initiator: LeaveInitiator.app,
    message: 'call disposed',
  );

  /// Leaves the call, or waits for the leave that ran first, then closes
  /// [_phase].
  ///
  /// A call that never joined or left is not left: it only releases what this
  /// instance holds, so a live call with the same cid is not touched.
  Future<void> dispose() async {
    // A leave already started is waited for, not skipped, so a ring it
    // cancels is not released a second time.
    if (_phase.value is ConnectionIdle && _leaveSettled == null) {
      _setPhase(const ConnectionDisconnected(_disposed));
      // Counts as this call's leave, so a later leave or dispose does not
      // abort the telemetry of a live call with the same cid.
      _leaveSettled = Future.value();
      _leaveFinished = true;
      await _releaseUnjoined();
    } else {
      try {
        await leave(reason: _disposed);
      } catch (e, stk) {
        _call._logger.e(() => '[dispose] leave failed: $e\n$stk');
      }
    }
    await _phase.close();
  }

  /// Cancels the ring of an outgoing call this user created, while nobody has
  /// accepted or joined it, so the callees stop ringing.
  Future<void> _cancelUnansweredRing() async {
    final state = _call.state.value;
    final status = state.status;
    if (status is! CallStatusOutgoing ||
        status.acceptedByCallee ||
        !state.createdByMe ||
        state.otherParticipants.isNotEmpty) {
      return;
    }

    _call._logger.d(() => '[leave] cancelling the unanswered ring');
    try {
      final result = await _call._coordinatorClient.rejectCall(
        cid: _call.callCid,
        reason: CallRejectReason.cancel().value,
      );
      if (result is Failure) {
        _call._logger.w(() => '[leave] cancelling the ring failed: $result');
      }
    } catch (e, stk) {
      _call._logger.e(() => '[leave] cancelling the ring failed: $e\n$stk');
    }
  }

  /// Releases what a call that never joined holds, and drops this instance
  /// from the client's ringing, incoming, outgoing and watched calls.
  ///
  /// A call that is still ringing is reported disconnected, and the native
  /// call UI is told as on a leave, see [_endNativeCall]. An unanswered
  /// outgoing ring is cancelled first.
  Future<void> _releaseUnjoined() async {
    _cancelables.cancelAll();
    await _call.dynascaleManager.dispose();
    _call.viewportVisibility.clear();
    await _call.clearE2EEManager();

    final client = _call._host;
    final status = _call.state.value.status;
    if (status is CallStatusIncoming || status is CallStatusOutgoing) {
      await _cancelUnansweredRing();
      _call._stateManager.lifecycleCallDisconnected(reason: _disposed);
      await _endNativeCall(
        unjoined: true,
        acceptedHere: identical(
          client.state.callAcceptedOnThisDevice(_call.callCid),
          _call,
        ),
      );
    }

    _call._ringing.release();
    client.state.removeWatchedCall(_call);
    if (identical(client.state.outgoingCall.value, _call)) {
      await client.state.setOutgoingCall(null);
    }
    if (identical(client.state.incomingCall.value, _call)) {
      await client.state.setIncomingCall(null);
    }
  }

  // Tells the native call UI that this call was left, unless another
  // instance holds the same call joined or accepted it on this device.
  //
  // A call this instance never joined has a native call only while it
  // rings: unless this instance accepted it, its ring is over. A call this
  // instance joined or accepted is left.
  Future<void> _endNativeCall({
    required bool unjoined,
    required bool acceptedHere,
  }) async {
    final client = _call._host;
    final manager = client.pushNotificationManager;
    if (manager == null) return;
    if (unjoined && !_call.state.value.isRingingFlow) return;

    final joinedElsewhere = client.state.activeCalls.value.any(
      (call) => !identical(call, _call) && call.callCid == _call.callCid,
    );
    if (joinedElsewhere) return;

    final accepted = client.state.callAcceptedOnThisDevice(_call.callCid);
    if (accepted != null && !identical(accepted, _call)) return;

    final cid = _call.callCid.value;
    try {
      if (unjoined && !acceptedHere) {
        await manager.onRingEnded(cid);
      } else {
        await manager.onCallLeft(cid);
      }
    } catch (e, stk) {
      _call._logger.e(() => '[leave] ending the native call failed: $e\n$stk');
    }
  }

  /// Leaves the call for [reason]. A [remote] leave does not cancel an
  /// unanswered ring: the server ended the call already, or knows of it.
  ///
  /// The first leave wins. A later one, such as the app closing its call
  /// screen after a remote end or a reject, runs nothing again: it waits for
  /// the first to finish and succeeds, also when the first one threw.
  Future<Result<None>> _leave({
    required DisconnectReason reason,
    bool remote = false,
  }) {
    if (_leaveSettled case final settled?) {
      _call._logger.v(() => '[leave] ignored, a leave ran first: $reason');
      // A finished future answers in the zone it finished in, which may be
      // gone, so a finished leave answers with a new one.
      if (_leaveFinished) return Future.value(const Result.success(none));
      return settled.then((_) => const Result.success(none));
    }
    final leave = _runLeave(reason: reason, remote: remote);
    // An error does not cross into another error zone, so a later leave
    // awaiting it from one would never complete: it waits on this instead.
    // The error still reaches the first caller, and is logged here, since
    // that caller may not await it.
    _leaveSettled = leave.then<void>(
      (_) => _leaveFinished = true,
      onError: (Object e, StackTrace stk) {
        _leaveFinished = true;
        _call._logger.e(() => '[leave] failed: $e\n$stk');
      },
    );
    return leave;
  }

  Future<Result<None>> _runLeave({
    required DisconnectReason reason,
    required bool remote,
  }) async {
    final attribution = _leaveAttribution(reason);
    _call._logger.i(
      () => '[leave] reason: $reason, remote: $remote, $attribution',
    );

    _call._host.clientEventReporter
      ..abort(_call.callCid, attribution.abortFailure)
      ..unregisterCall(_call.callCid);

    // A reject already told the server, and a remote end needs no answer.
    if (!remote && !_isLeftOrLeaving && reason is! DisconnectReasonRejected) {
      await _cancelUnansweredRing();
    }

    // Read before the disconnect moves the phase on and drops the accept. A
    // join still waiting for the ring to be answered has not joined either.
    final unjoined =
        _phase.value is ConnectionIdle || _phase.value is ConnectionJoining;
    final acceptedHere = identical(
      _call._host.state.callAcceptedOnThisDevice(_call.callCid),
      _call,
    );

    final bool didDisconnect;
    try {
      didDisconnect = await _disconnect(sfuLeaveReason: attribution.message);
    } catch (_) {
      // A teardown that throws still leaves the call, and a later leave does
      // not disconnect again, so the native call is ended here.
      _settleDisconnected(reason);
      await _endNativeCall(unjoined: unjoined, acceptedHere: acceptedHere);
      rethrow;
    }

    if (didDisconnect) {
      _settleDisconnected(reason);
      await _endNativeCall(unjoined: unjoined, acceptedHere: acceptedHere);
    }

    _call._logger.v(() => '[leave] finished');
    return const Result.success(none);
  }

  /// Ends the call on the server, then leaves it.
  ///
  /// A server that refuses the end leaves the call untouched. An end the
  /// server never decided on, because the device is offline, the request
  /// timed out after [endRequestTimeout], or the server failed or rate
  /// limited it, still leaves this side, as the user asked to be out of the
  /// call.
  Future<Result<None>> end({
    String? reason,
    LeaveInitiator initiator = LeaveInitiator.unknown,
  }) {
    return _endInFlight ??= _end(
      reason: reason,
      initiator: initiator,
    ).whenComplete(() => _endInFlight = null);
  }

  Future<Result<None>> _end({
    String? reason,
    required LeaveInitiator initiator,
  }) async {
    _call._logger.d(() => '[end] status: ${_call.state.value.status}');

    if (_call.state.value.status is! CallStatusActive) {
      _call._logger.w(
        () => '[end] rejected (invalid status): ${_call.state.value.status}',
      );
      return failureWithError('invalid status: ${_call.state.value.status}');
    }

    final endReason = DisconnectReasonEnded(
      initiator: initiator,
      message: reason,
    );

    // A leave already started wins, also while it still cancels an unanswered
    // ring, before it disconnects: the call is on its way out, so the server
    // is not asked to end it. This waits for that leave to finish, so it never
    // returns while the call is still publishing.
    if (_leaveStarted) {
      _call._logger.v(() => '[end] rejected (already leaving)');
      return _leave(reason: endReason);
    }

    // The call's own `call.ended` can arrive before the response. While the
    // request runs, the state writes it as this end, not as one from
    // elsewhere, so the call disconnects once and with this reason.
    final stateManager = _call._stateManager..pendingEnd = endReason;
    final Result<None> result;
    try {
      result = await _call._permissionsManager.endCall().timeout(
        endRequestTimeout,
        onTimeout: () => failureWithError(
          'end request timed out',
          cause: TimeoutException('end request', endRequestTimeout),
        ),
      );
    } finally {
      stateManager.pendingEnd = null;
    }

    switch (result) {
      case Success<None>():
        // The backend ended it for everyone, so there is no ring to cancel.
        final leaving = _leave(reason: endReason, remote: true);
        // Once the leave has started, so a listener that leaves on seeing the
        // end joins it, and the call keeps this reason.
        stateManager.lifecycleCallEndedByMe(
          _call._host.state.currentUser.toCallUser(),
        );
        await leaving;
      case Failure(:final error) when _isNotDelivered(error):
        _call._logger.w(() => '[end] not delivered, leaving anyway: $error');
        await _leave(
          reason: DisconnectReason.left(
            initiator: initiator,
            message: 'end not delivered',
          ),
        );
      case Failure():
        _call._logger.w(() => '[end] rejected by the server: $result');
        return result;
    }

    _call._logger.v(() => '[end] completed: $result');
    return result;
  }

  // Whether [error] means the server never decided on the end: the device was
  // offline, the request timed out, the server failed (5xx) or turned the
  // request away for its rate (429). Anything else is the server refusing it.
  static bool _isNotDelivered(Object error) {
    if (error case StreamVideoException(:final apiStatusCode?)) {
      if (apiStatusCode >= 500 || apiStatusCode == 429) return true;
    }
    final code = const ClientEventErrorMapper().map(error).code;
    return code == ClientEventStandardCode.networkOffline ||
        code == ClientEventStandardCode.requestTimeout;
  }

  /// Moves to [ConnectionDisconnected] and reports the call disconnected for
  /// [reason].
  void _settleDisconnected(DisconnectReason? reason) {
    _setPhase(ConnectionDisconnected(reason));
    _publishStatus();
  }

  /// Shared cleanup sequence for [leave] and [end].
  ///
  /// Moves to [ConnectionLeaving], which stops in-flight join and reconnect
  /// work at its next check, sends the SFU leave message, and runs [_clear].
  /// Returns `true` when the cleanup ran; `false` if the call had already
  /// disconnected.
  ///
  /// Only the first leave gets here, so no other disconnect can be in
  /// flight. A disconnect written into the status while that leave runs, such
  /// as the rejection that follows a cancelled ring, starts no leave of its
  /// own, so the phase decides.
  Future<bool> _disconnect({required String sfuLeaveReason}) async {
    if (_phase.value is ConnectionDisconnected) {
      _call._logger.d(() => '[disconnect] rejected (already disconnected)');
      return false;
    }

    _setPhase(const ConnectionLeaving());

    try {
      // While the SFU still knows the participant, so it takes the stop.
      await _call._noiseCancellation.stopReportingBeforeLeave();
      _session?.leave(reason: sfuLeaveReason);
      for (final session in _supersededSessions) {
        session.leave(reason: sfuLeaveReason);
      }
    } finally {
      await _clear('disconnect');
    }

    return true;
  }

  Future<void> _flushAndStopSfuStatsReporter() async {
    final reporter = _sfuStatsReporter;
    if (reporter == null) return;

    final status = _call.state.value.status;
    if (status is CallStatusDisconnected) {
      _session?.trace(
        'call.leaveReason',
        _leaveAttribution(status.reason).message,
      );
    }

    await reporter.flush();
    reporter.stop();
    _sfuStatsReporter = null;
  }

  LeaveAttribution _leaveAttribution(DisconnectReason reason) {
    return LeaveAttribution.of(
      reason,
      currentUserId: _call.state.value.currentUserId,
    );
  }

  /// Releases the HLS player, if any, waiting at most
  /// [_hlsDisposeTimeout] so a stuck player cannot hold up the leave.
  Future<void> _disposeHls() async {
    final hls = _hls;
    _hls = null;
    if (hls == null) return;
    try {
      await hls.dispose().timeout(_hlsDisposeTimeout);
    } catch (e, stk) {
      _call._logger.w(() => '[clear] HLS dispose failed: $e\n$stk');
    }
  }

  Future<void> _clear(String src) async {
    _call._logger.d(() => '[clear] src: $src');

    Future<void>? hlsDisposed;

    // The client state is cleared even when an earlier step throws, so a
    // call that failed to tear down fully is not left looking active.
    try {
      // Events stop first, so none can arm a timer after it is cancelled.
      _call._subscriptions.cancelAll();
      // The HLS player is released before any step below can throw, so its
      // timers stop with the call. Awaited last, so a slow player does not
      // keep the call active and block joining it again.
      hlsDisposed = _disposeHls();
      // Subscription changes stop with them: none goes to an SFU this call
      // is leaving, not even one still waiting to be sent.
      _call.dynascaleManager.detachSession();
      _call._reactions.cancelTimers();
      _call._closedCaptions.reset();
      await _call._audioInterruptions.reset();
      _call._moderation.cancelTimer();
      _call._dropIfAlone.cancel();

      _call._ringing.stopRingStatePolling();

      await _call._media.cancelSfuStatsTimers();
      _call._media.releaseBroadcastRequest();
      _call._media.stopFollowingAudioOutputs();
      // Before the session stops the captures the filters run on.
      await _call._media.releaseFilters();

      await _flushAndStopSfuStatsReporter();
      _cancelables.cancelAll();

      // Any stop owed to the SFU was sent before the leave. The processor
      // stays on if another active call still uses it.
      _call._noiseCancellation.releaseOnLeave();

      _call._resetStereoPlayoutPreference();

      if (_session != null) {
        await _session!.dispose().catchError((Object e) {
          _call._logger.w(() => '[clear] session dispose failed: $e');
        });
      }
      // The disposed session stays, so feedback can name it after leave.
      await _releaseSupersededSessions();
      _credentials = null;
      _sfuStatsOptions = null;
      _unifiedSessionId = null;

      final pcFactory = _pcFactory;
      _pcFactory = null;
      if (pcFactory != null) {
        await _stopPendingTracksOf(pcFactory);
        unawaited(
          pcFactory.dispose().catchError((Object e) {
            _call._logger.w(() => '[clear] pcFactory dispose failed: $e');
          }),
        );
      }

      await _call.dynascaleManager.dispose();
      _call.viewportVisibility.clear();
      await _call.clearE2EEManager();
    } finally {
      _call._ringing.release();
      await _call._host.state.removeActiveCall(_call);
      if (identical(_call._host.state.outgoingCall.value, _call)) {
        await _call._host.state.setOutgoingCall(null);
      }

      if (identical(_call._host.state.incomingCall.value, _call)) {
        await _call._host.state.setIncomingCall(null);
      }
    }

    await hlsDisposed;

    _call._logger.v(() => '[clear] completed');
  }

  /// Stops the tracks the connect options still hold that were opened on
  /// [pcFactory], before it is disposed.
  ///
  /// A track handed over as [TrackOption.provided] that no session adopted —
  /// the outgoing screen's camera preview, when the call is cancelled while
  /// ringing — is not stopped by the session's dispose. Its native track dies
  /// with the factory, and a renderer still showing it then lets go of freed
  /// memory and crashes the app. Stopping the track first detaches those
  /// renderers natively. Stopping one twice is harmless, so a track the
  /// session already stopped, or that its owner stops later, is fine.
  Future<void> _stopPendingTracksOf(
    StreamPeerConnectionFactory pcFactory,
  ) async {
    final factoryId = pcFactory.nativeFactory?.factoryId;
    if (factoryId == null) return;

    final options = _call.connectOptions;
    final tracks = [
      options.camera.trackOrNull,
      options.microphone.trackOrNull,
      options.screenShare.trackOrNull,
      ..._call._media.turnedOffTracks,
    ].nonNulls.where((track) => track.nativeFactory?.factoryId == factoryId);

    for (final track in tracks) {
      _call._logger.d(() => '[clear] stopping pending ${track.trackId}');
      await track.stop();
    }
  }
}

/// What a coordinator join gave: an SFU to connect to, or an HLS grant.
sealed class _CoordinatorJoinResult {
  const _CoordinatorJoinResult();
}

/// The credentials of the SFU to connect to.
final class _SfuJoin extends _CoordinatorJoinResult {
  const _SfuJoin(this.credentials);

  final CallCredentials credentials;
}

/// The HLS playback the coordinator granted at join, with the call session
/// it was granted in.
final class _HlsGrant extends _CoordinatorJoinResult {
  const _HlsGrant({required this.playback, required this.callSession});

  final PlaybackResponse playback;
  final CallSessionData callSession;
}
