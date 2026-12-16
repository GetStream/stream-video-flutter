import 'package:material_ui/material_ui.dart';

import '../../stream_video_flutter.dart';

/// Widget that represents a call control option.
@Deprecated(
  'Use CallControlButton for the microphone, camera, answer, decline '
  'and leave controls, or CallFeatureButton for a feature that is off '
  'by default and prominent when on. Both are built on the design '
  "system's StreamButton and take their colours from the theme rather "
  'than from per-instance parameters.',
)
class CallControlOption extends StatelessWidget {
  /// Creates a new instance of [CallControlOption].
  @Deprecated(
    'Use CallControlButton or CallFeatureButton instead. See the CHANGELOG '
    'for the mapping.',
  )
  const CallControlOption({
    super.key,
    required this.icon,
    this.iconColor,
    this.disabledIconColor,
    this.elevation,
    this.backgroundColor,
    this.disabledBackgroundColor,
    this.shape,
    this.padding,
    this.onPressed,
  });

  /// The icon of the call control option.
  final Widget icon;

  /// The color of the icon of the call control option.
  final Color? iconColor;

  /// The color of the icon of the call control option when it is disabled.
  final Color? disabledIconColor;

  /// The elevation of the call control option.
  final double? elevation;

  /// The background color of the call control option.
  final Color? backgroundColor;

  /// The background color of the call control option when it is disabled.
  final Color? disabledBackgroundColor;

  /// The shape of the call control option.
  final OutlinedBorder? shape;

  /// The padding applied to the call control option.
  final EdgeInsetsGeometry? padding;

  /// The callback to invoke when the user taps on the call control option.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = StreamCallControlsTheme.of(context);

    Color? iconColor;
    if (onPressed != null) {
      iconColor = this.iconColor ?? theme.optionIconColor;
    } else {
      iconColor = disabledIconColor ?? theme.inactiveOptionIconColor;
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: elevation ?? theme.optionElevation,
        backgroundColor: backgroundColor ?? theme.optionBackgroundColor,
        shape: shape ?? theme.optionShape,
        padding: padding ?? theme.optionPadding,
        visualDensity: VisualDensity.comfortable,
        disabledBackgroundColor:
            disabledBackgroundColor ?? theme.inactiveOptionBackgroundColor,
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          color: iconColor,
        ),
        child: icon,
      ),
    );
  }
}
