import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../open_api/video/coordinator/api.dart';
import '../../models/models.dart';

@immutable
abstract class CoordinatorModel extends Equatable {
  const CoordinatorModel();

  @override
  bool? get stringify => true;

  @override
  List<Object?> get props => const [];
}

class CoordinatorJoined extends CoordinatorModel {
  const CoordinatorJoined({
    required this.wasCreated,
    required this.metadata,
    required this.credentials,
    required this.members,
    required this.users,
    required this.duration,
    required this.statsOptions,
    required this.ownCapabilities,
    this.ringId,
    this.playback,
  });

  final bool wasCreated;
  final CallMetadata metadata;

  /// The SFU to connect to; blank when the coordinator granted [playback].
  final CallCredentials credentials;
  final Map<String, CallMember> members;
  final Map<String, CallUser> users;
  final String duration;
  final StatsOptions statsOptions;
  final List<CallPermission> ownCapabilities;

  /// The id of the ring the join sent, or null when it sent none.
  final String? ringId;

  /// The playback the coordinator granted instead of an SFU, when the join
  /// declared a playback capability.
  final PlaybackResponse? playback;

  @override
  List<Object?> get props => [
    wasCreated,
    metadata,
    credentials,
    members,
    users,
    duration,
    statsOptions,
    ringId,
    playback,
  ];
}

/// What the coordinator answered to a ring request.
class CoordinatorRingSent extends CoordinatorModel {
  const CoordinatorRingSent({
    required this.membersIds,
    this.ringId,
  });

  /// The members the ring was sent to.
  final List<String> membersIds;

  /// The id the server gave the ring, or null when it sent none.
  final String? ringId;

  @override
  List<Object?> get props => [membersIds, ringId];
}

class SfuServerSelected extends CoordinatorModel {
  const SfuServerSelected({
    required this.metadata,
    required this.credentials,
  });

  final CallMetadata metadata;
  final CallCredentials credentials;

  @override
  List<Object?> get props => [credentials, metadata];
}

class SfuEdge extends CoordinatorModel {
  const SfuEdge({
    required this.name,
    required this.latencyUrl,
    this.coordinates,
  });

  final String name;
  final String latencyUrl;
  final SfuCoordinates? coordinates;

  @override
  List<Object?> get props => [name, latencyUrl, coordinates];
}

class SfuCoordinates extends CoordinatorModel {
  const SfuCoordinates({
    this.lat,
    this.lng,
  });

  final double? lat;
  final double? lng;

  @override
  List<Object?> get props => [lat, lng];
}

class SfuLatency extends CoordinatorModel {
  const SfuLatency({
    required this.measurementsSeconds,
  });

  factory SfuLatency.maxFinite(int rounds) {
    return SfuLatency(
      measurementsSeconds: List.filled(rounds, double.maxFinite),
    );
  }

  final List<double> measurementsSeconds;

  @override
  List<Object?> get props => [measurementsSeconds];
}
