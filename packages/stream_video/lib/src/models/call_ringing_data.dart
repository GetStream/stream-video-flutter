import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'call_cid.dart';
import 'call_metadata.dart';

@immutable
class CallRingingData extends Equatable {
  const CallRingingData({
    required this.callCid,
    required this.ringing,
    required this.metadata,
    this.ringId,
  });

  final StreamCallCid callCid;
  final bool ringing;
  final CallMetadata metadata;

  /// The id the server gave this ring, or null when the source of the ring
  /// carried none.
  final String? ringId;

  @override
  List<Object?> get props => [callCid, ringing, metadata, ringId];

  @override
  String toString() {
    return 'CallRingingData{callCid: $callCid, ringing: $ringing, '
        'ringId: $ringId, metadata: $metadata}';
  }
}
