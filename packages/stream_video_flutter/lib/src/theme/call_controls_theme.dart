import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../stream_video_flutter.dart';
import 'lerp_if_set.dart';

/// Defines default property values for [StreamCallControls] widgets.
///
/// A property left out of the constructor is unset: it reads as its default,
/// and [merge] keeps the other theme's value for it. So a
/// [StreamCallControlsTheme] that sets one property overrides only that one. A
/// property set to its default value still counts as set, so it still
/// overrides on [merge], and makes the theme unequal to one that leaves it
/// unset.
@immutable
class StreamCallControlsThemeData with Diagnosticable {
  /// Creates a new instance of [StreamCallControlsThemeData].
  const StreamCallControlsThemeData({
    BorderRadius? borderRadius,
    Color? backgroundColor,
    double? elevation,
    EdgeInsets? padding,
    double? spacing,
    Color? optionIconColor,
    Color? inactiveOptionIconColor,
    double? optionElevation,
    double? inactiveOptionElevation,
    Color? optionBackgroundColor,
    Color? inactiveOptionBackgroundColor,
    OutlinedBorder? optionShape,
    EdgeInsetsGeometry? optionPadding,
    List<CallReactionData>? callReactions,
  }) : _borderRadius = borderRadius,
       _backgroundColor = backgroundColor,
       _elevation = elevation,
       _padding = padding,
       _spacing = spacing,
       _optionIconColor = optionIconColor,
       _inactiveOptionIconColor = inactiveOptionIconColor,
       _optionElevation = optionElevation,
       _inactiveOptionElevation = inactiveOptionElevation,
       _optionBackgroundColor = optionBackgroundColor,
       _inactiveOptionBackgroundColor = inactiveOptionBackgroundColor,
       _optionShape = optionShape,
       _optionPadding = optionPadding,
       _callReactions = callReactions;

  // The values as set, null where unset. merge, copyWith and == work on these,
  // so an unset property never overwrites the value it is merged over.
  final BorderRadius? _borderRadius;
  final Color? _backgroundColor;
  final double? _elevation;
  final EdgeInsets? _padding;
  final double? _spacing;
  final Color? _optionIconColor;
  final Color? _inactiveOptionIconColor;
  final double? _optionElevation;
  final double? _inactiveOptionElevation;
  final Color? _optionBackgroundColor;
  final Color? _inactiveOptionBackgroundColor;
  final OutlinedBorder? _optionShape;
  final EdgeInsetsGeometry? _optionPadding;
  final List<CallReactionData>? _callReactions;

  /// The border radius of the call controls bar.
  BorderRadius get borderRadius =>
      _borderRadius ??
      const BorderRadius.only(
        topLeft: Radius.circular(32),
        topRight: Radius.circular(32),
      );

  /// The background color of the call controls bar.
  Color get backgroundColor => _backgroundColor ?? Colors.white;

  /// The elevation of the call controls bar.
  double get elevation => _elevation ?? 8;

  /// The padding applied to the call controls bar.
  EdgeInsets get padding => _padding ?? const EdgeInsets.all(14);

  /// The spacing between the call controls.
  double get spacing => _spacing ?? 10;

  /// The color of the icon of the call control option.
  Color get optionIconColor => _optionIconColor ?? Colors.black;

  /// The color of the icon of the call control option when it is inactive.
  Color get inactiveOptionIconColor => _inactiveOptionIconColor ?? Colors.white;

  /// The elevation of the call control option.
  double get optionElevation => _optionElevation ?? 2;

  /// The elevation of the call control option when it is inactive.
  double get inactiveOptionElevation => _inactiveOptionElevation ?? 2;

  /// The background color of the call control option.
  Color get optionBackgroundColor => _optionBackgroundColor ?? Colors.white;

  /// The background color of the call control option when it is inactive.
  Color get inactiveOptionBackgroundColor =>
      _inactiveOptionBackgroundColor ?? const Color.fromRGBO(0, 0, 0, 0.4);

  /// The shape of the call control option.
  OutlinedBorder get optionShape => _optionShape ?? const CircleBorder();

  /// The padding applied to the call control option.
  EdgeInsetsGeometry get optionPadding =>
      _optionPadding ?? const EdgeInsets.all(16);

  /// The reactions offered by [StreamCallReactionPicker].
  List<CallReactionData> get callReactions =>
      _callReactions ?? _defaultCallReactions;

