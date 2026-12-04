import 'dart:async';

import 'package:collection/collection.dart';
import 'package:state_notifier/state_notifier.dart';

import '../../../stream_video.dart';
import '../../webrtc/rtc_manager.dart';

class StatsReporter extends StateNotifier<CallMetrics?> {
  StatsReporter({
    required this.rtcManager,
    required this.clientEnvironment,
  }) : super(null);

  final RtcManager rtcManager;
  final ClientEnvironment clientEnvironment;

  CallMetrics? get currentMetrics => state;

  Stream<
    ({
      PeerConnectionStatsBundle publisherStatsBundle,
      PeerConnectionStatsBundle subscriberStatsBundle,
    })
  >
  run({
    Duration interval = const Duration(seconds: 10),
  }) {
    return Stream.periodic(interval, (tick) => (collectStats(), tick)).asyncMap(
      (data) async {
        final stats = await data.$1;
        if (!mounted) return stats;

        unawaited(_processStats(stats, data.$2));
        return stats;
      },
    );
  }

  Future<
    ({
      PeerConnectionStatsBundle publisherStatsBundle,
      PeerConnectionStatsBundle subscriberStatsBundle,
    })
  >
  collectStats() async {
    final publisherStatsBundle = await rtcManager.publisher?.getStats();
    final subscriberStatsBundle = await rtcManager.subscriber.getStats();

    final publisherStats = PeerConnectionStatsBundle(
      peerType: StreamPeerType.publisher,
      stats: publisherStatsBundle?.rtcStats ?? [],
      printable:
          publisherStatsBundle?.printable ??
          const RtcPrintableStats(local: '', remote: ''),
      raw: publisherStatsBundle?.rawStats ?? [],
    );

    final subscriberStats = PeerConnectionStatsBundle(
      peerType: StreamPeerType.subscriber,
      stats: subscriberStatsBundle.rtcStats,
      printable: subscriberStatsBundle.printable,
      raw: subscriberStatsBundle.rawStats,
    );

    return (
      publisherStatsBundle: publisherStats,
      subscriberStatsBundle: subscriberStats,
    );
  }

  /// Seconds as whole milliseconds.
  static int? _toMs(double? seconds) =>
      seconds == null ? null : (seconds * 1000).toInt();

  /// Bits per second as kilobits per second.
  static double? _toKbps(double? bitsPerSecond) =>
      bitsPerSecond == null ? null : bitsPerSecond / 1000;

  /// The battery level, or null where it is not read or unknown.
  static Future<int?> _readBatteryLevel() async {
    final available =
        CurrentPlatform.isAndroid ||
        CurrentPlatform.isIos ||
        CurrentPlatform.isMacOS ||
        CurrentPlatform.isWindows;
    if (!available) return null;

    try {
      return await StreamVideoPlatform.instance.batteryLevel();
    } catch (_) {
      return null;
    }
  }

  /// The thermal status, or null where it is not read or unknown.
  static Future<DeviceThermalStatus?> _readThermalStatus() async {
    if (!CurrentPlatform.isAndroid && !CurrentPlatform.isIos) return null;

    try {
      return await StreamVideoPlatform.instance.thermalStatus();
    } catch (_) {
      return null;
    }
  }

  /// [history] with [sample] appended, keeping the last 50 samples.
  static List<int> _appendSample(List<int>? history, int sample) {
    return [...?history?.reversed.take(49).toList().reversed, sample];
  }

