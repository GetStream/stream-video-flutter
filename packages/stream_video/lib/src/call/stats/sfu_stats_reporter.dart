import 'dart:async';

import 'package:synchronized/synchronized.dart';

import '../../../../protobuf/video/sfu/signal_rpc/signal.pb.dart' as sfu;
import '../../../globals.dart';
import '../../../protobuf/video/sfu/models/models.pb.dart' as sfu_models;
import '../../../protobuf/video/sfu/models/models.pb.dart';
import '../../../stream_video.dart';
import '../../extensions/thermal_status_ext.dart';
import '../../webrtc/webrtc_engine.dart';
import '../session/call_session.dart';
import 'trace_record.dart';
import 'trace_tag.dart';
import 'tracer.dart';

class SfuStatsReporter {
  SfuStatsReporter({
    required this.callSession,
    required this.statsOptions,
    this.unifiedSessionId,
  }) {
    _deviceTracer = Tracer('sfu-stats-device')
      ..setEnabled(statsOptions.enableRtcStats);

    final sharedStream = _ThermalMonitor.stream;
    if (sharedStream != null) {
      _thermalStatus = _ThermalMonitor.lastStatus;
      _thermalStatusSubscription = sharedStream.listen((
        DeviceThermalStatus status,
      ) {
        _thermalStatus = status;
        _deviceTracer.trace(TraceTag.deviceThermalState, status.name);
      });
    }
  }

  /// Whether the device is in battery saver mode, or null when unknown.
  /// Traces each change.
  Future<bool?> _readLowPowerMode() async {
    final available =
        CurrentPlatform.isAndroid ||
        CurrentPlatform.isIos ||
        CurrentPlatform.isMacOS ||
        CurrentPlatform.isWindows;
    if (!available) return null;

    try {
      final lowPowerMode = await StreamVideoPlatform.instance
          .isInBatterySaveMode();
      if (lowPowerMode != null && lowPowerMode != _lastLowPowerMode) {
        _deviceTracer.trace(TraceTag.deviceLowPowerMode, lowPowerMode);
        _lastLowPowerMode = lowPowerMode;
      }
      return lowPowerMode;
    } catch (e) {
      _logger.d(() => 'Failed to get battery save mode: $e');
      return null;
    }
  }

  // In the initial stage send stats more often in case of early-call issues.
  static const _initialReportingDelays = <Duration>[
    Duration(milliseconds: 1500),
    Duration(seconds: 3),
    Duration(seconds: 3),
    Duration(seconds: 5),
  ];

  final CallSession callSession;
  final StatsOptions statsOptions;
  final String? unifiedSessionId;

  late final _sfuStatsLock = Lock();

  final _logger = taggedLogger(tag: 'SV:SfuStatsReporter');

  StreamSubscription<DeviceThermalStatus>? _thermalStatusSubscription;

  DeviceThermalStatus? _thermalStatus;
  bool? _lastLowPowerMode;

  late final Tracer _deviceTracer;

  Timer? _timer;
  int _reportCount = 0;
  bool _stopped = false;

  static const _flushTimeout = Duration(seconds: 2);
  static const _getStatsTimeout = Duration(seconds: 5);

  /// Whether a send is skipped: once stopped, only a send that is
  /// [keptAfterStop] still goes out.
  bool _skips({required bool keptAfterStop}) => _stopped && !keptAfterStop;

  void run({Duration interval = const Duration(seconds: 8)}) {
    _timer?.cancel();
    _reportCount = 0;
    _stopped = false;
    _scheduleNextReport(interval);
  }

  void _scheduleNextReport(Duration regularInterval) {
    if (_reportCount < _initialReportingDelays.length) {
      _timer = Timer(_initialReportingDelays[_reportCount], () {
        _reportCount++;
        _invokeSendStats();
        _scheduleNextReport(regularInterval);
      });
    } else {
      _timer = Timer.periodic(regularInterval, (_) => _invokeSendStats());
    }
  }

