// m3e_collection reads Flutter's own Material theme, so its widgets get one
// built from the material_ui theme.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:m3e_collection/m3e_collection.dart';
import 'package:material_ui/material_ui.dart';

/// Gives [child] a Flutter Material theme with the material_ui theme's colors
/// and text styles, and the M3E tokens for those colors.
class M3EMaterialTheme extends StatelessWidget {
  const M3EMaterialTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = _colorScheme(theme.colorScheme);
    return flutter_material.Theme(
      data: flutter_material.ThemeData(
        colorScheme: colorScheme,
        textTheme: _textTheme(theme.textTheme),
        extensions: [M3ETheme.defaults(colorScheme)],
      ),
      child: child,
    );
  }

  static flutter_material.ColorScheme _colorScheme(ColorScheme c) =>
      flutter_material.ColorScheme(
        brightness: c.brightness,
        primary: c.primary,
        onPrimary: c.onPrimary,
        primaryContainer: c.primaryContainer,
        onPrimaryContainer: c.onPrimaryContainer,
        primaryFixed: c.primaryFixed,
        primaryFixedDim: c.primaryFixedDim,
        onPrimaryFixed: c.onPrimaryFixed,
        onPrimaryFixedVariant: c.onPrimaryFixedVariant,
        secondary: c.secondary,
        onSecondary: c.onSecondary,
        secondaryContainer: c.secondaryContainer,
        onSecondaryContainer: c.onSecondaryContainer,
        secondaryFixed: c.secondaryFixed,
        secondaryFixedDim: c.secondaryFixedDim,
        onSecondaryFixed: c.onSecondaryFixed,
        onSecondaryFixedVariant: c.onSecondaryFixedVariant,
        tertiary: c.tertiary,
        onTertiary: c.onTertiary,
        tertiaryContainer: c.tertiaryContainer,
        onTertiaryContainer: c.onTertiaryContainer,
        tertiaryFixed: c.tertiaryFixed,
        tertiaryFixedDim: c.tertiaryFixedDim,
        onTertiaryFixed: c.onTertiaryFixed,
        onTertiaryFixedVariant: c.onTertiaryFixedVariant,
        error: c.error,
        onError: c.onError,
        errorContainer: c.errorContainer,
        onErrorContainer: c.onErrorContainer,
        surface: c.surface,
        onSurface: c.onSurface,
        surfaceDim: c.surfaceDim,
        surfaceBright: c.surfaceBright,
        surfaceContainerLowest: c.surfaceContainerLowest,
        surfaceContainerLow: c.surfaceContainerLow,
        surfaceContainer: c.surfaceContainer,
        surfaceContainerHigh: c.surfaceContainerHigh,
        surfaceContainerHighest: c.surfaceContainerHighest,
        onSurfaceVariant: c.onSurfaceVariant,
        outline: c.outline,
        outlineVariant: c.outlineVariant,
        shadow: c.shadow,
        scrim: c.scrim,
        inverseSurface: c.inverseSurface,
        onInverseSurface: c.onInverseSurface,
        inversePrimary: c.inversePrimary,
        surfaceTint: c.surfaceTint,
      );

  static flutter_material.TextTheme _textTheme(TextTheme t) =>
      flutter_material.TextTheme(
        displayLarge: t.displayLarge,
        displayMedium: t.displayMedium,
        displaySmall: t.displaySmall,
        headlineLarge: t.headlineLarge,
        headlineMedium: t.headlineMedium,
        headlineSmall: t.headlineSmall,
        titleLarge: t.titleLarge,
        titleMedium: t.titleMedium,
        titleSmall: t.titleSmall,
        bodyLarge: t.bodyLarge,
        bodyMedium: t.bodyMedium,
        bodySmall: t.bodySmall,
        labelLarge: t.labelLarge,
        labelMedium: t.labelMedium,
        labelSmall: t.labelSmall,
      );
}
