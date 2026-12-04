// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'package:flutter/material.dart';
import 'package:stream_video_filters/stream_video_filters.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../utils/consts.dart';
import '../../utils/feedback_dialog.dart';
import 'background_filters_menu_item.dart';
import 'connection_failure_section.dart';

/// What the control bar already carries at a given width.
///
/// The more menu offers a control only where this says the bar does not, so
/// each one is reachable exactly once. It mirrors the layouts `CallScreen`
/// gives `CallControlBar`, and has to move with them.
extension on StreamScreenSize {
  /// The bar's reaction button, and with it raising a hand.
  bool get hasReactions => isLarge;

  bool get hasClosedCaptions => isLarge;

  bool get hasStats => isLarge;

  bool get hasRecording => isLarge;

  /// Screen sharing survives into the medium bar; only a phone drops it.
  bool get hasScreenShare => !isSmall;

  /// The carets on the microphone and camera split buttons, which are plain
  /// round buttons on a phone.
  bool get hasDevicePickers => !isSmall;
}

/// The call's overflow menu.
///
/// A bottom sheet on Android and iOS and an anchored menu elsewhere, both
/// through [StreamAdaptiveMenuAnchor]. Its contents follow the window size:
/// anything the control bar already shows at this width is left out, and
/// anything the bar drops at this width is picked up here.
class CallMoreMenu extends StatefulWidget {
  const CallMoreMenu({
    required this.call,
    required this.devices,
    required this.icon,
    this.screenShareConstraints,
    this.onStatsPressed,
    this.snackbarMessenger,
    super.key,
  });

  final Call call;

  /// The screen's device controller — the same one behind the split buttons'
  /// carets, so the menu and the carets never disagree about what is in use.
  final StreamMediaDevicesController devices;

  /// The glyph on the button that opens the menu.
  final IconData icon;

  final ScreenShareConstraints? screenShareConstraints;

  final VoidCallback? onStatsPressed;

  /// Shows the menu's confirmations above the control bar.
  final StreamSnackbarMessenger? snackbarMessenger;

  @override
  State<CallMoreMenu> createState() => _CallMoreMenuState();
}

class _CallMoreMenuState extends State<CallMoreMenu> {
  /// Resolved asynchronously, so the strip is absent on the first frame.
  bool _effectsSupported = false;

