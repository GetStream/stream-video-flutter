import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/src/platform/web_browser.dart';

void main() {
  group('webBrowserFromBrands', () {
    test('picks Google Chrome over Chromium and GREASE', () {
      expect(
        webBrowserFromBrands(const [
          WebBrowser('Not)A;Brand', '8.0.0.0'),
          WebBrowser('Chromium', '158.0.8127.108'),
          WebBrowser('Google Chrome', '158.0.8127.108'),
        ]),
        const WebBrowser('Google Chrome', '158.0.8127.108'),
      );
    });

    test('picks Microsoft Edge', () {
      expect(
        webBrowserFromBrands(const [
          WebBrowser('Microsoft Edge', '158.0.3800.70'),
          WebBrowser('Not_A Brand', '99.0.0.0'),
          WebBrowser('Chromium', '158.0.8127.108'),
        ]),
        const WebBrowser('Microsoft Edge', '158.0.3800.70'),
      );
    });

    test('skips every GREASE placeholder', () {
      expect(
        webBrowserFromBrands(const [
          WebBrowser('Not/A)Brand', '8.0.0.0'),
          WebBrowser('Not=A?Brand', '24.0.0.0'),
          WebBrowser('Not.A/Brand', '99.0.0.0'),
          WebBrowser('Not:A-Brand', '8.0.0.0'),
          WebBrowser('Opera', '124.0.5705.15'),
        ]),
        const WebBrowser('Opera', '124.0.5705.15'),
      );
    });

    test('is null when only Chromium and GREASE are left', () {
      expect(
        webBrowserFromBrands(const [
          WebBrowser('Not)A;Brand', '8.0.0.0'),
          WebBrowser('Chromium', '158.0.8127.108'),
        ]),
        isNull,
      );
      expect(webBrowserFromBrands(const []), isNull);
    });
  });

  group('webBrowserFromUserAgent', () {
    final userAgents = <(String, String, WebBrowser)>[
      (
        'Chrome on macOS',
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36',
        const WebBrowser('Chrome', '158.0.0.0'),
      ),
      (
        'Chrome on Android',
        'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36',
        const WebBrowser('Mobile Chrome', '158.0.0.0'),
      ),
      (
        'Chrome on iOS',
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) '
            'AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/158.0.7258.76 '
            'Mobile/15E148 Safari/604.1',
        const WebBrowser('Mobile Chrome', '158.0.7258.76'),
      ),
      (
        'Edge on Windows',
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36 '
            'Edg/158.0.3800.70',
        const WebBrowser('Edge', '158.0.3800.70'),
      ),
      (
        'Edge on Android',
        'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36 '
            'EdgA/158.0.3800.70',
        const WebBrowser('Edge', '158.0.3800.70'),
      ),
      (
        'Opera on Windows',
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
            '(KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36 '
            'OPR/124.0.0.0',
        const WebBrowser('Opera', '124.0.0.0'),
      ),
      (
        'Samsung Internet on Android',
        'Mozilla/5.0 (Linux; Android 14; SAMSUNG SM-S921B) '
            'AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/28.0 '
            'Chrome/130.0.0.0 Mobile Safari/537.36',
        const WebBrowser('Samsung Internet', '28.0'),
      ),
      (
        'Firefox on macOS',
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:146.0) '
            'Gecko/20100101 Firefox/146.0',
        const WebBrowser('Firefox', '146.0'),
      ),
      (
        'Firefox on Android',
        'Mozilla/5.0 (Android 14; Mobile; rv:146.0) Gecko/146.0 '
            'Firefox/146.0',
        const WebBrowser('Mobile Firefox', '146.0'),
      ),
      (
        'Firefox on iOS',
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) '
            'AppleWebKit/605.1.15 (KHTML, like Gecko) FxiOS/146.0 '
            'Mobile/15E148 Safari/605.1.15',
        const WebBrowser('Firefox', '146.0'),
      ),
      (
        'Safari on macOS',
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
            'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 '
            'Safari/605.1.15',
        const WebBrowser('Safari', '26.2'),
      ),
      (
        'Safari on iOS',
        'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) '
            'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 '
            'Mobile/15E148 Safari/604.1',
        const WebBrowser('Mobile Safari', '18.5'),
      ),
    ];

    for (final (description, userAgent, browser) in userAgents) {
      test('reads $description', () {
        expect(webBrowserFromUserAgent(userAgent), browser);
      });
    }

    test('is null for an unknown browser', () {
      expect(webBrowserFromUserAgent('curl/8.7.1'), isNull);
    });
  });
}
