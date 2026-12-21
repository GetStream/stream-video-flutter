import 'dart:ui' show ViewFocusDirection, ViewFocusEvent, ViewFocusState;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video_flutter/src/call_screen/call_content/picture_in_picture/web/picture_in_picture_web_window.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' hide Finder;
import 'package:stream_video_flutter/stream_video_flutter_l10n.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../../../test_utils/test_wrapper.dart';
import '../../../../mocks.dart';

// A call whose state the window reads, with no tracks behind it.
class _FakeCall extends Mock implements Call {
  _FakeCall(CallState callState)
    : _changes = BehaviorSubject.seeded(callState, sync: true) {
    when(() => _emitter.value).thenAnswer((_) => _changes.value);
    when(() => viewportVisibility).thenReturn(
      ViewportVisibilityRegistry(onAggregate: (_) async => true),
    );
  }

  final BehaviorSubject<CallState> _changes;

  void emit(CallState state) => _changes.add(state);

  final _emitter = MockStateEmitter<CallState>();

  @override
  StateEmitter<CallState> get state => _emitter;

  @override
  Stream<T> partialState<T>(CallStateSelector<T> selector) =>
      _changes.stream.map(selector).distinct();

  @override
  Stream<List<CallParticipantState>> get participantsStream =>
      _changes.stream.map((state) => state.callParticipants);

  @override
  RtcTrack? getTrack(String trackIdPrefix, SfuTrackType trackType) => null;

  @override
  CallConnectOptions get connectOptions => const CallConnectOptions();
}