  Future<void> _processStats(
    ({
      PeerConnectionStatsBundle publisherStatsBundle,
      PeerConnectionStatsBundle subscriberStatsBundle,
    })
    stats,
    int tick,
  ) async {
    if (!mounted) return;

    var publisherStats = state?.publisher ?? PeerConnectionStats.empty();
    var subscriberStats = state?.subscriber ?? PeerConnectionStats.empty();

    final allStats = stats.publisherStatsBundle.stats
        .whereType<RtcOutboundRtpVideoStream>()
        .map(
          MediaStatsInfo.fromRtcOutboundRtpVideoStream,
        );

    final mediaStats = allStats.firstWhereOrNull(
      (s) => s.width != null && s.height != null && s.fps != null,
    );

    final jitterInMs = ((mediaStats?.jitter ?? 0) * 1000).toInt();
    final resolution = mediaStats != null
        ? '${mediaStats.width} x ${mediaStats.height} @ ${mediaStats.fps}fps'
        : null;

    var activeOutbound = allStats.toList();

    if (publisherStats.outboundMediaStats.isNotEmpty) {
      activeOutbound = activeOutbound
          .where(
            (s) =>
                publisherStats.outboundMediaStats.none((i) => s.id == i.id) ||
                publisherStats.outboundMediaStats
                        .firstWhere((i) => i.id == s.id)
                        .bytesSent !=
                    s.bytesSent,
          )
          .toList();
    }

    final codec = stats.publisherStatsBundle.stats
        .whereType<RtcCodec>()
        .where((c) => c.mimeType?.startsWith('video') ?? false)
        .where((c) => activeOutbound.any((s) => s.videoCodecId == c.id))
        .map((c) => c.mimeType?.replaceFirst('video/', ''))
        .where((c) => c != null)
        .cast<String>()
        .toList();

    publisherStats = publisherStats.copyWith(
      resolution: resolution,
      qualityDropReason: mediaStats?.qualityLimit,
      jitterInMs: jitterInMs,
      videoCodec: codec,
      outboundMediaStats: allStats.toList(),
    );

    final inboudRtpVideo = stats.subscriberStatsBundle.stats
        .whereType<RtcInboundRtpVideoStream>()
        .firstOrNull;

    if (inboudRtpVideo != null) {
      final jitterInMs = ((inboudRtpVideo.jitter ?? 0) * 1000).toInt();
      final resolution =
          inboudRtpVideo.frameWidth != null &&
              inboudRtpVideo.frameHeight != null &&
              inboudRtpVideo.framesPerSecond != null
          ? '${inboudRtpVideo.frameWidth} x ${inboudRtpVideo.frameHeight} @ ${inboudRtpVideo.framesPerSecond}fps'
          : null;

      final codecStats = stats.subscriberStatsBundle.stats
          .whereType<RtcCodec>()
          .where((c) => c.mimeType?.startsWith('video') ?? false)
          .firstOrNull;

      final codec = codecStats?.mimeType?.replaceFirst('video/', '');

      subscriberStats = subscriberStats.copyWith(
        resolution: resolution,
        jitterInMs: jitterInMs,
        videoCodec: codec != null ? [codec] : [],
      );
    }

    final subscriberCandidatePair = stats.subscriberStatsBundle.stats
        .whereType<RtcIceCandidatePair>()
        .firstOrNull;
    if (subscriberCandidatePair != null) {
      subscriberStats = subscriberStats.copyWith(
        latency: _toMs(subscriberCandidatePair.currentRoundTripTime),
        bitrateKbps: _toKbps(subscriberCandidatePair.availableIncomingBitrate),
      );
    }

    final publisherCandidatePair = stats.publisherStatsBundle.stats
        .whereType<RtcIceCandidatePair>()
        .firstOrNull;
    if (publisherCandidatePair != null) {
      publisherStats = publisherStats.copyWith(
        latency: _toMs(publisherCandidatePair.currentRoundTripTime),
        bitrateKbps: _toKbps(publisherCandidatePair.availableOutgoingBitrate),
      );
    }

    var latencyHistory = state?.latencyHistory;
    if (publisherStats.latency != null) {
      latencyHistory = [
        ...state?.latencyHistory.reversed.take(19).toList().reversed ?? [],
        publisherStats.latency!,
      ];
    }

    var batteryLevelHistory = state?.batteryLevelHistory;
    var thermalStatusHistory = state?.thermalStatusHistory;
    var batteryLevel = 0;

    // check battery and thermal state every 10th tick (by default every 100s)
    if (tick % 10 == 0) {
      final level = await _readBatteryLevel();
      if (level != null) {
        batteryLevel = level;
        batteryLevelHistory = _appendSample(state?.batteryLevelHistory, level);
      }

      final thermalStatus = await _readThermalStatus();
      if (thermalStatus != null) {
        thermalStatusHistory = _appendSample(
          state?.thermalStatusHistory,
          thermalStatus.index,
        );
      }
    }

    state =
        state?.copyWith(
          publisher: publisherStats,
          subscriber: subscriberStats,
          latencyHistory: latencyHistory ?? [],
          batteryLevelHistory: batteryLevelHistory,
          thermalStatusHistory: thermalStatusHistory,
          clientEnvironment: clientEnvironment,
        ) ??
        CallMetrics(
          publisher: publisherStats,
          subscriber: subscriberStats,
          clientEnvironment: clientEnvironment,
          latencyHistory: latencyHistory ?? [],
          batteryLevelHistory: batteryLevelHistory ?? [],
          thermalStatusHistory: thermalStatusHistory ?? [],
          initialBatteryLevel: batteryLevel,
        );
  }
}
