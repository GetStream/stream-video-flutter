import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/src/video_environment_collector.dart';
import 'package:stream_video/stream_video.dart';

import 'fixtures/fake_stream_video_platform.dart';

void main() {
  tearDown(StreamVideoPlatform.debugUnregister);

  test("copies every field of the platform's environment", () async {
    StreamVideoPlatform.instance = FakeStreamVideoPlatform(
      environmentInfo: const PlatformEnvironment(
        appName: 'app',
        appVersion: '1.2.3',
        osVersion: '17',
        osArchitecture: 'arm64',
        deviceModel: 'Pixel 9',
        deviceVersion: '25A',
        browserName: 'chrome',
        browserVersion: '140',
      ),
    );

    final environment = await VideoEnvironmentCollector.collect();

    expect(environment.appName, 'app');
    expect(environment.appVersion, '1.2.3');
    expect(environment.osVersion, '17');
    expect(environment.osArchitecture, 'arm64');
    expect(environment.deviceModel, 'Pixel 9');
    expect(environment.deviceVersion, '25A');
    expect(environment.browserName, 'chrome');
    expect(environment.browserVersion, '140');
  });

  test('leaves the fields unknown without platform services', () async {
    final environment = await VideoEnvironmentCollector.collect();

    expect(environment.appName, isNull);
    expect(environment.osVersion, isNull);
    expect(environment.deviceModel, isNull);
  });
}