void main() {
  group('pictureInPictureGrid', () {
    ({int columns, int rows}) grid(Size size, int count) =>
        pictureInPictureGrid(
          size: size,
          count: count,
          spacing: 8,
          minTileSize: const Size(120, 90),
          tileAspectRatio: 4 / 3,
        );

    test('has no cells for nobody', () {
      expect(grid(const Size(300, 450), 0), (columns: 0, rows: 0));
    });

    test('has no cells for a window with no room', () {
      expect(grid(Size.zero, 3), (columns: 0, rows: 0));
    });

    test('stacks a few participants in a tall window', () {
      // The default window, less its padding and buttons.
      expect(grid(const Size(284, 440), 2), (columns: 1, rows: 2));
      expect(grid(const Size(284, 440), 3), (columns: 1, rows: 3));
    });

    test('puts participants side by side in a wide window', () {
      expect(grid(const Size(640, 240), 2), (columns: 2, rows: 1));
    });

    test('uses two columns once one column would be too small', () {
      expect(grid(const Size(284, 440), 6), (columns: 2, rows: 3));
    });

    test('leaves out those who would make every tile too small', () {
      // 2 columns of 120 and 4 rows of 90 fit; 8 of the 12 are shown.
      final result = grid(const Size(260, 400), 12);
      expect(result, (columns: 2, rows: 4));
    });

    test('shows one tile even when the window is smaller than a tile', () {
      expect(grid(const Size(80, 60), 3), (columns: 1, rows: 1));
    });
  });
  group('pictureInPictureRoom', () {
    int room(Size size) => pictureInPictureRoom(
      size: size,
      spacing: 8,
      minTileSize: const Size(120, 90),
    );

    test('has no room in an empty window', () {
      expect(room(Size.zero), 0);
    });

    test('counts the tiles that fit at their smallest', () {
      // 2 columns of 120 and 4 rows of 90.
      expect(room(const Size(260, 400)), 8);
    });

    test('has room for one tile in a window smaller than a tile', () {
      expect(room(const Size(80, 60)), 1);
    });
  });

  group('PictureInPictureWebWindow', () {
    // Process-wide, so it goes back to what it was for whatever runs next.
    late Duration updateInterval;

    setUp(() {
      updateInterval = VisibilityDetectorController.instance.updateInterval;
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
    });

    tearDown(() {
      VisibilityDetectorController.instance.updateInterval = updateInterval;
    });

    CallParticipantState participant(String userId, {bool isLocal = false}) =>
        CallParticipantState(
          name: userId,
          userId: userId,
          sessionId: '$userId-session',
          custom: const {},
          roles: const [],
          trackIdPrefix: userId,
          isLocal: isLocal,
        );

    Future<void> pump(
      WidgetTester tester,
      TextDirection textDirection, {
      bool asWindow = false,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(640, 320);
      addTearDown(tester.view.reset);

      final call = _FakeCall(
        CallState(
          currentUserId: 'bob',
          callCid: StreamCallCid(cid: 'default:test'),
          preferences: DefaultCallPreferences(),
        ).copyWith(
          callParticipants: [
            participant('alice'),
            participant('bob', isLocal: true),
          ],
        ),
      );

      final window = Directionality(
        textDirection: textDirection,
        child: PictureInPictureWebWindow(
          call: call,
          configuration: const PictureInPictureConfiguration(),
        ),
      );
      await tester.pumpWidget(
        asWindow
            // Built straight into its view, as in the browser's window: no
            // navigator, and so no route to hold the focus.
            ? MaterialApp(
                theme: streamTestTheme(),
                localizationsDelegates:
                    StreamVideoFlutterLocalizations.localizationsDelegates,
                builder: (context, _) => window,
              )
            : TestWrapper(child: window),
      );
      await tester.pump();
    }

    Finder tileOf(String userId) =>
        find.byKey(ValueKey(participant(userId).uniqueParticipantKey));

    Rect tile(WidgetTester tester, String userId) =>
        tester.getRect(tileOf(userId));

    // The tiles release their viewports a moment after they go.
    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    Rect button<T extends Widget>(WidgetTester tester) =>
        tester.getRect(find.byType(T));

    testWidgets('lays the tiles and buttons out from the left', (
      tester,
    ) async {
      await pump(tester, TextDirection.ltr);

      expect(tile(tester, 'alice').left, lessThan(tile(tester, 'bob').left));
      expect(
        button<StreamMicrophoneButton>(tester).left,
        lessThan(button<StreamCameraButton>(tester).left),
      );

      await unmount(tester);
    });

    testWidgets('lays the tiles and buttons out from the right in RTL', (
      tester,
    ) async {
      await pump(tester, TextDirection.rtl);

      expect(tile(tester, 'alice').left, greaterThan(tile(tester, 'bob').left));
      expect(
        button<StreamMicrophoneButton>(tester).left,
        greaterThan(button<StreamCameraButton>(tester).left),
      );

      await unmount(tester);
    });

    group('when the window gains focus', () {
      // What a click in the window reports on the web, like a Tab into it.
      void focusView(
        WidgetTester tester, [
        ViewFocusDirection direction = ViewFocusDirection.forward,
      ]) => tester.binding.handleViewFocusChanged(
        ViewFocusEvent(
          viewId: tester.view.viewId,
          state: ViewFocusState.focused,
          direction: direction,
        ),
      );

      bool buttonHasFocus<T extends Widget>() {
        final focus = FocusManager.instance.primaryFocus?.context;
        if (focus == null) return false;
        return find
            .descendant(
              of: find.byType(T),
              matching: find.byElementPredicate((e) => e == focus),
            )
            .evaluate()
            .isNotEmpty;
      }

      testWidgets('focuses no button', (tester) async {
        await pump(tester, TextDirection.ltr, asWindow: true);

        focusView(tester);
        await tester.pump();

        expect(buttonHasFocus<StreamMicrophoneButton>(), isFalse);
        expect(buttonHasFocus<StreamCameraButton>(), isFalse);

        await unmount(tester);
      });

      testWidgets('focuses no button when it comes from no direction', (
        tester,
      ) async {
        await pump(tester, TextDirection.ltr, asWindow: true);

        focusView(tester, ViewFocusDirection.undefined);
        await tester.pump();

        expect(buttonHasFocus<StreamMicrophoneButton>(), isFalse);
        expect(buttonHasFocus<StreamCameraButton>(), isFalse);

        await unmount(tester);
      });

      testWidgets('reaches the microphone button with Tab', (tester) async {
        await pump(tester, TextDirection.ltr, asWindow: true);

        focusView(tester);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(buttonHasFocus<StreamMicrophoneButton>(), isTrue);

        await unmount(tester);
      });
    });

    group('when someone speaks', () {
      // Room for two tiles side by side, and three participants.
      Future<_FakeCall> pumpThree(WidgetTester tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 200);
        addTearDown(tester.view.reset);

        final call = _FakeCall(
          CallState(
            currentUserId: 'bob',
            callCid: StreamCallCid(cid: 'default:test'),
            preferences: DefaultCallPreferences(),
          ).copyWith(
            callParticipants: [
              participant('alice'),
              participant('bob', isLocal: true),
              participant('carol'),
            ],
          ),
        );

        await tester.pumpWidget(
          TestWrapper(
            child: PictureInPictureWebWindow(
              call: call,
              configuration: const PictureInPictureConfiguration(),
            ),
          ),
        );
        await tester.pump();
        return call;
      }

      Future<void> speaking(
        WidgetTester tester,
        _FakeCall call,
        String userId,
      ) async {
        final state = call.state.value;
        call.emit(
          state.copyWith(
            callParticipants: [
              for (final it in state.callParticipants)
                it.copyWith(
                  isSpeaking: it.userId == userId,
                  isDominantSpeaker: it.userId == userId,
                ),
            ],
          ),
        );
        await tester.pump();
      }

      testWidgets('keeps the tiles in the window where they are', (
        tester,
      ) async {
        final call = await pumpThree(tester);
        expect(tileOf('carol'), findsNothing);
        final bob = tile(tester, 'bob');

        await speaking(tester, call, 'bob');

        expect(tile(tester, 'bob'), bob);
        expect(tileOf('carol'), findsNothing);

        await unmount(tester);
      });

      testWidgets('gives a speaker left out the place of one tile', (
        tester,
      ) async {
        final call = await pumpThree(tester);
        final alice = tile(tester, 'alice');
        final bob = tile(tester, 'bob');

        await speaking(tester, call, 'carol');

        expect(tile(tester, 'alice'), alice);
        expect(tile(tester, 'carol'), bob);
        expect(tileOf('bob'), findsNothing);

        await unmount(tester);
      });
    });

    _FakeCall callOf(List<String> userIds) => _FakeCall(
      CallState(
        currentUserId: userIds.first,
        callCid: StreamCallCid(cid: 'default:${userIds.first}'),
        preferences: DefaultCallPreferences(),
      ).copyWith(
        callParticipants: [for (final id in userIds) participant(id)],
      ),
    );

    // Room for two tiles side by side, or three in the wider window.
    const narrow = Size(320, 200);
    const wide = Size(480, 200);

    Future<void> pumpWindow(
      WidgetTester tester,
      _FakeCall call, {
      Size size = narrow,
      PictureInPictureConfiguration configuration =
          const PictureInPictureConfiguration(),
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TestWrapper(
          child: PictureInPictureWebWindow(
            call: call,
            configuration: configuration,
          ),
        ),
      );
      await tester.pump();
    }

    // The users with a tile, from left to right.
    List<String> shown(WidgetTester tester, List<String> userIds) => [
      for (final id in userIds)
        if (tileOf(id).evaluate().isNotEmpty) id,
    ]..sort((a, b) => tile(tester, a).left.compareTo(tile(tester, b).left));

    testWidgets('adds a tile when the window grows wide enough', (
      tester,
    ) async {
      final users = ['alice', 'bob', 'carol'];
      final call = callOf(users);
      await pumpWindow(tester, call);
      expect(shown(tester, users), ['alice', 'bob']);

      await pumpWindow(tester, call, size: wide);

      expect(shown(tester, users), ['alice', 'bob', 'carol']);

      await unmount(tester);
    });

    testWidgets('drops the last tile when the window shrinks', (tester) async {
      final users = ['alice', 'bob', 'carol'];
      final call = callOf(users);
      await pumpWindow(tester, call, size: wide);

      await pumpWindow(tester, call);

      expect(shown(tester, users), ['alice', 'bob']);

      await unmount(tester);
    });

    testWidgets('moves no tile for a speaker who joins with room to spare', (
      tester,
    ) async {
      final users = ['alice', 'bob', 'carol'];
      final call = callOf(['alice', 'bob']);
      await pumpWindow(tester, call, size: wide);

      call.emit(
        call.state.value.copyWith(
          callParticipants: [
            participant('alice'),
            participant('bob'),
            participant(
              'carol',
            ).copyWith(isSpeaking: true, isDominantSpeaker: true),
          ],
        ),
      );
      await tester.pump();

      expect(shown(tester, users), ['alice', 'bob', 'carol']);

      await unmount(tester);
    });

    testWidgets('shows the participants of a new call', (tester) async {
      await pumpWindow(tester, callOf(['alice', 'bob']));

      await pumpWindow(tester, callOf(['carol', 'dave']));

      expect(shown(tester, ['alice', 'bob', 'carol', 'dave']), [
        'carol',
        'dave',
      ]);

      await unmount(tester);
    });

    testWidgets('ignores updates from the previous call', (tester) async {
      final first = callOf(['alice', 'bob']);
      await pumpWindow(tester, first);
      await pumpWindow(tester, callOf(['carol', 'dave']));

      first.emit(
        first.state.value.copyWith(callParticipants: [participant('erin')]),
      );
      await tester.pump();

      expect(shown(tester, ['carol', 'dave', 'erin']), ['carol', 'dave']);

      await unmount(tester);
    });

    testWidgets('reorders the tiles when the sort changes', (tester) async {
      final users = ['alice', 'bob'];
      final call = callOf(users);
      await pumpWindow(tester, call);

      await pumpWindow(
        tester,
        call,
        configuration: PictureInPictureConfiguration(
          sort: CallParticipantSort((a, b) => b.userId.compareTo(a.userId)),
        ),
      );

      expect(shown(tester, users), ['bob', 'alice']);

      await unmount(tester);
    });
  });
}
