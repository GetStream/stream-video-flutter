/// Stream Video Flutter UI toolkit and widgets.
///
/// High-level Flutter components, themes, and utilities for building call
/// experiences with the Stream Video SDK. Import this library to access call
/// screens, participants views, controls, livestream UI, screen sharing, and
/// related helpers built on top of `package:stream_video/stream_video.dart`.
library stream_video_flutter;

export 'package:stream_core_flutter/core.dart' hide StreamTextTheme;
export 'package:stream_video/stream_video.dart';
export 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart'
    show
        androidWebRTCVersion,
        iosWebRTCVersion,
        linuxWebRTCVersion,
        macOsWebRTCVersion,
        NativeWebRtcEngine,
        windowsWebRTCVersion;
export 'src/call_background/background_service.dart';
export 'src/call_background/model/notification_options.dart';
export 'src/call_background/model/notification_payload.dart';
export 'src/call_background/model/service_type.dart';
export 'src/call_controls/call_control_bar.dart';
export 'src/call_controls/call_control_button.dart';
export 'src/call_controls/call_control_option.dart';
export 'src/call_controls/call_controls.dart';
export 'src/call_controls/call_feature_button.dart';
export 'src/call_controls/call_ringing_button.dart';
export 'src/call_controls/controls/default_control_options.dart';
export 'src/call_controls/controls/screen_share_action.dart';
export 'src/call_controls/controls/stream_add_reaction_button.dart';
export 'src/call_controls/controls/stream_call_reaction_picker.dart';
export 'src/call_controls/controls/stream_camera_button.dart';
export 'src/call_controls/controls/stream_closed_captions_button.dart';
export 'src/call_controls/controls/stream_flip_camera_button.dart';
export 'src/call_controls/controls/stream_incoming_video_quality_button.dart';
export 'src/call_controls/controls/stream_layout_button.dart';
export 'src/call_controls/controls/stream_leave_call_button.dart';
export 'src/call_controls/controls/stream_microphone_button.dart';
export 'src/call_controls/controls/stream_recording_button.dart';
export 'src/call_controls/controls/stream_screen_share_button.dart';
export 'src/call_controls/controls/stream_speakerphone_button.dart';
export 'src/call_controls/device_control.dart';
export 'src/call_controls/device_split_buttons.dart';
export 'src/call_controls/participants_button.dart';
export 'src/call_controls/stream_call_button_badge.dart';
export 'src/call_participants/call_participants.dart';
export 'src/call_participants/call_participants_sorting_mixin.dart';
export 'src/call_participants/floating_participant_tile.dart';
export 'src/call_participants/indicators/audio_indicator.dart';
export 'src/call_participants/indicators/connection_quality_indicator.dart';
export 'src/call_participants/layout/call_participants_spotlight_view.dart';
export 'src/call_participants/layout/participant_fold_layout.dart'
    hide FoldRegions, FoldRegionsSingle, FoldRegionsSplit, resolveFoldRegions;
export 'src/call_participants/layout/participant_grid_arrangement.dart';
export 'src/call_participants/layout/participant_layout_mode.dart';
export 'src/call_participants/livestream_hosts.dart';
export 'src/call_participants/local_video.dart';
export 'src/call_participants/participant_label.dart';
export 'src/call_participants/participant_placeholder.dart';
export 'src/call_participants/participant_tile.dart';
export 'src/call_participants/participant_tile_action.dart';
export 'src/call_participants/participant_tile_chrome.dart'
    hide resolveParticipantTileChrome;
