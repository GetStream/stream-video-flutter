import 'dart:async';

import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:stream_core/stream_core.dart';

import '../../logger/impl/tagged_logger.dart';
import '../../utils/extensions.dart';
import '../../utils/none.dart';
import '../../webrtc/rtc_media_device/rtc_media_device.dart';
import '../../webrtc/rtc_media_device/rtc_media_device_notifier.dart';
import '../state/call_state_notifier.dart';

/// Switches WebRTC to an audio output and, with `routeSystem`, asks the
/// system route to follow. With `selectedByUser` false, the call records it
/// as an output the user did not choose.
@internal
typedef SetAudioOutput =
    Future<Result<None>> Function(
      RtcMediaDevice device, {
      required bool routeSystem,
      required bool selectedByUser,
    });

/// Moves a call's audio output as the platform's outputs change, where the
/// call has to do that itself.
@internal
abstract interface class AudioOutputFollower {
  /// The follower of the current platform: on Android, where WebRTC keeps
  /// every output the call sets as the user's choice, one that follows the
  /// listed outputs and the system's route; elsewhere, one that does nothing.
  factory AudioOutputFollower.forPlatform({
    required CallStateNotifier stateManager,
    required RtcMediaDeviceNotifier Function() rtcMediaDeviceNotifier,
    required SetAudioOutput setOutput,
    required void Function(RtcMediaDevice device) nameOutput,
    required RtcMediaDevice? Function(List<RtcMediaDevice> outputs)
    defaultOutputOf,
    required Future<void> Function() outputSet,
    required TaggedLogger logger,
  }) {
    if (!CurrentPlatform.isAndroid) return const _NoAudioOutputFollower();
    return AndroidAudioOutputFollower(
      stateManager: stateManager,
      rtcMediaDeviceNotifier: rtcMediaDeviceNotifier,
      setOutput: setOutput,
      nameOutput: nameOutput,
      defaultOutputOf: defaultOutputOf,
      outputSet: outputSet,
      logger: logger,
    );
  }

  /// Whether the call picks its default output again as outputs come and go,
  /// so a session applies the default as an output the user did not choose.
  bool get repicksDefaultOutput;

  /// Follows from now on, once a session has applied the connect options'
  /// output. Each session calls it again. Does nothing after [stop].
  void start();

  /// Follows [device], the output the system routed the call to.
  Future<void> followSystemOutput(RtcMediaDevice device);

  /// Stops following for good, as the call leaves.
  void stop();
}

class _NoAudioOutputFollower implements AudioOutputFollower {
  const _NoAudioOutputFollower();

  @override
  bool get repicksDefaultOutput => false;

  @override
  void start() {}

  @override
  Future<void> followSystemOutput(RtcMediaDevice device) => Future.value();

  @override
  void stop() {}
}

/// Follows the outputs Android lists and the route the system reports.
///
/// WebRTC on Android keeps every output the call sets as the user's choice,
/// also while a headset connects. So the call moves the output itself, as
/// each list WebRTC gives says:
///
/// * A headset that connects takes over, also from an output the user chose.
/// * Otherwise an output the user chose stays while it is listed.
/// * Any other output follows the call's default, so once a headset
///   disconnects the call goes back to the output its settings ask for.
///
/// Once the system reports a route, as Telecom does for a call it holds, the
/// call follows those reports instead, and a list only retries a switch
/// WebRTC could not make.
///
/// Reports and lists are followed one after the other, and of those that
/// arrive meanwhile, only the last report and the last list. A list waits
/// for an output being set to be set first.
@internal
@visibleForTesting
class AndroidAudioOutputFollower implements AudioOutputFollower {
  AndroidAudioOutputFollower({
    required this._stateManager,
    required this._rtcMediaDeviceNotifier,
    required this._setOutput,
    required this._nameOutput,
    required this._defaultOutputOf,
    required this._outputSet,
    required this._logger,
  });

  final CallStateNotifier _stateManager;
  final RtcMediaDeviceNotifier Function() _rtcMediaDeviceNotifier;
  final SetAudioOutput _setOutput;

  /// Names an output as the call's, in its state and connect options,
  /// without switching WebRTC.
  final void Function(RtcMediaDevice device) _nameOutput;
  final RtcMediaDevice? Function(List<RtcMediaDevice> outputs) _defaultOutputOf;

  /// Completes once the output being set, if any, is set: it is newer than
  /// a list.
  final Future<void> Function() _outputSet;
  final TaggedLogger _logger;

  StreamSubscription<List<RtcMediaDevice>>? _listedOutputs;
  bool _started = false;
  bool _stopped = false;

  /// Whether the system has reported a route for the call.
  bool _routedBySystem = false;

  /// The output the system routed the call to that WebRTC could not switch
  /// to, such as a headset it does not list yet.
  RtcMediaDevice? _unswitchedOutput;

  /// The outputs of the last list followed, which tell a headset that
  /// connects since from one that was there. Kept across sessions, so a
  /// headset that connects during a rejoin counts as new.
  List<RtcMediaDevice>? _followedOutputs;

  RtcMediaDevice? _pendingReport;
  List<RtcMediaDevice>? _pendingOutputs;
  Future<void> _follows = Future.value();

