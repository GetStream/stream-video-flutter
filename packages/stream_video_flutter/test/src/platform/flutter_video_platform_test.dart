import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:stream_video_flutter/src/platform/flutter_video_platform.dart';
import 'package:stream_video_flutter/src/platform/web_browser.dart';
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
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
        ..handleAppLifecycleStateChanged(AppLifecycleState.detached);
      await tester.pump();

      expect(states, [
        VideoLifecycleState.resumed,
        VideoLifecycleState.inactive,
        VideoLifecycleState.hidden,
        VideoLifecycleState.paused,
        VideoLifecycleState.detached,
      ]);

      // A change after cancelling would add to a closed controller and throw
      // if the observer were still registered.
      unawaited(subscription.cancel());
      await tester.pump();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();

      expect(states, hasLength(5));
    });
  });

  group('device plugins', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    void mockChannel(String name, Object? Function(MethodCall call) answer) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (call) async => answer(call),
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(MethodChannel(name), null),
      );
    }

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      // A platform the battery and thermal status are read on.
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
    });

    tearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);

    test('reads the battery level and battery saver mode', () async {
      mockChannel(
        'dev.fluttercommunity.plus/battery',
        (call) => switch (call.method) {
          'getBatteryLevel' => 42,
          'isInBatterySaveMode' => true,
          _ => null,
        },
      );
      final platform = FlutterVideoPlatform();

      expect(await platform.batteryLevel(), 42);
      expect(await platform.isInBatterySaveMode(), isTrue);
    });

    const thermalChannel = 'stream_video_flutter/thermal';
    const thermalEvents = EventChannel('stream_video_flutter/thermal/events');

    tearDown(() {
      messenger
        ..setMockMethodCallHandler(const MethodChannel(thermalChannel), null)
        ..setMockStreamHandler(thermalEvents, null);
    });

    test('reads every thermal status by name', () async {
      String? name;
      mockChannel(
        thermalChannel,
        (call) => call.method == 'getThermalStatus' ? name : null,
      );
      final platform = FlutterVideoPlatform();

      for (final status in DeviceThermalStatus.values) {
        name = status.name;
        expect(await platform.thermalStatus(), status);
      }
    });

    test('reads an unknown or missing thermal status as null', () async {
      String? name;
      mockChannel(thermalChannel, (_) => name);
      final platform = FlutterVideoPlatform();

      expect(await platform.thermalStatus(), isNull);
      name = 'overheating';
      expect(await platform.thermalStatus(), isNull);
    });

    test(
      'reports thermal status changes, starting with the current one',
      () async {
        mockChannel(thermalChannel, (_) => 'light');
        messenger.setMockStreamHandler(
          thermalEvents,
          MockStreamHandler.inline(
            onListen: (_, sink) {
              sink
                // Android repeats the current status when listening starts.
                ..success('light')
                ..success('severe')
                ..success('overheating')
                ..success('critical')
                ..endOfStream();
            },
          ),
        );
        final platform = FlutterVideoPlatform();

        expect(await platform.thermalStatusChanges().toList(), [
          DeviceThermalStatus.light,
          DeviceThermalStatus.severe,
          DeviceThermalStatus.critical,
        ]);
      },
    );

    test('reports only changes while the current status is unknown', () async {
      mockChannel(thermalChannel, (_) => null);
      messenger.setMockStreamHandler(
        thermalEvents,
        MockStreamHandler.inline(
          onListen: (_, sink) => sink
            ..success('moderate')
            ..endOfStream(),
        ),
      );
      final platform = FlutterVideoPlatform();

      expect(await platform.thermalStatusChanges().toList(), [
        DeviceThermalStatus.moderate,
      ]);
    });

    test('reads only the battery on macOS', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.macOS;
      mockChannel(
        'dev.fluttercommunity.plus/battery',
        (call) => switch (call.method) {
          'getBatteryLevel' => 42,
          'isInBatterySaveMode' => true,
          _ => null,
        },
      );
      mockChannel(thermalChannel, (_) => 'severe');
      final platform = FlutterVideoPlatform();

      expect(await platform.batteryLevel(), 42);
      expect(await platform.isInBatterySaveMode(), isTrue);
      expect(await platform.thermalStatus(), isNull);
      expect(await platform.thermalStatusChanges().isEmpty, isTrue);
    });

    test('reads neither the battery nor the thermal status on web', () async {
      CurrentPlatform.debugCurrentPlatformOverride = PlatformType.web;
      final platform = FlutterVideoPlatform();

      expect(await platform.batteryLevel(), isNull);
      expect(await platform.isInBatterySaveMode(), isNull);
      expect(await platform.thermalStatus(), isNull);
      expect(await platform.thermalStatusChanges().isEmpty, isTrue);
    });

    test('reports connectivity changes as one stream', () {
      final platform = FlutterVideoPlatform();

      expect(
        platform.connectivityChanges(),
        same(platform.connectivityChanges()),
      );
    });

    test('prints with debugPrint', () {
      final printed = <String?>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message);
      addTearDown(() => debugPrint = original);

      FlutterVideoPlatform().printLine('line');

      expect(printed, ['line']);
    });

    group('environment', () {
      setUp(() {
        PackageInfo.setMockInitialValues(
          appName: 'app',
          packageName: 'io.example',
          version: '1.2.3',
          buildNumber: '4',
          buildSignature: '',
        );
      });

      tearDown(() => CurrentPlatform.debugCurrentPlatformOverride = null);

      test('reports the app and Android device', () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.android;
        final deviceInfo = DeviceInfoPlugin.setMockInitialValues(
          androidDeviceInfo: AndroidDeviceInfo.setMockInitialValues(
            version: AndroidBuildVersion.setMockInitialValues(
              codename: 'REL',
              incremental: '',
              previewSdkInt: 0,
              release: '17',
              sdkInt: 37,
            ),
            board: '',
            bootloader: '',
            brand: 'google',
            device: 'shiba',
            display: '',
            fingerprint: '',
            hardware: '',
            host: '',
            id: '',
            manufacturer: 'Google',
            model: 'Pixel 8',
            product: '',
            name: '',
            supported32BitAbis: const [],
            supported64BitAbis: const [],
            supportedAbis: const [],
            tags: '',
            type: '',
            isPhysicalDevice: true,
            freeDiskSize: 0,
            totalDiskSize: 0,
            systemFeatures: const [],
            isLowRamDevice: false,
            physicalRamSize: 0,
            availableRamSize: 0,
          ),
        );

        final environment = await FlutterVideoPlatform(
          deviceInfo: deviceInfo,
        ).environment();

        expect(environment.appName, 'app');
        expect(environment.appVersion, '1.2.3');
        expect(environment.osVersion, '17');
        expect(environment.deviceModel, 'Google Pixel 8');
      });

      test('reports the iOS device', () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.ios;
        final deviceInfo = DeviceInfoPlugin.setMockInitialValues(
          iosDeviceInfo: IosDeviceInfo.setMockInitialValues(
            name: '',
            systemName: 'iOS',
            systemVersion: '27.1',
            model: 'iPhone',
            modelName: '',
            localizedModel: '',
            freeDiskSize: 0,
            totalDiskSize: 0,
            isPhysicalDevice: true,
            isiOSAppOnMac: false,
            isiOSAppOnVision: false,
            physicalRamSize: 0,
            availableRamSize: 0,
            utsname: IosUtsname.setMockInitialValues(
              sysname: '',
              nodename: '',
              release: '',
              version: '',
              machine: 'iPhone17,1',
            ),
          ),
        );

        final environment = await FlutterVideoPlatform(
          deviceInfo: deviceInfo,
        ).environment();

        expect(environment.osVersion, '27.1');
        expect(environment.deviceModel, 'iPhone17,1');
      });

      group('on web', () {
        DeviceInfoPlugin browser(String userAgent) {
          return DeviceInfoPlugin.setMockInitialValues(
            webBrowserInfo: WebBrowserInfo(
              appCodeName: 'Mozilla',
              appName: 'Netscape',
              // Most of the user agent, longer than the coordinator accepts.
              appVersion: userAgent.substring('Mozilla/'.length),
              deviceMemory: null,
              language: 'en-US',
              languages: const ['en-US'],
              platform: 'MacIntel',
              product: 'Gecko',
              productSub: '20030107',
              userAgent: userAgent,
              vendor: 'Google Inc.',
              vendorSub: '',
              maxTouchPoints: 0,
              hardwareConcurrency: 8,
            ),
          );
        }

        const chrome =
            'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
            'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 '
            'Safari/537.36';

        setUp(
          () => CurrentPlatform.debugCurrentPlatformOverride = PlatformType.web,
        );

        test('reports the browser from the client hints', () async {
          final environment = await FlutterVideoPlatform(
            deviceInfo: browser(chrome),
            browserBrands: () async => const [
              WebBrowser('Not)A;Brand', '8.0.0.0'),
              WebBrowser('Chromium', '158.0.8127.108'),
              WebBrowser('Google Chrome', '158.0.8127.108'),
            ],
          ).environment();

          expect(environment.appName, 'app');
          expect(environment.browserName, 'Google Chrome');
          expect(environment.browserVersion, '158.0.8127.108');
        });

        test('reads the user agent without client hints', () async {
          final environment = await FlutterVideoPlatform(
            deviceInfo: browser(
              'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:146.0) '
              'Gecko/20100101 Firefox/146.0',
            ),
            browserBrands: () async => null,
          ).environment();

          expect(environment.browserName, 'Firefox');
          expect(environment.browserVersion, '146.0');
        });

        test('reads the user agent when the client hints fail', () async {
          final environment = await FlutterVideoPlatform(
            deviceInfo: browser(chrome),
            browserBrands: () => Future.error(StateError('no hints')),
          ).environment();

          expect(environment.browserName, 'Chrome');
          expect(environment.browserVersion, '158.0.0.0');
        });

        test('sends no version for an unknown browser', () async {
          final environment = await FlutterVideoPlatform(
            deviceInfo: browser('Mozilla/5.0 (X11; Linux x86_64) Unknown/1.0'),
            browserBrands: () async => null,
          ).environment();

          expect(environment.browserName, 'unknown');
          expect(environment.browserVersion, isNull);
        });
      });

      test('keeps the app info when the device info fails', () async {
        // No mock: the device info plugin is not available in tests.
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.windows;

        final environment = await FlutterVideoPlatform().environment();

        expect(environment.appName, 'app');
        expect(environment.osVersion, isNull);
      });

      test('reports only the app info on other platforms', () async {
        CurrentPlatform.debugCurrentPlatformOverride = PlatformType.fuchsia;

        final environment = await FlutterVideoPlatform().environment();

        expect(environment.appName, 'app');
        expect(environment.deviceModel, isNull);
      });
    });
  });
}
