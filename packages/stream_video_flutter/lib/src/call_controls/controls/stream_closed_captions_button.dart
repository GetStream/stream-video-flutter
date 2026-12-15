import 'package:material_ui/material_ui.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// A call control that turns closed captions on and off.
class StreamClosedCaptionsButton extends StatelessWidget {
  /// Creates a new instance of [StreamClosedCaptionsButton].
  const StreamClosedCaptionsButton({
    super.key,
    required this.call,
    this.enabledClosedCaptionIcon,
    this.disabledClosedCaptionIcon,
  });

  /// Represents a call.
  final Call call;

  /// The icon that is shown when the closed caption is enabled.
  ///
  /// Defaults to `context.streamIcons.captionFill`.
  final IconData? enabledClosedCaptionIcon;

  /// The icon that is shown when the closed caption is disabled.
  ///
  /// Defaults to `context.streamIcons.captionFill`.
  final IconData? disabledClosedCaptionIcon;

  static bool _isCaptioning(CallState state) => state.isCaptioning;

  @override
  Widget build(BuildContext context) {
    final icons = context.streamIcons;

    return PartialCallStateBuilder<bool>(
      call: call,
      selector: _isCaptioning,
      builder: (_, enabled) => CallFeatureButton(
        // The design system has one caption glyph: whether captions are on is
        // carried by the selected state, not by a second icon.
        icon: Icon(
          enabled
              ? enabledClosedCaptionIcon ?? icons.captionFill
              : disabledClosedCaptionIcon ?? icons.captionFill,
        ),
        tooltip: context.translations.callControlsToggleCaptions,
        selected: enabled,
        onPressed: () {
          if (!enabled) {
            call.startClosedCaptions();
          } else {
            call.stopClosedCaptions();
          }
        },
      ),
    );
  }
}

/// ToggleClosedCaptionsOption is [StreamClosedCaptionsButton] now.
@Deprecated(
  'ToggleClosedCaptionsOption is StreamClosedCaptionsButton now, matching the rest of the '
  'call controls. Will be removed in the next major version.',
)
typedef ToggleClosedCaptionsOption = StreamClosedCaptionsButton;
