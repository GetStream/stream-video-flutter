// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'package:material_ui/material_ui.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// A call control that opens a [StreamCallReactionPicker].
///
/// The picker opens through [StreamAdaptiveMenuAnchor]: a bottom sheet in an
/// Android or iOS app, and an anchored menu on desktop and the web, mobile
/// browsers included, unless [StreamAdaptiveMenuAnchorThemeData.useSheet] says
/// otherwise. On a folded window it stays in the half the button is in.
class StreamAddReactionButton extends StatelessWidget {
  /// Creates a new instance of [StreamAddReactionButton].
  const StreamAddReactionButton({
    super.key,
    required this.call,
    this.reactionIcon,
    this.menuDirection = .up,
  });

  /// Represents a call.
  final Call call;

  /// The icon of the add-reaction button.
  ///
  /// Defaults to `context.streamIcons.emojiAddFill`.
  final IconData? reactionIcon;

  /// Which way the picker opens. Defaults to up, for a button in a control
  /// bar along the bottom of the screen.
  final VerticalDirection menuDirection;

  @override
  Widget build(BuildContext context) {
    final spacing = context.streamSpacing;
    final translations = context.translations;

    return StreamAdaptiveMenuAnchor(
      title: translations.callControlsReaction,
      direction: menuDirection,
      sections: [
        StreamMenuSection(
          content: (context, menu) => Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.sm,
              spacing.xs,
              spacing.sm,
              spacing.sm,
            ),
            child: StreamCallReactionPicker(
              call: call,
              onReactionSent: menu.close,
            ),
          ),
        ),
      ],
      builder: (context, menu, _) => CallControlButton(
        icon: Icon(reactionIcon ?? context.streamIcons.emojiAddFill),
        tooltip: translations.callControlsReaction,
        isSelected: menu.isOpen,
        onPressed: menu.toggle,
      ),
    );
  }
}

/// AddReactionOption is [StreamAddReactionButton] now.
@Deprecated(
  'AddReactionOption is StreamAddReactionButton now, matching the rest of the '
  'call controls. Will be removed in the next major version.',
)
typedef AddReactionOption = StreamAddReactionButton;
