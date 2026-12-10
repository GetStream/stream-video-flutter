// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';

final class _Platform extends StreamVideoPlatform {}

void main() {
  tearDown(StreamVideoPlatform.debugUnregister);

  test('the defaults report nothing', () async {
    final platform = _Platform();

    expect(await platform.appLifecycleStates().isEmpty, isTrue);
    expect(platform.screenDimension(), isNull);
    expect(await platform.batteryLevel(), isNull);
    expect(await platform.isInBatterySaveMode(), isNull);
    expect(await platform.thermalStatus(), isNull);
    expect(await platform.thermalStatusChanges().isEmpty, isTrue);
    expect(await platform.connectivityChanges().isEmpty, isTrue);

    final environment = await platform.environment();
    expect(environment.appName, isNull);
    expect(environment.deviceModel, isNull);
  });

  test('registers and unregisters services', () {
    expect(StreamVideoPlatform.isRegistered, isFalse);

    final platform = _Platform();
    StreamVideoPlatform.instance = platform;

    expect(StreamVideoPlatform.isRegistered, isTrue);
    expect(StreamVideoPlatform.instance, same(platform));

    StreamVideoPlatform.debugUnregister();

    expect(StreamVideoPlatform.isRegistered, isFalse);
    expect(StreamVideoPlatform.instance, isNot(same(platform)));
  });
}