  static const _defaultCallReactions = [
    CallReactionData(
      type: 'reaction',
      emojiCode: ':like:',
      icon: '👍',
    ),
    CallReactionData(
      type: 'raised-hand',
      emojiCode: ':raise-hand:',
      icon: '✋',
    ),
    CallReactionData(
      type: 'reaction',
      emojiCode: ':fireworks:',
      icon: '🎉',
    ),
  ];

  /// Creates a copy of this object with the given fields replaced with the
  /// new values.
  StreamCallControlsThemeData copyWith({
    BorderRadius? borderRadius,
    Color? backgroundColor,
    double? elevation,
    EdgeInsets? padding,
    double? spacing,
    Color? optionIconColor,
    Color? inactiveOptionIconColor,
    double? optionElevation,
    double? inactiveOptionElevation,
    Color? optionBackgroundColor,
    Color? inactiveOptionBackgroundColor,
    OutlinedBorder? optionShape,
    EdgeInsetsGeometry? optionPadding,
    List<CallReactionData>? callReactions,
  }) {
    return StreamCallControlsThemeData(
      borderRadius: borderRadius ?? _borderRadius,
      backgroundColor: backgroundColor ?? _backgroundColor,
      elevation: elevation ?? _elevation,
      padding: padding ?? _padding,
      spacing: spacing ?? _spacing,
      optionIconColor: optionIconColor ?? _optionIconColor,
      inactiveOptionIconColor:
          inactiveOptionIconColor ?? _inactiveOptionIconColor,
      optionElevation: optionElevation ?? _optionElevation,
      inactiveOptionElevation:
          inactiveOptionElevation ?? _inactiveOptionElevation,
      optionBackgroundColor: optionBackgroundColor ?? _optionBackgroundColor,
      inactiveOptionBackgroundColor:
          inactiveOptionBackgroundColor ?? _inactiveOptionBackgroundColor,
      optionShape: optionShape ?? _optionShape,
      optionPadding: optionPadding ?? _optionPadding,
      callReactions: callReactions ?? _callReactions,
    );
  }

  /// Linearly interpolate between two [StreamCallControlsThemeData] themes.
  ///
  /// A property neither theme sets stays unset.
  StreamCallControlsThemeData lerp(
    StreamCallControlsThemeData other,
    double t,
  ) {
    return StreamCallControlsThemeData(
      borderRadius: lerpIfSet(
        _borderRadius,
        other._borderRadius,
        () => BorderRadius.lerp(borderRadius, other.borderRadius, t),
      ),
      backgroundColor: lerpIfSet(
        _backgroundColor,
        other._backgroundColor,
        () => Color.lerp(backgroundColor, other.backgroundColor, t),
      ),
      elevation: lerpIfSet(
        _elevation,
        other._elevation,
        () => lerpDouble(elevation, other.elevation, t),
      ),
      padding: lerpIfSet(
        _padding,
        other._padding,
        () => EdgeInsets.lerp(padding, other.padding, t),
      ),
      spacing: lerpIfSet(
        _spacing,
        other._spacing,
        () => lerpDouble(spacing, other.spacing, t),
      ),
      optionIconColor: lerpIfSet(
        _optionIconColor,
        other._optionIconColor,
        () => Color.lerp(optionIconColor, other.optionIconColor, t),
      ),
      inactiveOptionIconColor: lerpIfSet(
        _inactiveOptionIconColor,
        other._inactiveOptionIconColor,
        () => Color.lerp(
          inactiveOptionIconColor,
          other.inactiveOptionIconColor,
          t,
        ),
      ),
      optionElevation: lerpIfSet(
        _optionElevation,
        other._optionElevation,
        () => lerpDouble(optionElevation, other.optionElevation, t),
      ),
      inactiveOptionElevation: lerpIfSet(
        _inactiveOptionElevation,
        other._inactiveOptionElevation,
        () => lerpDouble(
          inactiveOptionElevation,
          other.inactiveOptionElevation,
          t,
        ),
      ),
      optionBackgroundColor: lerpIfSet(
        _optionBackgroundColor,
        other._optionBackgroundColor,
        () => Color.lerp(optionBackgroundColor, other.optionBackgroundColor, t),
      ),
      inactiveOptionBackgroundColor: lerpIfSet(
        _inactiveOptionBackgroundColor,
        other._inactiveOptionBackgroundColor,
        () => Color.lerp(
          inactiveOptionBackgroundColor,
          other.inactiveOptionBackgroundColor,
          t,
        ),
      ),
      optionShape: lerpIfSet(
        _optionShape,
        other._optionShape,
        () => OutlinedBorder.lerp(optionShape, other.optionShape, t),
      ),
      optionPadding: lerpIfSet(
        _optionPadding,
        other._optionPadding,
        () => EdgeInsetsGeometry.lerp(optionPadding, other.optionPadding, t),
      ),
      callReactions: lerpIfSet(
        _callReactions,
        other._callReactions,
        () => other.callReactions,
      ),
    );
  }

