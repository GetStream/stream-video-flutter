// m3e_collection reads Flutter's own Material theme, so its widgets get one
// built from the material_ui theme.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:m3e_collection/m3e_collection.dart';
import 'package:material_ui/material_ui.dart';

/// Gives [child] a Flutter Material theme built from the material_ui theme by
/// [MaterialUiCompatibilityBridge], with the M3E tokens for its colors.
class M3EMaterialTheme extends StatelessWidget {
  const M3EMaterialTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return MaterialUiCompatibilityBridge(
      child: Builder(
        builder: (context) {
          final theme = flutter_material.Theme.of(context);
          return flutter_material.Theme(
            data: theme.copyWith(
              extensions: [M3ETheme.defaults(theme.colorScheme)],
            ),
            child: child,
          );
        },
      ),
    );
  }
}
