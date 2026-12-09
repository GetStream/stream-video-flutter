import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:meta/meta.dart';

import 'package:stream_video/stream_video.dart';

import '../stream_video_push_notification_platform_interface.dart';
import 'background/background_dispatcher.dart';
import 'background/background_push_router.dart';

export 'background/background_push_router.dart'
    show CreateStreamVideo, ResolveExistingClient;

/// Runs a Stream ringing push through its whole background lifecycle.
///
/// On Android, background messages are delivered to an isolate that never ran
/// `main()`, either Firebase's or the plugin's own background engine's, so
/// nothing you set up at launch exists there. Everything from building the
/// client to tearing it down again needs to happen inside the handler, and
/// that is what this does.
///
/// Firebase spins up that background isolate on Android alone. On Apple
/// platforms your handler is called on the app's own isolate instead, and only
/// for data-only messages, so there is no isolate to set up: the client belongs
/// to the running app, the push is forwarded to it, and nothing is built or
/// torn down.
///
/// That is not where iOS ringing is set up. A ringing push normally reaches an
/// Apple device as a VoIP push over APNs, which PushKit and CallKit handle
/// without Firebase in the picture at all. What this covers on Apple platforms
/// is whatever Firebase does deliver, such as a missed call, or a ringing push
/// in an app that rings over Firebase rather than PushKit.
///
/// The same call site is safe on both:
///
/// ```dart
/// @pragma('vm:entry-point')
/// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
///   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
///
///   await StreamVideoPushHandler.handleBackgroundMessage(
///     message.data,
///     createStreamVideo: () async {
///       // Read credentials, fetch a token, build the client. Return null if
///       // nobody is logged in.
///     },
///     onDispose: () => MyDependencies.reset(),
///   );
/// }
/// ```
///
/// You keep the parts that are genuinely yours, such as Firebase
/// initialization and credential management, and hand the rest over.
///
/// With `firebase_messaging`, the `@pragma('vm:entry-point')` handler is the
/// only thing Firebase's background isolate can reach, so it calls this with
/// the factory.
///
/// On Android, an app can instead register the factory with
/// [registerBackgroundHandler], and the plugin delivers Stream's pushes itself,
/// without `firebase_messaging` or a background message handler.
class StreamVideoPushHandler {
  const StreamVideoPushHandler._();

  /// This isolate's router. Static because the isolate outlives a single
  /// message: a second push can arrive while the first call is still ringing.
  static final _router = BackgroundPushRouter();

  /// How long to wait before tearing the client down, so the flow that is
  /// resolving the notification finishes first.
  @visibleForTesting
  static Duration get resolutionGrace => _router.resolutionGrace;

  @visibleForTesting
  static set resolutionGrace(Duration value) => _router.resolutionGrace = value;

  /// Whether this handler owns the client's lifecycle where it is running.
  ///
  /// It does on Android, where pushes arrive in an isolate that never ran
  /// `main()`, either Firebase's or the plugin's own background engine's:
  /// nothing else is there to build a client or take it down again.
  /// Everywhere else the handler is called on the app's own isolate, where
  /// that belongs to the running app. A function rather than a constant so a
  /// test can stand somewhere other than the host it happens to run on.
  @visibleForTesting
  static bool Function() get ownsClientLifecycle => _router.ownsClientLifecycle;

  @visibleForTesting
  static set ownsClientLifecycle(bool Function() value) =>
      _router.ownsClientLifecycle = value;

  /// Handles a Stream call notification in the background, from the [data]
  /// the push carried: Firebase Messaging's `RemoteMessage.data`.
  ///
  /// Returns `true` if the push was a Stream Video notification and was handled;
  /// otherwise returns `false`.
  ///
  /// If no client exists in the isolate, this builds one using [createStreamVideo],
  /// sets up observers, and disposes of all resources (optionally via [onDispose])
  /// once the notification is resolved (answered, declined, or missed).
  ///
  /// If a client already exists (e.g., on the main app isolate), the notification
  /// is simply forwarded to it—no extra lifecycle or teardown logic runs.
  /// The [existingClient] callback lets you provide that own client if needed.
  ///
  /// Messages not intended for Stream Video are ignored, so your app can handle
  /// its own background notifications as usual.
  ///
  /// Handles multiple concurrent calls; the client stays alive until all calls finish.
  ///
  /// On Android, a push the plugin already ran through the handler registered
  /// with [registerBackgroundHandler] is not run again, and this returns the
  /// plugin's answer. While the plugin is still deciding, this waits for it,
  /// up to 40 seconds after its engine started running the push.
  static Future<bool> handleBackgroundMessage(
    Map<String, dynamic> data, {
    required CreateStreamVideo createStreamVideo,
    ResolveExistingClient? existingClient,
    FutureOr<void> Function()? onDispose,
  }) async {
    // Registers the Dart side of the app's plugins, such as the WebRTC
    // engine, in case the isolate that runs this did not.
    DartPluginRegistrant.ensureInitialized();

    // A push the plugin ran through the handler registered with
    // [registerBackgroundHandler] is not run again: its answer is the
    // plugin's.
    final claim = await _pluginClaim(data);
    if (claim == PushClaim.handled) return true;
    if (claim == PushClaim.unhandled) return false;

    return _router.handle(
      data,
      createStreamVideo: createStreamVideo,
      existingClient: existingClient,
      onDispose: onDispose,
    );
  }

