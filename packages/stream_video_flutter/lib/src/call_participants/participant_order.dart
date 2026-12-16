import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:stream_video/stream_video.dart';

/// The participants in the order their tiles are shown in.
///
/// Each [update] starts from that order and sorts it with
/// [sortParticipants], so the tiles on screen keep their places, and a
/// participant off screen who sorts ahead of one on it takes the place of a
/// single tile.
@internal
class ParticipantOrder {
  /// Whether two lists hold the same participant instances in the same
  /// order. Call state hands back the same instance for a participant an
  /// update leaves untouched, so that means there is nothing to redraw.
  static const sameInstances = ListEquality<CallParticipantState>(
    IdentityEquality(),
  );

  /// The participants, in order.
  List<CallParticipantState> get participants => _participants;
  List<CallParticipantState> _participants = const [];

  /// Orders [incoming] from [participants], and sorts it with [sort].
  ///
  /// Who is on screen comes from each participant's
  /// [CallParticipantState.viewportVisibility], or, with [onScreen], from
  /// their place: the first [onScreen] are on screen and the rest are not.
  ///
  /// Returns whether [participants] changed, by [sameInstances].
  bool update(
    Iterable<CallParticipantState> incoming, {
    Comparator<CallParticipantState>? sort,
    int? onScreen,
  }) {
    final byKey = {
      for (final participant in incoming)
        participant.uniqueParticipantKey: participant,
    };
    var ordered = [
      for (final previous in _participants)
        if (byKey.remove(previous.uniqueParticipantKey) case final current?)
          current,
      // Whoever the order has not had yet, in the order they arrived.
      ...byKey.values,
    ];

    if (sort != null) {
      ordered = onScreen == null
          ? sortParticipants(ordered, sort: sort)
          : _sortWithOnScreen(ordered, sort, onScreen);
    }

    if (sameInstances.equals(ordered, _participants)) return false;
    _participants = ordered;
    return true;
  }

  /// Forgets the order, so the next [update] sorts from the order the
  /// participants arrive in.
  void clear() => _participants = const [];

  // Sorts [ordered] with the first [onScreen] on screen, by sorting copies
  // with that visibility and handing back the participants themselves.
  static List<CallParticipantState> _sortWithOnScreen(
    List<CallParticipantState> ordered,
    Comparator<CallParticipantState> sort,
    int onScreen,
  ) {
    final originals = <String, CallParticipantState>{};
    final placed = [...ordered];
    for (var i = 0; i < placed.length; i++) {
      final participant = placed[i];
      final visibility = i < onScreen
          ? ViewportVisibility.visible
          : ViewportVisibility.hidden;
      if (participant.viewportVisibility == visibility) continue;
      originals[participant.uniqueParticipantKey] = participant;
      placed[i] = participant.copyWith(viewportVisibility: visibility);
    }

    return [
      for (final participant in sortParticipants(placed, sort: sort))
        originals[participant.uniqueParticipantKey] ?? participant,
    ];
  }
}
