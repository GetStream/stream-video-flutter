import 'package:meta/meta.dart';

/// The noise cancellation options of a call type: the `noise_cancellation`
/// group of its client options (`extra_opts`).
///
/// Each option can be set per browser with a suffixed key next to it, such
/// as `engine_safari` next to `engine`: the suffixed value wins over the
/// plain one when it is set. Values of another type are left out.
@internal
@immutable
final class CallNoiseCancellationOptions {
  const CallNoiseCancellationOptions({
    this.engine,
    this.enabledInSafari,
    this.modelPath,
  });

  /// Reads the options from [extraOptions], with the keys of [browser]
  /// winning over the plain ones.
  factory CallNoiseCancellationOptions.fromExtraOptions(
    Map<String, Object?> extraOptions, {
    BrowserSuffix? browser,
  }) {
    final group = extraOptions['noise_cancellation'];
    if (group is! Map) return const CallNoiseCancellationOptions();

    Object? read(String key) {
      final suffixed = browser == null ? null : group['${key}_${browser.name}'];
      return suffixed ?? group[key];
    }

    final enabledInSafari = read('enabled_in_safari');
    final modelPath = read('model_path');
    return CallNoiseCancellationOptions(
      engine: _engineOf(read('engine')),
      enabledInSafari: enabledInSafari is bool ? enabledInSafari : null,
      modelPath: modelPath is String ? modelPath : null,
    );
  }

  /// The engine to run, `krisp` or `stream`. Null when unset or unknown, so
  /// the default engine runs.
  final String? engine;

  /// Whether noise cancellation runs on Safari and the other WebKit
  /// browsers.
  final bool? enabledInSafari;

  /// The URL of the Krisp model to load.
  final String? modelPath;

  static const _engines = ['krisp', 'stream'];

  static String? _engineOf(Object? value) {
    if (value is! String) return null;
    final engine = value.trim().toLowerCase();
    return _engines.contains(engine) ? engine : null;
  }

  @override
  bool operator ==(Object other) =>
      other is CallNoiseCancellationOptions &&
      other.engine == engine &&
      other.enabledInSafari == enabledInSafari &&
      other.modelPath == modelPath;

  @override
  int get hashCode => Object.hash(engine, enabledInSafari, modelPath);
}

/// The suffix of the client options that apply to a browser.
@internal
enum BrowserSuffix {
  /// Safari, the other iOS browsers, and the iOS web views that copy
  /// Safari's user agent.
  safari,

  /// The other WebKit runtimes, such as iOS and macOS web views.
  webkit,

  /// Firefox.
  firefox,

  /// Chromium browsers, Android web views and Electron.
  chrome;

  /// The suffix for [userAgent], null when none applies.
  static BrowserSuffix? of(String userAgent) {
    if (RegExp(
      '^((?!chrome|android).)*safari',
      caseSensitive: false,
    ).hasMatch(userAgent)) {
      return safari;
    }
    if (userAgent.contains('AppleWebKit/') &&
        !RegExp('Chrome/|Chromium/|Android').hasMatch(userAgent)) {
      return webkit;
    }
    if (userAgent.contains('Firefox')) return firefox;
    if (userAgent.contains('Chrome')) return chrome;
    return null;
  }
}
