import 'package:flutter/foundation.dart';

/// A browser's name and version, such as `Google Chrome` `158.0.8127.108`.
///
/// Also one entry of the client hints' `fullVersionList`, where [name] is
/// the brand.
@internal
@immutable
class WebBrowser {
  const WebBrowser(this.name, this.version);

  final String name;
  final String version;

  @override
  bool operator ==(Object other) =>
      other is WebBrowser && other.name == name && other.version == version;

  @override
  int get hashCode => Object.hash(name, version);

  @override
  String toString() => 'WebBrowser($name, $version)';
}

/// Characters that only GREASE brands, such as `Not)A;Brand`, contain.
final _greaseCharacters = RegExp(r'[()\-./:;=?_]');

/// The browser among the client hints' [brands], the `fullVersionList` of
/// `navigator.userAgentData`.
///
/// Picks the first brand that is not `Chromium` and not a GREASE
/// placeholder, such as `Google Chrome` or `Microsoft Edge`. Null when no
/// brand is left.
@internal
WebBrowser? webBrowserFromBrands(List<WebBrowser> brands) {
  for (final brand in brands) {
    if (brand.name.isEmpty || brand.version.isEmpty) continue;
    if (brand.name.contains('Chromium')) continue;
    if (brand.name.contains(_greaseCharacters)) continue;
    return brand;
  }
  return null;
}

/// Browsers recognised in a user agent, the first match winning.
///
/// Browsers built on Chrome also name Chrome and Safari in their user agent,
/// so they come before Chrome, and Chrome comes before Safari.
final _userAgentBrowsers = <(RegExp, String)>[
  (RegExp(r'\bEdg(?:e|A|iOS)?/([\w.]+)'), 'Edge'),
  (RegExp(r'\bOPR/([\w.]+)'), 'Opera'),
  (RegExp(r'\bOPT/([\w.]+)'), 'Opera Touch'),
  (RegExp(r'\bSamsungBrowser/([\w.]+)'), 'Samsung Internet'),
  (RegExp(r'\bFxiOS/([\w.]+)'), 'Firefox'),
  (RegExp(r'(?:Mobile|Tablet);.*\bFirefox/([\w.]+)'), 'Mobile Firefox'),
  (RegExp(r'\bFirefox/([\w.]+)'), 'Firefox'),
  (RegExp(r'\bCriOS/([\w.]+)'), 'Mobile Chrome'),
  (RegExp(r'\bChrome/([\w.]+) Mobile\b'), 'Mobile Chrome'),
  (RegExp(r'\bChrome/([\w.]+)'), 'Chrome'),
  (RegExp(r'\bVersion/([\w.]+) .*\bMobile/\w+ .*\bSafari/'), 'Mobile Safari'),
  (RegExp(r'\bVersion/([\w.]+) .*\bSafari/'), 'Safari'),
];

/// The browser named in a [userAgent], such as `Chrome` `158.0.0.0` or
/// `Safari` `26.2`. Null when the browser is not recognised.
@internal
WebBrowser? webBrowserFromUserAgent(String userAgent) {
  for (final (pattern, name) in _userAgentBrowsers) {
    final version = pattern.firstMatch(userAgent)?.group(1);
    if (version != null) return WebBrowser(name, version);
  }
  return null;
}
