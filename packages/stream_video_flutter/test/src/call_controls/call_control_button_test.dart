import 'dart:ui' show Tristate;

import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../test_utils/goldens.dart';
import '../../test_utils/test_wrapper.dart';

void main() {
  const icons = StreamIcons();

  for (final brightness in Brightness.values) {
    streamGoldenTest(
      'CallControlButton paints one tone per state',
      fileName: 'call_control_button',
      brightness: brightness,
      builder: () => GoldenTestGroup(
        columns: 3,
        children: [
          GoldenTestScenario(
            name: 'neutral',
            child: CallControlButton(
              icon: Icon(icons.voiceFill),
              onPressed: () {},
            ),
          ),
          GoldenTestScenario(
            name: 'negative',
            child: CallControlButton(
              icon: Icon(icons.voiceOffFill),
              tone: .negative,
              onPressed: () {},
            ),
          ),
          GoldenTestScenario(
            name: 'positive',
            child: CallControlButton(
              icon: Icon(icons.phoneFill),
              tone: .positive,
              onPressed: () {},
            ),
          ),
          GoldenTestScenario(
            name: 'error badge',
            child: CallControlButton(
              icon: Icon(icons.voiceOffFill),
              tone: .negative,
              badge: const CallControlErrorBadge(),
              onPressed: () {},
            ),
          ),
          // A null callback is what disables the button; the badge is a
          // separate axis, so both can be true at once.
          GoldenTestScenario(
            name: 'disabled',
            child: CallControlButton(icon: Icon(icons.voiceFill)),
          ),
          GoldenTestScenario(
            name: 'disabled with badge',
            child: CallControlButton(
              icon: Icon(icons.videoOffFill),
              tone: .negative,
              badge: const CallControlErrorBadge(),
            ),
          ),
        ],
      ),
    );
  }

  group('selected state', () {
    Future<Tristate> selected(WidgetTester tester, Widget button) async {
      await tester.pumpWidget(TestWrapper(child: button));
      return tester
          .getSemantics(find.byType(StreamButton))
          .flagsCollection
          .isSelected;
    }

    testWidgets('is not announced when not given', (tester) async {
      final handle = tester.ensureSemantics();
      expect(
        await selected(
          tester,
          CallControlButton(icon: Icon(icons.voiceFill), onPressed: () {}),
        ),
        Tristate.none,
      );
      handle.dispose();
    });

    testWidgets('is announced when given', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (isSelected, expected) in [
        (true, Tristate.isTrue),
        (false, Tristate.isFalse),
      ]) {
        expect(
          await selected(
            tester,
            CallControlButton(
              icon: Icon(icons.voiceFill),
              isSelected: isSelected,
              onPressed: () {},
            ),
          ),
          expected,
        );
      }
      handle.dispose();
    });
  });
}
