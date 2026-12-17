import 'dart:async';

import 'package:meta/meta.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart'
    show AudioProcessorConfiguration;
import 'package:synchronized/synchronized.dart';

import '../../../open_api/video/coordinator/api.dart'
    show FeatureActivationMode;
import '../../logger/impl/tagged_logger.dart';
import '../../models/call_settings.dart';
import '../../sfu/data/models/sfu_audio_bitrate.dart';
import '../../utils/none.dart';
import '../../utils/result.dart';
import '../call_host.dart';
import '../session/call_session.dart';
import '../state/call_state_notifier.dart';

/// A call's noise cancellation: turns the client's audio processor on and
/// off for it, and tells the SFU, which meters its use.
///
/// - The call type's `autoOn` mode starts it as the call joins, on devices
///   that can run it.
/// - The music bitrate profile turns it off, and leaving music restores what
///   it was before.
/// - Leaving stops it, unless another active call still uses the processor,
///   which the client shares between calls.
///
/// The SFU knows a participant only once it has answered its join, so it is
/// told nothing before [onSessionJoined]. A rejoin or a migration makes a new
/// participant, which is told again; a fast reconnect resumes the one it had.
@internal
class CallNoiseCancellation {
  CallNoiseCancellation({
    required this._host,
    required this._stateManager,
    required this._hasPermission,
    required this._isUsedByAnotherCall,
    required this._logger,
  });

  /// How long a leave waits for the SFU to take the stop. A stop to a far
  /// SFU over a mobile network can take most of a second.
  @visibleForTesting
  static const stopBeforeLeaveTimeout = Duration(seconds: 3);

  // Runs starts and stops one at a time, across every call, since they
  // share the client's audio processor.
  static final _lock = Lock();

  /// Whether [settings] start noise cancellation as the call joins.
  static bool isAutoOn(CallSettings settings) =>
      settings.audio.noiseCancellation?.mode == FeatureActivationMode.autoOn;

  final CallHost _host;
  final CallStateNotifier _stateManager;

  // Whether the user may turn noise cancellation on in this call.
  final bool Function() _hasPermission;

  // Whether another active call uses the audio processor or will start it.
  final bool Function() _isUsedByAnotherCall;

  final TaggedLogger _logger;

  // Whether it was on when the microphone switched to music, so leaving
  // music restores exactly that. Null while not in music.
  bool? _beforeMusic;

  // Whether the restore when leaving music stands in for the autoOn start
  // skipped on join, and so keeps autoOn's device check.
  bool _restoreIsAutoOn = false;

  // The session whose SFU join was answered last; the SFU is told about no
  // other.
  CallSession? _joined;

  // The session told noise cancellation started, until it is told it
  // stopped or the call leaves. A replaced session stays here until the new
  // one's first report.
  CallSession? _reportedTo;

  // The reports to the SFU, sent one after the other.
  Future<void> _reports = Future.value();

  /// Whether the client was given an audio processor.
  bool get isConfigured => _host.isAudioProcessorConfigured();

  bool get _isActive => _stateManager.callState.isAudioProcessing;

  /// Starts noise cancellation, after the start or stop that is running.
  Future<Result<None>> start({bool requireAdvancedSupport = false}) {
    return _lock.synchronized(
      () => _start(requireAdvancedSupport: requireAdvancedSupport),
    );
  }

  /// Stops noise cancellation, after the start or stop that is running.
  Future<Result<None>> stop() => _lock.synchronized(_stop);

  /// The coordinator joined the call with [settings]. Hands them to the
  /// audio processor, then starts noise cancellation if they say `autoOn`,
  /// or, in music, has leaving music start it. A rejoin or migration keeps
  /// what was recorded before music.
  void onCoordinatorJoined(CallSettings settings, {required bool isFirstJoin}) {
    if (!isConfigured) return;
    _host.configureAudioProcessor(
      AudioProcessorConfiguration(callExtraOptions: settings.extraOptions),
    );
    if (!isAutoOn(settings)) return;

    if (_stateManager.callState.audioBitrateProfile ==
        SfuAudioBitrateProfile.musicHighQuality) {
      if (isFirstJoin) {
        _logger.d(() => '[noiseCancellation] autoOn deferred (music profile)');
        _beforeMusic = true;
        _restoreIsAutoOn = true;
      }
      return;
    }

    // Only where the device has the processing power for it.
    unawaited(start(requireAdvancedSupport: true));
  }

  /// The SFU answered [session]'s join: the SFU is told about it from now
  /// on. After a rejoin or migration, which may leave iOS without the audio
  /// filter, the processor is enabled again if noise cancellation is on.
  void onSessionJoined(
    CallSession session, {
    required bool rejoinedOrMigrated,
  }) {
    if (rejoinedOrMigrated && isConfigured) unawaited(_reenable());
    if (!identical(_joined, session)) {
      // A report the previous session never answers does not hold this one
      // up. Reports still queued for it do nothing, and one still running
      // there records nothing once it ends.
      _reports = Future.value();
    }
    _joined = session;
    _report();
  }

  /// Turns noise cancellation off for the music [profile], and back to what
  /// it was before when leaving music. A call that never entered music keeps
  /// whatever the app or the user chose.
  Future<void> applyBitrateProfile(SfuAudioBitrateProfile profile) async {
    if (!isConfigured) return;

    if (profile == SfuAudioBitrateProfile.musicHighQuality) {
      _beforeMusic ??= _isActive;
      _logFailure(await stop());
      return;
    }

    final restore = _beforeMusic;
    final restoreIsAutoOn = _restoreIsAutoOn;
    _beforeMusic = null;
    _restoreIsAutoOn = false;
    if (restore ?? false) {
      _logFailure(await start(requireAdvancedSupport: restoreIsAutoOn));
    }
  }

