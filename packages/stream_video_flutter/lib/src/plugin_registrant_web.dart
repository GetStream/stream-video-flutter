import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

import 'platform/flutter_video_platform.dart';

/// Registers Flutter's platform services on web. stream_video uses the
/// browser's WebRTC engine there.
///
/// Flutter's plugin registrant calls [registerWith] before the app's `main`.
@internal
// ignore: avoid_classes_with_only_static_members, the shape Flutter's plugin registrant calls
class StreamVideoFlutterWebRegistrant {
  /// Registers a [FlutterVideoPlatform] as `StreamVideoPlatform.instance`,
  /// unless services are registered already.
  static void registerWith(Registrar registrar) {
    registerFlutterVideoPlatform();
  }
}
