import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../../test_utils/test_wrapper.dart';
import '../../mocks.dart';

void main() {
  Widget picker(List<CallReactionData> reactions, {double width = 400}) =>
      TestWrapper(
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            final videoTheme = StreamVideoTheme.of(context);

            return Theme(
              data: theme.copyWith(
                extensions: [
                  for (final extension in theme.extensions.values)
                    if (extension is! StreamVideoTheme) extension,
                  videoTheme.copyWith(
                    callControlsTheme: videoTheme.callControlsTheme.copyWith(
                      callReactions: reactions,
                    ),
                  ),
                ],
              ),
              child: Center(
                child: SizedBox(
                  width: width,
                  child: StreamCallReactionPicker(call: MockCall()),
                ),
              ),
            );
          },
        ),
      );

  testWidgets('shows the reactions of a StreamCallControlsTheme above it', (
    tester,
  ) async {
    await tester.pumpWidget(
      TestWrapper(
        child: StreamCallControlsTheme(
          data: const StreamCallControlsThemeData(
            callReactions: [
              CallReactionData(type: 'heart', emojiCode: ':heart:', icon: '❤️'),
            ],
          ),
          child: SizedBox(
            width: 400,
            child: StreamCallReactionPicker(call: MockCall()),
          ),
        ),
      ),
    );

    expect(find.text('❤️'), findsOneWidget);
    // The app-wide reactions are replaced, not added to.
    expect(find.text('👍'), findsNothing);
  });

  testWidgets('shows no raise-hand button without a :raise-hand: reaction', (
    tester,
  ) async {
    await tester.pumpWidget(
      picker(const [
        CallReactionData(type: 'like', emojiCode: ':like:', icon: '👍'),
        CallReactionData(type: 'heart', emojiCode: ':heart:', icon: '❤️'),
      ]),
    );

    expect(find.text('👍'), findsOneWidget);
    expect(find.text('❤️'), findsOneWidget);
    expect(find.text('Raise hand'), findsNothing);
  });

  testWidgets('scrolls a row of reactions wider than the picker', (
    tester,
  ) async {
    await tester.pumpWidget(
      picker(width: 320, [
        for (var i = 0; i < 12; i++)
          CallReactionData(type: 'r$i', emojiCode: ':r$i:', icon: '😊'),
        const CallReactionData(
          type: 'raise-hand',
          emojiCode: ':raise-hand:',
          icon: '✋',
        ),
      ]),
    );

    expect(tester.takeException(), isNull);
    final row = find.byType(SingleChildScrollView);
    expect(tester.getSize(row).width, lessThanOrEqualTo(320));

    final firstBefore = tester.getRect(find.text('😊').first);
    await tester.drag(row, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('😊').first).left,
      lessThan(firstBefore.left),
    );
  });
}
