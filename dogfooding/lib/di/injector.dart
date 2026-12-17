import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart'
    hide CurrentPlatform, User;
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_hls/stream_video_hls.dart';
import 'package:stream_video_noise_cancellation/noise_cancellation_audio_processor.dart';
import 'package:stream_video_push_notification/stream_video_push_notification.dart';

import '../app/app_display_settings.dart';
import '../app/user_auth_controller.dart';
import '../core/model/environment.dart';
import '../core/repos/app_preferences.dart';
import '../core/repos/custom_environment_loader.dart';
import '../core/repos/token_service.dart';
import '../core/repos/user_auth_repository.dart';
import '../core/repos/user_chat_repository.dart';
import '../log_config.dart';
import '../utils/consts.dart';
import '../utils/ringing_encryption.dart';
import '../utils/simulated_internet_connection.dart';

GetIt locator = GetIt.instance;

/// This class is responsible for registering dependencies
/// and injecting them into the app.
class AppInjector {
  AppInjector._();

  // Register dependencies
  static Future<void> init({Environment? forceEnvironment}) async {
    // Google sign in. On web we use Firebase Auth's popup flow instead of the
    // google_sign_in plugin (see LoginScreen), so we only initialize the
    // plugin on the native platforms it supports.
    if (!kIsWeb && kGoogleSignInSupported) {
      locator.registerSingletonAsync<GoogleSignIn>(() async {
        await GoogleSignIn.instance.initialize(hostedDomain: 'getstream.io');
        return GoogleSignIn.instance;
      });
    }

    // App Preferences
    final prefs = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(prefs: prefs);

    if (forceEnvironment != null) {
      if (kIsWeb && kIsProd) {
        appPrefs.pinEnvironment(forceEnvironment);
      } else {
        await appPrefs.setEnvironment(forceEnvironment);
      }
    }

    locator.registerSingleton<AppPreferences>(appPrefs);
    locator.registerSingleton(AppDisplaySettings(preferences: appPrefs));

    // Repositories
    locator.registerSingleton(
      // ignore: prefer_const_constructors, avoid_redundant_argument_values
      TokenService(customEnvironmentLoader: customEnvironmentLoader),
    );

    locator.registerFactoryParam<UserAuthRepository, User, TokenResponse>((
      user,
      tokenResponse,
    ) {
      registerStreamChat(tokenResponse.apiKey);

      // We need to register the video client here because we need it to
      // initialise the user auth repo.
      registerStreamVideo(tokenResponse, user, appPrefs.environment);

      return UserAuthRepository(
        videoClient: locator(),
        tokenService: locator(),
      );
    });

    // App wide Controller
    locator.registerLazySingleton<UserAuthController>(
      dispose: (controller) => controller.dispose(),
      () => UserAuthController(prefs: locator(), tokenService: locator()),
    );
  }

  static void registerStreamChat(String apiKey) {
    locator.registerSingleton<StreamChatClient>(
      _initStreamChat(apiKey),
      dispose: (client) => client.dispose(),
    );

    locator.registerLazySingleton<UserChatRepository>(
      () => UserChatRepository(chatClient: locator(), tokenService: locator()),
    );
  }

  static StreamVideo registerStreamVideo(
    TokenResponse tokenResponse,
    User user,
    Environment environment,
  ) {
    _setupLogger();

    return locator.registerSingleton(
      dispose: (_) => StreamVideo.reset(),
      _initStreamVideo(
        tokenResponse.apiKey,
        user,
        initialToken: tokenResponse.token,
        tokenLoader: switch (user.type) {
          UserType.regular => (String userId) {
            final tokenService = locator<TokenService>();
            return tokenService
                .loadToken(userId: userId, environment: environment)
                .then((response) => response.token);
          },
          _ => null,
        },
      ),
    );
  }

  static Future<void> reset() => locator.reset();
}

StreamLog _setupLogger() {
  const consoleLogger = ConsoleStreamLogger();
  final children = <StreamLogger>[consoleLogger];
  FileStreamLogger? fileLogger;
  if (!kIsWeb) {
    fileLogger = FileStreamLogger(
      AppFileLogConfig('1.0.0'),
      sender: (logFile) async {
        consoleLogger.log(
          Priority.debug,
          'DogFoodingApp',
          () => '[send] logFile: $logFile(${logFile.existsSync()})',
        );

        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(logFile.path)],
            subject: 'Share Logs',
            text: 'Stream Flutter Dogfooding Logs',
          ),
        );
      },
      console: consoleLogger,
    );
    children.add(fileLogger);
  }
  return StreamLog()..logger = CompositeStreamLogger(children);
}

StreamChatClient _initStreamChat(String apiKey) {
  final streamChatClient = StreamChatClient(apiKey, logLevel: Level.INFO);

  return streamChatClient;
}

StreamVideo _initStreamVideo(
  String apiKey,
  User user, {
  String? initialToken,
  TokenLoader? tokenLoader,
}) {
  const networkMonitorSettings = NetworkMonitorSettings();

  // Outside prod, the call screen's more menu can take the network offline.
  if (!kIsProd && !locator.isRegistered<SimulatedInternetConnection>()) {
    locator.registerSingleton(
      SimulatedInternetConnection(settings: networkMonitorSettings),
      dispose: (connection) => connection.dispose(),
    );
  }

  final streamVideoClient = StreamVideo(
    apiKey,
    user: user,
    userToken: initialToken,
    tokenLoader: tokenLoader,
    options: StreamVideoOptions(
      logPriority: Priority.debug,
      keepConnectionsAliveWhenInBackground: true,
      networkMonitorSettings: NetworkMonitorSettings(
        checkInterval: networkMonitorSettings.checkInterval,
        offlineCheckInterval: networkMonitorSettings.offlineCheckInterval,
        customEndpoints: networkMonitorSettings.customEndpoints,
        internetConnectionInstance: kIsProd
            ? null
            : locator<SimulatedInternetConnection>(),
      ),
      // Noise cancellation runs on Android, iOS and web.
      audioProcessor:
          kIsWeb || CurrentPlatform.isAndroid || CurrentPlatform.isIos
          // On web, the Stream engine unless the call type selects one,
          // like the React dogfooding app.
          ? NoiseCancellationAudioProcessor(
              webOptions: const WebNoiseCancellationOptions(
                defaultEngine: WebNoiseCancellationEngine.stream,
              ),
            )
          : null,
      hlsPlayerFactory: const StreamHlsPlayerFactory(),
      defaultCallPreferences: DefaultCallPreferences(
        encryptionKeyResolver: resolveRingingEncryptionKey,
        audioInterruptionReaction: AudioInterruptionReaction.muteMicrophone,
      ),
    ),
    pushNotificationManagerProvider: StreamVideoPushNotificationManager.create(
      iosPushProvider: const StreamVideoPushProvider.apn(name: 'flutter-apn'),
      androidPushProvider: const StreamVideoPushProvider.firebase(
        name: 'flutter-firebase',
      ),
      pushConfiguration: const StreamVideoPushConfiguration(
        ios: IOSPushConfiguration(
          iconName: 'IconMask',
          supportsHolding: true,
          reportOutgoingCalls: true,
        ),
        android: AndroidPushConfiguration(
          defaultAvatar: 'assets/logo.png',
          reportOutgoingCalls: true,
          telecom: TelecomPushConfiguration(
            enabled: true,
            schema: 'streamvideo',
          ),
        ),
      ),
      registerApnDeviceToken: true,
    ),
  );

  return streamVideoClient;
}
