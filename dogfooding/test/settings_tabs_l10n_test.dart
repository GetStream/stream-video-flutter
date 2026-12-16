// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'package:flutter_dogfooding/app/app_accent_color.dart';
import 'package:flutter_dogfooding/app/app_design.dart';
import 'package:flutter_dogfooding/app/app_display_settings.dart';
import 'package:flutter_dogfooding/core/repos/app_preferences.dart';
import 'package:flutter_dogfooding/di/injector.dart';
import 'package:flutter_dogfooding/l10n/localizations/app_localizations.dart';
import 'package:flutter_dogfooding/widgets/settings_window/language_tab.dart';
import 'package:flutter_dogfooding/widgets/settings_window/theme_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter_l10n.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(prefs: await SharedPreferences.getInstance());
    locator.registerSingleton(AppDisplaySettings(preferences: prefs));
  });

  tearDown(() => locator.reset());

  Future<void> pump(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...StreamVideoFlutterLocalizations.localizationsDelegates,
        ],
        home: Builder(
          builder: (context) => StreamModalWindow(
            tabs: [themeTab(context), languageTab(context)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the theme and language tabs follow the app language', (
    tester,
  ) async {
    await pump(tester, const Locale('nl'));

    expect(find.text('Thema'), findsWidgets);
    expect(find.text('Taal'), findsOneWidget);
    expect(find.text('Weergave'), findsOneWidget);
    expect(find.text('Systeem'), findsOneWidget);
  });

  testWidgets('System follows the device with a settings icon', (
    tester,
  ) async {
    await pump(tester, const Locale('en'));

    expect(find.text('System'), findsOneWidget);
    expect(find.byIcon(const StreamIcons().settings), findsOneWidget);
  });

  testWidgets('credits the packages of a design other than Stream', (
    tester,
  ) async {
    await pump(tester, const Locale('en'));
    expect(find.textContaining('Built with'), findsNothing);

    await locator.get<AppDisplaySettings>().setDesign(AppDesign.fluent);
    await tester.pumpAndSettle();

    expect(find.textContaining('Built with'), findsOneWidget);
    expect(find.text('fluent_ui'), findsOneWidget);
    expect(find.text('fluentui_system_icons'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.link ?? false),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('picking an accent color names it and keeps it', (tester) async {
    await pump(tester, const Locale('en'));
    expect(find.text('Default'), findsOneWidget);

    // Through the semantics tree, as a screen reader would.
    tester.semantics.tap(find.semantics.byLabel('Violet'));
    await tester.pumpAndSettle();

    expect(
      locator.get<AppDisplaySettings>().accentColor,
      AppAccentColor.violet,
    );
    expect(find.text('Violet'), findsOneWidget);
    expect(find.text('Default'), findsNothing);
  });

  testWidgets('the accent colors fit on one line', (tester) async {
    await pump(tester, const Locale('en'));

    final tops = {
      for (final color in AppAccentColor.values)
        tester.getTopLeft(find.bySemanticsLabel(color.label)).dy,
    };
    expect(tops, hasLength(1));
  });
}

extension on AppAccentColor {
  String get label => switch (this) {
    AppAccentColor.designDefault => 'Default',
    _ => name[0].toUpperCase() + name.substring(1),
  };
}
