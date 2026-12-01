import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../../test_utils/test_wrapper.dart';
import '../../mocks.dart';

void main() {
  late MockCall call;

  setUp(() => call = MockCall());

  Widget buttonAt(
    Alignment alignment, {
    TargetPlatform platform = TargetPlatform.macOS,
  }) => TestWrapper(
    platform: platform,
    child: SizedBox.expand(
      child: Padding(
        // Clear of the bottom of the window, as a control bar over the home
        // indicator would be.
        padding: const EdgeInsets.only(bottom: 40),
        child: Align(
          alignment: alignment,
          child: StreamAddReactionButton(call: call),
        ),
      ),
    ),
  );

  Rect picker(WidgetTester tester) =>
      tester.getRect(find.byType(StreamCallReactionPicker));

  testWidgets('opens the picker above the button', (tester) async {
    await tester.pumpWidget(buttonAt(Alignment.bottomCenter));
    await tester.tap(find.byType(StreamAddReactionButton));
    await tester.pumpAndSettle();

    final button = tester.getRect(find.byType(StreamAddReactionButton));
    expect(picker(tester).bottom, lessThan(button.top));
  });

  testWidgets('is selected while the picker is open', (tester) async {
    bool isSelected() => tester
        .widget<CallControlButton>(find.byType(CallControlButton))
        .isSelected;

    await tester.pumpWidget(buttonAt(Alignment.bottomCenter));
    expect(isSelected(), isFalse);

    await tester.tap(find.byType(StreamAddReactionButton));
    await tester.pumpAndSettle();
    expect(isSelected(), isTrue);

    await tester.tap(find.byType(CallControlButton));
    await tester.pumpAndSettle();
    expect(isSelected(), isFalse);
  });

  testWidgets('shows raising a hand as a button below the emoji', (
    tester,
  ) async {
    await tester.pumpWidget(buttonAt(Alignment.bottomCenter));
    await tester.tap(find.byType(StreamAddReactionButton));
    await tester.pumpAndSettle();

    expect(find.text('👍'), findsOneWidget);
    expect(find.text('🎉'), findsOneWidget);
    expect(find.text('✋'), findsNothing);
    expect(
      tester.getRect(find.text('Raise hand')).top,
      greaterThan(tester.getRect(find.text('👍')).bottom),
    );
  });

  group('on a half-open fold', () {
    const fold = Rect.fromLTWH(580, 0, 40, 800);

    void foldWindow(WidgetTester tester) {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(1200, 800)
        ..displayFeatures = const [
          DisplayFeature(
            bounds: fold,
            type: DisplayFeatureType.hinge,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ];
      addTearDown(tester.view.reset);
    }

    for (final (name, alignment) in [
      ('left', const Alignment(-0.1, 1)),
      ('right', const Alignment(0.1, 1)),
    ]) {
      testWidgets('keeps the menu in the $name half', (tester) async {
        foldWindow(tester);

        await tester.pumpWidget(buttonAt(alignment));
        await tester.tap(find.byType(StreamAddReactionButton));
        await tester.pumpAndSettle();

        final rect = picker(tester);
        final button = tester.getRect(find.byType(StreamAddReactionButton));
        expect(
          rect.right <= fold.left || rect.left >= fold.right,
          isTrue,
          reason: 'the picker $rect runs into the fold $fold',
        );
        expect(rect.center.dx < fold.left, button.center.dx < fold.left);
      });

      testWidgets('keeps the sheet in the $name half', (tester) async {
        foldWindow(tester);

        await tester.pumpWidget(
          buttonAt(alignment, platform: TargetPlatform.iOS),
        );
        await tester.tap(find.byType(StreamAddReactionButton));
        await tester.pumpAndSettle();

        final rect = picker(tester);
        final button = tester.getRect(find.byType(StreamAddReactionButton));
        expect(
          rect.right <= fold.left || rect.left >= fold.right,
          isTrue,
          reason: 'the picker $rect runs into the fold $fold',
        );
        expect(rect.center.dx < fold.left, button.center.dx < fold.left);
      });
    }
  });
}
