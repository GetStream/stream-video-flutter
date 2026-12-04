// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'package:flutter/material.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// A call control that opens a [StreamCallReactionPicker].
///
/// The picker opens through [StreamAdaptiveMenuAnchor]: a bottom sheet when
/// the theme's platform is Android or iOS, mobile browsers included, and an
/// anchored menu elsewhere, unless [StreamAdaptiveMenuAnchorThemeData.useSheet]
/// says otherwise. On a folded window it stays in the half the button is in.
class StreamAddReactionButton extends StatelessWidget {
  /// Creates a new instance of [StreamAddReactionButton].
  const StreamAddReactionButton({
    super.key,
    required this.call,
    this.reactionIcon,
    this.menuDirection = VerticalDirection.up,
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
          content: (context, handle) => Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.sm,
              spacing.xs,
              spacing.sm,
              spacing.sm,
            ),
            child: StreamCallReactionPicker(
              call: call,
              onReactionSent: handle.close,
            ),
          ),
        ),
      ],
      builder: (context, handle, _) => CallControlButton(
        icon: Icon(reactionIcon ?? context.streamIcons.emojiAddFill),
        tooltip: translations.callControlsReaction,
        isSelected: handle.isOpen,
        onPressed: handle.toggle,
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
