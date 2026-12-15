import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../test_utils/test_wrapper.dart';
import '../mocks.dart';

final _icons = StreamTheme.light().icons;

const _longName =
    'Bartholomew Fitzgerald-Montgomery the Third of Northumberland';

MockCallParticipantState _participant({
  String name = 'Rene Floor',
  bool isSpeaking = false,
  bool isAudioEnabled = true,
  bool isVideoEnabled = true,
  SfuConnectionQuality quality = SfuConnectionQuality.excellent,
  bool hasReaction = false,
}) {
  final participant = MockCallParticipantState();
  when(() => participant.name).thenReturn(name);
  when(() => participant.isSpeaking).thenReturn(isSpeaking);
  when(() => participant.isAudioEnabled).thenReturn(isAudioEnabled);
  when(() => participant.isVideoEnabled).thenReturn(isVideoEnabled);
  when(() => participant.connectionQuality).thenReturn(quality);
  when(() => participant.reaction).thenReturn(
    hasReaction ? _reaction : null,
  );
  return participant;
}

// The default theme's ':like:' reaction, whose icon the tile draws.
final _reaction = CallReaction(
  type: 'reaction',
  emojiCode: ':like:',
  user: CallUser.empty(),
);

const _reactionIcon = '\u{1F44D}';

StreamParticipantTileAction _pin() => StreamParticipantTileAction(
  icon: Icons.push_pin,
  label: 'Pin',
  onPressed: () {},
);

