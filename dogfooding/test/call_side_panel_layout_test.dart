import 'dart:async';
import 'dart:ui';

import 'package:flutter_dogfooding/widgets/side_panel/call_side_panel_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Smaller than the 800x600 test surface, so the body is never clamped.
  const bodySize = Size(700, 500);

  const gridKey = ValueKey('grid');
  const panelKey = ValueKey('panel');

  /// A stand-in that fills whatever it is given, so the assertions below
  /// measure the layout rather than an intrinsic size.
  Widget filler(Key key) => SizedBox.expand(
    key: key,
    child: const ColoredBox(color: Color(0xFF000000)),
  );

  Widget wrap({
    required Animation<double> animation,
    required bool fullScreen,
    bool withPanel = true,
    double coveredTopExtent = 0,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return MaterialApp(
      home: Center(
        child: SizedBox.fromSize(
          size: bodySize,
          child: Directionality(
            textDirection: textDirection,
            child: CallSidePanelLayout(
              animation: animation,
              fullScreen: fullScreen,
              coveredTopExtent: coveredTopExtent,
              panel: withPanel ? filler(panelKey) : null,
              child: filler(gridKey),
            ),
          ),
        ),
      ),
    );
  }

  Rect body(WidgetTester tester) =>
      tester.getRect(find.byType(CallSidePanelLayout));

  group('docked', () {
    testWidgets('an open panel takes its width from the grid', (tester) async {
      await tester.pumpWidget(
        wrap(animation: kAlwaysCompleteAnimation, fullScreen: false),
      );

      expect(tester.getSize(find.byKey(gridKey)).width, bodySize.width - 360);
      expect(tester.getSize(find.byKey(panelKey)).width, 360);
      // Stretched, not settled at an intrinsic height.
      expect(tester.getSize(find.byKey(panelKey)).height, bodySize.height);
    });

    testWidgets('a closed panel leaves the grid its full width', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(animation: kAlwaysDismissedAnimation, fullScreen: false),
      );

      expect(tester.getSize(find.byKey(gridKey)).width, bodySize.width);
    });

    testWidgets('the panel keeps its full width while clipped', (tester) async {
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 250),
      )..value = 0.5;
      addTearDown(controller.dispose);

      await tester.pumpWidget(wrap(animation: controller, fullScreen: false));

      // Half the panel's width is given up by the grid...
      expect(tester.getSize(find.byKey(gridKey)).width, bodySize.width - 180);
      // ...but the panel itself never reflows, it is only clipped.
      expect(tester.getSize(find.byKey(panelKey)).width, 360);
      // Its leading edge travels with the growing box, so the content slides
      // in rather than being uncovered in place.
      expect(
        tester.getRect(find.byKey(panelKey)).left,
        body(tester).right - 180,
      );
    });

    testWidgets('the covered extent is ignored beside the grid', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          animation: kAlwaysCompleteAnimation,
          fullScreen: false,
          coveredTopExtent: 56,
        ),
      );

      // Nothing is covered when the panel is docked, so the grid keeps its
      // full height.
      expect(tester.getSize(find.byKey(gridKey)).height, bodySize.height);
    });

    testWidgets('no panel means no divided width', (tester) async {
      await tester.pumpWidget(
        wrap(
          animation: kAlwaysCompleteAnimation,
          fullScreen: false,
          withPanel: false,
        ),
      );

      expect(tester.getSize(find.byKey(gridKey)).width, bodySize.width);
      expect(find.byKey(panelKey), findsNothing);
    });
  });

  group('full screen', () {
    testWidgets('an open panel covers the whole body', (tester) async {
      await tester.pumpWidget(
        wrap(animation: kAlwaysCompleteAnimation, fullScreen: true),
      );

      expect(tester.getRect(find.byKey(panelKey)), body(tester));
    });

    testWidgets('a closed panel waits off the trailing edge', (tester) async {
      await tester.pumpWidget(
        wrap(animation: kAlwaysDismissedAnimation, fullScreen: true),
      );

      expect(tester.getRect(find.byKey(panelKey)).left, body(tester).right);
    });

    testWidgets('the grid keeps the height the covered chrome gave up', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          animation: kAlwaysCompleteAnimation,
          fullScreen: true,
          coveredTopExtent: 56,
        ),
      );

      final grid = tester.getRect(find.byKey(gridKey));

      expect(grid.height, bodySize.height - 56);
      expect(grid.top - body(tester).top, 56);
      // The grid keeps its full width — nothing is docked beside it.
      expect(grid.width, bodySize.width);
    });

    testWidgets('no panel means the covered chrome is not given back', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          animation: kAlwaysDismissedAnimation,
          fullScreen: true,
          withPanel: false,
          coveredTopExtent: 56,
        ),
      );

      // There is no panel covering the chrome, so padding the grid down would
      // leave a gap under a bar that is still on screen.
      expect(tester.getRect(find.byKey(gridKey)), body(tester));
    });
  });

  testWidgets('a panel behind a global key survives crossing the breakpoint', (
    tester,
  ) async {
    // The two layouts hang the panel in different places — a Row in one, a
    // Stack in the other — so without the key the chat would remount and lose
    // its scroll offset when the window crossed the breakpoint.
    _ScrollProbeState.mounts = 0;
    final key = GlobalKey<_ScrollProbeState>();

    Widget at({required bool fullScreen}) => MaterialApp(
      home: CallSidePanelLayout(
        animation: kAlwaysCompleteAnimation,
        fullScreen: fullScreen,
        panel: _ScrollProbe(key: key),
        child: filler(gridKey),
      ),
    );

    await tester.pumpWidget(at(fullScreen: false));
    expect(_ScrollProbeState.mounts, 1);
    key.currentState!.offset = 120;

    await tester.pumpWidget(at(fullScreen: true));
    expect(_ScrollProbeState.mounts, 1, reason: 'the panel was remounted');
    expect(key.currentState!.offset, 120, reason: 'panel state was lost');

    await tester.pumpWidget(at(fullScreen: false));
    expect(_ScrollProbeState.mounts, 1, reason: 'the panel was remounted back');
    expect(key.currentState!.offset, 120);
  });

  testWidgets('the call content survives crossing the breakpoint', (
    tester,
  ) async {
    // The content moves between the two shapes the same way the panel does,
    // and it carries every video renderer in the call. Remounting it tears
    // those down, so the whole call blanks until the tracks decode a frame
    // again.
    _ScrollProbeState.mounts = 0;

    Widget at({required bool fullScreen}) => MaterialApp(
      home: CallSidePanelLayout(
        animation: kAlwaysCompleteAnimation,
        fullScreen: fullScreen,
        panel: filler(panelKey),
        child: const _ScrollProbe(),
      ),
    );

    await tester.pumpWidget(at(fullScreen: false));
    expect(_ScrollProbeState.mounts, 1);

    await tester.pumpWidget(at(fullScreen: true));
    expect(_ScrollProbeState.mounts, 1, reason: 'the content was remounted');

    await tester.pumpWidget(at(fullScreen: false));
    expect(
      _ScrollProbeState.mounts,
      1,
      reason: 'the content was remounted back',
    );
  });

  group('at a half-open fold', () {
    // The test surface is 800x600, the body centred in it at (50, 50).
    void fold(WidgetTester tester, Rect bounds) {
      tester.view.displayFeatures = [
        DisplayFeature(
          bounds: bounds,
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ];
      addTearDown(tester.view.resetDisplayFeatures);
    }

    testWidgets('docks in the trailing half, into a hinge', (tester) async {
      fold(tester, const Rect.fromLTWH(380, 0, 40, 600));

      await tester.pumpWidget(
        wrap(animation: kAlwaysCompleteAnimation, fullScreen: true),
      );
      await tester.pump();

      // The two meet half the grid's 8 padding past the middle of the hinge,
      // so the tiles and the card keep that gap centred on it.
      expect(tester.getRect(find.byKey(gridKey)).right, 404);
      expect(tester.getRect(find.byKey(panelKey)).left, 404);
      expect(tester.getRect(find.byKey(panelKey)).right, 750);
    });

    testWidgets('docks in the leading half in right-to-left', (tester) async {
      fold(tester, const Rect.fromLTWH(400, 0, 0, 600));

      await tester.pumpWidget(
        wrap(
          animation: kAlwaysCompleteAnimation,
          fullScreen: false,
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();

      expect(
        tester.getRect(find.byKey(panelKey)),
        const Rect.fromLTRB(50, 50, 396, 550),
      );
      expect(tester.getRect(find.byKey(gridKey)).left, 396);
    });

    testWidgets('gives the call its final box as soon as the panel moves', (
      tester,
    ) async {
      fold(tester, const Rect.fromLTWH(400, 0, 0, 600));
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 250),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(wrap(animation: controller, fullScreen: false));
      await tester.pump();
      expect(tester.getRect(find.byKey(gridKey)).right, 750);

      // Opening: the call takes the leading half on the first frame, and the
      // panel slides over the other one.
      unawaited(controller.forward());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getRect(find.byKey(gridKey)).right, 404);
      expect(tester.getRect(find.byKey(panelKey)).left, greaterThan(404));

      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(panelKey)).left, 404);

      // Closing: the call has its whole box back on the first frame.
      unawaited(controller.reverse());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getRect(find.byKey(gridKey)).right, 750);
      await tester.pumpAndSettle();
    });

    testWidgets('docks in the bottom half in tabletop', (tester) async {
      fold(tester, const Rect.fromLTWH(0, 300, 800, 0));

      await tester.pumpWidget(
        wrap(animation: kAlwaysCompleteAnimation, fullScreen: true),
      );
      await tester.pump();

      expect(tester.getRect(find.byKey(gridKey)).bottom, 304);
      expect(
        tester.getRect(find.byKey(panelKey)),
        const Rect.fromLTRB(50, 304, 750, 550),
      );
    });
  });
}

/// Stands in for the chat, whose scroll offset is what the key protects.
class _ScrollProbe extends StatefulWidget {
  const _ScrollProbe({super.key});

  @override
  State<_ScrollProbe> createState() => _ScrollProbeState();
}

class _ScrollProbeState extends State<_ScrollProbe> {
  /// How many times any probe has been built from scratch.
  static int mounts = 0;

  double offset = 0;

  @override
  void initState() {
    super.initState();
    mounts++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
