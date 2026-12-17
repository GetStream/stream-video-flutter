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
    required this.credentials,
    required this.statsOptions,
    this.playback,
  });

  final StreamCallCid callCid;
  final bool wasCreated;
  final CallMetadata metadata;
  final CallCredentials credentials;
  final StatsOptions statsOptions;

  /// The playback the coordinator granted instead of an SFU; the
  /// [credentials] are blank then.
  final PlaybackResponse? playback;

  @override
  List<Object?> get props => [
    callCid,
    wasCreated,
    metadata,
    credentials,
    statsOptions,
    playback,
  ];

  @override
  String toString() {
    return 'CallJoined{callCid: $callCid, wasCreated: $wasCreated, '
        'metadata: $metadata, credentials: $credentials, statsOptions: $statsOptions, '
        'playback: ${playback?.type}}';
  }
}