export 'src/call_participants/participant_video.dart';
export 'src/call_participants/waiting_for_participants.dart';
export 'src/call_screen/call_container.dart';
export 'src/call_screen/call_content/call_app_bar.dart';
export 'src/call_screen/call_content/call_content.dart';
export 'src/call_screen/call_content/picture_in_picture/android_pip_manager.dart';
export 'src/call_screen/call_content/picture_in_picture/android_pip_overlay.dart';
export 'src/call_screen/call_content/picture_in_picture/picture_in_picture_configuration.dart';
export 'src/call_screen/call_content/picture_in_picture/stream_picture_in_picture_android_view.dart';
export 'src/call_screen/call_content/picture_in_picture/stream_picture_in_picture_ui_kit_view.dart';
export 'src/call_screen/call_content/picture_in_picture/web/stream_picture_in_picture_web_view.dart';
export 'src/call_screen/call_content/stream_call_connection_banner.dart';
export 'src/call_screen/call_content/stream_call_duration_badge.dart';
export 'src/call_screen/call_content/stream_call_latency_badge.dart';
export 'src/call_screen/call_content/stream_call_participants_badge.dart';
export 'src/call_screen/common/ringing_call_background.dart';
export 'src/call_screen/incoming_call/incoming_call_content.dart';
export 'src/call_screen/lobby_actions.dart';
export 'src/call_screen/lobby_actions/lobby_device_menu.dart';
export 'src/call_screen/lobby_actions/lobby_device_selects.dart';
export 'src/call_screen/lobby_actions/lobby_footer.dart';
export 'src/call_screen/lobby_actions/lobby_header.dart';
export 'src/call_screen/lobby_actions/lobby_participants_button.dart';
export 'src/call_screen/lobby_actions/lobby_split_buttons.dart';
export 'src/call_screen/lobby_actions/lobby_toggles.dart';
export 'src/call_screen/lobby_controller.dart';
export 'src/call_screen/lobby_scope.dart';
export 'src/call_screen/lobby_view.dart';
export 'src/call_screen/media_devices_controller.dart';
export 'src/call_screen/outgoing_call/outgoing_call_content.dart';
export 'src/call_screen/outgoing_call/ringing_camera_controller.dart';
export 'src/call_screen/stream_device_error.dart';
export 'src/components/stream_video_component_builders.dart';
export 'src/livestream/livestream_backstage_content.dart';
export 'src/livestream/livestream_content.dart';
export 'src/livestream/livestream_ended_content.dart';
export 'src/livestream/livestream_info.dart';
export 'src/livestream/livestream_player.dart';
export 'src/livestream/livestream_speakerphone_option.dart';
export 'src/livestream/stream_live_indicator.dart';
export 'src/livestream/stream_livestream_tile.dart';
export 'src/livestream/stream_spectators_indicator.dart';
export 'src/models/mute_toggle_titles.dart';
export 'src/models/stream_icon_toggle.dart';
export 'src/renderer/video_renderer.dart';
export 'src/renderer/viewport_visibility_reporter.dart';
export 'src/screen_share/screen_share.dart';
export 'src/settings_window/captions_settings.dart';
export 'src/settings_window/device_settings.dart';
export 'src/settings_window/effects_settings.dart';
export 'src/settings_window/incoming_video_quality.dart';
export 'src/settings_window/recordings_settings.dart';
export 'src/settings_window/transcription_language_label.dart';
export 'src/settings_window/video_effect.dart';
export 'src/theme/themes.dart';
export 'src/utils/device_segmentation.dart' hide isDesktopOrWeb;
export 'src/utils/display_fold.dart' hide trailingTopAnchorOf;
export 'src/utils/present_icon.dart';
export 'src/utils/screen_size.dart';
export 'src/widgets/design_system_candidates/stream_adaptive_menu_anchor.dart';
export 'src/widgets/design_system_candidates/stream_context_menu_anchor.dart';
export 'src/widgets/design_system_candidates/stream_context_menu_heading.dart';
export 'src/widgets/design_system_candidates/stream_empty_state.dart';
export 'src/widgets/design_system_candidates/stream_modal_dialog.dart';
export 'src/widgets/design_system_candidates/stream_modal_window.dart';
export 'src/widgets/design_system_candidates/stream_radio_indicator.dart';
export 'src/widgets/design_system_candidates/stream_select_input.dart';
export 'src/widgets/design_system_candidates/stream_tab_bar.dart';
export 'src/widgets/floating_view/floating_view_alignment.dart';
export 'src/widgets/floating_view/floating_view_container.dart';
export 'src/widgets/partial_call_state_builder.dart';
export 'src/widgets/size_change_listener.dart';
export 'src/widgets/stream_user_avatar.dart';
