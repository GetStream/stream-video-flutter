import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../../../../mocks.dart';

void main() {
  group('StreamPictureInPictureWebView', () {
    late MockCall call;
    late MockCallState callState;
    late MutableStateEmitter<CallState> emitter;

    setUp(() {
      call = MockCall();
      callState = MockCallState();
      when(() => callState.status).thenReturn(CallStatus.connected());
      when(() => callState.localParticipant).thenReturn(null);
      when(() => callState.callParticipants).thenReturn([]);
      emitter = MutableStateEmitter<CallState>(callState, sync: true);
      when(() => call.state).thenAnswer((_) => emitter);
    });

    // Off the web the browser has no picture-in-picture, which is what the
    // tests run as.
    testWidgets('shows its child and offers no window off the web', (
      tester,
    ) async {
      StreamWebPictureInPictureController? controller;

      await tester.pumpWidget(
        MaterialApp(
          home: StreamPictureInPictureWebView(
            call: call,
            configuration: const PictureInPictureConfiguration(
              enablePictureInPicture: true,
            ),
            child: Builder(
              builder: (context) {
                controller = StreamWebPictureInPictureController.maybeOf(
                  context,
                );
                return const Text('call screen');
              },
            ),
          ),
        ),
      );

      expect(find.text('call screen'), findsOneWidget);
      expect(controller, isNotNull);
      expect(controller!.isSupported, isFalse);
      expect(controller!.isOpen, isFalse);

      await controller!.open();
      await tester.pump();
      expect(controller!.isOpen, isFalse);

      final participant = MockCallParticipantState();
      when(() => participant.uniqueParticipantKey).thenReturn('rene-session');
      await controller!.openFor(participant);
      await tester.pump();
      expect(controller!.isOpenFor(participant), isFalse);
    });

    testWidgets('is not above widgets outside it', (tester) async {
      StreamWebPictureInPictureController? controller;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              controller = StreamWebPictureInPictureController.maybeOf(
                context,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(controller, isNull);
    });

    testWidgets('survives the call ending', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StreamPictureInPictureWebView(
            call: call,
            configuration: const PictureInPictureConfiguration(
              enablePictureInPicture: true,
            ),
            child: const Text('call screen'),
          ),
        ),
      );

      final ended = MockCallState();
      when(() => ended.status).thenReturn(
        CallStatus.disconnected(const DisconnectReason.ended()),
      );
      emitter.value = ended;
      await tester.pump();

      expect(find.text('call screen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  test('no view is a picture-in-picture window off the web', () {
    final view = TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .views
        .first;
    expect(StreamPictureInPictureWebView.isPictureInPictureView(view), isFalse);
  });
}
