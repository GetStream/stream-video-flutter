import 'package:material_ui/material_ui.dart';

import '../../stream_video_flutter.dart';

/// The tone of a [CallControlButton].
///
/// A control is something the call cannot happen without — the microphone, the
/// camera, answering, declining, hanging up. Its tone says what pressing it
/// means, not whether some feature is switched on: see [CallFeatureButton] for
/// that.
enum CallControlTone {
  /// An affirmative action. Answering a call.
  positive,

  /// The resting tone. A live microphone, a running camera.
  neutral,

  /// A destructive action, or a control the user has turned off. Declining a
  /// call, hanging up, a muted microphone.
  negative,
}

/// A round icon button for the controls a call is built on: the microphone and
/// camera toggles, and answering, declining and leaving.
///
/// Use [CallFeatureButton] instead for anything that is off by default and
/// merely prominent when on — screen sharing, closed captions, recording, or a
/// side panel.
///
/// {@tool snippet}
///
/// ```dart
/// CallControlButton(
///   icon: Icon(context.streamIcons.voiceFill),
///   tone: isMuted ? .negative : .neutral,
///   onPressed: () => call.setMicrophoneEnabled(enabled: isMuted),
/// )
/// ```
/// {@end-tool}
class CallControlButton extends StatelessWidget {
  /// Creates a new instance of [CallControlButton].
  const CallControlButton({
    super.key,
    required this.icon,
    this.tone = .neutral,
    this.badge,
    this.onPressed,
    this.tooltip,
    this.isSelected,
    this.themeStyle,
  });

  /// The icon of the button.
  final Widget icon;

  /// What pressing this button means.
  final CallControlTone tone;

  /// The badge on the button's top-end corner.
  ///
  /// A [CallControlErrorBadge] marks a control the user should look at — a
  /// microphone permission that was refused, a camera that failed to start —
  /// and is independent of [tone] and of whether the button can be pressed. A
  /// [CallControlNotificationBadge] shows a count, such as the people in a
  /// call. A button that simply cannot be used right now takes a null
  /// [onPressed] instead.
  final CallControlBadge? badge;

  /// The callback to invoke when the user taps on the button.
  ///
  /// Null renders the button disabled.
  final VoidCallback? onPressed;

  /// The message shown when the button is long-pressed or hovered.
  final String? tooltip;

  /// Whether the button draws its selected state, such as while a menu it
  /// opened is showing.
  ///
  /// Null for a button without a selected state, which is then not announced
  /// as selected or unselected. Not for a feature that is on:
  /// [CallFeatureButton] draws that.
  final bool? isSelected;

  /// Overrides handed to this button alone.
  ///
  /// Resolved after the ambient [StreamButtonTheme], so it reaches this button
  /// without restyling every other control around it. A nested
  /// [StreamButtonTheme] would not compose the same way: only the nearest one
  /// is read.
  final StreamButtonThemeStyle? themeStyle;

  @override
  Widget build(BuildContext context) {
    final button = StreamCallButtonBadge(
      badge: badge,
      child: StreamButton.icon(
        icon: icon,
        onPressed: onPressed,
        tooltip: tooltip,
        isSelected: isSelected,
        themeStyle: themeStyle,
        style: switch (tone) {
          .positive => .primary,
          .neutral => .secondary,
          .negative => .destructive,
        },
      ),
    );

    // There is no success button style in the design system, and answering
    // has to read as an answer rather than as an accent, so `positive`
    // repaints the primary background. No other tone uses primary, so no
    // other tone overrides the app's theme.
    if (tone != CallControlTone.positive) return button;

    return StreamButtonTheme(
      data: .new(
        primary: .new(
          solid: .new(
            backgroundColor: .all(context.streamColorScheme.accentSuccess),
          ),
        ),
      ),
      child: button,
    );
  }
}