  @override
  int get hashCode => Object.hash(
    _borderRadius,
    _backgroundColor,
    _elevation,
    _padding,
    _spacing,
    _optionIconColor,
    _inactiveOptionIconColor,
    _optionElevation,
    _inactiveOptionElevation,
    _optionBackgroundColor,
    _inactiveOptionBackgroundColor,
    _optionShape,
    _optionPadding,
    _callReactions,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is StreamCallControlsThemeData &&
        other._borderRadius == _borderRadius &&
        other._backgroundColor == _backgroundColor &&
        other._elevation == _elevation &&
        other._padding == _padding &&
        other._spacing == _spacing &&
        other._optionIconColor == _optionIconColor &&
        other._inactiveOptionIconColor == _inactiveOptionIconColor &&
        other._optionElevation == _optionElevation &&
        other._inactiveOptionElevation == _inactiveOptionElevation &&
        other._optionBackgroundColor == _optionBackgroundColor &&
        other._inactiveOptionBackgroundColor ==
            _inactiveOptionBackgroundColor &&
        other._optionShape == _optionShape &&
        other._optionPadding == _optionPadding &&
        other._callReactions == _callReactions;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<BorderRadius>('borderRadius', borderRadius))
      ..add(ColorProperty('backgroundColor', backgroundColor))
      ..add(DoubleProperty('elevation', elevation))
      ..add(DiagnosticsProperty<EdgeInsets>('padding', padding))
      ..add(DoubleProperty('spacing', spacing))
      ..add(ColorProperty('optionIconColor', optionIconColor))
      ..add(ColorProperty('inactiveOptionIconColor', inactiveOptionIconColor))
      ..add(DoubleProperty('optionElevation', optionElevation))
      ..add(DoubleProperty('inactiveOptionElevation', inactiveOptionElevation))
      ..add(ColorProperty('optionBackgroundColor', optionBackgroundColor))
      ..add(
        ColorProperty(
          'inactiveOptionBackgroundColor',
          inactiveOptionBackgroundColor,
        ),
      )
      ..add(DiagnosticsProperty<OutlinedBorder>('optionShape', optionShape))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'optionPadding',
          optionPadding,
        ),
      )
      ..add(
        DiagnosticsProperty<List<CallReactionData>>(
          'callReactions',
          callReactions,
        ),
      );
  }

  /// Merges [other] over this theme: each property [other] sets replaces
  /// this one's, and each it leaves unset keeps this one's value.
  StreamCallControlsThemeData merge(StreamCallControlsThemeData? other) {
    if (other == null) return this;
    return copyWith(
      borderRadius: other._borderRadius,
      backgroundColor: other._backgroundColor,
      elevation: other._elevation,
      padding: other._padding,
      spacing: other._spacing,
      optionIconColor: other._optionIconColor,
      inactiveOptionIconColor: other._inactiveOptionIconColor,
      optionElevation: other._optionElevation,
      inactiveOptionElevation: other._inactiveOptionElevation,
      optionBackgroundColor: other._optionBackgroundColor,
      inactiveOptionBackgroundColor: other._inactiveOptionBackgroundColor,
      optionShape: other._optionShape,
      optionPadding: other._optionPadding,
      callReactions: other._callReactions,
    );
  }
}

/// Applies a call controls theme to descendant [StreamCallControls]
/// widgets.
class StreamCallControlsTheme extends InheritedTheme {
  /// Creates a new instance of [StreamCallControlsTheme].
  const StreamCallControlsTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The properties used for all descendant [StreamCallControls] widgets.
  final StreamCallControlsThemeData data;

  /// Returns the [StreamCallControlsThemeData] merged from local and global themes.
  ///
  /// Local values from the nearest [StreamCallControlsTheme] ancestor take precedence over
  /// the global values from [StreamVideoTheme.callControlsTheme]. This allows partial
  /// overrides: setting only [StreamCallControlsThemeData.backgroundColor] leaves the remaining properties
  /// coming from the global theme.
  static StreamCallControlsThemeData of(BuildContext context) {
    final callControlsTheme = context
        .dependOnInheritedWidgetOfExactType<StreamCallControlsTheme>();
    return StreamVideoTheme.of(
      context,
    ).callControlsTheme.merge(callControlsTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamCallControlsTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamCallControlsTheme oldWidget) {
    return data != oldWidget.data;
  }
}