  @override
  void initState() {
    super.initState();
    StreamVideoFilters.isSupported().then((supported) {
      if (mounted) setState(() => _effectsSupported = supported);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Both sources feed the menu's rows, and both have to be watched here
    // rather than inside it: the sheet presentation builds its body once, on a
    // route, so what it is handed at open time is what it shows.
    return ListenableBuilder(
      listenable: widget.devices,
      builder: (context, _) => StreamBuilder<CallState>(
        stream: widget.call.state,
        initialData: widget.call.state.value,
        builder: (context, snapshot) {
          final state = snapshot.data ?? widget.call.state.value;

          return StreamAdaptiveMenuAnchor(
            title: 'More',
            // The control bar runs along the bottom of the call.
            direction: VerticalDirection.up,
            sections: _sections(context, state),
            builder: (context, handle, _) => CallFeatureButton(
              icon: Icon(widget.icon),
              tooltip: 'More',
              selected: handle.isOpen,
              onPressed: handle.toggle,
            ),
          );
        },
      ),
    );
  }

  List<StreamMenuSection> _sections(BuildContext context, CallState state) {
    final size = context.streamScreenSize;

    return [
      if (!size.hasReactions)
        StreamMenuSection(
          content: (context, handle) => StreamCallReactionPicker(
            call: widget.call,
            onReactionSent: handle.close,
          ),
        ),
      if (_effectsSupported)
        StreamMenuSection(
          // No handle: the strip stays open so several filters can be tried.
          content: (context, _) => BackgroundFiltersMenuItem(call: widget.call),
        ),
      StreamMenuSection(entries: _actions(context, state, size)),
      if (!size.hasDevicePickers)
        ...[
          ...widget.devices.audioSections(context),
          ...widget.devices.videoSections(context),
        ].map(_folded),
      if (!kIsProd) ..._developerSections(context, state),
    ];
  }

  /// The same section, folded away until its heading is pressed.
  ///
  /// The device lists are the long tail of the menu on a phone, where they are
  /// the only way to pick a microphone.
  static StreamMenuSection _folded(StreamMenuSection section) =>
      StreamMenuSection(
        heading: section.heading,
        entries: section.entries,
        content: section.content,
        collapsible: true,
      );

  List<StreamMenuEntry> _actions(
    BuildContext context,
    CallState state,
    StreamScreenSize size,
  ) {
    final icons = context.streamIcons;
    final call = widget.call;
    final sharing = state.localParticipant?.isScreenShareEnabled ?? false;

    return [
      // Absent where the call or the client is not configured for it, rather
      // than offered as a switch that does nothing.
      if (state.settings.audio.noiseCancellation?.mode !=
              FeatureActivationMode.disabled &&
          call.isAudioProcessorConfigured)
        StreamMenuEntry(
          label: 'Noise cancellation',
          leading: Icon(icons.audio),
          trailing: _OnOff(on: state.isAudioProcessing),
          // Leaves the menu up: the row reports the state the press changes,
          // and closing over it would hide the answer.
          closeOnActivate: false,
          onSelected: () => state.isAudioProcessing
              ? call.stopAudioProcessing()
              : call.startAudioProcessing(),
        ),
      if (!size.hasClosedCaptions &&
          state.settings.transcription.closedCaptionMode !=
              ClosedCaptionSettingsMode.disabled)
        StreamMenuEntry(
          label: 'Closed captions',
          leading: Icon(icons.captionFill),
          trailing: _OnOff(on: state.isCaptioning),
          closeOnActivate: false,
          onSelected: () => state.isCaptioning
              ? call.stopClosedCaptions()
              : call.startClosedCaptions(),
        ),
      if (!size.hasScreenShare)
        StreamMenuEntry(
          label: 'Screen share',
          leading: Icon(icons.presentMobileFill),
          trailing: _OnOff(on: sharing),
          // This state's context rather than the row's: the menu closes
          // before the callback runs, and on desktop the action still has a
          // picker to put on screen.
          onSelected: () => toggleScreenShare(
            this.context,
            call: call,
            enabled: !sharing,
            constraints: widget.screenShareConstraints,
            desktopScreenPickerType: DesktopScreenSharePickerType.system,
          ),
        ),
      if (!size.hasRecording)
        StreamMenuEntry(
          label: 'Record call',
          leading: Icon(
            state.isRecording ? icons.recordingStopFill : icons.recordingFill,
          ),
          trailing: _OnOff(on: state.isRecording),
          closeOnActivate: false,
          onSelected: () =>
              state.isRecording ? call.stopRecording() : call.startRecording(),
        ),
      if (!size.hasStats)
        StreamMenuEntry(
          label: 'Stats',
          leading: Icon(icons.statsFill),
          onSelected: widget.onStatsPressed,
        ),
    ];
  }

  List<StreamMenuSection> _developerSections(
    BuildContext context,
    CallState state,
  ) {
    final icons = context.streamIcons;
    final quality = widget.call.incomingVideoQuality;

    return [
      StreamMenuSection(
        heading: 'Developer options',
        collapsible: true,
        entries: [
          StreamMenuEntry(
            label: 'Provide feedback',
            leading: Icon(icons.questionCircleFill),
            onSelected: () => showFeedbackDialog(context, call: widget.call),
          ),
        ],
      ),
      StreamMenuSection(
        heading: 'Incoming video quality',
        collapsible: true,
        entries: [
          for (final value in IncomingVideoQuality.values)
            StreamMenuEntry(
              label: value.label(context),
              selected: value == quality,
              onSelected: () => widget.call.setIncomingVideoQuality(value),
            ),
        ],
      ),
      connectionFailureSection(
        widget.call,
        messenger: widget.snackbarMessenger,
      ),
    ];
  }
}

/// The value a toggle row reports, accented while it is on.
class _OnOff extends StatelessWidget {
  const _OnOff({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final colors = context.streamColorScheme;

    return Text(
      on ? 'On' : 'Off',
      style: context.streamTextTheme.captionDefault.copyWith(
        color: on ? colors.accentSuccess : colors.textSecondary,
      ),
    );
  }
}
