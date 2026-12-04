import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

import 'background_push_router.dart';

/// The channel between the plugin and its background dispatcher.
@internal
const backgroundChannelName = 'stream_video_push_notification_background';

/// The entry point of the plugin's background engine on Android.
///
/// The plugin starts it from its callback handle, which
/// `StreamVideoPushHandler.registerBackgroundHandler` stores, in an isolate
/// that never ran `main()`. It runs each push the plugin hands it through a
/// `BackgroundPushRouter` of its own, with the factory the app registered,
/// and fails the push when no client could be built, so the plugin hands it
/// back to the app.
@internal
@pragma('vm:entry-point')
Future<void> streamVideoPushBackgroundDispatcher() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await BackgroundDispatcher(
    const MethodChannel(backgroundChannelName),
  ).start();
}

/// Looks up the function a callback handle stands for.
@internal
typedef CallbackLookup = Function? Function(int handle);

/// Runs one push with the app's functions.
@internal
typedef BackgroundPushRunner =
    Future<bool> Function(
      Map<String, dynamic> data, {
      required CreateStreamVideo createStreamVideo,
      FutureOr<void> Function()? onDispose,
    });

/// Answers the plugin's `handlePush` calls on the background channel.
@internal
class BackgroundDispatcher {
  BackgroundDispatcher(
    this._channel, {
    CallbackLookup? lookup,
    BackgroundPushRunner? runPush,
  }) : _lookup = lookup ?? _lookupCallback,
       _runPush = runPush ?? _routerPush;

  final MethodChannel _channel;
  final CallbackLookup _lookup;
  final BackgroundPushRunner _runPush;

  /// Listens for pushes, then tells the plugin it does.
  Future<void> start() async {
    _channel.setMethodCallHandler(handleCall);
    await _channel.invokeMethod<void>('initialized');
  }

  /// Answers one call on the background channel: runs a `handlePush` and
  /// answers what the router answered, or fails when the app's factory or
  /// `onDispose` cannot be found.
  @visibleForTesting
  Future<Object?> handleCall(MethodCall call) async {
    if (call.method != 'handlePush') {
      throw MissingPluginException(
        'No ${call.method} on the background channel',
      );
    }

    final arguments = Map<String, dynamic>.from(call.arguments as Map);
    final data = Map<String, dynamic>.from(arguments['data'] as Map);

    final createStreamVideo = _lookup(arguments['factory'] as int);
    if (createStreamVideo is! CreateStreamVideo) {
      // Answered as an error, so the plugin releases the push to the app's
      // own handler.
      throw PlatformException(
        code: 'no-factory',
        message: 'The registered createStreamVideo could not be found.',
      );
    }

    FutureOr<void> Function()? onDispose;
    if (arguments['onDispose'] case final int handle) {
      final found = _lookup(handle);
      if (found is! FutureOr<void> Function()) {
        // Run without it, the app's teardown would silently never run.
        throw PlatformException(
          code: 'no-on-dispose',
          message: 'The registered onDispose could not be found.',
        );
      }
      onDispose = found;
    }

    return _runPush(
      data,
      createStreamVideo: createStreamVideo,
      onDispose: onDispose,
    );
  }

  /// This isolate's router. A client that could not be built fails the call,
  /// so the plugin hands the push back to the app's own handler.
  static final _router = BackgroundPushRouter();

  static Future<bool> _routerPush(
    Map<String, dynamic> data, {
    required CreateStreamVideo createStreamVideo,
    FutureOr<void> Function()? onDispose,
  }) => _router.handle(
    data,
    createStreamVideo: createStreamVideo,
    onDispose: onDispose,
    rethrowStartFailure: true,
  );

  static Function? _lookupCallback(int handle) =>
      PluginUtilities.getCallbackFromHandle(
        CallbackHandle.fromRawHandle(handle),
      );
}
