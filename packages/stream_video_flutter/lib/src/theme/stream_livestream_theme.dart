// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../stream_video_flutter.dart';

/// Defines default property values for [StreamLivestreamThemeData] widgets.
@immutable
class StreamLivestreamThemeData with Diagnosticable {
  /// Creates a new instance of [StreamLivestreamThemeData].
  const StreamLivestreamThemeData({
    @Deprecated('Not read by any widget.')
    this.playIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    @Deprecated('Not read by any widget.')
    this.pauseIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    @Deprecated('Not read by any widget.') this.playPauseIconSize = 64.0,
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamLiveIndicatorThemeData instead.',
    )
    this.liveButtonColor = const Color(0xff0066f5),
    @Deprecated('Not read by any widget.')
    this.backstageButtonColor = Colors.red,
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamLiveIndicatorThemeData instead.',
    )
    this.callStateButtonTextStyle = const TextStyle(
      color: Colors.white,
    ),
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamSpectatorsIndicatorThemeData instead.',
    )
    this.participantCountTextStyle = const TextStyle(
      color: Colors.white,
    ),
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamCallDurationBadgeThemeData instead.',
    )
    this.durationTextStyle = const TextStyle(
      color: Colors.white,
    ),
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    this.backstageTextStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    ),
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    this.backstageCounterTextStyle = const TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    ),
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    this.backstageParticipantsTextStyle = const TextStyle(
      fontSize: 16,
      color: Colors.white54,
    ),
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    this.liveEndedTextStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    ),
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    this.liveEndedRecordingsTextStyle = const TextStyle(
      fontSize: 16,
      color: Colors.white54,
    ),
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamSpectatorsIndicatorThemeData instead.',
    )
    this.participantIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    this.speakerEnabledIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    this.speakerDisabledIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    this.expandIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    this.contractIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    this.hostsGridPadding = const EdgeInsets.all(4),
    this.hostsGridMainAxisSpacing = 4,
    this.hostsGridCrossAxisSpacing = 4,
  });

  /// The icon theme for the play icon for playing the livestream
  @Deprecated('Not read by any widget.')
  final IconThemeData playIconTheme;

  /// The icon theme for the pause icon for pausing the livestream
  @Deprecated('Not read by any widget.')
  final IconThemeData pauseIconTheme;

  /// The size of the play/pause icon
  @Deprecated('Not read by any widget.')
  final double playPauseIconSize;

  /// The color of the "live" button on the control bar
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamLiveIndicatorThemeData instead.',
  )
  final Color liveButtonColor;

  /// The color of the "backstage" button on the control bar
  @Deprecated('Not read by any widget.')
  final Color backstageButtonColor;

  /// The [TextStyle] for the live/backstage button
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamLiveIndicatorThemeData instead.',
  )
  final TextStyle callStateButtonTextStyle;

  /// The [TextStyle] for the participant count
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamSpectatorsIndicatorThemeData instead.',
  )
  final TextStyle participantCountTextStyle;

  /// The [TextStyle] for the backstage text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  final TextStyle backstageTextStyle;

  /// The [TextStyle] for the backstage counter
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  final TextStyle backstageCounterTextStyle;

  /// The [TextStyle] for the backstage participants text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  final TextStyle backstageParticipantsTextStyle;

  /// The [TextStyle] for the live ended text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  final TextStyle liveEndedTextStyle;

  /// The [TextStyle] for the live ended recordings text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  final TextStyle liveEndedRecordingsTextStyle;

  /// The [TextStyle] for the duration count
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamCallDurationBadgeThemeData instead.',
  )
  final TextStyle durationTextStyle;

  /// The icon theme for the participant icon
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamSpectatorsIndicatorThemeData instead.',
  )
  final IconThemeData participantIconTheme;

  /// The icon theme for the speaker icon on the control bar while the
  /// stream's audio is playing.
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  final IconThemeData speakerEnabledIconTheme;

  /// The icon theme for the speaker icon on the control bar while the
  /// stream's audio is muted.
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  final IconThemeData speakerDisabledIconTheme;

  /// The icon theme for the expand icon on the control bar
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  final IconThemeData expandIconTheme;

  /// The icon theme for the contract icon on the control bar
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  final IconThemeData contractIconTheme;

  /// The padding between the hosts in the grid layout.
  final EdgeInsets hostsGridPadding;

  /// Main axis spacing between the hosts in the grid layout.
  final double hostsGridMainAxisSpacing;

  /// Cross axis spacing between the hosts in the grid layout.
  final double hostsGridCrossAxisSpacing;

  /// Creates a copy of this object with the given fields replaced with the
  /// new values.
  StreamLivestreamThemeData copyWith({
    IconThemeData? playIconTheme,
    IconThemeData? pauseIconTheme,
    double? playPauseIconSize,
    Color? liveButtonColor,
    Color? backstageButtonColor,
    TextStyle? callStateButtonTextStyle,
    TextStyle? participantCountTextStyle,
    TextStyle? durationTextStyle,
    TextStyle? backstageTextStyle,
    TextStyle? backstageCounterTextStyle,
    TextStyle? backstageParticipantsTextStyle,
    TextStyle? liveEndedTextStyle,
    TextStyle? liveEndedRecordingsTextStyle,
    IconThemeData? participantIconTheme,
    IconThemeData? speakerEnabledIconTheme,
    IconThemeData? speakerDisabledIconTheme,
    IconThemeData? expandIconTheme,
    IconThemeData? contractIconTheme,
    EdgeInsets? hostsGridPadding,
    double? hostsGridMainAxisSpacing,
    double? hostsGridCrossAxisSpacing,
  }) {
    return StreamLivestreamThemeData(
      playIconTheme: playIconTheme ?? this.playIconTheme,
      pauseIconTheme: pauseIconTheme ?? this.pauseIconTheme,
      playPauseIconSize: playPauseIconSize ?? this.playPauseIconSize,
      liveButtonColor: liveButtonColor ?? this.liveButtonColor,
      backstageButtonColor: backstageButtonColor ?? this.backstageButtonColor,
      callStateButtonTextStyle:
          callStateButtonTextStyle ?? this.callStateButtonTextStyle,
      participantCountTextStyle:
          participantCountTextStyle ?? this.participantCountTextStyle,
      durationTextStyle: durationTextStyle ?? this.durationTextStyle,
      backstageTextStyle: backstageTextStyle ?? this.backstageTextStyle,
      backstageCounterTextStyle:
          backstageCounterTextStyle ?? this.backstageCounterTextStyle,
      backstageParticipantsTextStyle:
          backstageParticipantsTextStyle ?? this.backstageParticipantsTextStyle,
      liveEndedTextStyle: liveEndedTextStyle ?? this.liveEndedTextStyle,
      liveEndedRecordingsTextStyle:
          liveEndedRecordingsTextStyle ?? this.liveEndedRecordingsTextStyle,
      participantIconTheme: participantIconTheme ?? this.participantIconTheme,
      speakerEnabledIconTheme:
          speakerEnabledIconTheme ?? this.speakerEnabledIconTheme,
      speakerDisabledIconTheme:
          speakerDisabledIconTheme ?? this.speakerDisabledIconTheme,
      expandIconTheme: expandIconTheme ?? this.expandIconTheme,
      contractIconTheme: contractIconTheme ?? this.contractIconTheme,
      hostsGridPadding: hostsGridPadding ?? this.hostsGridPadding,
      hostsGridMainAxisSpacing:
          hostsGridMainAxisSpacing ?? this.hostsGridMainAxisSpacing,
      hostsGridCrossAxisSpacing:
          hostsGridCrossAxisSpacing ?? this.hostsGridCrossAxisSpacing,
    );
  }

  /// Linearly interpolate between two [StreamLivestreamThemeData] themes.
  ///
  /// All the properties must be non-null.
  StreamLivestreamThemeData lerp(
    StreamLivestreamThemeData other,
    double t,
  ) {
    return StreamLivestreamThemeData(
      playIconTheme: IconThemeData.lerp(playIconTheme, other.playIconTheme, t),
      pauseIconTheme: IconThemeData.lerp(
        pauseIconTheme,
        other.pauseIconTheme,
        t,
      ),
      playPauseIconSize: lerpDouble(
        playPauseIconSize,
        other.playPauseIconSize,
        t,
      )!,
      liveButtonColor: Color.lerp(liveButtonColor, other.liveButtonColor, t)!,
      backstageButtonColor: Color.lerp(
        backstageButtonColor,
        other.backstageButtonColor,
        t,
      )!,
      callStateButtonTextStyle: TextStyle.lerp(
        callStateButtonTextStyle,
        other.callStateButtonTextStyle,
        t,
      )!,
      participantCountTextStyle: TextStyle.lerp(
        participantCountTextStyle,
        other.participantCountTextStyle,
        t,
      )!,
      durationTextStyle: TextStyle.lerp(
        durationTextStyle,
        other.durationTextStyle,
        t,
      )!,
      backstageTextStyle: TextStyle.lerp(
        backstageTextStyle,
        other.backstageTextStyle,
        t,
      )!,
      backstageCounterTextStyle: TextStyle.lerp(
        backstageCounterTextStyle,
        other.backstageCounterTextStyle,
        t,
      )!,
      backstageParticipantsTextStyle: TextStyle.lerp(
        backstageParticipantsTextStyle,
        other.backstageParticipantsTextStyle,
        t,
      )!,
      liveEndedTextStyle: TextStyle.lerp(
        liveEndedTextStyle,
        other.liveEndedTextStyle,
        t,
      )!,
      liveEndedRecordingsTextStyle: TextStyle.lerp(
        liveEndedRecordingsTextStyle,
        other.liveEndedRecordingsTextStyle,
        t,
      )!,
      participantIconTheme: IconThemeData.lerp(
        participantIconTheme,
        other.participantIconTheme,
        t,
      ),
      speakerEnabledIconTheme: IconThemeData.lerp(
        speakerEnabledIconTheme,
        other.speakerEnabledIconTheme,
        t,
      ),
      speakerDisabledIconTheme: IconThemeData.lerp(
        speakerDisabledIconTheme,
        other.speakerDisabledIconTheme,
        t,
      ),
      expandIconTheme: IconThemeData.lerp(
        expandIconTheme,
        other.expandIconTheme,
        t,
      ),
      contractIconTheme: IconThemeData.lerp(
        contractIconTheme,
        other.contractIconTheme,
        t,
      ),
      hostsGridPadding: EdgeInsets.lerp(
        hostsGridPadding,
        other.hostsGridPadding,
        t,
      )!,
      hostsGridMainAxisSpacing: lerpDouble(
        hostsGridMainAxisSpacing,
        other.hostsGridMainAxisSpacing,
        t,
      )!,
      hostsGridCrossAxisSpacing: lerpDouble(
        hostsGridCrossAxisSpacing,
        other.hostsGridCrossAxisSpacing,
        t,
      )!,
    );
  }

  @override
  int get hashCode => Object.hashAll([
    playIconTheme,
    pauseIconTheme,
    playPauseIconSize,
    liveButtonColor,
    backstageButtonColor,
    callStateButtonTextStyle,
    participantCountTextStyle,
    durationTextStyle,
    backstageTextStyle,
    backstageCounterTextStyle,
    backstageParticipantsTextStyle,
    liveEndedTextStyle,
    liveEndedRecordingsTextStyle,
    participantIconTheme,
    speakerEnabledIconTheme,
    speakerDisabledIconTheme,
    expandIconTheme,
    contractIconTheme,
    hostsGridPadding,
    hostsGridMainAxisSpacing,
    hostsGridCrossAxisSpacing,
  ]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is StreamLivestreamThemeData &&
        other.playIconTheme == playIconTheme &&
        other.pauseIconTheme == pauseIconTheme &&
        other.playPauseIconSize == playPauseIconSize &&
        other.liveButtonColor == liveButtonColor &&
        other.backstageButtonColor == backstageButtonColor &&
        other.callStateButtonTextStyle == callStateButtonTextStyle &&
        other.participantCountTextStyle == participantCountTextStyle &&
        other.durationTextStyle == durationTextStyle &&
        other.backstageTextStyle == backstageTextStyle &&
        other.backstageCounterTextStyle == backstageCounterTextStyle &&
        other.backstageParticipantsTextStyle ==
            backstageParticipantsTextStyle &&
        other.liveEndedTextStyle == liveEndedTextStyle &&
        other.liveEndedRecordingsTextStyle == liveEndedRecordingsTextStyle &&
        other.participantIconTheme == participantIconTheme &&
        other.speakerEnabledIconTheme == speakerEnabledIconTheme &&
        other.speakerDisabledIconTheme == speakerDisabledIconTheme &&
        other.expandIconTheme == expandIconTheme &&
        other.contractIconTheme == contractIconTheme &&
        other.hostsGridPadding == hostsGridPadding &&
        other.hostsGridMainAxisSpacing == hostsGridMainAxisSpacing &&
        other.hostsGridCrossAxisSpacing == hostsGridCrossAxisSpacing;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('playIconTheme', playIconTheme))
      ..add(DiagnosticsProperty('pauseIconTheme', pauseIconTheme))
      ..add(DoubleProperty('playPauseIconSize', playPauseIconSize))
      ..add(ColorProperty('liveButtonColor', liveButtonColor))
      ..add(ColorProperty('backstageButtonColor', backstageButtonColor))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'callStateButtonTextStyle',
          callStateButtonTextStyle,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'participantCountTextStyle',
          participantCountTextStyle,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>('durationTextStyle', durationTextStyle),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'backstageTextStyle',
          backstageTextStyle,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'backstageCounterTextStyle',
          backstageCounterTextStyle,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'backstageParticipantsTextStyle',
          backstageParticipantsTextStyle,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'liveEndedTextStyle',
          liveEndedTextStyle,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'liveEndedRecordingsTextStyle',
          liveEndedRecordingsTextStyle,
        ),
      )
      ..add(DiagnosticsProperty('participantIconTheme', participantIconTheme))
      ..add(
        DiagnosticsProperty('speakerEnabledIconTheme', speakerEnabledIconTheme),
      )
      ..add(
        DiagnosticsProperty(
          'speakerDisabledIconTheme',
          speakerDisabledIconTheme,
        ),
      )
      ..add(DiagnosticsProperty('expandIconTheme', expandIconTheme))
      ..add(DiagnosticsProperty('contractIconTheme', contractIconTheme))
      ..add(DiagnosticsProperty('hostsGridPadding', hostsGridPadding))
      ..add(
        DiagnosticsProperty(
          'hostsGridMainAxisSpacing',
          hostsGridMainAxisSpacing,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'hostsGridCrossAxisSpacing',
          hostsGridCrossAxisSpacing,
        ),
      );
  }

  /// Merges one [StreamLivestreamThemeData] with the another.
  StreamLivestreamThemeData merge(StreamLivestreamThemeData? other) {
    if (other == null) return this;
    return copyWith(
      playIconTheme: other.playIconTheme,
      pauseIconTheme: other.pauseIconTheme,
      playPauseIconSize: other.playPauseIconSize,
      liveButtonColor: other.liveButtonColor,
      backstageButtonColor: other.backstageButtonColor,
      callStateButtonTextStyle: other.callStateButtonTextStyle,
      participantCountTextStyle: other.participantCountTextStyle,
      durationTextStyle: other.durationTextStyle,
      backstageTextStyle: other.backstageTextStyle,
      backstageCounterTextStyle: other.backstageCounterTextStyle,
      backstageParticipantsTextStyle: other.backstageParticipantsTextStyle,
      liveEndedTextStyle: other.liveEndedTextStyle,
      liveEndedRecordingsTextStyle: other.liveEndedRecordingsTextStyle,
      participantIconTheme: other.participantIconTheme,
      speakerEnabledIconTheme: other.speakerEnabledIconTheme,
      speakerDisabledIconTheme: other.speakerDisabledIconTheme,
      expandIconTheme: other.expandIconTheme,
      contractIconTheme: other.contractIconTheme,
      hostsGridPadding: other.hostsGridPadding,
      hostsGridMainAxisSpacing: other.hostsGridMainAxisSpacing,
      hostsGridCrossAxisSpacing: other.hostsGridCrossAxisSpacing,
    );
  }
}

/// Applies a call controls theme to descendant [StreamLivestreamThemeData]
/// widgets.
class StreamLivestreamTheme extends InheritedWidget {
  /// Creates a new instance of [StreamLivestreamTheme].
  const StreamLivestreamTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The properties used for all descendant [StreamLivestreamThemeData] widgets.
  final StreamLivestreamThemeData data;

  /// Returns the configuration [data] from the closest
  /// [StreamLivestreamTheme] ancestor. If there is no ancestor,
  /// it returns [StreamVideoTheme.livestreamTheme].
  static StreamLivestreamThemeData of(BuildContext context) {
    final livestreamTheme = context
        .dependOnInheritedWidgetOfExactType<StreamLivestreamTheme>();
    return livestreamTheme?.data ??
        StreamVideoTheme.of(context).livestreamTheme;
  }

  @override
  bool updateShouldNotify(StreamLivestreamTheme oldWidget) {
    return data != oldWidget.data;
  }
}
