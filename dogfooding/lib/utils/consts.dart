import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../core/model/environment.dart';
import '../core/repos/custom_environment_loader.dart';

final StreamCallType kCallType = StreamCallType.defaultType();

/// Chat channel type used on Stream's own environments.
const String kMessageChannelType = 'videocall';

const String kAppName = 'Stream Video Calls';
const double kMaxWidthRegularScreen = 500;

/// The flavor of a web build, set with `--dart-define=WEB_FLAVOR=<flavor>`.
///
/// `flutter build web` takes no `--flavor`, so [appFlavor] is never set on web.
// ignore: do_not_use_environment
const String _kWebFlavor = String.fromEnvironment('WEB_FLAVOR');

/// Whether the app runs as the production build.
bool get kIsProd => (kIsWeb ? _kWebFlavor : appFlavor) == 'prod';

/// Firebase has no Linux implementation, so the app runs without it there.
bool get kFirebaseSupported =>
    kIsWeb || defaultTargetPlatform != TargetPlatform.linux;

/// Crashlytics is supported on Android, iOS and macOS.
bool get kCrashlyticsSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

/// Google sign-in is supported on web, Android, iOS and macOS.
bool get kGoogleSignInSupported =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

/// Returns the chat channel type to use for [environment].
///
/// Custom environments use the type configured on [CustomEnvironmentLoader]
/// (`messaging` by default).
String messageChannelTypeFor(Environment environment) {
  if (environment != Environment.custom) return kMessageChannelType;

  return customEnvironmentLoader?.messageChannelType ??
      kDefaultMessageChannelType;
}
