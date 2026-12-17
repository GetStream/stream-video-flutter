import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'call_created_data.dart';

@immutable
class CallReceivedOrCreatedData extends Equatable {
  const CallReceivedOrCreatedData({
    required this.wasCreated,
    required this.data,
    this.ringId,
  });

  final bool wasCreated;
  final CallCreatedData data;

  /// The id of the ring the request sent, or null when it sent none.
  final String? ringId;

  @override
  List<Object?> get props => [wasCreated, data, ringId];

  @override
  String toString() {
    return 'CallReceivedOrCreated{wasCreated: $wasCreated, ringId: $ringId, '
        'data: $data}';
  }
}