  /// Tells the SFU noise cancellation stopped, if it was told it started,
  /// while it still knows the participant, and tells it nothing more until
  /// another session joins.
  ///
  /// Waits at most [stopBeforeLeaveTimeout], and leaves without the stop
  /// after that. Assumed, to confirm with the SFU team: the SFU stops metering
  /// a participant once it is gone, so a stop that misses costs only the time
  /// until then. The SFU source suggests this, since its usage worker reads a
  /// closed participant's meter one last time and then drops it, but no
  /// protocol documentation says so.
  Future<void> stopReportingBeforeLeave() async {
    final leaving = _joined;
    final reportedTo = _reportedTo;
    _joined = null;
    _reportedTo = null;
    if (leaving == null || !identical(reportedTo, leaving)) return;

    try {
      final result = await leaving.notifyNoiseCancellationStopped().timeout(
        stopBeforeLeaveTimeout,
      );
      if (result case Failure(:final error)) {
        _logger.w(() => '[noiseCancellation] SFU not told it stopped: $error');
      }
    } on TimeoutException {
      _logger.w(() => '[noiseCancellation] SFU slow, leaving without the stop');
    } catch (e, stk) {
      // The leave goes on whatever happens to the stop.
      _logger.e(() => '[noiseCancellation] SFU not told it stopped: $e\n$stk');
    }
  }

  /// Stops the processor as the call is torn down, unless another active
  /// call still uses it.
  void releaseOnLeave() {
    if (!isConfigured) return;
    if (!_isActive && !isAutoOn(_stateManager.callState.settings)) return;

    unawaited(
      _lock
          .synchronized(() {
            if (_isUsedByAnotherCall()) {
              _logger.d(
                () =>
                    '[noiseCancellation] kept on (another active call uses it)',
              );
              return Future.value(const Result<None>.success(none));
            }
            return _stop();
          })
          .then(_logFailure)
          .catchError((Object e, StackTrace stk) {
            _logger.e(
              () => '[noiseCancellation] not stopped on leave: $e\n$stk',
            );
          }),
    );
  }

  // Enables the processor again if noise cancellation is on, in turn with
  // starts and stops, so it does not undo one that ran meanwhile.
  Future<void> _reenable() async {
    final result = await _lock.synchronized(
      () => _isActive
          ? _host.setAudioProcessingEnabled(true)
          : Future.value(const Result<None>.success(none)),
    );
    if (result case Failure(:final error)) {
      _logger.w(() => '[noiseCancellation] not re-enabled: $error');
    }
  }

  Future<Result<None>> _start({required bool requireAdvancedSupport}) async {
    if (!isConfigured) {
      _logger.w(() => '[startAudioProcessing] rejected (not configured)');
      return failureWithError('Cannot start audio processing (not configured)');
    }

    if (!_hasPermission()) {
      _logger.w(() => '[startAudioProcessing] rejected (no permission)');
      return failureWithError('Cannot start audio processing (no permission)');
    }

    if (requireAdvancedSupport) {
      final supported = await _host.deviceSupportsAdvancedAudioProcessing();
      if (supported.isFailure) {
        return failureWithError(
          'Cannot start audio processing (failed to check advanced audio processing support)',
        );
      }
      if (!(supported.getDataOrNull() ?? false)) {
        return failureWithError(
          'Cannot start audio processing (device does not support required advanced audio processing)',
        );
      }
    }

    final result = await _host.setAudioProcessingEnabled(true);
    if (result.isSuccess) {
      _stateManager.setCallAudioProcessing(isAudioProcessing: true);
      _report();
    }
    return result;
  }

  Future<Result<None>> _stop() async {
    if (!isConfigured) {
      _logger.w(() => '[stopAudioProcessing] rejected (not configured)');
      return failureWithError('Cannot stop audio processing (not configured)');
    }

    final result = await _host.setAudioProcessingEnabled(false);
    if (result.isSuccess) {
      _stateManager.setCallAudioProcessing(isAudioProcessing: false);
      _report();
    }
    return result;
  }

  // Tells the joined session whether noise cancellation runs, after the
  // reports before it. Each report sends the state as it is when it runs,
  // so quick toggles end on the latest one.
  void _report() {
    final session = _joined;
    if (session == null) return;
    _reports = _reports.then((_) => _sendReport(session)).catchError((
      Object e,
      StackTrace stk,
    ) {
      _logger.e(() => '[noiseCancellation] SFU not told: $e\n$stk');
    });
  }

  // Reports to `joined`, unless another session joined or the call left
  // since the report was asked for.
  Future<void> _sendReport(CallSession joined) async {
    if (!identical(_joined, joined)) return;

    if (_isActive) {
      if (identical(_reportedTo, joined)) return;
      final result = await joined.notifyNoiseCancellationStarted();
      if (result case Failure(:final error)) {
        // Sent again on the next start or session join.
        _logger.w(() => '[noiseCancellation] SFU not told it started: $error');
        return;
      }
      // Unless the call left meanwhile.
      if (identical(_joined, joined)) _reportedTo = joined;
      return;
    }

    if (!identical(_reportedTo, joined)) {
      // Never told, or told a session that has since been replaced. That
      // session is assumed to stop being metered as it goes, as at leave.
      _reportedTo = null;
      return;
    }
    final result = await joined.notifyNoiseCancellationStopped();
    if (result case Failure(:final error)) {
      // Still told it started, so the next report tries the stop again.
      _logger.w(() => '[noiseCancellation] SFU not told it stopped: $error');
      return;
    }
    if (identical(_reportedTo, joined)) _reportedTo = null;
  }

  void _logFailure(Result<None> result) {
    if (result case Failure(:final error)) {
      _logger.w(() => '[noiseCancellation] not toggled: $error');
    }
  }
}
