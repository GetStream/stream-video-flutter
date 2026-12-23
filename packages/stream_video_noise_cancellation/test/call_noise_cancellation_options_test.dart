import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_noise_cancellation/src/web/call_noise_cancellation_options.dart';

void main() {
  group('CallNoiseCancellationOptions', () {
    test('reads the noise cancellation group', () {
      final options = CallNoiseCancellationOptions.fromExtraOptions({
        'noise_cancellation': {
          'engine': ' Stream ',
          'enabled_in_safari': true,
          'model_path': 'https://example.com/model.kef',
        },
      });

      expect(options.engine, 'stream');
      expect(options.enabledInSafari, isTrue);
      expect(options.modelPath, 'https://example.com/model.kef');
    });

    test('is empty without the group', () {
      expect(
        CallNoiseCancellationOptions.fromExtraOptions({
          'audio': <String, Object?>{},
        }),
        const CallNoiseCancellationOptions(),
      );
      expect(
        CallNoiseCancellationOptions.fromExtraOptions({
          'noise_cancellation': 'krisp',
        }),
        const CallNoiseCancellationOptions(),
      );
    });

    test('leaves out an unknown engine and values of another type', () {
      final options = CallNoiseCancellationOptions.fromExtraOptions({
        'noise_cancellation': {
          'engine': 'rnnoise',
          'enabled_in_safari': 'yes',
          'model_path': 3,
        },
      });

      expect(options, const CallNoiseCancellationOptions());
    });

    test('the browser key wins over the plain one when it is set', () {
      const extraOptions = {
        'noise_cancellation': {
          'engine': 'krisp',
          'engine_safari': 'stream',
          'enabled_in_safari': false,
          'enabled_in_safari_safari': null,
        },
      };

      final safari = CallNoiseCancellationOptions.fromExtraOptions(
        extraOptions,
        browser: BrowserSuffix.safari,
      );
      final chrome = CallNoiseCancellationOptions.fromExtraOptions(
        extraOptions,
        browser: BrowserSuffix.chrome,
      );

      expect(safari.engine, 'stream');
      expect(safari.enabledInSafari, isFalse);
      expect(chrome.engine, 'krisp');
    });
  });

  group('BrowserSuffix', () {
    test('matches the user agents of the browsers', () {
      expect(
        BrowserSuffix.of(
          'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 '
          '(KHTML, like Gecko) Version/18.2 Safari/605.1.15',
        ),
        BrowserSuffix.safari,
      );
      expect(
        BrowserSuffix.of(
          'Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) '
          'AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148',
        ),
        BrowserSuffix.webkit,
      );
      expect(
        BrowserSuffix.of(
          'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:133.0) '
          'Gecko/20100101 Firefox/133.0',
        ),
        BrowserSuffix.firefox,
      );
      expect(
        BrowserSuffix.of(
          'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
        ),
        BrowserSuffix.chrome,
      );
      expect(BrowserSuffix.of('Dart/3.12 (dart:io)'), isNull);
    });
  });
}
