import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter_l10n.dart';

/// The participant tile this app registers on the component factory.
///
/// Adds an overflow menu to every tile in the app at once — the grid, the
/// spotlight strip and the screen-share filmstrip — which is what registering a
/// component rather than passing actions at a call site buys.
class DogfoodingParticipantTile extends StatelessWidget {
  /// Creates the app's participant tile.
  const DogfoodingParticipantTile({super.key, required this.props});

  /// The properties the SDK built this tile with.
  final StreamParticipantTileProps props;

  @override
  Widget build(BuildContext context) {
    // Decorate rather than clobber: a call site that supplied its own actions
    // asked for something more specific than an app-wide default.
    if (props.actionsBuilder != null) {
      return DefaultStreamParticipantTile(props: props);
    }

    return DefaultStreamParticipantTile(
      props: props.copyWith(actionsBuilder: _actionsFor),
    );
  }

  /// The overflow menu offered on a participant's tile.
  ///
  /// Rebuilt for each participant on every build, so it reflects whether they
  /// are pinned or muted right now.
  List<StreamParticipantTileAction> _actionsFor(
    BuildContext context,
    CallParticipantState participant,
  ) {
    // The coordinator reports moderation failures as a Failure rather than by
    // throwing, so discarding the future loses them outright: no unhandled
    // async error, and nothing above verbose in the log. The moderator would
    // tap Mute, watch the menu close, see nothing change, and have no way to
    // tell a rejection from a slow round-trip.
    void report(Future<Result<void>> action) {
      final messenger = ScaffoldMessenger.of(context);
      action.then((result) {
        if (result is! Failure) return;
        messenger.showSnackBar(
          SnackBar(content: Text(result.videoError.message)),
        );
      }).ignore();
    }

    final call = props.call;
    final icons = context.streamIcons;
    // Only on the web, inside a call screen with picture-in-picture.
    final pictureInPicture = StreamWebPictureInPictureController.maybeOf(
      context,
    );
    final strings = context.streamVideoTranslations;

    return [
      StreamParticipantTileAction(
        icon: participant.isPinned ? icons.unpin : icons.pin,
        label: participant.isPinned ? 'Unpin' : 'Pin',
        onPressed: () => call.setParticipantPinnedLocally(
          sessionId: participant.sessionId,
          userId: participant.userId,
          pinned: !participant.isPinned,
        ),
      ),
      // Muting someone else is a moderation action, so it is only offered to a
      // user the call has granted it to. Muting yourself is what the call
      // controls are for.
      if (!participant.isLocal && call.hasPermission(CallPermission.muteUsers))
        StreamParticipantTileAction(
          icon: icons.voiceOffFill,
          label: 'Mute',
          // Listed but unselectable once they are muted, so the menu keeps its
          // shape as people talk.
          enabled: participant.isAudioEnabled,
          onPressed: () =>
              report(call.muteUsers(userIds: [participant.userId])),
        ),
      // Last: pinning and muting are what the menu is mostly for.
      if (pictureInPicture != null && pictureInPicture.isSupported)
        if (pictureInPicture.isOpenFor(participant))
          StreamParticipantTileAction(
            icon: icons.pipFill,
            label: strings.pictureInPictureClose,
            onPressed: pictureInPicture.close,
          )
        else
          StreamParticipantTileAction(
            icon: icons.pipFill,
            label: strings.pictureInPictureOpen,
            onPressed: () => unawaited(pictureInPicture.openFor(participant)),
          ),
    ];
  }
}
