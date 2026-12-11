import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stands in for the engine's platform views, so a `UiKitView` is created
/// under `flutter test` and its `onPlatformViewCreated` runs.
///
/// Creation answers at once, unless [holdCreation] held it back until
/// [finishCreation], which is when the native side of a view starts handling
/// the channels the view sets up.
class FakePlatformViews {
  Completer<void>? _creation;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform_views, (call) async {
          if (call.method == 'create') await _creation?.future;
          return null;
        });
  }

  void uninstall() {
    _creation = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform_views, null);
  }

  void holdCreation() => _creation = Completer<void>();

  void finishCreation() => _creation!.complete();
}
