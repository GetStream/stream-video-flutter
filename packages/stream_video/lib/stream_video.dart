/// Stream Video SDK for Dart and Flutter.
///
/// This library exposes the public API for building real‑time audio/video
/// experiences with Stream Video.
///
library stream_video;

export 'package:stream_core/stream_core.dart'
    show
        AuthType,
        CurrentPlatform,
        Disposable,
        Failure,
        MutableSharedEmitter,
        MutableSharedEmitterExtension,
        MutableStateEmitter,
        MutableStateEmitterExtension,
        OnTokenUpdated,
        PlatformType,
        Result,
        SharedEmitter,
        SharedEmitterExtension,
        StateEmitter,
        StreamApiError,
        StreamApiErrorPredicates,
        StreamApiException,
        StreamAuthenticationException,
        StreamClientException,
        StreamErrorCode,
        StreamErrorCodePredicates,
        StreamException,
        StreamNetworkException,
        Success,
        User,
        UserToken,
        UserType,
        WsEvent;

/// End-to-end encryption, backed by the registered `WebRtcEngine`, why an
/// audio route changed, and the engine itself, for a test to register.
export 'package:stream_webrtc_interface/stream_webrtc_interface.dart'
    show
        AudioRouteChangeReason,
        E2eeEvent,
        E2eeEventType,
        E2eeKeyState,
        E2eeSharedKey,
        E2eeTrackPerf,
        E2eeTrackType,
        E2eeUserKey,
        EncryptionAlgorithm,
        EncryptionManager,
        WebRtcEngine;

/// Filters that process local media before it is sent, and the audio
/// processor.
export 'package:stream_webrtc_interface/stream_webrtc_interface.dart'
    show
        AudioFilter,
        AudioProcessor,
        MediaStream,
        MediaStreamFilter,
        MediaStreamFilterInput,
        MediaStreamFilterResult,
        MediaStreamFilterSource,
        MediaStreamFilterStopDetails,
        MediaStreamFilterStopReason,
        VideoFilter;

export 'open_api/video/coordinator/api.dart'
    hide Action, Attachment, RecordingType, Role, User;
export 'open_api/video/coordinator_aliases.dart';
export 'open_api/video/coordinator_legacy_enums.dart';
export 'src/audio/platform_audio_controller.dart';
export 'src/audio_processing/audio_recognition.dart';
export 'src/audio_processing/speaking_while_muted_recognition.dart';
export 'src/call/call.dart'
    hide BaseCallFactory, CallConnectionCoordinator, CallDebug;
export 'src/call/call_connect_options.dart';
export 'src/call/call_events.dart';
export 'src/call/call_host.dart';
export 'src/call/call_reject_reason.dart';
export 'src/call/call_ringing_state.dart' hide GetCallRingStateResponseX;
export 'src/call/call_type.dart';
export 'src/call/hls/hls_player.dart' show HlsPlayerFactory;
export 'src/call/incoming_video_quality.dart';
export 'src/call/session/dynascale_manager.dart';
export 'src/call/state/call_state_selection.dart';
export 'src/call/viewport_visibility_registry.dart';
export 'src/call_state.dart';
export 'src/coordinator/coordinator_client.dart';
export 'src/coordinator/models/coordinator_events.dart';
export 'src/core/connection_state.dart'
    show
        StateConnected,
        StateConnecting,
        StateDisconnected,
        StateFailed,
        StateReconnecting;
export 'src/errors/stream_video_exception.dart';
export 'src/latency/latency_settings.dart';
export 'src/lifecycle/video_lifecycle_state.dart';
export 'src/logger/impl/console_logger.dart';
export 'src/logger/impl/file_logger.dart';
export 'src/logger/impl/tagged_logger.dart';
export 'src/logger/logger_api.dart';
export 'src/logger/stream_log.dart';
export 'src/models/audio_configuration_policy.dart';
export 'src/models/models.dart'
    hide
        CallJoinTransport,
        CallJoinTransportHls,
        CallJoinTransportSfu,
        CallJoinedData,
        UserToCallUserExtension;
export 'src/network_monitor_settings.dart';
export 'src/platform/stream_video_platform.dart';
export 'src/push_notification/push_notification_manager.dart';
export 'src/retry/retry_policy.dart';
export 'src/ring_state_polling_settings.dart';
export 'src/ringing/ringing_flow_coordinator.dart';
export 'src/sfu/data/models/sfu_audio_bitrate.dart';
export 'src/sfu/data/models/sfu_client_capability.dart';
export 'src/sfu/data/models/sfu_connection_quality.dart';
export 'src/sfu/data/models/sfu_error.dart';
export 'src/sfu/data/models/sfu_goaway_reason.dart';
export 'src/sfu/data/models/sfu_participant_source.dart';
export 'src/sfu/data/models/sfu_track_type.dart';
export 'src/sorting/call_participant_sorting_presets.dart';
export 'src/sorting/call_participant_state_sorting.dart';
export 'src/sorting/sort_participants.dart';
export 'src/stream_video.dart';
export 'src/token/token.dart';
export 'src/types/other.dart';
export 'src/utils/none.dart';
export 'src/utils/result.dart';
export 'src/utils/state_emitter.dart';
export 'src/utils/string.dart';
export 'src/utils/subscriptions.dart';
export 'src/webrtc/e2ee/call_encryption_key.dart';
export 'src/webrtc/media/media_constraints.dart';
export 'src/webrtc/model/rtc_video_dimension.dart';
export 'src/webrtc/model/rtc_video_parameters.dart';
export 'src/webrtc/model/stats/rtc_stats_models.dart';
export 'src/webrtc/peer_type.dart';
export 'src/webrtc/rtc_media_device/rtc_media_device.dart';
export 'src/webrtc/rtc_media_device/rtc_media_device_notifier.dart';
export 'src/webrtc/rtc_track/rtc_track.dart';
export 'src/webrtc/sdp/policy/sdp_policy.dart';
export 'src/webrtc/sdp/sdp.dart' show SdpLine, SdpType;
