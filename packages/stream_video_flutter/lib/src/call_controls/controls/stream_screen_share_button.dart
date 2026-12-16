import 'package:material_ui/material_ui.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// A call control that starts and stops screen sharing
class StreamScreenShareButton extends StatelessWidget {
  /// Creates a new instance of [StreamScreenShareButton].
  const StreamScreenShareButton({
    super.key,
    required this.call,
    this.localParticipant,
    this.enabledScreenShareIcon,
    this.disabledScreenShareIcon,
    this.screenShareConstraints,
    this.screenSharingNotificationOptionsBuilder,
    this.desktopScreenSelectorBuilder,
    this.desktopScreenPickerType = DesktopScreenSharePickerType.inApp,
  });

  /// Represents a call.
  final Call call;

  /// The current local participant.
  /// If provided this [localParticipant] will be used, otherwise the localParticipant of the [call] will be used.
  final CallParticipantState? localParticipant;

  /// The icon that is shown when the screen sharing is enabled.
  ///
  /// Defaults to `context.streamPresentIcon`.
  final IconData? enabledScreenShareIcon;

  /// The icon that is shown when the screen sharing is disabled.
  ///
  /// Defaults to `context.streamPresentIcon`.
  final IconData? disabledScreenShareIcon;

  /// Constraints for screen sharing
  final ScreenShareConstraints? screenShareConstraints;

  /// Builds the foreground-service notification shown while sharing.
  ///
  /// Android only, and read by the screen-sharing plugin rather than by this
  /// widget.
  final NotificationOptionsBuilder? screenSharingNotificationOptionsBuilder;

  /// Builds the picker that chooses which screen or window to share.
  ///
  /// Desktop only, where the platform offers no chooser of its own. Null uses
  /// the built-in selector.
  final DesktopScreenSelectorBuilder? desktopScreenSelectorBuilder;

  /// Which picker chooses what to share on desktop.
  ///
  /// [DesktopScreenSharePickerType.system] uses the picker of the operating system
  /// where [isDesktopSystemContentPickerSupported] is true, and falls back to the
  /// selector from [desktopScreenSelectorBuilder] everywhere else.
  final DesktopScreenSharePickerType desktopScreenPickerType;

  static bool _isScreenShareEnabled(CallState state) =>
      state.localParticipant?.isScreenShareEnabled ?? false;

  @override
  Widget build(BuildContext context) {
    final presentIcon = context.streamPresentIcon;

    Widget buildContent(bool enabled) => CallFeatureButton(
      // One glyph in both states: a live screen share is marked by the
      // selected accent, not by a different picture.
      icon: Icon(
        enabled
            ? enabledScreenShareIcon ?? presentIcon
            : disabledScreenShareIcon ?? presentIcon,
      ),
      tooltip: context.translations.callControlsToggleScreenShare,
      selected: enabled,
      onPressed: () => toggleScreenShare(
        context,
        call: call,
        enabled: !enabled,
        constraints: screenShareConstraints,
        desktopScreenSelectorBuilder: desktopScreenSelectorBuilder,
        desktopScreenPickerType: desktopScreenPickerType,
      ),
    );

    if (localParticipant != null) {
      return buildContent(localParticipant!.isScreenShareEnabled);
    }

    return PartialCallStateBuilder<bool>(
      call: call,
      selector: _isScreenShareEnabled,
      builder: (_, enabled) => buildContent(enabled),
    );
  }
}

/// ToggleScreenShareOption is [StreamScreenShareButton] now.
@Deprecated(
  'ToggleScreenShareOption is StreamScreenShareButton now, matching the rest of the '
  'call controls. Will be removed in the next major version.',
)
typedef ToggleScreenShareOption = StreamScreenShareButton;
