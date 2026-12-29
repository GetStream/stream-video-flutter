import 'dart:ui'
    show DisplayFeature, DisplayFeatureState, DisplayFeatureType, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../../test_utils/test_wrapper.dart';

class _MockCoordinatorClient extends Mock implements CoordinatorClient {}

void main() {
  late Call call;

  // A real call, since sending a reaction is an extension a mock cannot
  // stub. Without the createReaction capability the send fails without
  // reaching the coordinator.
  setUp(() {
    final coordinatorClient = _MockCoordinatorClient();
    when(
      () => coordinatorClient.events,
    ).thenAnswer((_) => MutableSharedEmitter<StreamVideoEvent>());

    call =
        StreamVideo.forTesting(
          'test-api-key',
          user: const User(id: 'test-user'),
          userToken:
              'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiSm9obiBEb2UifQ.hrrtiYCtfs2cowE2sx2dypxoXhsEE8pQl-V6Nq4i8qU',
          options: StreamVideoOptions(autoConnect: false),
          coordinatorClient: coordinatorClient,
        ).makeCall(
          callType: StreamCallType.defaultType(),
          id: 'test-call',
        );
  });

  tearDown(StreamVideo.reset);

  Widget buttonAt(
    Alignment alignment, {
    TargetPlatform platform = TargetPlatform.macOS,
    VerticalDirection menuDirection = .up,
  }) => TestWrapper(
    platform: platform,
    child: SizedBox.expand(
      child: Padding(
        // Clear of the bottom of the window, as a control bar over the home
        // indicator would be.
        padding: const EdgeInsets.only(bottom: 40),
        child: Align(
          alignment: alignment,
          child: StreamAddReactionButton(
            call: call,
            menuDirection: menuDirection,
          ),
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

  testWidgets('opens the picker below the button when asked to', (
    tester,
  ) async {
    await tester.pumpWidget(
      buttonAt(
        Alignment.topCenter,
        menuDirection: .down,
      ),
    );
    await tester.tap(find.byType(StreamAddReactionButton));
    await tester.pumpAndSettle();

    final button = tester.getRect(find.byType(StreamAddReactionButton));
    expect(picker(tester).top, greaterThan(button.bottom));
  });

  testWidgets('is selected while the picker is open', (tester) async {
    final handle = tester.ensureSemantics();
    Tristate isSelected() => tester
        .getSemantics(
          find.descendant(
            of: find.byType(CallControlButton),
            matching: find.byType(StreamButton),
          ),
        )
        .flagsCollection
        .isSelected;

    await tester.pumpWidget(buttonAt(Alignment.bottomCenter));
    expect(isSelected(), Tristate.isFalse);

    await tester.tap(find.byType(StreamAddReactionButton));
    await tester.pumpAndSettle();
    expect(isSelected(), Tristate.isTrue);

    await tester.tap(find.byType(CallControlButton));
    await tester.pumpAndSettle();
    expect(isSelected(), Tristate.isFalse);
    handle.dispose();
  });

  for (final (name, platform) in [
    ('menu', TargetPlatform.macOS),
    ('sheet', TargetPlatform.android),
  ]) {
    testWidgets('the $name shows the reactions of a StreamCallControlsTheme', (
      tester,
    ) async {
      await tester.pumpWidget(
        TestWrapper(
          platform: platform,
          child: SizedBox.expand(
            child: StreamCallControlsTheme(
              data: const StreamCallControlsThemeData(
                callReactions: [
                  CallReactionData(
                    type: 'heart',
                    emojiCode: ':heart:',
                    icon: '❤️',
                  ),
                ],
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: StreamAddReactionButton(call: call),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(StreamAddReactionButton));
      await tester.pumpAndSettle();

      // On mobile the picker opens in a sheet on the root navigator, which
      // the theme reaches only as an InheritedTheme the sheet captures.
      expect(find.text('❤️'), findsOneWidget);
      expect(find.text('👍'), findsNothing);
    });
  }

  for (final (name, platform) in [
    ('menu', TargetPlatform.macOS),
    ('sheet', TargetPlatform.iOS),
  ]) {
    for (final label in ['👍', 'Raise hand']) {
      testWidgets('closes the $name when $label is picked', (tester) async {
        await tester.pumpWidget(
          buttonAt(Alignment.bottomCenter, platform: platform),
        );
        await tester.tap(find.byType(StreamAddReactionButton));
        await tester.pumpAndSettle();
        expect(find.byType(StreamCallReactionPicker), findsOneWidget);

        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.byType(StreamCallReactionPicker), findsNothing);
      });
    }
  }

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