  @override
  bool get repicksDefaultOutput => true;

  /// Listens again on each start: a new listener gets WebRTC's last list,
  /// so an output listed while a rejoin had no session to switch is taken
  /// up once it has.
  @override
  void start() {
    if (_stopped) return;
    _started = true;
    _listedOutputs?.cancel();
    _listedOutputs = _rtcMediaDeviceNotifier().onDeviceChange.listen((
      devices,
    ) {
      _pendingOutputs = devices
          .where((it) => it.kind == RtcMediaDeviceKind.audioOutput)
          .toList();
      unawaited(_follow());
    });
  }

  /// From the first report on, also one before [start], the system routes
  /// the call, and the call follows its reports instead of the lists. The
  /// report itself is ignored until [start]: until then the system's route
  /// is its default, which the join is about to replace.
  @override
  Future<void> followSystemOutput(RtcMediaDevice device) {
    _routedBySystem = true;
    if (!_started || _stopped) return Future.value();

    _pendingReport = device;
    return _follow();
  }

  @override
  void stop() {
    _stopped = true;
    _listedOutputs?.cancel();
    _listedOutputs = null;
    _pendingReport = null;
    _pendingOutputs = null;
  }

  Future<void> _follow() => _follows = _follows.then((_) async {
    final report = _pendingReport;
    final outputs = _pendingOutputs;
    _pendingReport = null;
    _pendingOutputs = null;

    try {
      if (report != null) await _followReport(report);
      if (outputs != null) await _followList(outputs);
    } catch (e, stk) {
      _logger.e(() => '[AudioOutputFollower] failed: $e\n$stk');
    }
  });

  /// Switches WebRTC to [device], the output the system routed the call to,
  /// without asking the system to route the call again. When WebRTC cannot
  /// switch, the call names it all the same, so a rejoin applies it, and
  /// WebRTC tries again on the system's next report of it, or once it lists
  /// it.
  Future<void> _followReport(RtcMediaDevice device) async {
    if (_stopped) return;
    final selected = _stateManager.callState.audioOutputDevice;
    final unswitched = _unswitchedOutput;
    final retry = unswitched != null && _isSameOutput(unswitched, device);
    if (selected != null && _isSameOutput(selected, device) && !retry) {
      return;
    }

    _logger.d(
      () => '[followSystemOutput] ${device.id}, selected: ${selected?.id}',
    );
    final result = await _setOutput(
      device,
      routeSystem: false,
      selectedByUser: true,
    );
    if (_stopped) return;
    if (result is Failure) {
      _logger.w(
        () =>
            '[followSystemOutput] WebRTC not switched to ${device.id}: '
            '${result.error}',
      );
      _nameOutput(device);
      _unswitchedOutput = device;
    } else {
      _unswitchedOutput = null;
    }
  }

  Future<void> _followList(List<RtcMediaDevice> outputs) async {
    await _outputSet();
    if (_stopped) return;
    if (_routedBySystem) return _retryUnswitched(outputs);

    final before = _followedOutputs;
    _followedOutputs = outputs;
    final connected = before == null
        ? null
        : outputs.firstWhereOrNull(
            (it) => it.isExternal && !before.any((b) => _isSameOutput(b, it)),
          );

    final current = _stateManager.callState.audioOutputDevice;
    final currentListed =
        current != null && outputs.any((it) => _isSameOutput(it, current));
    if (connected == null &&
        currentListed &&
        _stateManager.audioOutputSelectedByUser) {
      return;
    }

    final output = connected ?? _defaultOutputOf(outputs);
    if (output == null) return;
    if (currentListed && _isSameOutput(current, output)) return;

    _logger.d(
      () => '[followListedOutputs] ${output.id}, current: ${current?.id}',
    );
    final result = await _setOutput(
      output,
      routeSystem: true,
      selectedByUser: false,
    );
    if (result is Failure) {
      _logger.w(
        () =>
            '[followListedOutputs] not switched to ${output.id}: '
            '${result.error}',
      );
      // So the next list, such as the one a new session replays, still
      // finds a headset that connected here new.
      _followedOutputs = before;
    }
  }

  /// Switches WebRTC to the output it could not switch to, once it lists it:
  /// the system may not report that output again.
  Future<void> _retryUnswitched(List<RtcMediaDevice> outputs) async {
    final unswitched = _unswitchedOutput;
    if (unswitched == null) return;

    // Another output was set since.
    final current = _stateManager.callState.audioOutputDevice;
    if (current == null || !_isSameOutput(current, unswitched)) {
      _unswitchedOutput = null;
      return;
    }

    if (outputs.any((it) => _isSameOutput(it, unswitched))) {
      await _followReport(unswitched);
    }
  }

  /// Whether [a] and [b] are the same output as Android names them. Every
  /// Bluetooth headset has the id `bluetooth`, so a move from one to another
  /// shows only in the label.
  static bool _isSameOutput(RtcMediaDevice a, RtcMediaDevice b) {
    if (!a.id.equalsIgnoreCase(b.id)) return false;
    return !a.id.equalsIgnoreCase('bluetooth') || a.label == b.label;
  }
}
