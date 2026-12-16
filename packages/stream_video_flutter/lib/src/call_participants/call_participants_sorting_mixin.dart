import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:stream_video/stream_video.dart';

import 'call_participants.dart';
import 'participant_order.dart';

/// A mixin that provides participant sorting and filtering logic.
mixin CallParticipantsSortingMixin<T extends StatefulWidget> on State<T> {
  List<CallParticipantState> get sortedParticipants => _participants;
  List<CallParticipantState> _participants = [];

  CallParticipantState? get screenShareParticipant => _screenShareParticipant;
  CallParticipantState? _screenShareParticipant;

  /// The order the tiles are in, which the sort keeps the tiles on screen in.
  final _order = ParticipantOrder();

  /// The filter function to apply to participants.
  ///
  /// Override this getter to provide the filter from your widget.
  CallParticipantFilter<CallParticipantState>? get participantFilter;

  /// The sort comparator to apply to participants.
  ///
  /// Override this getter to provide the sort from your widget.
  CallParticipantSort<CallParticipantState>? get participantSort;

  /// Call this method whenever the participant list changes, typically from
  /// a stream subscription or in [didUpdateWidget].
  void recalculateParticipants(List<CallParticipantState> newParticipants) {
    final filter = participantFilter;
    _order.update(
      filter == null ? newParticipants : newParticipants.where(filter),
      sort: participantSort?.compare,
    );
    // Against the list shown rather than the order's last result, which
    // [clearParticipantSortingCache] forgets.
    final participants = _order.participants;
    if (!mounted ||
        ParticipantOrder.sameInstances.equals(participants, _participants)) {
      return;
    }

    setState(() {
      _participants = participants.toList();
      _screenShareParticipant = participants.firstWhereOrNull(
        (it) => it.isScreenShareEnabled && it.screenShareTrack != null,
      );
    });
  }

  void clearParticipantSortingCache() => _order.clear();
}
