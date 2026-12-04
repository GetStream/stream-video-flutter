import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/src/platform/flutter_video_platform.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

void main() {
  group('screenDimension', () {
    testWidgets("reports the view's physical size", (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.resetPhysicalSize);

      expect(
        FlutterVideoPlatform().screenDimension(),
        const RtcVideoDimension(width: 1080, height: 2400),
      );
    });

    testWidgets('is unknown while the view has no size', (tester) async {
      tester.view.physicalSize = Size.zero;
      addTearDown(tester.view.resetPhysicalSize);

      expect(FlutterVideoPlatform().screenDimension(), isNull);
    });
  });

  group('appLifecycleStates', () {
    testWidgets('starts with the current state and follows the app', (
      tester,
    ) async {
      final binding = tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      addTearDown(
        () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );

      final states = <VideoLifecycleState>[];
      final subscription = FlutterVideoPlatform().appLifecycleStates().listen(
        states.add,
      );

      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      expect(states, [
        VideoLifecycleState.resumed,
        VideoLifecycleState.inactive,
        VideoLifecycleState.hidden,
        VideoLifecycleState.paused,
      ]);

      // A change after cancelling would add to a closed controller and throw
      // if the observer were still registered.
      unawaited(subscription.cancel());
      await tester.pump();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();

      expect(states, hasLength(4));
    });
  });
}
