// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'package:material_ui/material_ui.dart';

import '../../stream_video_flutter.dart';
import '../l10n/localization_extension.dart';

/// Shows how many people are in the call, and opens the list of them.
///
/// Tapping opens the list itself — an anchored menu on desktop, a bottom sheet
/// on Android and iOS. Pass [onTap] to do something else with the press: in a
/// call an app usually has a side panel of its own to open, with more in it
/// than names.
///
/// {@tool snippet}
///
/// ```dart
/// StreamParticipantsButton(
///   call: call,
///   onTap: () => openParticipantsPanel(),
/// )
/// ```
/// {@end-tool}
class StreamParticipantsButton extends StatelessWidget {
  /// Creates a button over the people in [call].
  ///
  /// The count follows the call's participants as they come and go. Use
  /// [StreamParticipantsButton.forParticipants] where the people are not a
  /// joined call's — in a lobby, which lists who is already inside.
  const StreamParticipantsButton({super.key, required Call call, this.onTap})
    : _call = call,
      _participants = null;

  /// Creates a button over [participants], a list the caller keeps.
  const StreamParticipantsButton.forParticipants({
    super.key,
    required List<UserInfo> participants,
    this.onTap,
  }) : _call = null,
       _participants = participants;

  final Call? _call;
  final List<UserInfo>? _participants;

  /// Called instead of opening the built-in list.
  ///
  /// The control is disabled when this is null and there is nobody to list.
  final VoidCallback? onTap;

  static List<CallParticipantState> _callParticipants(CallState state) =>
      state.callParticipants;

  @override
  Widget build(BuildContext context) {
    if (_participants case final participants?) {
      return _build(context, participants);
    }

    return PartialCallStateBuilder<List<CallParticipantState>>(
      call: _call!,
      selector: _callParticipants,
      builder: (context, participants) => _build(context, [
        for (final participant in participants)
          UserInfo(
            id: participant.userId,
            // The id where the call has no name for somebody: a menu row
            // labelled with an empty string is a row of nothing.
            name: participant.name.isNotEmpty
                ? participant.name
                : participant.userId,
            image: participant.image,
          ),
      ]),
    );
  }

  Widget _build(BuildContext context, List<UserInfo> participants) {
    final translations = context.translations;
    final spacing = context.streamSpacing;

    Widget button(VoidCallback? onPressed) => CallControlButton(
      icon: Icon(context.streamIcons.usersFill),
      tooltip: translations.lobbyParticipants,
      badge: CallControlNotificationBadge(
        count: participants.length,
        type: .neutral,
      ),
      onPressed: onPressed,
    );

    // Nothing to anchor a menu to when the press is the caller's to handle.
    if (onTap case final onTap?) return button(onTap);

    return StreamAdaptiveMenuAnchor(
      title: translations.lobbyParticipants,
      // The design's menu row is sized for a 16px icon; an avatar is 40, and
      // in a 40px row it touches both edges. A 56px row gives it 8px above
      // and below. The sheet keeps the design's 48px mobile list item.
      menuItemStyle: StreamContextMenuActionStyle(
        minimumSize: const WidgetStatePropertyAll(Size(200, 56)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: spacing.sm),
        ),
      ),
      sections: [
        StreamMenuSection(
          // One unlabelled group: the sheet's header already names it, and an
          // anchored menu of names needs no heading over them.
          entries: [
            for (final participant in participants)
              StreamMenuEntry(
                label: participant.name,
                leading: StreamUserAvatar(user: participant),
              ),
          ],
        ),
      ],
      builder: (context, menu, _) =>
          button(participants.isEmpty ? null : menu.toggle),
    );
  }
}
