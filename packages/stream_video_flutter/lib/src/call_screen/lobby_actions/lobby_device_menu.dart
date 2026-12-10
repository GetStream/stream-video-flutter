// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'package:flutter/widgets.dart';

import '../../../stream_video_flutter.dart';
import '../../l10n/localization_extension.dart';

/// Builds the device menu the lobby's audio and camera controls share.
///
/// Both the caret of a split button and the body of a select input open the
/// same sections over the same [StreamMediaDevicesController], which is what
/// keeps the two in step: picking a microphone in one is immediately visible
/// in the other.
extension LobbyDeviceMenus on StreamMediaDevicesController {
  /// The microphone group, plus a speaker group where the platform has one.
  List<StreamMenuSection> audioSections(BuildContext context) => [
    ...microphoneSections(context),
    ...speakerSections(context),
  ];

  /// The microphone group.
  List<StreamMenuSection> microphoneSections(BuildContext context) => [
    if (audioInputs.isNotEmpty)
      StreamMenuSection(
        heading: context.translations.lobbyMicrophoneSection,
        entries: _options(
          context,
          devices: audioInputs,
          selected: selectedAudioInput,
          onSelected: selectAudioInput,
        ),
      ),
  ];

  /// The speaker group, where the platform has one.
  List<StreamMenuSection> speakerSections(BuildContext context) => [
    // Android routes audio itself and names no outputs; iOS names only the
    // earpiece RtcMediaDeviceNotifier synthesises. Built only where there is
    // something to pick from — see StreamMediaDevicesController.audioOutputs.
    if (audioOutputs.isNotEmpty)
      StreamMenuSection(
        heading: context.translations.lobbySpeakerSection,
        entries: _options(
          context,
          devices: audioOutputs,
          selected: selectedAudioOutput,
          onSelected: selectAudioOutput,
        ),
      ),
  ];

  /// The camera group.
  List<StreamMenuSection> videoSections(BuildContext context) => [
    if (videoInputs.isNotEmpty)
      StreamMenuSection(
        heading: context.translations.lobbyCameraSection,
        entries: _options(
          context,
          devices: videoInputs,
          selected: selectedVideoInput,
          onSelected: selectVideoInput,
        ),
      ),
  ];

  List<StreamMenuEntry> _options(
    BuildContext context, {
    required List<RtcMediaDevice> devices,
    required RtcMediaDevice? selected,
    required ValueChanged<RtcMediaDevice?> onSelected,
  }) => [
    // "Default" means "let the platform pick". A section is only built
    // where there is something to pick from, so this is never the lone entry
    // in a menu that cannot do anything — and it is left out entirely where
    // the controller has no way to hand the choice back, as an in-call one
    // does not, rather than offering a row that moves the radio button and
    // changes nothing.
    if (supportsSystemDefault)
      StreamMenuEntry(
        label: context.translations.defaultDevice,
        selected: selected == null,
        onSelected: () => onSelected(null),
      ),
    for (final device in devices)
      StreamMenuEntry(
        // A device the platform will not name is still pickable; its id is
        // the only handle there is.
        label: device.label.isNotEmpty ? device.label : device.id,
        selected: device.id == selected?.id,
        onSelected: () => onSelected(device),
      ),
  ];
}
