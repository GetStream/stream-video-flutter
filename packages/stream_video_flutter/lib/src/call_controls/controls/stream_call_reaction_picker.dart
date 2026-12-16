import 'package:material_ui/material_ui.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// The emoji code of the reaction that raises a hand.
const _raiseHandEmojiCode = ':raise-hand:';

/// A row of emoji over a button that raises a hand, each sending a reaction to
/// [call].
///
/// The reactions come from [StreamCallControlsThemeData.callReactions]. The one
/// with the `:raise-hand:` emoji code is drawn as the button rather than in the
/// row; without one, there is no button.
///
/// Used by [StreamAddReactionButton], and usable on its own inside any menu.
class StreamCallReactionPicker extends StatelessWidget {
  /// Creates a reaction picker.
  const StreamCallReactionPicker({
    super.key,
    required this.call,
    this.onReactionSent,
  });

  /// The call the reactions are sent to.
  final Call call;

  /// Called when a reaction is picked, typically to close the menu holding
  /// the picker.
  final VoidCallback? onReactionSent;

  void _send(CallReactionData reaction) {
    call.sendReaction(
      reactionType: reaction.type,
      emojiCode: reaction.emojiCode,
    );

    onReactionSent?.call();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.streamSpacing;
    final reactions = StreamVideoTheme.of(
      context,
    ).callControlsTheme.callReactions;
    final raiseHand = reactions
        .where((it) => it.emojiCode == _raiseHandEmojiCode)
        .firstOrNull;
    final emoji = reactions.where((it) => it != raiseHand);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.xs,
      children: [
        // Centred in a picker wider than the row, such as a bottom sheet.
        // Scrolls rather than wraps, so a long list of reactions does not
        // change the picker's height.
        Center(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: spacing.xxxs,
              children: [
                for (final reaction in emoji)
                  StreamEmojiButton(
                    size: StreamEmojiButtonSize.lg,
                    emoji: StreamUnicodeEmoji(reaction.icon),
                    onPressed: () => _send(reaction),
                  ),
              ],
            ),
          ),
        ),
        if (raiseHand != null)
          StreamButton(
            iconLeft: Icon(context.streamIcons.raiseHandFill),
            onPressed: () => _send(raiseHand),
            child: Text(context.translations.callControlsRaiseHand),
          ),
      ],
    );
  }
}
