import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../open_api/video/coordinator/api.dart';
import 'call_cid.dart';
import 'call_credentials.dart';
import 'call_metadata.dart';

@immutable
class CallJoinedData extends Equatable {
  const CallJoinedData({
    required this.callCid,
    required this.wasCreated,
    required this.metadata,
    required this.transport,
    required this.statsOptions,
  });

  final StreamCallCid callCid;
  final bool wasCreated;
  final CallMetadata metadata;

  /// Where the call's media comes from: an SFU, or an HLS playlist.
  final CallJoinTransport transport;
  final StatsOptions statsOptions;

  @override
  List<Object?> get props => [
    callCid,
    wasCreated,
    metadata,
    transport,
    statsOptions,
  ];

  @override
  String toString() {
    return 'CallJoined{callCid: $callCid, wasCreated: $wasCreated, '
        'metadata: $metadata, transport: $transport, statsOptions: $statsOptions}';
  }
}

/// Where a joined call's media comes from.
///
/// A switch over it is exhaustive: a new transport would be a breaking
/// change.
@immutable
sealed class CallJoinTransport extends Equatable {
  const CallJoinTransport();
}

/// The call connects to the SFU these [credentials] point at.
final class CallJoinTransportSfu extends CallJoinTransport {
  const CallJoinTransportSfu(this.credentials);

  final CallCredentials credentials;

  @override
  List<Object?> get props => [credentials];

  @override
  String toString() => 'CallJoinTransport.sfu($credentials)';
}

/// The call plays the HLS [playback] the coordinator granted, without an SFU.
final class CallJoinTransportHls extends CallJoinTransport {
  const CallJoinTransportHls(this.playback);

  final PlaybackResponse playback;

  @override
  List<Object?> get props => [playback];

  // The playlist URL may carry a signature.
  @override
  String toString() => 'CallJoinTransport.hls(${playback.type})';
}
