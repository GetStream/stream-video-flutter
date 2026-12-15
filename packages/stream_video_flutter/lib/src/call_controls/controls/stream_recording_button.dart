import 'package:material_ui/material_ui.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// A call control that starts and stops recording.
class StreamRecordingButton extends StatelessWidget {
  /// Creates a new instance of [StreamRecordingButton].
  const StreamRecordingButton({
    super.key,
    required this.call,
    this.enabledRecordingIcon,
    this.disabledRecordingIcon,
  });

  /// Represents a call.
  final Call call;

  /// The icon that is shown when the recording is enabled.
  ///
  /// Defaults to `context.streamIcons.recordingStopFill`.
  final IconData? enabledRecordingIcon;

  /// The icon that is shown when the recording is disabled.
  ///
  /// Defaults to `context.streamIcons.recordingFill`.
  final IconData? disabledRecordingIcon;

  static bool _isRecording(CallState state) => state.isRecording;

  @override
  Widget build(BuildContext context) {
    final icons = context.streamIcons;

    return PartialCallStateBuilder<bool>(
      call: call,
      selector: _isRecording,
      builder: (_, enabled) => CallFeatureButton(
        icon: Icon(
          enabled
              ? enabledRecordingIcon ?? icons.recordingStopFill
              : disabledRecordingIcon ?? icons.recordingFill,
        ),
        tooltip: context.translations.callControlsToggleRecording,
        selected: enabled,
        tone: .destructive,
        onPressed: () {
          if (!enabled) {
            call.startRecording();
          } else {
            call.stopRecording();
          }
        },
      ),
    );
  }
}

/// ToggleRecordingOption is [StreamRecordingButton] now.
@Deprecated(
  'ToggleRecordingOption is StreamRecordingButton now, matching the rest of the '
  'call controls. Will be removed in the next major version.',
)
typedef ToggleRecordingOption = StreamRecordingButton;
