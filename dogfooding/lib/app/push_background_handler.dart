import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../core/repos/app_preferences.dart';
import '../core/repos/token_service.dart';
import '../di/injector.dart';
import '../firebase_options.dart';

/// Builds the client for the push plugin's background engine, which runs
/// Stream's ring pushes on Android when no app screen is in front and
/// unlocked to take them, so the app needs no firebase_messaging. Returns nothing when nobody
/// is logged in. That engine never ran main(), so the app is set up from
/// scratch; the SDK owns the client's lifecycle from there.
@pragma('vm:entry-point')
Future<StreamVideo?> createPushStreamVideo() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // A second push can land in an engine an earlier one already set up, so
  // this has to be able to run more than once.
  if (!locator.isRegistered<AppPreferences>()) await AppInjector.init();

  final prefs = locator.get<AppPreferences>();
  final credentials = prefs.userCredentials;
  if (credentials == null) return null;

  final tokenResponse = await locator.get<TokenService>().loadToken(
    userId: credentials.userInfo.id,
    environment: prefs.environment,
  );

  return AppInjector.registerStreamVideo(
    tokenResponse,
    credentials.userInfo.toUser(),
    prefs.environment,
  );
}

/// Tears down what [createPushStreamVideo] set up, once the SDK is done with
/// the background client.
@pragma('vm:entry-point')
Future<void> disposePushStreamVideo() => AppInjector.reset();
