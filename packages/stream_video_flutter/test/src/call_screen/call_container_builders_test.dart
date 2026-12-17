import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../mocks.dart';

/// A container's builders get what it would give its default screens, so a
/// custom screen can pass it on rather than lose it (#1661).
void main() {
  late MockCall call;

  MockCall stubbedCall(CallStatus status) {
    final stub = MockCall();
    final state = MockStateEmitter<CallState>();
    final callState = MockCallState();

    when(() => callState.status).thenReturn(status);
    when(() => state.value).thenReturn(callState);
    when(() => stub.state).thenAnswer((_) => state);
    when(
      () => stub.partialState<CallStatus>(any()),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => stub.join(connectOptions: any(named: 'connectOptions')),
    ).thenAnswer((_) async => const Result.success(none));
    return stub;
  }

  Future<void> pump(WidgetTester tester, StreamCallContainer container) =>
      tester.pumpWidget(MaterialApp(home: container));

  void onBack() {}
  void onLeave() {}
  void onAccept() {}
  void onDecline() {}
  void onCancel() {}

  const pip = PictureInPictureConfiguration(enablePictureInPicture: true);

  testWidgets(
    'the call content builder gets the container picture-in-picture setting '
    'and callbacks',
    (tester) async {
      call = stubbedCall(CallStatus.connected());
      StreamCallContainerContentProps? received;

      await pump(
        tester,
        StreamCallContainer(
          call: call,
          onBackPressed: onBack,
          onLeaveCallTap: onLeave,
          pictureInPictureConfiguration: pip,
          callContentWidgetBuilder: (_, props) {
            received = props;
            return const Text('content');
          },
        ),
      );

      expect(find.text('content'), findsOneWidget);
      expect(received?.call, same(call));
      expect(received?.pictureInPictureConfiguration, same(pip));
      expect(received?.onBackPressed, onBack);
      expect(received?.onLeaveCallTap, onLeave);
    },
  );

  testWidgets(
    'the incoming call builder gets the accept and decline callbacks',
    (
      tester,
    ) async {
      call = stubbedCall(CallStatus.incoming());
      StreamCallContainerIncomingProps? received;

      await pump(
        tester,
        StreamCallContainer(
          call: call,
          onAcceptCallTap: onAccept,
          onDeclineCallTap: onDecline,
          incomingCallWidgetBuilder: (_, props) {
            received = props;
            return const Text('incoming');
          },
        ),
      );

      expect(find.text('incoming'), findsOneWidget);
      expect(received?.call, same(call));
      expect(received?.onAcceptCallTap, onAccept);
      expect(received?.onDeclineCallTap, onDecline);
    },
  );

  testWidgets('the outgoing call builder gets the cancel callback', (
    tester,
  ) async {
    call = stubbedCall(CallStatus.outgoing());
    StreamCallContainerOutgoingProps? received;

    await pump(
      tester,
      StreamCallContainer(
        call: call,
        onCancelCallTap: onCancel,
        outgoingCallWidgetBuilder: (_, props) {
          received = props;
          return const Text('outgoing');
        },
      ),
    );

    expect(find.text('outgoing'), findsOneWidget);
    expect(received?.call, same(call));
    expect(received?.onCancelCallTap, onCancel);
  });
}
