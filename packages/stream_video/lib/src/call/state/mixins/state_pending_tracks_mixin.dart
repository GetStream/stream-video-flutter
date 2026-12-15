import 'package:state_notifier/state_notifier.dart';

import '../../../call_state.dart';
import '../../../logger/impl/tagged_logger.dart';
import '../../../models/call_track_state.dart';
import '../../../sfu/data/models/sfu_track_type.dart';

final _logger = taggedLogger(tag: 'SV:CallState:PendingTracks');

/// Mixin to handle pending remote tracks that arrive before their participant
/// is added to the call state.
mixin StatePendingTracksMixin on StateNotifier<CallState> {
  final Map<String, Map<SfuTrackType, RemoteTrackState>> _pendingRemoteTracks =
      {};

  /// Buffers the track [trackIdPrefix]:[trackType] as published. A track
  /// whose media arrived first keeps what that recorded, such as being
  /// received, as for a participant already known.
  void addPendingTrack(String trackIdPrefix, SfuTrackType trackType) {
    final pendingForPrefix = _pendingRemoteTracks.putIfAbsent(
      trackIdPrefix,
      () => {},
    );
    pendingForPrefix[trackType] =
        pendingForPrefix[trackType]?.copyWith(muted: false) ??
        (TrackState.remote() as RemoteTrackState);

    _logger.d(
      () => '[addPendingTrack] Buffered: $trackIdPrefix:$trackType',
    );
  }

  void updatePendingSubscriberTrack(
    String trackIdPrefix,
    SfuTrackType trackType, {
    required String receivedMediaId,
  }) {
    final pendingForPrefix = _pendingRemoteTracks.putIfAbsent(
      trackIdPrefix,
      () => {},
    );

    final existing = pendingForPrefix[trackType];
    if (existing != null) {
      pendingForPrefix[trackType] = existing.copyWith(
        subscribed: true,
        received: true,
        muted: false,
        receivedMediaId: receivedMediaId,
      );

      _logger.d(
        () =>
            '[updatePendingSubscriberTrack] Updated: $trackIdPrefix:$trackType',
      );
    } else {
      pendingForPrefix[trackType] =
          TrackState.remote(
                subscribed: true,
                received: true,
                receivedMediaId: receivedMediaId,
              )
              as RemoteTrackState;

      _logger.d(
        () => '[updatePendingSubscriberTrack] Added: $trackIdPrefix:$trackType',
      );
    }
  }

  Map<SfuTrackType, RemoteTrackState>? consumePendingTracks(
    String trackIdPrefix,
  ) {
    return _pendingRemoteTracks.remove(trackIdPrefix);
  }

  void clearPendingTracks(String trackIdPrefix) {
    _pendingRemoteTracks.remove(trackIdPrefix);
  }
}
