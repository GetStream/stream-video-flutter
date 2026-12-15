// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// Shows the quality other participants' video is received at, and opens a
/// menu to pick another.
///
/// Follows [call]'s [IncomingVideoQuality], so it stays in step with anything
/// else that sets it, such as [StreamDeviceSettings].
class StreamIncomingVideoQualityButton extends StatefulWidget {
  /// Creates an incoming video quality button.
  const StreamIncomingVideoQualityButton({
    super.key,
    required this.call,
    this.menuDirection = .down,
  });

  /// The call whose incoming video quality is shown and set.
  final Call call;

  /// Which way the menu opens. A button along the bottom of the screen opens
  /// it upwards.
  final VerticalDirection menuDirection;

  @override
  State<StreamIncomingVideoQualityButton> createState() =>
      _StreamIncomingVideoQualityButtonState();
}

class _StreamIncomingVideoQualityButtonState
    extends State<StreamIncomingVideoQualityButton> {
  static final _logger = taggedLogger(tag: 'SV:IncomingVideoQualityButton');

  late Stream<IncomingVideoQuality> _quality =
      widget.call.incomingVideoQualityStream;

  @override
  void didUpdateWidget(StreamIncomingVideoQualityButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.call != widget.call) {
      _quality = widget.call.incomingVideoQualityStream;
    }
  }

  Future<void> _setQuality(IncomingVideoQuality quality) async {
    final result = await widget.call.setIncomingVideoQuality(quality);
    if (result case Failure(:final error)) {
      // The quality is kept, and applies with the next subscription update.
      final status = widget.call.state.value.status;
      if (status.isReconnecting || status.isMigrating) {
        _logger.i(
          () => 'Incoming video quality not sent while reconnecting: $error',
        );
      } else {
        _logger.e(() => 'Setting the incoming video quality failed: $error');
      }
    }
  }

  IconData _caret(BuildContext context, {required bool isOpen}) {
    final icons = context.streamIcons;
    // Points where the menu will appear, and back at the button while it is
    // open.
    return switch ((widget.menuDirection, isOpen)) {
      (.down, false) => icons.caretDown,
      (.down, true) => icons.caretUp,
      (.up, false) => icons.caretUp,
      (.up, true) => icons.caretDown,
    };
  }

  /// The horizontal room a padded tap target gives the round icon buttons
  /// beside this one, which this wider button does not get on its own.
  EdgeInsets _tapTargetInset(BuildContext context) {
    final padded =
        Theme.of(context).materialTapTargetSize == MaterialTapTargetSize.padded;
    if (!padded) return EdgeInsets.zero;

    final inset =
        (kMinInteractiveDimension - StreamButtonSize.medium.value) / 2;
    return EdgeInsets.symmetric(horizontal: math.max(0, inset));
  }

  @override
  Widget build(BuildContext context) {
    final call = widget.call;
    final translations = context.translations;

    return StreamBuilder<IncomingVideoQuality>(
      stream: _quality,
      initialData: call.incomingVideoQuality,
      builder: (context, snapshot) {
        final quality = snapshot.data ?? IncomingVideoQuality.auto;

        return StreamAdaptiveMenuAnchor(
          title: translations.deviceSettingsIncomingVideoQuality,
          direction: widget.menuDirection,
          sections: [
            StreamMenuSection(
              entries: [
                for (final value in IncomingVideoQuality.values)
                  StreamMenuEntry(
                    label: value.label(context),
                    selected: value == quality,
                    onSelected: () => _setQuality(value),
                  ),
              ],
            ),
          ],
          builder: (context, menu, _) => Padding(
            padding: _tapTargetInset(context),
            child: Tooltip(
              message: translations.deviceSettingsIncomingVideoQuality,
              child: StreamButton(
                style: StreamButtonStyle.secondary,
                iconLeft: Icon(context.streamIcons.slidersFill),
                iconRight: Icon(_caret(context, isOpen: menu.isOpen)),
                isSelected: menu.isOpen,
                onPressed: menu.toggle,
                child: Text(quality.shortLabel(context)),
              ),
            ),
          ),
        );
      },
    );
  }
}