  void _invokeSendStats() {
    try {
      sendSfuStats();
    } catch (e) {
      _logger.v(() => 'Failed to send SFU stats');
    }
  }

  Future<void> flush() async {
    if (_stopped) return;

    final sendStatsFuture = sendSfuStats(keepAfterStop: true);

    try {
      await sendStatsFuture.timeout(
        _flushTimeout,
        onTimeout: () {
          _logger.v(() => 'SFU stats flush timed out during sampling');
        },
      );
    } catch (e) {
      _logger.v(() => 'Failed to flush SFU stats: $e');
    }
  }

  /// Sends the current stats. With [keepAfterStop], it still goes out when
  /// [stop] is called before it has: the flush, and the stats sent as the
  /// connection drops, which describe the drop.
  Future<void> sendSfuStats({
    int? connectionTimeMs,
    SfuReconnectionStrategy? reconnectionStrategy,
    bool keepAfterStop = false,
  }) async {
    if (_skips(keptAfterStop: keepAfterStop)) return;
    try {
      await _sfuStatsLock.synchronized(() async {
        if (_skips(keptAfterStop: keepAfterStop)) return;
        final publisherStatsBundle = await _withinStatsTimeout(
          callSession.rtcManager?.publisher?.getStats(),
          'publisher',
        );

        if (_skips(keptAfterStop: keepAfterStop)) return;
        final subscriberStatsBundle = await _withinStatsTimeout(
          callSession.rtcManager?.subscriber.getStats(),
          'subscriber',
        );

        if (_skips(keptAfterStop: keepAfterStop) ||
            (publisherStatsBundle == null && subscriberStatsBundle == null)) {
          return;
        }

        final lowPowerMode = await _readLowPowerMode();

        sfu_models.AndroidState? androidState;
        sfu_models.AppleState? appleState;

        if (CurrentPlatform.isAndroid) {
          androidState = sfu_models.AndroidState(
            thermalState: _thermalStatus?.toAndroidThermalState(),
            isPowerSaverMode: lowPowerMode,
          );
        } else if (CurrentPlatform.isIos) {
          appleState = sfu_models.AppleState(
            thermalState: _thermalStatus?.toAppleThermalState(),
            isLowPowerModeEnabled: lowPowerMode,
          );
        }

        List<PerformanceStats>? encodeStats;
        List<PerformanceStats>? decodeStats;
        final traces = <TraceSlice>[];

        if (statsOptions.enableRtcStats) {
          if (publisherStatsBundle != null) {
            await callSession.rtcManager?.publisher?.traceStats(
              publisherStatsBundle.rawStats,
            );

            encodeStats = callSession.rtcManager?.publisher
                ?.getPerformanceStats(
                  publisherStatsBundle.rtcStats,
                  callSession.getTrackType,
                );
          }

          if (subscriberStatsBundle != null) {
            await callSession.rtcManager?.subscriber.traceStats(
              subscriberStatsBundle.rawStats,
            );

            decodeStats = callSession.rtcManager?.subscriber
                .getPerformanceStats(
                  subscriberStatsBundle.rtcStats,
                  callSession.getTrackType,
                );
          }

          final subscriberTrace = callSession.rtcManager?.subscriber.tracer
              .take();
          final publisherTrace = callSession.rtcManager?.publisher?.tracer
              .take();
          final sessionTrace = callSession.getTrace();
          final mediaDeviceNotifierTrace = RtcMediaDeviceNotifier.instance
              .getTrace();
          final platformAudioTrace = PlatformAudioController.instance
              .getTrace();

          traces.addAll([
            if (subscriberTrace != null) subscriberTrace,
            if (publisherTrace != null) publisherTrace,
            ...sessionTrace,
            mediaDeviceNotifierTrace,
            platformAudioTrace,
            _deviceTracer.take(),
          ]);
        }

        try {
          final request = sfu.SendStatsRequest(
            sessionId: callSession.sessionId,
            sdkVersion: streamVideoVersion,
            sdk: streamSdkName,
            android: androidState,
            apple: appleState,
            webrtcVersion: webRtcEngine.webRtcVersion,
            telemetry: _calculateTelemetry(
              connectionTimeMs,
              reconnectionStrategy,
            ),
            rtcStats: [
              ...traces.expand((trace) => trace.snapshot),
            ].toJsonString(),
            encodeStats: encodeStats,
            decodeStats: decodeStats,
            unifiedSessionId: unifiedSessionId,
          );

          await _sendRequest(request, traces, keepAfterStop: keepAfterStop);
        } catch (e) {
          for (final trace in traces) {
            trace.rollback();
          }

          rethrow;
        }
      });
    } catch (e) {
      _logger.v(
        () => 'Failed to send SFU stats: $e',
      );
    }
  }

