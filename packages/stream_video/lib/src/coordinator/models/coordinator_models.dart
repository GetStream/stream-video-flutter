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
    this.playback,
  });

  final bool wasCreated;
  final CallMetadata metadata;

  /// The SFU to connect to. Blank when [playback] is set.
  final CallCredentials credentials;
  final Map<String, CallMember> members;
  final Map<String, CallUser> users;
  final String duration;
  final StatsOptions statsOptions;
  final List<CallPermission> ownCapabilities;

  /// The playback the coordinator granted instead of an SFU connection, when
  /// the join declared a playback capability.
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
    playback,
  ];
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
