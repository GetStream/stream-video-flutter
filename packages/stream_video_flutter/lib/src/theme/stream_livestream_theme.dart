// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../stream_video_flutter.dart';
import 'lerp_if_set.dart';

/// Defines default property values for [StreamLivestreamThemeData] widgets.
///
/// A property left out of the constructor is unset: it reads as its default,
/// and [merge] keeps the other theme's value for it. So a
/// [StreamLivestreamTheme] that sets one property overrides only that one. A
/// property set to its default value still counts as set, so it still
/// overrides on [merge], and makes the theme unequal to one that leaves it
/// unset.
@immutable
class StreamLivestreamThemeData with Diagnosticable {
  /// Creates a new instance of [StreamLivestreamThemeData].
  const StreamLivestreamThemeData({
    @Deprecated('Not read by any widget.') IconThemeData? playIconTheme,
    @Deprecated('Not read by any widget.') IconThemeData? pauseIconTheme,
    @Deprecated('Not read by any widget.') double? playPauseIconSize,
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamLiveIndicatorThemeData instead.',
    )
    Color? liveButtonColor,
    @Deprecated('Not read by any widget.') Color? backstageButtonColor,
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamLiveIndicatorThemeData instead.',
    )
    TextStyle? callStateButtonTextStyle,
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamSpectatorsIndicatorThemeData instead.',
    )
    TextStyle? participantCountTextStyle,
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamCallDurationBadgeThemeData instead.',
    )
    TextStyle? durationTextStyle,
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    TextStyle? backstageTextStyle,
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    TextStyle? backstageCounterTextStyle,
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    TextStyle? backstageParticipantsTextStyle,
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    TextStyle? liveEndedTextStyle,
    @Deprecated(
      'No longer read: LivestreamPlayer takes its colours and text styles '
      'from the StreamTheme tokens.',
    )
    TextStyle? liveEndedRecordingsTextStyle,
    @Deprecated(
      'Only read by the deprecated LivestreamInfo. Use '
      'StreamSpectatorsIndicatorThemeData instead.',
    )
    IconThemeData? participantIconTheme,
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    IconThemeData? speakerEnabledIconTheme,
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    IconThemeData? speakerDisabledIconTheme,
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    IconThemeData? expandIconTheme,
    @Deprecated(
      "Only read by the deprecated LivestreamInfo. The livestream tile's "
      'buttons follow StreamButtonThemeData.',
    )
    IconThemeData? contractIconTheme,
    EdgeInsets? hostsGridPadding,
    double? hostsGridMainAxisSpacing,
    double? hostsGridCrossAxisSpacing,
  }) : _playIconTheme = playIconTheme,
       _pauseIconTheme = pauseIconTheme,
       _playPauseIconSize = playPauseIconSize,
       _liveButtonColor = liveButtonColor,
       _backstageButtonColor = backstageButtonColor,
       _callStateButtonTextStyle = callStateButtonTextStyle,
       _participantCountTextStyle = participantCountTextStyle,
       _durationTextStyle = durationTextStyle,
       _backstageTextStyle = backstageTextStyle,
       _backstageCounterTextStyle = backstageCounterTextStyle,
       _backstageParticipantsTextStyle = backstageParticipantsTextStyle,
       _liveEndedTextStyle = liveEndedTextStyle,
       _liveEndedRecordingsTextStyle = liveEndedRecordingsTextStyle,
       _participantIconTheme = participantIconTheme,
       _speakerEnabledIconTheme = speakerEnabledIconTheme,
       _speakerDisabledIconTheme = speakerDisabledIconTheme,
       _expandIconTheme = expandIconTheme,
       _contractIconTheme = contractIconTheme,
       _hostsGridPadding = hostsGridPadding,
       _hostsGridMainAxisSpacing = hostsGridMainAxisSpacing,
       _hostsGridCrossAxisSpacing = hostsGridCrossAxisSpacing;

  // The values as set, null where unset. merge, copyWith and == work on these,
  // so an unset property never overwrites the value it is merged over.
  final IconThemeData? _playIconTheme;
  final IconThemeData? _pauseIconTheme;
  final double? _playPauseIconSize;
  final Color? _liveButtonColor;
  final Color? _backstageButtonColor;
  final TextStyle? _callStateButtonTextStyle;
  final TextStyle? _participantCountTextStyle;
  final TextStyle? _durationTextStyle;
  final TextStyle? _backstageTextStyle;
  final TextStyle? _backstageCounterTextStyle;
  final TextStyle? _backstageParticipantsTextStyle;
  final TextStyle? _liveEndedTextStyle;
  final TextStyle? _liveEndedRecordingsTextStyle;
  final IconThemeData? _participantIconTheme;
  final IconThemeData? _speakerEnabledIconTheme;
  final IconThemeData? _speakerDisabledIconTheme;
  final IconThemeData? _expandIconTheme;
  final IconThemeData? _contractIconTheme;
  final EdgeInsets? _hostsGridPadding;
  final double? _hostsGridMainAxisSpacing;
  final double? _hostsGridCrossAxisSpacing;

  /// The icon theme for the play icon for playing the livestream
  @Deprecated('Not read by any widget.')
  IconThemeData get playIconTheme =>
      _playIconTheme ?? const IconThemeData(color: Colors.white);

  /// The icon theme for the pause icon for pausing the livestream
  @Deprecated('Not read by any widget.')
  IconThemeData get pauseIconTheme =>
      _pauseIconTheme ?? const IconThemeData(color: Colors.white);

  /// The size of the play/pause icon
  @Deprecated('Not read by any widget.')
  double get playPauseIconSize => _playPauseIconSize ?? 64;

  /// The color of the "live" button on the control bar
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamLiveIndicatorThemeData instead.',
  )
  Color get liveButtonColor => _liveButtonColor ?? const Color(0xff0066f5);

  /// The color of the "backstage" button on the control bar
  @Deprecated('Not read by any widget.')
  Color get backstageButtonColor => _backstageButtonColor ?? Colors.red;

  /// The [TextStyle] for the live/backstage button
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamLiveIndicatorThemeData instead.',
  )
  TextStyle get callStateButtonTextStyle =>
      _callStateButtonTextStyle ?? const TextStyle(color: Colors.white);

  /// The [TextStyle] for the participant count
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamSpectatorsIndicatorThemeData instead.',
  )
  TextStyle get participantCountTextStyle =>
      _participantCountTextStyle ?? const TextStyle(color: Colors.white);

  /// The [TextStyle] for the duration count
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamCallDurationBadgeThemeData instead.',
  )
  TextStyle get durationTextStyle =>
      _durationTextStyle ?? const TextStyle(color: Colors.white);

  /// The [TextStyle] for the backstage text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  TextStyle get backstageTextStyle =>
      _backstageTextStyle ??
      const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      );

  /// The [TextStyle] for the backstage counter
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  TextStyle get backstageCounterTextStyle =>
      _backstageCounterTextStyle ??
      const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      );

  /// The [TextStyle] for the backstage participants text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  TextStyle get backstageParticipantsTextStyle =>
      _backstageParticipantsTextStyle ??
      const TextStyle(fontSize: 16, color: Colors.white54);

  /// The [TextStyle] for the live ended text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  TextStyle get liveEndedTextStyle =>
      _liveEndedTextStyle ??
      const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      );

  /// The [TextStyle] for the live ended recordings text
  @Deprecated(
    'No longer read: LivestreamPlayer takes its colours and text styles '
    'from the StreamTheme tokens.',
  )
  TextStyle get liveEndedRecordingsTextStyle =>
      _liveEndedRecordingsTextStyle ??
      const TextStyle(fontSize: 16, color: Colors.white54);

  /// The icon theme for the participant icon
  @Deprecated(
    'Only read by the deprecated LivestreamInfo. Use '
    'StreamSpectatorsIndicatorThemeData instead.',
  )
  IconThemeData get participantIconTheme =>
      _participantIconTheme ?? const IconThemeData(color: Colors.white);

  /// The icon theme for the speaker icon on the control bar while the
  /// stream's audio is playing.
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  IconThemeData get speakerEnabledIconTheme =>
      _speakerEnabledIconTheme ?? const IconThemeData(color: Colors.white);

  /// The icon theme for the speaker icon on the control bar while the
  /// stream's audio is muted.
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  IconThemeData get speakerDisabledIconTheme =>
      _speakerDisabledIconTheme ?? const IconThemeData(color: Colors.white);

  /// The icon theme for the expand icon on the control bar
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  IconThemeData get expandIconTheme =>
      _expandIconTheme ?? const IconThemeData(color: Colors.white);

  /// The icon theme for the contract icon on the control bar
  @Deprecated(
    "Only read by the deprecated LivestreamInfo. The livestream tile's "
    'buttons follow StreamButtonThemeData.',
  )
  IconThemeData get contractIconTheme =>
      _contractIconTheme ?? const IconThemeData(color: Colors.white);

  /// The padding between the hosts in the grid layout.
  EdgeInsets get hostsGridPadding =>
      _hostsGridPadding ?? const EdgeInsets.all(4);

  /// Main axis spacing between the hosts in the grid layout.
  double get hostsGridMainAxisSpacing => _hostsGridMainAxisSpacing ?? 4;

  /// Cross axis spacing between the hosts in the grid layout.
  double get hostsGridCrossAxisSpacing => _hostsGridCrossAxisSpacing ?? 4;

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
      playIconTheme: playIconTheme ?? _playIconTheme,
      pauseIconTheme: pauseIconTheme ?? _pauseIconTheme,
      playPauseIconSize: playPauseIconSize ?? _playPauseIconSize,
      liveButtonColor: liveButtonColor ?? _liveButtonColor,
      backstageButtonColor: backstageButtonColor ?? _backstageButtonColor,
      callStateButtonTextStyle:
          callStateButtonTextStyle ?? _callStateButtonTextStyle,
      participantCountTextStyle:
          participantCountTextStyle ?? _participantCountTextStyle,
      durationTextStyle: durationTextStyle ?? _durationTextStyle,
      backstageTextStyle: backstageTextStyle ?? _backstageTextStyle,
      backstageCounterTextStyle:
          backstageCounterTextStyle ?? _backstageCounterTextStyle,
      backstageParticipantsTextStyle:
          backstageParticipantsTextStyle ?? _backstageParticipantsTextStyle,
      liveEndedTextStyle: liveEndedTextStyle ?? _liveEndedTextStyle,
      liveEndedRecordingsTextStyle:
          liveEndedRecordingsTextStyle ?? _liveEndedRecordingsTextStyle,
      participantIconTheme: participantIconTheme ?? _participantIconTheme,
      speakerEnabledIconTheme:
          speakerEnabledIconTheme ?? _speakerEnabledIconTheme,
      speakerDisabledIconTheme:
          speakerDisabledIconTheme ?? _speakerDisabledIconTheme,
      expandIconTheme: expandIconTheme ?? _expandIconTheme,
      contractIconTheme: contractIconTheme ?? _contractIconTheme,
      hostsGridPadding: hostsGridPadding ?? _hostsGridPadding,
      hostsGridMainAxisSpacing:
          hostsGridMainAxisSpacing ?? _hostsGridMainAxisSpacing,
      hostsGridCrossAxisSpacing:
          hostsGridCrossAxisSpacing ?? _hostsGridCrossAxisSpacing,
    );
  }

  /// Linearly interpolate between two [StreamLivestreamThemeData] themes.
  ///
  /// A property neither theme sets stays unset.
  StreamLivestreamThemeData lerp(
    StreamLivestreamThemeData other,
    double t,
  ) {
    return StreamLivestreamThemeData(
      playIconTheme: lerpIfSet(
        _playIconTheme,
        other._playIconTheme,
        () => IconThemeData.lerp(playIconTheme, other.playIconTheme, t),
      ),
      pauseIconTheme: lerpIfSet(
        _pauseIconTheme,
        other._pauseIconTheme,
        () => IconThemeData.lerp(pauseIconTheme, other.pauseIconTheme, t),
      ),
      playPauseIconSize: lerpIfSet(
        _playPauseIconSize,
        other._playPauseIconSize,
        () => lerpDouble(playPauseIconSize, other.playPauseIconSize, t),
      ),
      liveButtonColor: lerpIfSet(
        _liveButtonColor,
        other._liveButtonColor,
        () => Color.lerp(liveButtonColor, other.liveButtonColor, t),
      ),
      backstageButtonColor: lerpIfSet(
        _backstageButtonColor,
        other._backstageButtonColor,
        () => Color.lerp(backstageButtonColor, other.backstageButtonColor, t),
      ),
      callStateButtonTextStyle: lerpIfSet(
        _callStateButtonTextStyle,
        other._callStateButtonTextStyle,
        () => TextStyle.lerp(
          callStateButtonTextStyle,
          other.callStateButtonTextStyle,
          t,
        ),
      ),
      participantCountTextStyle: lerpIfSet(
        _participantCountTextStyle,
        other._participantCountTextStyle,
        () => TextStyle.lerp(
          participantCountTextStyle,
          other.participantCountTextStyle,
          t,
        ),
      ),
      durationTextStyle: lerpIfSet(
        _durationTextStyle,
        other._durationTextStyle,
        () => TextStyle.lerp(durationTextStyle, other.durationTextStyle, t),
      ),
      backstageTextStyle: lerpIfSet(
        _backstageTextStyle,
        other._backstageTextStyle,
        () => TextStyle.lerp(backstageTextStyle, other.backstageTextStyle, t),
      ),
      backstageCounterTextStyle: lerpIfSet(
        _backstageCounterTextStyle,
        other._backstageCounterTextStyle,
        () => TextStyle.lerp(
          backstageCounterTextStyle,
          other.backstageCounterTextStyle,
          t,
        ),
      ),
      backstageParticipantsTextStyle: lerpIfSet(
        _backstageParticipantsTextStyle,
        other._backstageParticipantsTextStyle,
        () => TextStyle.lerp(
          backstageParticipantsTextStyle,
          other.backstageParticipantsTextStyle,
          t,
        ),
      ),
      liveEndedTextStyle: lerpIfSet(
        _liveEndedTextStyle,
        other._liveEndedTextStyle,
        () => TextStyle.lerp(liveEndedTextStyle, other.liveEndedTextStyle, t),
      ),
      liveEndedRecordingsTextStyle: lerpIfSet(
        _liveEndedRecordingsTextStyle,
        other._liveEndedRecordingsTextStyle,
        () => TextStyle.lerp(
          liveEndedRecordingsTextStyle,
          other.liveEndedRecordingsTextStyle,
          t,
        ),
      ),
      participantIconTheme: lerpIfSet(
        _participantIconTheme,
        other._participantIconTheme,
        () => IconThemeData.lerp(
          participantIconTheme,
          other.participantIconTheme,
          t,
        ),
      ),
      speakerEnabledIconTheme: lerpIfSet(
        _speakerEnabledIconTheme,
        other._speakerEnabledIconTheme,
        () => IconThemeData.lerp(
          speakerEnabledIconTheme,
          other.speakerEnabledIconTheme,
          t,
        ),
      ),
      speakerDisabledIconTheme: lerpIfSet(
        _speakerDisabledIconTheme,
        other._speakerDisabledIconTheme,
        () => IconThemeData.lerp(
          speakerDisabledIconTheme,
          other.speakerDisabledIconTheme,
          t,
        ),
      ),
      expandIconTheme: lerpIfSet(
        _expandIconTheme,
        other._expandIconTheme,
        () => IconThemeData.lerp(expandIconTheme, other.expandIconTheme, t),
      ),
      contractIconTheme: lerpIfSet(
        _contractIconTheme,
        other._contractIconTheme,
        () => IconThemeData.lerp(contractIconTheme, other.contractIconTheme, t),
      ),
      hostsGridPadding: lerpIfSet(
        _hostsGridPadding,
        other._hostsGridPadding,
        () => EdgeInsets.lerp(hostsGridPadding, other.hostsGridPadding, t),
      ),
      hostsGridMainAxisSpacing: lerpIfSet(
        _hostsGridMainAxisSpacing,
        other._hostsGridMainAxisSpacing,
        () => lerpDouble(
          hostsGridMainAxisSpacing,
          other.hostsGridMainAxisSpacing,
          t,
        ),
      ),
      hostsGridCrossAxisSpacing: lerpIfSet(
        _hostsGridCrossAxisSpacing,
        other._hostsGridCrossAxisSpacing,
        () => lerpDouble(
          hostsGridCrossAxisSpacing,
          other.hostsGridCrossAxisSpacing,
          t,
        ),
      ),
    );
  }

  @override
  int get hashCode => Object.hashAll([
    _playIconTheme,
    _pauseIconTheme,
    _playPauseIconSize,
    _liveButtonColor,
    _backstageButtonColor,
    _callStateButtonTextStyle,
    _participantCountTextStyle,
    _durationTextStyle,
    _backstageTextStyle,
    _backstageCounterTextStyle,
    _backstageParticipantsTextStyle,
    _liveEndedTextStyle,
    _liveEndedRecordingsTextStyle,
    _participantIconTheme,
    _speakerEnabledIconTheme,
    _speakerDisabledIconTheme,
    _expandIconTheme,
    _contractIconTheme,
    _hostsGridPadding,
    _hostsGridMainAxisSpacing,
    _hostsGridCrossAxisSpacing,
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
        other._playIconTheme == _playIconTheme &&
        other._pauseIconTheme == _pauseIconTheme &&
        other._playPauseIconSize == _playPauseIconSize &&
        other._liveButtonColor == _liveButtonColor &&
        other._backstageButtonColor == _backstageButtonColor &&
        other._callStateButtonTextStyle == _callStateButtonTextStyle &&
        other._participantCountTextStyle == _participantCountTextStyle &&
        other._durationTextStyle == _durationTextStyle &&
        other._backstageTextStyle == _backstageTextStyle &&
        other._backstageCounterTextStyle == _backstageCounterTextStyle &&
        other._backstageParticipantsTextStyle ==
            _backstageParticipantsTextStyle &&
        other._liveEndedTextStyle == _liveEndedTextStyle &&
        other._liveEndedRecordingsTextStyle == _liveEndedRecordingsTextStyle &&
        other._participantIconTheme == _participantIconTheme &&
        other._speakerEnabledIconTheme == _speakerEnabledIconTheme &&
        other._speakerDisabledIconTheme == _speakerDisabledIconTheme &&
        other._expandIconTheme == _expandIconTheme &&
        other._contractIconTheme == _contractIconTheme &&
        other._hostsGridPadding == _hostsGridPadding &&
        other._hostsGridMainAxisSpacing == _hostsGridMainAxisSpacing &&
        other._hostsGridCrossAxisSpacing == _hostsGridCrossAxisSpacing;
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

  /// Merges [other] over this theme: each property [other] sets replaces
  /// this one's, and each it leaves unset keeps this one's value.
  StreamLivestreamThemeData merge(StreamLivestreamThemeData? other) {
    if (other == null) return this;
    return copyWith(
      playIconTheme: other._playIconTheme,
      pauseIconTheme: other._pauseIconTheme,
      playPauseIconSize: other._playPauseIconSize,
      liveButtonColor: other._liveButtonColor,
      backstageButtonColor: other._backstageButtonColor,
      callStateButtonTextStyle: other._callStateButtonTextStyle,
      participantCountTextStyle: other._participantCountTextStyle,
      durationTextStyle: other._durationTextStyle,
      backstageTextStyle: other._backstageTextStyle,
      backstageCounterTextStyle: other._backstageCounterTextStyle,
      backstageParticipantsTextStyle: other._backstageParticipantsTextStyle,
      liveEndedTextStyle: other._liveEndedTextStyle,
      liveEndedRecordingsTextStyle: other._liveEndedRecordingsTextStyle,
      participantIconTheme: other._participantIconTheme,
      speakerEnabledIconTheme: other._speakerEnabledIconTheme,
      speakerDisabledIconTheme: other._speakerDisabledIconTheme,
      expandIconTheme: other._expandIconTheme,
      contractIconTheme: other._contractIconTheme,
      hostsGridPadding: other._hostsGridPadding,
      hostsGridMainAxisSpacing: other._hostsGridMainAxisSpacing,
      hostsGridCrossAxisSpacing: other._hostsGridCrossAxisSpacing,
    );
  }
}

/// Applies a call controls theme to descendant [StreamLivestreamThemeData]
/// widgets.
class StreamLivestreamTheme extends InheritedTheme {
  /// Creates a new instance of [StreamLivestreamTheme].
  const StreamLivestreamTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The properties used for all descendant [StreamLivestreamThemeData] widgets.
  final StreamLivestreamThemeData data;

  /// Returns the [StreamLivestreamThemeData] merged from local and global themes.
  ///
  /// Local values from the nearest [StreamLivestreamTheme] ancestor take precedence over
  /// the global values from [StreamVideoTheme.livestreamTheme]. This allows partial
  /// overrides: setting only [StreamLivestreamThemeData.hostsGridPadding] leaves the remaining properties
  /// coming from the global theme.
  static StreamLivestreamThemeData of(BuildContext context) {
    final livestreamTheme = context
        .dependOnInheritedWidgetOfExactType<StreamLivestreamTheme>();
    return StreamVideoTheme.of(
      context,
    ).livestreamTheme.merge(livestreamTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamLivestreamTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamLivestreamTheme oldWidget) {
    return data != oldWidget.data;
  }
}
