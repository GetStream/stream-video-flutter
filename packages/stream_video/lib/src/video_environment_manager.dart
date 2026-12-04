import 'dart:async';

import 'package:meta/meta.dart';

import '../globals.dart' show streamVideoVersion;
import '../protobuf/video/sfu/models/models.pb.dart' as sfu_models;
import 'platform_detector/platform_detector.dart';
import 'video_environment.dart';
import 'video_environment_collector.dart';

/// Manages the current [VideoEnvironment] and derives the header / proto objects from it.
class VideoEnvironmentManager {
  VideoEnvironmentManager({VideoEnvironment? environment})
    : _initialEnvironment =
          environment ??
          VideoEnvironment(
            sdkVersion: streamVideoVersion,
            osName: CurrentPlatform.name,
          ) {
    _environment = _initialEnvironment;
  }

  final VideoEnvironment _initialEnvironment;
  late VideoEnvironment _environment;

  VideoEnvironment get environment => _environment;

  // ignore: use_setters_to_change_properties
  void updateEnvironment(VideoEnvironment environment) {
    _environment = environment;
  }

  /// How long [ensureCollected] waits for a collection to finish.
  static const collectionTimeout = Duration(seconds: 2);

  Future<void>? _collection;
  bool _collectionFinished = false;

  /// Collects platform info and updates the managed [VideoEnvironment].
  ///
  /// Runs the collection once; later calls return the same future. A failed
  /// collection is retried on the next call.
  Future<void> collectAndUpdate() {
    if (_collection case final collection?) return collection;

    final collection = _collectAndUpdate();
    _collection = collection;
    unawaited(
      collection.catchError((Object _) {
        if (identical(_collection, collection)) _collection = null;
      }),
    );
    return collection;
  }

  Future<void> _collectAndUpdate() async {
    try {
      final environment = await VideoEnvironmentCollector.collect();
      updateEnvironment(environment);
    } finally {
      _collectionFinished = true;
    }
  }

  /// Completes once a collection has finished, starting one if none ran yet.
  ///
  /// Waits at most once and for at most [collectionTimeout]: after that it
  /// completes right away, and a collection still running updates the
  /// environment when it finishes. Never completes with an error.
  Future<void> ensureCollected() async {
    if (_collectionFinished) return;
    try {
      await collectAndUpdate().timeout(collectionTimeout);
    } catch (_) {
      // The fallback environment is used.
    } finally {
      _collectionFinished = true;
    }
  }

  /// Restores the initial environment and forgets the collection, so the next
  /// [collectAndUpdate] or [ensureCollected] collects again.
  @visibleForTesting
  void resetCollection() {
    _environment = _initialEnvironment;
    _collection = null;
    _collectionFinished = false;
  }

  /// The `X-Stream-Client` header value for the current environment.
  String get xStreamClientHeader => _environment.xStreamClientHeader;

  /// The SFU `ClientDetails` proto for the current environment.
  sfu_models.ClientDetails get clientDetails {
    final env = _environment;
    final versionParts = env.sdkVersion.split('.');

    sfu_models.Device? device;
    if (env.deviceModel case final model?) {
      device = sfu_models.Device(
        name: model,
        version: env.deviceVersion ?? '',
      );
    }

    sfu_models.Browser? browser;
    if (env.browserName case final name?) {
      browser = sfu_models.Browser(
        name: name,
        version: env.browserVersion,
      );
    }

    return sfu_models.ClientDetails(
      sdk: sfu_models.Sdk(
        type: sfu_models.SdkType.SDK_TYPE_FLUTTER,
        major: versionParts.isNotEmpty ? versionParts[0] : '0',
        minor: versionParts.length > 1 ? versionParts[1] : '0',
        patch: versionParts.length > 2 ? versionParts[2] : '0',
      ),
      os: sfu_models.OS(
        name: env.osName,
        version: env.osVersion ?? '',
        architecture: env.osArchitecture ?? '',
      ),
      device: device,
      browser: browser,
      webrtcVersion: env.webrtcVersion ?? '',
    );
  }
}