  /// What became of [data] in the plugin's own delivery, through the handler
  /// registered with [registerBackgroundHandler]. Waits while the plugin is
  /// still deciding, up to 40 seconds after its engine started running the
  /// push. Android only.
  static Future<PushClaim> _pluginClaim(Map<String, dynamic> data) async {
    if (!CurrentPlatform.isAndroid) return PushClaim.unknown;
    final isRouted =
        StreamPushPayload.isRingingPush(data) ||
        StreamPushPayload.isMissedCallPush(data);
    final callCid = isRouted ? StreamPushPayload.callCidOf(data) : null;
    if (callCid == null) return PushClaim.unknown;

    try {
      return await StreamVideoPushNotificationPlatform.instance.pushClaim(
        callCid: callCid,
        type: data[StreamPushPayload.typeKey] as String?,
      );
    } on MissingPluginException {
      // An isolate without the plugin's channel: nothing claimed the push.
      return PushClaim.unknown;
    } catch (error) {
      streamLog.w(
        'SV:BackgroundPush',
        () =>
            '[pushClaim] could not ask the plugin about $callCid, handling '
            'the push here: $error',
      );
      return PushClaim.unknown;
    }
  }

  /// Registers [createStreamVideo] and [onDispose] for the plugin to run
  /// Stream pushes with in a background engine of its own, so the app does not
  /// need `firebase_messaging` to receive them. Android only; does nothing on
  /// other platforms.
  ///
  /// Call it at start-up. The registration is kept, across app updates too,
  /// until [unregisterBackgroundHandler]; a function an update renamed or
  /// removed is not found, and its pushes are left to the app.
  ///
  /// Both functions run in an isolate that never ran `main()`, so they have
  /// to be top-level or static functions, annotated with
  /// `@pragma('vm:entry-point')` so a release build keeps them. Throws an
  /// [ArgumentError] for a closure, which has no callback handle. A missing
  /// pragma is not caught here: the function still has a handle in the app's
  /// isolate, but is not found in the background one, so its pushes are left
  /// to the app's own Firebase handler, if it has one, with a warning in the
  /// Android log. That goes for [onDispose] too.
  static Future<void> registerBackgroundHandler(
    CreateStreamVideo createStreamVideo, {
    FutureOr<void> Function()? onDispose,
  }) async {
    if (!CurrentPlatform.isAndroid) return;

    final dispatcher = PluginUtilities.getCallbackHandle(
      streamVideoPushBackgroundDispatcher,
    );
    if (dispatcher == null) {
      throw StateError('The background dispatcher has no callback handle.');
    }

    await StreamVideoPushNotificationPlatform.instance
        .registerBackgroundHandler(
          dispatcher: dispatcher.toRawHandle(),
          factory: _handleOf(createStreamVideo, 'createStreamVideo'),
          onDispose: onDispose == null
              ? null
              : _handleOf(onDispose, 'onDispose'),
        );
  }

  /// Forgets the handler [registerBackgroundHandler] registered. Android
  /// only; does nothing on other platforms.
  static Future<void> unregisterBackgroundHandler() async {
    if (!CurrentPlatform.isAndroid) return;

    await StreamVideoPushNotificationPlatform.instance
        .unregisterBackgroundHandler();
  }

  static int _handleOf(Function function, String name) {
    final handle = PluginUtilities.getCallbackHandle(function);
    if (handle == null) {
      throw ArgumentError.value(
        function,
        name,
        "must be a top-level or static function annotated with @pragma('vm:entry-point')",
      );
    }
    return handle.toRawHandle();
  }

  /// Drops the session this isolate is holding, for tests that run more than
  /// one case in the same isolate.
  @visibleForTesting
  static Future<void> releaseForTesting() =>
      // ignore: invalid_use_of_visible_for_testing_member
      _router.releaseSession();
}
