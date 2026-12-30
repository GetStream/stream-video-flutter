import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/src/call/state/call_state_notifier.dart';
import 'package:stream_video/stream_video.dart';

import '../fixtures/call_test_helpers.dart';

void main() {
  group('lifecycleCallConnected', () {
    test('connects a call that is connecting', () {
      final notifier = CallStateNotifier(createTestCallState())
        ..lifecycleCallConnecting(
          attempt: 0,
          strategy: SfuReconnectionStrategy.unspecified,
        )
        ..lifecycleCallConnected();

      expect(notifier.callState.status, isA<CallStatusConnected>());
    });

    test('leaves a disconnected call disconnected', () {
      final notifier = CallStateNotifier(createTestCallState())
        ..lifecycleCallDisconnected(reason: DisconnectReason.ended())
        ..lifecycleCallConnected();

      expect(notifier.callState.status, isA<CallStatusDisconnected>());
    });
  });
}
