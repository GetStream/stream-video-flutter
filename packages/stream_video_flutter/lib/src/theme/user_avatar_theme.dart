import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../stream_video_flutter.dart';
import 'lerp_if_set.dart';

/// Defines default property values for [StreamUserAvatar] widgets.
///
/// A property left out of the constructor reads as its default but stays
/// unset, so [merge] keeps the other theme's value for it. A property set to
/// its default value counts as set.
@immutable
class StreamUserAvatarThemeData with Diagnosticable {
  /// Creates a new instance of [StreamUserAvatarThemeData].
  const StreamUserAvatarThemeData({
    BoxConstraints? constraints,
    BorderRadius? borderRadius,
    TextStyle? initialsTextStyle,
    Color? selectionColor,
    double? selectionThickness,
    this.initialsBackground,
  }) : _constraints = constraints,
       _borderRadius = borderRadius,
       _initialsTextStyle = initialsTextStyle,
       _selectionColor = selectionColor,
       _selectionThickness = selectionThickness;

  // The values as set, null where unset. merge, copyWith and == work on these,
  // so an unset property never overwrites the value it is merged over.
  // Hand-written because `@themeGen` needs nullable public fields.
  final BoxConstraints? _constraints;
  final BorderRadius? _borderRadius;
  final TextStyle? _initialsTextStyle;
  final Color? _selectionColor;
  final double? _selectionThickness;

  /// Sizing constraints of the avatar.
  BoxConstraints get constraints =>
      _constraints ?? const BoxConstraints.tightFor(height: 40, width: 40);

  /// [BorderRadius] of the image.
  BorderRadius get borderRadius =>
      _borderRadius ?? const BorderRadius.all(Radius.circular(20));

  /// [TextStyle] for the initials text.
  TextStyle get initialsTextStyle =>
      _initialsTextStyle ??
      const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      );

  /// Background color for the initials.
  final Color? initialsBackground;

  /// Color of the selection.
  Color get selectionColor => _selectionColor ?? const Color(0xff005FFF);

  /// Selection thickness around the avatar.
  double get selectionThickness => _selectionThickness ?? 4;

  /// Creates a copy of this object with the given fields replaced with the
  /// new values.
  StreamUserAvatarThemeData copyWith({
    BoxConstraints? constraints,
    BorderRadius? borderRadius,
    TextStyle? initialsTextStyle,
    Color? initialsBackground,
    Color? selectionColor,
    double? selectionThickness,
  }) {
    return StreamUserAvatarThemeData(
      constraints: constraints ?? _constraints,
      borderRadius: borderRadius ?? _borderRadius,
      initialsTextStyle: initialsTextStyle ?? _initialsTextStyle,
      initialsBackground: initialsBackground ?? this.initialsBackground,
      selectionColor: selectionColor ?? _selectionColor,
      selectionThickness: selectionThickness ?? _selectionThickness,
    );
  }

  /// Linearly interpolate between two [StreamUserAvatarThemeData] themes.
  ///
  /// A property neither theme sets stays unset.
  StreamUserAvatarThemeData lerp(StreamUserAvatarThemeData other, double t) {
    return StreamUserAvatarThemeData(
      borderRadius: lerpIfSet(
        _borderRadius,
        other._borderRadius,
        () => BorderRadius.lerp(borderRadius, other.borderRadius, t),
      ),
      constraints: lerpIfSet(
        _constraints,
        other._constraints,
        () => BoxConstraints.lerp(constraints, other.constraints, t),
      ),
      initialsTextStyle: lerpIfSet(
        _initialsTextStyle,
        other._initialsTextStyle,
        () => TextStyle.lerp(initialsTextStyle, other.initialsTextStyle, t),
      ),
      initialsBackground: Color.lerp(
        initialsBackground,
        other.initialsBackground,
        t,
      ),
      selectionColor: lerpIfSet(
        _selectionColor,
        other._selectionColor,
        () => Color.lerp(selectionColor, other.selectionColor, t),
      ),
      selectionThickness: lerpIfSet(
        _selectionThickness,
        other._selectionThickness,
        () => lerpDouble(selectionThickness, other.selectionThickness, t),
      ),
    );
  }

  @override
  int get hashCode => Object.hash(
    _constraints,
    _borderRadius,
    _initialsTextStyle,
    initialsBackground,
    _selectionColor,
    _selectionThickness,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreamUserAvatarThemeData &&
          runtimeType == other.runtimeType &&
          _constraints == other._constraints &&
          _borderRadius == other._borderRadius &&
          _initialsTextStyle == other._initialsTextStyle &&
          initialsBackground == other.initialsBackground &&
          _selectionColor == other._selectionColor &&
          _selectionThickness == other._selectionThickness;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('borderRadius', borderRadius))
      ..add(DiagnosticsProperty('constraints', constraints))
      ..add(DiagnosticsProperty('initialsTextStyle', initialsTextStyle))
      ..add(DiagnosticsProperty('initialsBackground', initialsBackground))
      ..add(DiagnosticsProperty('selectionColor', selectionColor))
      ..add(DiagnosticsProperty('selectionThickness', selectionThickness));
  }

  /// Merges [other] over this theme: each property [other] sets replaces
  /// this one's, and each it leaves unset keeps this one's value.
  StreamUserAvatarThemeData merge(StreamUserAvatarThemeData? other) {
    if (other == null) return this;
    return copyWith(
      constraints: other._constraints,
      borderRadius: other._borderRadius,
      initialsTextStyle: other._initialsTextStyle,
      initialsBackground: other.initialsBackground,
      selectionColor: other._selectionColor,
      selectionThickness: other._selectionThickness,
    );
  }
}

/// Applies a user avatar theme to descendant [StreamUserAvatar]
/// widgets.
class StreamUserAvatarTheme extends InheritedTheme {
  /// Creates a new instance of [StreamUserAvatarTheme].
  const StreamUserAvatarTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The properties used for all descendant [StreamUserAvatar] widgets.
  final StreamUserAvatarThemeData data;

  /// The user avatar theme that applies at [context].
  ///
  /// Merges the nearest [StreamUserAvatarTheme] over
  /// [StreamVideoTheme.userAvatarTheme], so an ancestor overrides only the
  /// properties it sets.
  static StreamUserAvatarThemeData of(BuildContext context) {
    final userAvatarTheme = context
        .dependOnInheritedWidgetOfExactType<StreamUserAvatarTheme>();
    return StreamVideoTheme.of(
      context,
    ).userAvatarTheme.merge(userAvatarTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamUserAvatarTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamUserAvatarTheme oldWidget) {
    return data != oldWidget.data;
  }
}
