import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../test_utils/test_wrapper.dart';

void main() {
  const appBackground = Color(0xFF112233);
  const appElevation = 3.0;
  const appPadding = EdgeInsets.all(7);

  group('StreamCallControlsTheme', () {
    final videoTheme = StreamVideoTheme.light().copyWith(
      callControlsTheme: const StreamCallControlsThemeData(
        backgroundColor: appBackground,
        elevation: appElevation,
        callReactions: [
          CallReactionData(type: 'reaction', emojiCode: ':a:', icon: 'A'),
        ],
      ),
    );

    testWidgets('resolves the app-wide theme without an ancestor', (
      tester,
    ) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => child,
        resolve: StreamCallControlsTheme.of,
      );

      expect(resolved, videoTheme.callControlsTheme);
    });

    testWidgets('overrides only what the ancestor sets', (tester) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => StreamCallControlsTheme(
          data: const StreamCallControlsThemeData(elevation: 12),
          child: child,
        ),
        resolve: StreamCallControlsTheme.of,
      );

      expect(resolved.elevation, 12);
      // Set app-wide and left alone by the ancestor: kept.
      expect(resolved.backgroundColor, appBackground);
      expect(resolved.callReactions.single.emojiCode, ':a:');
    });

    testWidgets('keeps the app-wide values it leaves unset, not defaults', (
      tester,
    ) async {
      final dark = StreamVideoTheme.dark();
      // Dark's bar colour, not the data class's white.
      expect(dark.callControlsTheme.backgroundColor, isNot(Colors.white));

      final resolved = await _resolve(
        tester,
        videoTheme: dark,
        wrap: (child) => StreamCallControlsTheme(
          data: const StreamCallControlsThemeData(elevation: 12),
          child: child,
        ),
        resolve: StreamCallControlsTheme.of,
      );

      expect(resolved.elevation, 12);
      expect(resolved.backgroundColor, dark.callControlsTheme.backgroundColor);
    });

    testWidgets(
      'an inner theme built from of(context) keeps the outer values',
      (tester) async {
        final resolved = await _resolve(
          tester,
          videoTheme: videoTheme,
          wrap: (child) => StreamCallControlsTheme(
            data: const StreamCallControlsThemeData(spacing: 20),
            child: Builder(
              builder: (context) => StreamCallControlsTheme(
                data: StreamCallControlsTheme.of(
                  context,
                ).merge(const StreamCallControlsThemeData(elevation: 12)),
                child: child,
              ),
            ),
          ),
          resolve: StreamCallControlsTheme.of,
        );

        expect(resolved.spacing, 20);
        expect(resolved.elevation, 12);
        expect(resolved.backgroundColor, appBackground);
      },
    );

    testWidgets('a plain inner theme merges over the app-wide theme only', (
      tester,
    ) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => StreamCallControlsTheme(
          data: const StreamCallControlsThemeData(spacing: 20),
          child: StreamCallControlsTheme(
            data: const StreamCallControlsThemeData(elevation: 12),
            child: child,
          ),
        ),
        resolve: StreamCallControlsTheme.of,
      );

      // Like the component themes, only the nearest ancestor is merged.
      expect(resolved.elevation, 12);
      expect(resolved.spacing, videoTheme.callControlsTheme.spacing);
      expect(resolved.backgroundColor, appBackground);
    });
  });

  group('StreamCallControlsThemeData', () {
    test('reads its defaults where nothing is set', () {
      const theme = StreamCallControlsThemeData();

      expect(theme.elevation, 8);
      expect(theme.backgroundColor, Colors.white);
      expect(theme.callReactions, hasLength(3));
    });

    test('merge keeps the properties the other theme leaves unset', () {
      const base = StreamCallControlsThemeData(
        backgroundColor: appBackground,
        padding: appPadding,
      );

      final merged = base.merge(
        const StreamCallControlsThemeData(elevation: 12),
      );

      expect(merged.elevation, 12);
      expect(merged.backgroundColor, appBackground);
      expect(merged.padding, appPadding);
    });

    test('a value set to the default still overrides on merge', () {
      const base = StreamCallControlsThemeData(elevation: appElevation);

      final merged = base.merge(
        const StreamCallControlsThemeData(elevation: 8),
      );

      expect(merged.elevation, 8);
    });

    test('lerp keeps a property neither theme sets unset', () {
      const a = StreamCallControlsThemeData(elevation: 2);
      const b = StreamCallControlsThemeData(elevation: 4);

      final lerped = a.lerp(b, 0.5);

      expect(lerped.elevation, 3);
      expect(lerped, const StreamCallControlsThemeData(elevation: 3));
      expect(
        const StreamCallControlsThemeData(
          backgroundColor: appBackground,
        ).merge(lerped).backgroundColor,
        appBackground,
      );
    });

    test('StreamVideoTheme.copyWith keeps what the new theme leaves unset', () {
      final dark = StreamVideoTheme.dark();
      // Dark's bar colour, not the data class's white.
      expect(dark.callControlsTheme.backgroundColor, isNot(Colors.white));

      final copy = dark.copyWith(
        callControlsTheme: const StreamCallControlsThemeData(elevation: 12),
      );

      expect(copy.callControlsTheme.elevation, 12);
      expect(
        copy.callControlsTheme.backgroundColor,
        dark.callControlsTheme.backgroundColor,
      );
    });
  });

  group('StreamLivestreamTheme', () {
    final videoTheme = StreamVideoTheme.light().copyWith(
      livestreamTheme: const StreamLivestreamThemeData(
        hostsGridPadding: appPadding,
        hostsGridMainAxisSpacing: 9,
      ),
    );

    testWidgets('resolves the app-wide theme without an ancestor', (
      tester,
    ) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => child,
        resolve: StreamLivestreamTheme.of,
      );

      expect(resolved, videoTheme.livestreamTheme);
    });

    testWidgets('overrides only what the ancestor sets', (tester) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => StreamLivestreamTheme(
          data: const StreamLivestreamThemeData(hostsGridCrossAxisSpacing: 11),
          child: child,
        ),
        resolve: StreamLivestreamTheme.of,
      );

      expect(resolved.hostsGridCrossAxisSpacing, 11);
      expect(resolved.hostsGridPadding, appPadding);
      expect(resolved.hostsGridMainAxisSpacing, 9);
      // Set by StreamVideoTheme.light() and left alone: kept.
      expect(
        // ignore: deprecated_member_use
        resolved.liveButtonColor,
        // ignore: deprecated_member_use
        StreamVideoTheme.light().livestreamTheme.liveButtonColor,
      );
    });
  });

  group('StreamCallContentTheme', () {
    final videoTheme = StreamVideoTheme.light().copyWith(
      callContentTheme: const StreamCallContentThemeData(
        callContentBackgroundColor: appBackground,
      ),
    );

    testWidgets('resolves the app-wide theme without an ancestor', (
      tester,
    ) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => child,
        resolve: StreamCallContentTheme.of,
      );

      expect(resolved.callContentBackgroundColor, appBackground);
    });

    testWidgets('an ancestor that sets nothing keeps the app-wide value', (
      tester,
    ) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => StreamCallContentTheme(
          data: const StreamCallContentThemeData(),
          child: child,
        ),
        resolve: StreamCallContentTheme.of,
      );

      expect(resolved.callContentBackgroundColor, appBackground);
    });

    testWidgets('an ancestor overrides the background', (tester) async {
      const local = Color(0xFF445566);

      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => StreamCallContentTheme(
          data: const StreamCallContentThemeData(
            callContentBackgroundColor: local,
          ),
          child: child,
        ),
        resolve: StreamCallContentTheme.of,
      );

      expect(resolved.callContentBackgroundColor, local);
    });

    testWidgets('incomingCallThemeOf resolves the same as of', (
      tester,
    ) async {
      const local = Color(0xFF445566);

      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => StreamCallContentTheme(
          data: const StreamCallContentThemeData(
            callContentBackgroundColor: local,
          ),
          child: child,
        ),
        // ignore: deprecated_member_use_from_same_package
        resolve: StreamCallContentTheme.incomingCallThemeOf,
      );

      expect(resolved.callContentBackgroundColor, local);
    });
  });

  group('StreamUserAvatarTheme', () {
    const appSelection = Color(0xFF778899);
    final videoTheme = StreamVideoTheme.dark().copyWith(
      userAvatarTheme: const StreamUserAvatarThemeData(
        selectionColor: appSelection,
        initialsBackground: appBackground,
      ),
    );

    testWidgets('resolves the app-wide theme without an ancestor', (
      tester,
    ) async {
      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => child,
        resolve: StreamUserAvatarTheme.of,
      );

      expect(resolved, videoTheme.userAvatarTheme);
    });

    testWidgets('overrides only what the ancestor sets', (tester) async {
      const constraints = BoxConstraints.tightFor(width: 80, height: 80);

      final resolved = await _resolve(
        tester,
        videoTheme: videoTheme,
        wrap: (child) => StreamUserAvatarTheme(
          data: const StreamUserAvatarThemeData(constraints: constraints),
          child: child,
        ),
        resolve: StreamUserAvatarTheme.of,
      );

      expect(resolved.constraints, constraints);
      expect(resolved.selectionColor, appSelection);
      expect(resolved.initialsBackground, appBackground);
      // Set by StreamVideoTheme.dark() from the colour theme, not the data
      // class's white.
      final dark = StreamVideoTheme.dark().userAvatarTheme.initialsTextStyle;
      expect(dark.color, isNot(Colors.white));
      expect(resolved.initialsTextStyle, dark);
    });
  });
}

/// Pumps [StreamVideoTheme] [videoTheme] app-wide, wraps the probe in
/// [wrap], and returns what [resolve] reads below it.
Future<T> _resolve<T>(
  WidgetTester tester, {
  required StreamVideoTheme videoTheme,
  required Widget Function(Widget child) wrap,
  required T Function(BuildContext context) resolve,
}) async {
  late T resolved;
  await tester.pumpWidget(
    MaterialApp(
      theme: streamTestTheme().copyWith(
        extensions: [StreamTheme.light(), videoTheme],
      ),
      home: wrap(
        Builder(
          builder: (context) {
            resolved = resolve(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );
  return resolved;
}