Widget _tile({
  required CallParticipantState participant,
  required double width,
  required double height,
  List<StreamParticipantTileAction>? actions,
  StreamParticipantTileActionsBuilder? actionsBuilder,
  StreamParticipantTileChromePolicy? chromePolicy,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final tile = StreamParticipantTile(
    call: MockCall(),
    participant: participant,
    actions: actions,
    actionsBuilder: actionsBuilder,
    // The renderer needs a live call to publish tracks.
    videoRendererBuilder: (_, _, _) =>
        const ColoredBox(color: Color(0xFF102030)),
  );

  return TestWrapper(
    child: Directionality(
      textDirection: textDirection,
      child: Center(
        child: SizedBox(
          width: width,
          height: height,
          child: switch (chromePolicy) {
            final policy? => StreamParticipantTileTheme(
              data: StreamParticipantTileThemeData(chromePolicy: policy),
              child: tile,
            ),
            null => tile,
          },
        ),
      ),
    ),
  );
}

// The circle the button paints, rather than the tap target around it.
final _paintedButton = find
    .descendant(of: find.byType(StreamButton), matching: find.byType(Material))
    .first;

StreamParticipantTileChrome _minimalPolicy(
  StreamParticipantTileChromeDetails details,
) => StreamParticipantTileChrome.minimal;

void main() {
  group('bottom toolbar', () {
    // The defect this layout exists to fix: the name used to be a Stack child
    // aligned bottom-left and the indicator one aligned bottom-right, so a long
    // name slid underneath the indicator instead of truncating.
    for (final width in [400.0, 320.0, 240.0, 200.0, 160.0, 152.0]) {
      testWidgets('a long name never reaches the indicator at ${width}px', (
        tester,
      ) async {
        await tester.pumpWidget(
          _tile(
            participant: _participant(name: _longName),
            width: width,
            height: 300,
          ),
        );

        expect(tester.takeException(), isNull);

        final label = tester.getRect(
          find.byType(DefaultStreamParticipantLabel),
        );
        final indicator = tester.getRect(
          find.byType(DefaultStreamConnectionQualityIndicator),
        );

        expect(
          label.right,
          lessThanOrEqualTo(indicator.left),
          reason: 'the name pill overlaps the connection quality indicator',
        );
      });
    }

    testWidgets('a long name ellipsizes rather than overflowing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(name: _longName),
          width: 200,
          height: 300,
        ),
      );

      expect(tester.takeException(), isNull);

      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(_longName),
      );
      expect(paragraph.didExceedMaxLines, isTrue);
    });

    testWidgets('a short name leaves the indicator at the trailing edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(participant: _participant(name: 'Al'), width: 300, height: 300),
      );

      final tile = tester.getRect(find.byType(DefaultStreamParticipantTile));
      final indicator = tester.getRect(
        find.byType(DefaultStreamConnectionQualityIndicator),
      );

      // Within the toolbar's own inset of the tile edge.
      expect(tile.right - indicator.right, lessThan(20));
    });
  });

  group('chrome', () {
    testWidgets('draws everything on a full tile', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 188, height: 160),
      );

      expect(find.text('Rene Floor'), findsOneWidget);
      expect(find.byType(StreamAudioIndicator), findsOneWidget);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsOneWidget,
      );
    });

    testWidgets('keeps the name on a narrow tile', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 130, height: 160),
      );

      expect(find.text('Rene Floor'), findsOneWidget);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsOneWidget,
      );
    });

    // The sound indicator is what the name was being squeezed out by: it costs
    // 24px plus the gap in front of it, which at this size is most of the room
    // the name has.
    testWidgets('drops the sound indicator on a narrow tile', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 130, height: 160),
      );

      expect(find.byType(StreamAudioIndicator), findsNothing);
    });

    testWidgets('drops the camera-off icon on a narrow tile', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(isVideoEnabled: false),
          width: 130,
          height: 160,
        ),
      );

      expect(find.text('Rene Floor'), findsOneWidget);
      expect(find.byIcon(_icons.videoOffFill), findsNothing);
    });

    testWidgets('drops the overflow button on a narrow tile', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 130,
          height: 160,
          actions: [_pin()],
        ),
      );

      expect(find.byType(StreamButton), findsNothing);
    });

    // The size a tile comes out at in the spotlight view's strip. The name used
    // to be left with nothing here — the pill drew an ellipsis over the video
    // and said nothing — and the corner-anchored chrome is what buys it back.
    testWidgets('keeps a name on a strip-sized tile', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 96, height: 72),
      );

      expect(find.byType(DefaultStreamParticipantLabel), findsOneWidget);
      expect(find.text('Rene Floor'), findsOneWidget);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsOneWidget,
      );
    });

    // Flush against the tile's own corners, square on the corner each one
    // occupies: what the inset was taking goes to the name.
    testWidgets('anchors the chrome in the corners on a narrow tile', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 130, height: 160),
      );

      final tile = tester.getRect(find.byType(DefaultStreamParticipantTile));
      final pill = tester.getRect(
        find.byType(DefaultStreamParticipantLabel),
      );
      final indicator = tester.getRect(
        find.byType(DefaultStreamConnectionQualityIndicator),
      );

      expect(pill.left, tile.left);
      expect(pill.bottom, tile.bottom);
      expect(indicator.right, tile.right);
      expect(indicator.bottom, tile.bottom);
    });

    testWidgets('insets the chrome on a full tile', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 200, height: 200),
      );

      final tile = tester.getRect(find.byType(DefaultStreamParticipantTile));
      final pill = tester.getRect(
        find.byType(DefaultStreamParticipantLabel),
      );

      expect(pill.left, greaterThan(tile.left));
      expect(pill.bottom, lessThan(tile.bottom));
    });

    // Being muted outlives the name: the pill keeps the icon after the name
    // has gone, because a thumbnail saying nothing else still says this.
    testWidgets('keeps the muted icon after the name has gone', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(isAudioEnabled: false),
          width: 96,
          height: 120,
        ),
      );

      expect(find.byType(DefaultStreamParticipantLabel), findsOneWidget);
      expect(find.text('Rene Floor'), findsNothing);
      expect(find.byIcon(_icons.voiceOffFill), findsOneWidget);
    });

    testWidgets('drops the pill on a very narrow tile', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 90, height: 120),
      );

      expect(find.byType(DefaultStreamParticipantLabel), findsNothing);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsOneWidget,
      );
    });

    testWidgets('drops both toolbars on a tile with no room for them', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 40, height: 40),
      );

      expect(find.byType(DefaultStreamParticipantLabel), findsNothing);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsNothing,
      );
    });

    // The gap before the indicator used to be emitted whether or not there was
    // a pill on the other side of it, so the narrowest band the ladder allows
    // was 12px short of what the row needed.
    for (final width in [56.0, 60.0, 66.0]) {
      testWidgets('fits the indicator alone at ${width}px', (tester) async {
        await tester.pumpWidget(
          _tile(participant: _participant(), width: width, height: 120),
        );

        expect(tester.takeException(), isNull);
        expect(
          find.byType(DefaultStreamConnectionQualityIndicator),
          findsOneWidget,
        );
      });
    }

    // The pill lays its state icons out at full size, so a muted camera-off
    // participant needs more room than the level's widths — measured against a
    // pill carrying nothing but the sound indicator — account for. Growing the
    // tile past a threshold must not cost it the name, so the pill gives up
    // the icons rather than the tile giving up the pill.
    testWidgets('gives up the state icons rather than the name', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(
            isAudioEnabled: false,
            isVideoEnabled: false,
          ),
          width: 130,
          height: 300,
          // The level says the tile is big enough for everything; the pill
          // measures what this participant hands it and finds it is not.
          chromePolicy: StreamParticipantTileChromePolicy.always,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Rene Floor'), findsOneWidget);
      expect(find.byIcon(_icons.videoOffFill), findsNothing);
    });

    testWidgets('keeps every state icon once they all fit', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(
            isAudioEnabled: false,
            isVideoEnabled: false,
          ),
          width: 220,
          height: 300,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byIcon(_icons.voiceOffFill), findsOneWidget);
      expect(find.byIcon(_icons.videoOffFill), findsOneWidget);
    });
  });

  group('chrome policy', () {
    testWidgets('always draws the full chrome on a narrow tile', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 130,
          height: 160,
          actions: [_pin()],
          chromePolicy: StreamParticipantTileChromePolicy.always,
        ),
      );

      expect(find.byType(StreamAudioIndicator), findsOneWidget);
      expect(find.byType(StreamButton), findsOneWidget);
    });

    testWidgets('none draws no chrome on a tile with room for it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actions: [_pin()],
          chromePolicy: StreamParticipantTileChromePolicy.none,
        ),
      );

      expect(find.byType(DefaultStreamParticipantLabel), findsNothing);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsNothing,
      );
      expect(find.byType(StreamButton), findsNothing);
    });

    testWidgets('a custom policy decides from the size it is given', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          chromePolicy: const StreamParticipantTileChromePolicy.custom(
            _minimalPolicy,
          ),
        ),
      );

      expect(find.byType(DefaultStreamParticipantLabel), findsNothing);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsOneWidget,
      );
    });
  });

  group('top toolbar', () {
    // A reaction arrives mid-call, so a tile that only fits the overflow button
    // would start overflowing the moment someone reacted.
    testWidgets('drops the reaction when it does not fit beside the button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(hasReaction: true),
          width: 110,
          height: 300,
          actions: [_pin()],
          chromePolicy: StreamParticipantTileChromePolicy.always,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(_reactionIcon), findsNothing);
      expect(find.byType(StreamButton), findsOneWidget);
    });

    testWidgets('keeps the reaction once it does fit', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(hasReaction: true),
          width: 130,
          height: 300,
          actions: [_pin()],
          chromePolicy: StreamParticipantTileChromePolicy.always,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(_reactionIcon), findsOneWidget);
    });

    // The two toolbars hang off opposite edges of a Stack, so a tile too short
    // for both does not overflow — the button lands on top of the name pill.
    testWidgets('drops the button on a tile too short to clear the pill', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 88,
          actions: [_pin()],
        ),
      );

      expect(find.byType(StreamButton), findsNothing);
      expect(find.byType(DefaultStreamParticipantLabel), findsOneWidget);
    });

    testWidgets(
      'keeps the button on a tile just tall enough to clear the pill',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          _tile(
            participant: _participant(),
            width: 300,
            height: 96,
            actions: [_pin()],
          ),
        );

        expect(find.byType(StreamButton), findsOneWidget);
      },
    );

    testWidgets('keeps the button clear of the pill when both are shown', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 120,
          actions: [_pin()],
        ),
      );

      final button = tester.getRect(find.byType(StreamButton));
      final label = tester.getRect(
        find.byType(DefaultStreamParticipantLabel),
      );

      expect(button.overlaps(label), isFalse);
    });
  });

  group('audio indicator', () {
    // The indicator stays put as someone starts and stops talking, so the pill
    // keeps its shape. Muting is what replaces it, with an icon.
    testWidgets('is shown while speaking', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(isSpeaking: true),
          width: 300,
          height: 300,
        ),
      );

      expect(find.byType(StreamAudioIndicator), findsOneWidget);
      expect(find.byIcon(_icons.voiceOffFill), findsNothing);
    });

    testWidgets('is shown while silent, with no microphone icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 300, height: 300),
      );

      expect(find.byType(StreamAudioIndicator), findsOneWidget);
      expect(find.byIcon(_icons.voiceOffFill), findsNothing);
    });

    // A muted microphone has nothing coming through it for the indicator to
    // report, and the icon that replaces it already says why.
    testWidgets('gives way to the muted icon while muted', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(isAudioEnabled: false),
          width: 300,
          height: 300,
        ),
      );

      expect(find.byType(StreamAudioIndicator), findsNothing);
      expect(find.byIcon(_icons.voiceOffFill), findsOneWidget);
    });

    // The icons that stand in for the indicator are shorter than it is, so the
    // pill would come out shorter for a muted participant than for everyone
    // else if it did not hold a height of its own.
    testWidgets('leaves the pill the same height when it gives way', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 300, height: 300),
      );
      final unmuted = tester.getSize(
        find.byType(DefaultStreamParticipantLabel),
      );

      await tester.pumpWidget(
        _tile(
          participant: _participant(isAudioEnabled: false),
          width: 300,
          height: 300,
        ),
      );
      final muted = tester.getSize(find.byType(DefaultStreamParticipantLabel));

      expect(muted.height, unmuted.height);
    });

    testWidgets('rests when the participant is not speaking', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 300, height: 300),
      );

      // A resting indicator runs no animation, so the tree settles. A speaking
      // one never would.
      await tester.pumpAndSettle();
    });
  });

  group('overflow menu', () {
    StreamParticipantTileAction action(String label) =>
        StreamParticipantTileAction(
          icon: Icons.push_pin,
          label: label,
          onPressed: () {},
        );

    testWidgets('is hidden when no actions are given', (tester) async {
      await tester.pumpWidget(
        _tile(participant: _participant(), width: 300, height: 300),
      );

      expect(find.byType(StreamButton), findsNothing);
    });

    testWidgets('is hidden when the action list is empty', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actions: const [],
        ),
      );

      expect(find.byType(StreamButton), findsNothing);
    });

    testWidgets('is hidden when the actions builder returns nothing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actionsBuilder: (_, _) => const [],
        ),
      );

      expect(find.byType(StreamButton), findsNothing);
    });

    testWidgets('opens a menu listing every action', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actions: [action('Pin'), action('Block')],
        ),
      );

      expect(find.byType(StreamButton), findsOneWidget);

      await tester.tap(find.byType(StreamButton));
      await tester.pumpAndSettle();

      expect(find.text('Pin'), findsOneWidget);
      expect(find.text('Block'), findsOneWidget);
    });

    for (final direction in TextDirection.values) {
      testWidgets(
        'lines the menu up with the start of the button in ${direction.name}',
        (tester) async {
          await tester.pumpWidget(
            _tile(
              participant: _participant(),
              width: 300,
              height: 300,
              actions: [action('Pin')],
              textDirection: direction,
            ),
          );

          await tester.tap(find.byType(StreamButton));
          await tester.pumpAndSettle();

          final button = tester.getRect(_paintedButton);
          final menu = tester.getRect(find.byType(StreamContextMenu));
          switch (direction) {
            case TextDirection.ltr:
              expect(menu.left, button.left);
            case TextDirection.rtl:
              expect(menu.right, button.right);
          }
          // The button keeps its 48px tap target and stays centred in it, so
          // only the menu moves.
          final target = tester.getRect(
            find
                .ancestor(
                  of: _paintedButton,
                  matching: find.byType(StreamTapTargetPadding),
                )
                .first,
          );
          expect(target.size, const Size.square(kMinInteractiveDimension));
          expect(button.center, target.center);

          // 8px in from the tile's top-start corner, as the design has it.
          final tile = tester.getRect(find.byType(StreamParticipantTile));
          expect(button.top - tile.top, 8);
          switch (direction) {
            case TextDirection.ltr:
              expect(button.left - tile.left, 8);
            case TextDirection.rtl:
              expect(tile.right - button.right, 8);
          }
          expect(menu.top - button.bottom, 8);
        },
      );
    }

    testWidgets('gives the button a full-size tap target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actions: [action('Pin')],
        ),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('opens the menu from the padding around the button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actions: [action('Pin')],
        ),
      );

      // Below and past the end of the 32px button, inside its 48px target.
      final button = tester.getRect(_paintedButton);
      await tester.tapAt(button.bottomRight + const Offset(6, 6));
      await tester.pumpAndSettle();

      expect(find.text('Pin'), findsOneWidget);
    });

    testWidgets('runs the action and closes the menu on tap', (tester) async {
      var pinned = 0;

      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actions: [
            StreamParticipantTileAction(
              icon: Icons.push_pin,
              label: 'Pin',
              onPressed: () => pinned++,
            ),
          ],
        ),
      );

      await tester.tap(find.byType(StreamButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pin'));
      await tester.pumpAndSettle();

      expect(pinned, 1);
      // A MenuAnchor panel is an overlay rather than a route, so it does not
      // dismiss itself when an item is chosen.
      expect(find.text('Pin'), findsNothing);
    });

    testWidgets('stays open when a rebuild yields an equal action list', (
      tester,
    ) async {
      // actionsBuilder returns a fresh list every build, so comparing identity
      // would close the menu on the next rebuild — which, with participant
      // state streaming in during a call, is immediately.
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actionsBuilder: (_, _) => [action('Pin')],
        ),
      );

      await tester.tap(find.byType(StreamButton));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);

      // Rebuild with an equal — but not identical — list.
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actionsBuilder: (_, _) => [action('Pin')],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pin'), findsOneWidget);
    });

    testWidgets('closes when the actions actually change', (tester) async {
      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actionsBuilder: (_, _) => [action('Pin')],
        ),
      );

      await tester.tap(find.byType(StreamButton));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);

      await tester.pumpWidget(
        _tile(
          participant: _participant(),
          width: 300,
          height: 300,
          actionsBuilder: (_, _) => [action('Unpin')],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unpin'), findsNothing);
    });

    testWidgets('builds the menu for the participant it is shown on', (
      tester,
    ) async {
      CallParticipantState? received;

      final participant = _participant();
      await tester.pumpWidget(
        _tile(
          participant: participant,
          width: 300,
          height: 300,
          actionsBuilder: (_, it) {
            received = it;
            return [action('From the builder')];
          },
        ),
      );

      await tester.tap(find.byType(StreamButton));
      await tester.pumpAndSettle();

      expect(find.text('From the builder'), findsOneWidget);
      expect(received, same(participant));
    });

    test('a list and a builder together is an error', () {
      // They describe the same menu, and a fixed list is collapsed into a
      // builder anyway — so there is no precedence left to get wrong.
      expect(
        () => StreamParticipantTile(
          call: MockCall(),
          participant: _participant(),
          actions: [action('From the list')],
          actionsBuilder: (_, _) => [action('From the builder')],
        ),
        throwsAssertionError,
      );
    });

    testWidgets('a fixed list reaches the props as a builder', (tester) async {
      // What lets a decorator substitute the menu: the props carry one field,
      // so copyWith can replace it.
      final tile = StreamParticipantTile(
        call: MockCall(),
        participant: _participant(),
        actions: [action('From the list')],
        // The renderer needs a live call.
        videoRendererBuilder: (_, _, _) =>
            const ColoredBox(color: Color(0xFF6E7A8A)),
      );

      expect(tile.props.actionsBuilder, isNotNull);

      await tester.pumpWidget(
        TestWrapper(
          child: SizedBox(
            width: 300,
            height: 300,
            child: DefaultStreamParticipantTile(
              props: tile.props.copyWith(
                actionsBuilder: (_, _) => [action('Substituted')],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(StreamButton));
      await tester.pumpAndSettle();

      expect(find.text('Substituted'), findsOneWidget);
      expect(find.text('From the list'), findsNothing);
    });
  });

  group('component factory', () {
    testWidgets('uses a registered participant label builder', (tester) async {
      await tester.pumpWidget(
        StreamComponentFactory(
          builders: StreamComponentBuilders(
            extensions: streamVideoComponentBuilders(
              participantLabel: (context, props) => Text('label:${props.name}'),
            ),
          ),
          child: _tile(participant: _participant(), width: 300, height: 300),
        ),
      );

      expect(find.text('label:Rene Floor'), findsOneWidget);
      expect(find.byType(DefaultStreamParticipantLabel), findsNothing);
    });

    testWidgets('uses a registered participant video builder', (tester) async {
      await tester.pumpWidget(
        StreamComponentFactory(
          builders: StreamComponentBuilders(
            extensions: streamVideoComponentBuilders(
              participantVideo: (context, props) => const Text('video'),
            ),
          ),
          child: TestWrapper(
            child: SizedBox(
              width: 300,
              height: 300,
              child: StreamParticipantTile(
                call: MockCall(),
                participant: _participant(),
              ),
            ),
          ),
        ),
      );

      expect(find.text('video'), findsOneWidget);
      expect(find.byType(DefaultStreamParticipantVideo), findsNothing);
    });

    testWidgets('prefers a per-instance renderer over the registered one', (
      tester,
    ) async {
      await tester.pumpWidget(
        StreamComponentFactory(
          builders: StreamComponentBuilders(
            extensions: streamVideoComponentBuilders(
              participantVideo: (context, props) => const Text('registered'),
            ),
          ),
          child: TestWrapper(
            child: SizedBox(
              width: 300,
              height: 300,
              child: StreamParticipantTile(
                call: MockCall(),
                participant: _participant(),
                videoRendererBuilder: (_, _, _) => const Text('per instance'),
              ),
            ),
          ),
        ),
      );

      // A call site that named a renderer said something more specific than an
      // app-wide default.
      expect(find.text('per instance'), findsOneWidget);
      expect(find.text('registered'), findsNothing);
    });

    testWidgets('uses a registered connection quality indicator builder', (
      tester,
    ) async {
      await tester.pumpWidget(
        StreamComponentFactory(
          builders: StreamComponentBuilders(
            extensions: streamVideoComponentBuilders(
              connectionQualityIndicator: (context, props) => SizedBox.square(
                dimension: 32,
                child: Text('q:${props.connectionQuality.name}'),
              ),
            ),
          ),
          child: _tile(participant: _participant(), width: 300, height: 300),
        ),
      );

      expect(find.text('q:excellent'), findsOneWidget);
      expect(
        find.byType(DefaultStreamConnectionQualityIndicator),
        findsNothing,
      );
    });
  });

  group('video forwarding', () {
    // Dynascale rides on onSizeChanged: the measured size decides which
    // quality layer is requested from the SFU, so dropping the forward
    // degrades every call silently — no layout changes, no golden moves.
    testWidgets('forwards onSizeChanged to the video', (tester) async {
      late StreamParticipantVideoProps captured;
      void onSizeChanged(Size _) {}

      await tester.pumpWidget(
        StreamComponentFactory(
          builders: StreamComponentBuilders(
            extensions: streamVideoComponentBuilders(
              participantVideo: (context, props) {
                captured = props;
                return const Text('video');
              },
            ),
          ),
          child: TestWrapper(
            child: SizedBox(
              width: 300,
              height: 300,
              child: StreamParticipantTile(
                call: MockCall(),
                participant: _participant(),
                onSizeChanged: onSizeChanged,
              ),
            ),
          ),
        ),
      );

      expect(captured.onSizeChanged, same(onSizeChanged));
    });

    testWidgets('resolves videoFit prop over style over default', (
      tester,
    ) async {
      Future<StreamParticipantVideoProps> pump({
        VideoFit? prop,
        VideoFit? styled,
      }) async {
        late StreamParticipantVideoProps captured;

        await tester.pumpWidget(
          StreamComponentFactory(
            builders: StreamComponentBuilders(
              extensions: streamVideoComponentBuilders(
                participantVideo: (context, props) {
                  captured = props;
                  return const Text('video');
                },
              ),
            ),
            child: TestWrapper(
              child: SizedBox(
                width: 300,
                height: 300,
                child: StreamParticipantTile(
                  call: MockCall(),
                  participant: _participant(),
                  videoFit: prop,
                  style: styled == null
                      ? null
                      : StreamParticipantTileStyle(videoFit: styled),
                ),
              ),
            ),
          ),
        );

        return captured;
      }

      final styledOnly = await pump(styled: VideoFit.contain);
      expect(styledOnly.videoFit, VideoFit.contain);

      final propWins = await pump(
        prop: VideoFit.cover,
        styled: VideoFit.contain,
      );
      expect(propWins.videoFit, VideoFit.cover);

      final neither = await pump();
      expect(neither.videoFit, isNotNull);
    });
  });
}
