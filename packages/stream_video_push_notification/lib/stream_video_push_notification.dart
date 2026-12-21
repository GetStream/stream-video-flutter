/// Stream Video push notifications for incoming-call ringing.
///
/// Provides APIs to initialize and interact with platform-specific incoming
/// call notifications used by the Stream Video SDK.
/// - iOS: CallKit-based ringing UI and behavior.
/// - Android: full-screen/custom ringing notifications and background handling.
///
/// Use this package to configure push params, customize caller info, and ensure
/// required permissions (e.g. Android full-screen intent) for a reliable
/// ringing experience.
library stream_video_push_notification;

export 'src/background_push_handler.dart' hide backgroundPushRouter;
export 'src/push_notification_manager_commands.dart';
export 'src/stream_video_push_configuration.dart';
export 'src/stream_video_push_notification.dart';
export 'src/stream_video_push_params.dart';
export 'src/stream_video_push_provider.dart';
export 'stream_video_push_notification_platform_interface.dart'
    show CallEndedReason, TelecomAudioEndpoint;