  /// Sends [request], unless it is skipped by now: the battery and trace reads
  /// before it can outlast [stop]. [traces] are rolled back when the request
  /// is skipped or fails.
  Future<void> _sendRequest(
    sfu.SendStatsRequest request,
    List<TraceSlice> traces, {
    required bool keepAfterStop,
  }) async {
    final skipped = _skips(keptAfterStop: keepAfterStop);
    final failed =
        !skipped && (await callSession.sfuClient.sendStats(request)).isFailure;
    if (skipped || failed) {
      for (final trace in traces) {
        trace.rollback();
      }
    }
  }

  /// The result of [getStats], or null when it takes longer than
  /// [_getStatsTimeout], so a peer connection that does not answer cannot
  /// hold up later reports.
  Future<T?> _withinStatsTimeout<T>(Future<T>? getStats, String label) async {
    if (getStats == null) return null;
    return getStats
        .then<T?>((stats) => stats)
        .timeout(
          _getStatsTimeout,
          onTimeout: () {
            _logger.w(() => '[sendSfuStats] $label getStats timed out');
            return null;
          },
        );
  }

  sfu.Telemetry? _calculateTelemetry(
    int? connectionTimeMs,
    SfuReconnectionStrategy? reconnectionStrategy,
  ) {
    if (connectionTimeMs == null) return null;

    final timeSeconds = connectionTimeMs / 1000;
    if (reconnectionStrategy != null &&
        reconnectionStrategy != SfuReconnectionStrategy.unspecified) {
      return sfu.Telemetry(
        reconnection: sfu.Reconnection(
          timeSeconds: timeSeconds,
          strategy: reconnectionStrategy.toDto(),
        ),
      );
    } else {
      return sfu.Telemetry(
        connectionTimeSeconds: timeSeconds,
      );
    }
  }

  void stop() {
    _stopped = true;
    _timer?.cancel();
    _thermalStatusSubscription?.cancel();
    _deviceTracer.dispose();
  }
}

/// Shared bridge to the registered platform's thermal status changes. It
/// follows the platform registered when a reporter is created.
class _ThermalMonitor {
  _ThermalMonitor._();

  static final _controller = StreamController<DeviceThermalStatus>.broadcast();
  static StreamVideoPlatform? _platform;
  static StreamSubscription<DeviceThermalStatus>? _subscription;
  static DeviceThermalStatus? _lastStatus;

  static DeviceThermalStatus? get lastStatus => _lastStatus;

  static Stream<DeviceThermalStatus>? get stream {
    final available = CurrentPlatform.isAndroid || CurrentPlatform.isIos;
    if (!available) return null;
    _ensureSubscribed();
    return _controller.stream;
  }

  static void _ensureSubscribed() {
    final platform = StreamVideoPlatform.instance;
    if (identical(platform, _platform)) return;
    _platform = platform;
    _lastStatus = null;
    _subscription?.cancel();
    _subscription = null;
    try {
      _subscription = platform.thermalStatusChanges().listen(
        (status) {
          _lastStatus = status;
          _controller.add(status);
        },
        onError: (Object _) {
          // Thermal status not available.
        },
      );
    } catch (_) {
      // Thermal status not available.
    }
  }
}
