import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../test_utils/test_wrapper.dart';
import '../mocks.dart';

void main() {
  final shadowColor = StreamColorScheme.light().shadowColor;

  testWidgets(
    'StreamFloatingParticipantTile casts its shadow in StreamColorScheme.shadowColor',
    (tester) async {
      await tester.pumpWidget(TestWrapper(child: _floatingTile()));

      expect(_castShadowColors(tester), {shadowColor});
    },
  );

  testWidgets(
    'StreamFloatingParticipantTile prefers the shadow color of its style',
    (tester) async {
      const styleShadowColor = Color(0xFF654321);

      await tester.pumpWidget(
        TestWrapper(
          child: _floatingTile(
            style: const StreamFloatingParticipantTileStyle(
              shadowColor: styleShadowColor,
            ),
          ),
        ),
      );

      expect(_castShadowColors(tester), {styleShadowColor});
    },
  );

  testWidgets(
    'PortraitCallControls casts its shadow in StreamColorScheme.shadowColor',
    (tester) async {
      await tester.pumpWidget(
        const TestWrapper(
          child: PortraitCallControls(options: [Text('Mute')]),
        ),
      );

      expect(_castShadowColors(tester), {shadowColor});
    },
  );
}

Widget _floatingTile({StreamFloatingParticipantTileStyle? style}) {
  return StreamFloatingParticipantTile(
    call: MockCall(),
    participant: MockCallParticipantState(),
    style: style,
    participantBuilder: (_, _, _) => const SizedBox.expand(),
  );
}

// The colors of every shadow painted at a non-zero elevation.
Set<Color> _castShadowColors(WidgetTester tester) => {
  for (final shape in tester.widgetList<PhysicalShape>(
    find.byType(PhysicalShape),
  ))
    if (shape.elevation > 0) shape.shadowColor,
  for (final model in tester.widgetList<PhysicalModel>(
    find.byType(PhysicalModel),
  ))
    if (model.elevation > 0) model.shadowColor,
};
