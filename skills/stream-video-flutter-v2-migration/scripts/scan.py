#!/usr/bin/env python3
"""Scan a Flutter app for code the stream_video_flutter 2.0 upgrade affects.

Usage: python3 scan.py [project_dir] [--json] [--all] [--every-file]
       python3 scan.py [project_dir] --files

Prints, per reference file of this skill, the patterns found in the project
with their locations. Each finding has a kind:

  build   a build or dependency setting to change
  fix     `dart fix --apply` migrates it after the upgrade
  manual  a compile error or deprecation to fix by hand
  silent  compiles unchanged but behaves differently in 2.0: review it

The scan is a text search. It finds candidates, not proof: a `silent` finding
means "this code uses something whose behaviour changed", and code the scan
does not match can still be affected.

Dart files are searched when they mention the SDK, are a part of a file that
does, or import a project file that exports the SDK. The number of other Dart
files is printed; --every-file searches them too, with more false matches.
--files prints only the Dart files that can use the SDK, one per line.

Safety: standard library only. It reads source and build files under the given
directory and prints their paths and line numbers. It never prints file
contents, writes or deletes anything, runs another program, or opens a network
connection. Symbolic links are not followed, and a directory without a
pubspec.yaml is refused, so it cannot search a home directory by mistake.
"""

from __future__ import annotations

import json
import os
import re
import sys

SKIP_DIRS = {
    ".git", ".dart_tool", "build", ".idea", ".vscode", "node_modules", "Pods",
    ".symlinks", "ephemeral", ".gradle", ".fvm", "DerivedData", ".pub-cache",
}

MAX_BYTES = 2_000_000  # skip anything larger: not hand-written source

DART = (".dart",)
NATIVE = (".kt", ".java", ".swift", ".m", ".mm", ".h")
GRADLE = (".gradle", ".kts", ".pro")
GENERATED = (".g.dart", ".freezed.dart")
PUBSPEC = ("pubspec.yaml",)
PODFILE = ("Podfile",)

# Call arguments, with calls nested up to two levels deep.
ARGS = r"(?:[^()]|\((?:[^()]|\([^()]*\))*\))*?"

# Flutter's own `dart fix` moves the whole app to these packages, so this is the
# one pattern that is searched in files that have nothing to do with the SDK.
MATERIAL_UI = r"package:(material_ui|cupertino_ui)/"

# (reference file, kind, file suffixes or names, regex, what to do)
RULES: list[tuple[str, str, tuple[str, ...], str, str]] = [
    # --- build.md
    ("build.md", "build", PUBSPEC,
     r"^[ \t]+stream_video(_\w+)?:"
     # A version, a range that stops before 2.0.0, `any`, or no constraint.
     r"(?:[ \t]*[\"']?(?:any\b|[\^><= \t]*[01]\.|[^\n#]*<=?[ \t]*2\.0\.0)"
     r"|[ \t]*(?:#.*)?$(?!\n[ \t]{3,}\S)"
     # The same under `version:` of a hosted dependency.
     r"|[ \t]*(?:#.*)?\n(?:[ \t]{3,}.*\n)*?[ \t]{3,}version:[ \t]*[\"']?(?:any\b|[\^><= \t]*[01]\.))",
     "Stream Video dependency that allows 0.x or 1.x: move every stream_video_* package to the same 2.x version"),
    ("build.md", "build", PUBSPEC, r"^\s*(dart_webrtc|webrtc_interface):",
     "Replace dart_webrtc with stream_dart_webrtc and webrtc_interface with stream_webrtc_interface"),
    ("build.md", "build", PUBSPEC, r"^\s*stream_webrtc_flutter:[ \t]*[\"']?(?:any\b|[\^><= \t]*[0-4]\.)",
     "stream_webrtc_flutter is ^5.0.0 in 2.0"),
    ("build.md", "build", PUBSPEC, r"^\s*stream_video:",
     "Keep stream_video only if the code imports package:stream_video directly; stream_video_flutter exports it"),
    ("build.md", "build", PODFILE, r"stream_video_screen_sharing|(?i:webrtc)|ONLY_ACTIVE_ARCH",
     "CocoaPods is not supported: remove the screen sharing pod and any WebRTC post_install workaround"),
    ("build.md", "build", GRADLE, r"minSdk(Version)?\s*=?\s*(1\d|2[0-2])\b",
     "minSdk below 23: raise it if the app uses stream_video_push_notification or stream_video_hls"),
    ("build.md", "build", GRADLE, r"FAIL_ON_PROJECT_REPOS|dependencyResolutionManagement",
     "Settings-managed repositories: add maven { url = uri(\"https://stream-io-repo.com\") }"),
    ("build.md", "build", GRADLE, r"stream-video-webrtc-android\b(?!-repackaged)|noise-cancellation-libwebrtc",
     "Remove the explicit dependency on the old WebRTC or noise cancellation artifact"),
    ("build.md", "manual", NATIVE + GRADLE, r"\borg\.webrtc\.(?!flutter)",
     "WebRTC classes moved to io.getstream.webrtc: update imports and ProGuard rules"),
    ("build.md", "manual", DART, r"package:stream_video_screen_sharing/",
     "stream_video_screen_sharing has no Dart API any more: remove the import"),

    # --- dart-fix.md
    ("dart-fix.md", "build", PUBSPEC, r"^\s*(material_ui|cupertino_ui):",
     "The SDK's themes and the app have to use the same Material library: see 'Restore the Material and Cupertino imports'"),
    ("dart-fix.md", "manual", DART, MATERIAL_UI,
     "The SDK's themes and the app have to use the same Material library: see 'Restore the Material and Cupertino imports'"),
    # The next ones must be fixed while still on 1.x.
    ("dart-fix.md", "manual", DART,
     r"\b(observeCoreCallKitEvents|observeCallAcceptCallKitEvent|observeCallDeclinedCallKitEvent|observeCallEndedCallKitEvent|onCallKitEvent)\b",
     "Removed in 2.0 together with its fix: run `dart fix` BEFORE upgrading"),
    ("dart-fix.md", "manual", DART, r"\bhandleVoipPushNotification\b",
     "Removed, no fix: rename to handleRingingFlowNotifications"),

    # --- client.md
    ("client.md", "fix", DART, r"\bUser\.regular\(",
     "User.regular(userId:, extraData:) is User(id:, custom:)"),
    ("client.md", "manual", DART, r"\bUser\(\s*info:|\bUser\.guest\(\s*userId:|\bUser\.anonymous\(\s*userId:",
     "User constructors changed: User(id:, name:, custom:), User.guest('id'), User.anonymous()"),
    ("client.md", "manual", DART, r"\buser\w*\.(info|extraData)\b|\bcurrentUser\.(info|extraData)\b",
     "user.info is user.toUserInfo() or the fields on user; extraData is custom. StreamVideo.instance.currentUser is still a UserInfo and does not change"),
    ("client.md", "manual", DART, r"\bUserToken\.jwt\(|\bUserType\.authenticated\b|\bTokenProvider\b",
     "UserToken.jwt(x) is UserToken(x); UserType.authenticated is regular; TokenProvider is no longer exported"),
    ("client.md", "manual", DART, r"\bfailIfSingletonExists\b",
     "Replaced by onInstanceReplaced, which does NOT disconnect the previous client for you"),
    ("client.md", "manual", DART, r"\bprecacheGenericSdps\b|\bandroidAudioConfiguration\b|\bcallRejoinTimeout\b",
     "Removed option: see 'Creating the client'"),
    ("client.md", "silent", DART, r"\bStreamVideo\.create\(",
     "StreamVideo.create no longer sets up logging: call StreamVideo.configureLogging first if logs are wanted"),
    ("client.md", "silent", DART, r"\bonTokenUpdated\b",
     "onTokenUpdated is no longer awaited, and fires at a different moment"),
    ("client.md", "silent", DART, r"\btokenLoader\b",
     "tokenLoader now also runs before an expired token is used, and a throw that is not a network failure ends the connection"),
    ("client.md", "silent", DART, r"\.name\s*(\?\?|==\s*null|\.isEmpty|\?\.)",
     "If this is a Stream user: user.name is non-null and falls back to the id; read originalName"),
    ("client.md", "silent", DART, r"\bStreamVideo\.reset\(|\.disconnect\(\)|\bStreamVideo\.instance\.dispose\(|\b(?!\w*Controller)\w*([Cc]lient|[Ss]treamVideo)\w*[?!]?\.dispose\(",
     "Log out and disposal: disconnect() and reset(disconnect: true) return a failure when the push device stays registered, so check the result; dispose() now leaves calls but keeps the push device; connect/disconnect semantics changed"),

    # --- results-errors-streams.md
    ("results-errors-streams.md", "manual", DART, r"\.fold\(\s*(success|failure):",
     "result.fold(success:, failure:) is foldResult(success:, failure:)"),
    ("results-errors-streams.md", "manual", DART, r"\bResult\.(error|errorWithCause|failure)\(|\b(whenOrElse|whenOrNull|foldOrElse|foldOrNull)\(",
     "Result.error is failureWithError; the OrElse/OrNull helpers are gone, switch over the result"),
    ("results-errors-streams.md", "manual", DART, r"\.error\.(message|cause|stackTrace)\b|\bgetErrorOrNull\(\)\?\.cause",
     "failure.error is failure.videoError (check that this is a Stream Result)"),
    ("results-errors-streams.md", "fix", DART, r"\bVideoError(WithCause)?\b",
     "Renamed to StreamVideoException(WithCause)"),
    ("results-errors-streams.md", "manual", DART, r"\bis\s+ApiException\b|\bApiException\b",
     "The generated ApiException is gone: read apiStatusCode, apiErrorCode, apiError on the error"),
    ("results-errors-streams.md", "silent", DART, r"\bon\s+Error\s+catch\b",
     "StreamVideoException implements Exception, not Error: `on Error catch` no longer catches it"),
    ("results-errors-streams.md", "manual", DART, r"\.(valueStream|valueOrNull|hasValue)\b|\.asStream\(\)",
     "State emitters are streams: use call.state directly (valueStream is deprecated, asStream() is removed), .value for the current value, and remove hasValue checks"),
    ("results-errors-streams.md", "manual", DART, r"firstWhere\(" + ARGS + r"\btimeLimit:",
     "firstWhere(test, timeLimit:) is firstWhere(test).timeout(duration)"),
    ("results-errors-streams.md", "fix", DART, r"\bCoordinator(Call\w*|Ingress\w+)?Event\b",
     "Renamed to StreamCall*Event or StreamVideoEvent (constructing one needs manual changes)"),
    ("results-errors-streams.md", "silent", DART, r"\.callEvents\b",
     "call.callEvents now carries only this call's events; other calls' events are on StreamVideo.instance.events"),
    ("results-errors-streams.md", "silent", DART, r"\.events\.(listen|on<|where|map)\b",
     "StreamVideo.events now delivers StreamCall*Event types: branches that never matched may start to run"),

    # --- calls.md
    ("calls.md", "manual", DART, r"\bsetAudioBitrateProfile\(",
     "Now async: await it"),
    ("calls.md", "manual", DART, r"\.connectOptions\s*=[^=]",
     "The connectOptions setter is deprecated: use call.setConnectOptions(...)"),
    ("calls.md", "manual", DART, r"\b(updateViewportVisibility|updateSubscription|removeSubscription|VisibilityChange|setModerationBlurEffectHandlers|CallJoinedData)\b",
     "Internal or removed in 2.0"),
    ("calls.md", "silent", DART, r"\.leave\(",
     "leave() now reports DisconnectReasonLeft and runs once; a left call cannot be joined again"),
    ("calls.md", "silent", DART, r"\.end\(",
     "If this is a Stream call: end() asks the server first and keeps you in the call when it refuses: handle the failure"),
    ("calls.md", "silent", DART, r"\bDisconnectReasonCancelled\b|\bDisconnectReason\.cancelled\b",
     "Cancelled now only means the caller cancelled the ring; a plain leave is DisconnectReasonLeft"),
    ("calls.md", "manual", DART, r"\bDisconnectReason(Timeout|ManuallyClosed)\b|\bDisconnectReason\.(timeout|manuallyClosed)\b",
     "Removed disconnect reason"),
    ("calls.md", "fix", DART, r"\bDisconnectReasonCallEnded\b|\bDisconnectReason\.callEnded\b",
     "Renamed to NativeCallEnded / nativeCallEnded()"),
    ("calls.md", "manual", DART, r"\bswitch\s*\([^)]*([Rr]eason)\b|==\s*(const\s+)?DisconnectReason\.ended\(",
     "DisconnectReason is sealed with new cases; compare with `is DisconnectReasonEnded`"),
    ("calls.md", "silent", DART, r"\bactiveCalls?\b",
     "An incoming call is not active until accepted: read state.incomingCall for a ringing call"),
    ("calls.md", "silent", DART, r"\.attempt\b",
     "CallStatusReconnecting.attempt starts at 1 now: remove any +1"),
    ("calls.md", "silent", DART, r"\bstartedAt\b|\bcallDurationStream\b",
     "startedAt no longer falls back to liveStartedAt; use liveDurationStream for live time"),
    ("calls.md", "silent", DART, r"\banonymousParticipantCount\b",
     "participantCount already includes anonymous participants: do not add them"),
    ("calls.md", "silent", DART, r"\breconnectTimeout\b|\bCallStatusReconnect\w*\b|\bisReconnecting\b",
     "Reconnects now give up after fixed limits and the SDK leaves the call: handle ReconnectionFailed and UnsupportedNetwork"),
    ("calls.md", "manual", DART, r"\bimplements\s+CallPreferences\b",
     "Add maxIceFailuresWithoutConnect and audioInterruptionReaction"),
    ("calls.md", "fix", DART, r"\bNoi[sc]eCancellationSettingsMode\b",
     "Deprecated alias of FeatureActivationMode; no longer an enum (values, name, index gone)"),
    ("calls.md", "manual", DART, r"\b\w+Enum\.\w+\b|\bSortParamRequest\(",
     "Generated API models changed: enum names lost the Enum suffix, SortParamRequest.type is a SortParamType"),
    ("calls.md", "manual", DART, r"\bifInvisibleBy\(",
     "Takes a priority now: ifInvisibleBy(dominantSpeakerPriority) and so on"),
    ("calls.md", "silent", DART, r"\bclosedCaptionsVisibilityDurationMs\b|\bdropIfAloneInRingingFlow\b|\bStreamTranscriptionSettings\(",
     "Default or meaning changed: see 'State and status' and 'Settings and generated models'"),

    # --- ringing-push.md
    ("ringing-push.md", "manual", DART,
     r"\.(observeCoreRingingEvents|observeCallAcceptRingingEvent|observeCallDeclinedRingingEvent|observeCallEndedRingingEvent|handleRingingFlowNotifications|consumeAndAcceptActiveCall|observeCoreRingingEventsForBackground|onRingingEvent|observeCallIncomingRingingEvent|consumeIncomingCall|getCallRingingState|isCallAcceptedOnThisDevice|verifyDisplayedIncomingCalls)(<\w+>)?\(",
     "Ringing helpers moved to StreamVideo.ringing (deprecated on StreamVideo); follow the push migration guide"),
    ("ringing-push.md", "manual", DART, r"\bdisposeAfterResolvingRinging\b",
     "Deprecated, and not on StreamVideo.ringing: StreamVideoPushHandler.handleBackgroundMessage replaces the background set-up"),
    ("ringing-push.md", "manual", DART, r"\b(currentActiveCalls|removedStoredTokens|isAcceptedOnThisDevice)\b",
     "Removed from the push package: see the push guide"),
    ("ringing-push.md", "manual", DART, r"\bFirebaseMessaging\.onBackgroundMessage\b|firebase_messaging",
     "Push: firebase is no longer a dependency of the push package; use StreamVideoPushHandler"),
    ("ringing-push.md", "manual", DART, r"\.(endCall|endCallByCid|endAllCalls|muteCall|holdCall|startOutgoingCall|setCallConnected|getDevicePushTokenVoIP)\(",
     "Native call commands moved off PushNotificationManager to StreamVideoPushNotificationManager"),
    ("ringing-push.md", "silent", DART, r"\.(muteCall|holdCall)\(",
     "On Android muteCall does nothing, and holdCall only works with the Telecom integration"),
    ("ringing-push.md", "silent", DART, r"\bActionCallEnded\b",
     "On Android dismissRingingCallByCid now reports ActionCallDismissed instead, and an unanswered ring ActionCallTimeout"),
    ("ringing-push.md", "silent", DART, r"\bActionCallToggleDtmf\b",
     "supportsDTMF defaults to false: set it to true to keep the CallKit keypad"),
    ("ringing-push.md", "silent", NATIVE, r"\bdidRegisterForRemoteNotificationsWithDeviceToken\b",
     "With registerApnDeviceToken, this override has to call super"),
    ("ringing-push.md", "silent", NATIVE, r"\bCXStartCallAction\b",
     "A CXStartCallAction from the app's own CXCallController is failed: use the plugin's startOutgoingCall"),
    ("ringing-push.md", "fix", DART, r"\bCallKitEvent\b",
     "Renamed to RingingEvent"),
    ("ringing-push.md", "manual", DART, r"\bActionCallToggleGroup\b|\bRingingEvent\b",
     "RingingEvent gained ActionCallDismissed and lost ActionCallToggleGroup: check switches"),
    ("ringing-push.md", "manual", NATIVE, r"\bStreamVideoPKDelegateManager\b|\bIncomingCallBroadcastReceiver\b",
     "Native push API changed: StreamVideoPKDelegateManager is VoIPPushRegistryHandler"),
    ("ringing-push.md", "manual", DART, r"\bIOSPushConfiguration\(|\bStreamVideoPushProvider\.firebase\(",
     "Push configuration changed: audio session options are inert; iOS Firebase needs a tokenStreamProvider"),

    # --- audio.md
    ("audio.md", "manual", DART,
     r"RtcMediaDeviceNotifier\.instance\s*\.\s*(nativeWebRtcEventsStream|speechActivityStream|triggeriOSAudioRouteSelectionUI|isAudioPlayoutPauseSupported|isAudioPlayoutPaused|audioPlayoutPausedChanges|pauseAudioPlayout|resumeAudioPlayout|resumeWebAudioPlayback|regainAndroidAudioFocus|reinitializeAudioConfiguration)",
     "Moved to PlatformAudioController.instance, same name"),
    ("audio.md", "manual", DART, r"\bhandleCallInterruptionCallbacks\b|\bAndroidInterruptionSource\b|\bInterruption(Begin|End)Event\b",
     "Removed: each call handles audio interruptions; set audioInterruptionReaction to mute the microphone"),
    ("audio.md", "manual", DART, r"\b(iOSExternalPorts|androidExternalAudioDeviceType)\b|ScreenSharing(Stopped|Started)Event",
     "Removed members: use device.isExternal, event.trackId"),
    ("audio.md", "manual", DART, r"\b(implements|extends)\s+AudioProcessor\b",
     "A custom AudioProcessor must extend the class, be final/base/sealed, and throw instead of returning Result"),
    ("audio.md", "silent", DART, r"\bsetAudioOutputDevice\(|\bmuteVideoWhenInBackground\b",
     "Audio output selection fails on WebKit; background camera on iOS changed"),

    # --- filters-screenshare-e2ee.md
    ("filters-screenshare-e2ee.md", "manual", DART, r"\bStreamVideoEffectsManager\b|video_effects_manager\.dart|\bBlurIntensity\.\w+\.(name|index)\b|\bapplyBlur\b|\bVideoModerationConfig\.blur\(|\bStreamVideoFilters\(\)",
     "StreamVideoEffectsManager is removed: call.setVideoFilter(...). StreamVideoFilters is static, and the moderation blur needs a filter"),
    ("filters-screenshare-e2ee.md", "manual", DART, r"\b(ScreenSelectorStateNotifier|TabbedScreenSelectWidget|ThumbnailGrid|ScreenShareThumbnailWidget)\b",
     "Desktop screen share picker classes replaced"),
    ("filters-screenshare-e2ee.md", "silent", DART, r"\bsetScreenShareEnabled\(",
     "With an iOS broadcast extension this returns when the picker is shown, not when sharing started"),
    ("filters-screenshare-e2ee.md", "manual", DART, r"\bEncryptionManager\.create\(",
     "Throws where encryption is unsupported: check EncryptionManager.isSupported first"),
    ("filters-screenshare-e2ee.md", "silent", DART, r"\bNoiseCancellationAudioProcessor\b",
     "Its methods return plain values and throw; the class is final"),

    # --- theming.md
    ("theming.md", "silent", DART, r"\b(colorTheme|StreamColorTheme|StreamTextTheme)\b|\bStreamVideoTheme(\.\w+)?\(" + ARGS + r"\btextTheme",
     "colorTheme and textTheme no longer style most components: move colors and fonts to StreamTheme"),
    ("theming.md", "silent", DART, r"\bStreamVideoTheme\b",
     "Register a StreamTheme next to StreamVideoTheme; the default look changed throughout"),
    ("theming.md", "manual", DART, r"\b(callParticipantTheme|localVideoTheme|incomingCallTheme|outgoingCallTheme|lobbyViewTheme|userAvatarTheme|livestreamTheme|callControlsTheme|callContentTheme|Stream(CallParticipant|LobbyView|CallControls|LocalVideo|IncomingOutgoingCall|UserAvatar|Livestream)Theme\w*)\b",
     "Component theme deprecated, reshaped or no longer read: see the table of component themes"),
    ("theming.md", "manual", DART, r"\bStreamIcons\.\w+|\bextends\s+StreamVideoFlutterLocalizations\b",
     "The package's icon font is removed (use context.streamIcons); a custom localization needs many new members"),

    # --- widgets.md
    ("widgets.md", "manual", DART, r"package:stream_video_flutter/src/",
     "Files under src/ moved: import the package's main library"),
    ("widgets.md", "silent", DART, r"\bStreamCallContainer\(",
     "Ends its call when disposed and closes its own route: check anything that rebuilds or replaces it"),
    ("widgets.md", "manual", DART, r"\b(callContent|incomingCall|outgoingCall)WidgetBuilder\s*:",
     "StreamCallContainer builders take (context, props): use props.call and pass the other props on"),
    ("widgets.md", "silent", DART, r"\bStreamCall(Content|Participants)\(",
     "Default layout is `auto`, not `grid`; participants stay on screen during a reconnect. In a small fixed-size panel, check padding, corners and self-view on a device"),
    ("widgets.md", "silent", DART, r"\bParticipantLayoutMode\.grid\b|\bStreamLocalVideoTheme\b|\blocalVideoTheme\b",
     "`grid` no longer floats the self-view, and the 1.x self-view theme is not read: choose the layout again, and check it on a device"),
    ("widgets.md", "manual", DART, r"\b[cC]allFastReconnecting\w+\b|\bis(Migrating|Reconnecting)\b|\bCallAppBar\(" + ARGS + r"\b(elevation|leadingWidth):",
     "Removed: see 'Call container and content'. isMigrating and isReconnecting only on CallNotConnectedProperties, CallStatus keeps them"),
    ("widgets.md", "silent", DART, r"\bCallAppBar\(",
     "The app bar is 72 high and takes the app background color"),
    ("widgets.md", "fix", DART,
     r"\b(ToggleMicrophoneOption|ToggleCameraOption|ToggleScreenShareOption|ToggleRecordingOption|ToggleClosedCaptionsOption|ToggleSpeakerphoneOption|FlipCameraOption|AddReactionOption|LeaveCallOption)\b",
     "Renamed to the Stream*Button name; color parameters are removed"),
    ("widgets.md", "manual", DART, r"\bToggleLayoutOption\b",
     "Renamed by dart fix, but StreamLayoutButton keeps no state: hold the layout yourself and pass layout:"),
    ("widgets.md", "manual", DART, r"\bCallControlOption\(",
     "Deprecated and off-design: use CallControlButton or CallFeatureButton"),
    ("widgets.md", "manual", DART, r"\b(sort|participantSort):\s|\b(Sort|Filter)<",
     "If this is a Stream widget: sort: takes a CallParticipantSort (wrap a comparator with an identity)"),
    ("widgets.md", "fix", DART, r"ParticipantLayoutMode\.(spotlight|pictureInPicture)\b|\b(enableLocalVideo|localVideoParticipantBuilder)\b",
     "Renamed; note pictureInPicture drew a grid in 1.x and is speakerOneToOne now"),
    ("widgets.md", "manual", DART, r"\bStreamCallParticipant\(|\bStreamUserAvatar\(|\bisMobile(Landscape|Portrait)\b|\bcompareScreenShareMode\b",
     "Deprecated or reshaped: StreamParticipantTile, StreamUserAvatar(user:) only, isMobileDevice with MediaQuery.orientationOf"),
    ("widgets.md", "manual", DART, r"\bStreamLobby(View|Video|ParticipantsView)\(",
     "StreamLobbyVideo and StreamLobbyParticipantsView are removed; StreamLobbyView has a new constructor, builds no Scaffold and does not create the call"),
    ("widgets.md", "manual", DART, r"\bStream(Incoming|Outgoing)CallContent\(",
     "Text style and avatar theme parameters removed; the outgoing screen now opens the camera while ringing"),
    ("widgets.md", "manual", DART, r"\blivestream(Ended|Backstage|Controls)Builder\b|\bLivestreamInfo\b|\bLivestreamContent\(" + ARGS + r"\bcallState:",
     "Livestream builders renamed to ...WidgetBuilder and get the call; callState is removed"),
    ("widgets.md", "fix", DART, r"\bLivestreamSpeakerphoneOption\b",
     "Renamed to StreamLivestreamMuteButton"),
    ("widgets.md", "silent", DART, r"\bLivestream(Player|Content|EndedContent|BackstageContent)\(",
     "LivestreamPlayer stays on its ended view, leaves on dispose, and its defaults changed: showMuteToggle, showRecordingsWhenEnded, videoFit, fullscreen fit. Its new app bar can overlap widgets drawn over it"),
    ("widgets.md", "silent", DART, r"\benablePictureInPicture\b|\bcallPictureInPictureWidgetBuilder\b|\bPictureInPictureConfiguration\(",
     "Picture-in-picture: Android auto-enter and root-overlay build, automatic web picture-in-picture"),

    # --- testing.md
    ("testing.md", "manual", DART, r"\bimplements\s+(Call|StreamVideo|PushNotificationManager|CoordinatorClient|ClientState|PlatformAudioController)\b",
     "A hand-written implementation needs the new members; sealed interfaces need an ignore"),
    ("testing.md", "manual", DART, r"\bextends\s+Mock\s+implements\s+(Call|StreamVideo)\b",
     "CallActions extension methods cannot be stubbed; SDK widgets pass a reason to leave()"),

    ("testing.md", "manual", DART, r"\bextends\s+(Mock|Fake)\s+implements\s+PushNotificationManager\b",
     "Overrides of changed members need the new signature, and a mock on a real client needs new stubs: see the table"),
    ("testing.md", "manual", DART, r"\bnative(Pause|Resume)AudioPlayout\b|\bdebugPlatformOverride\b",
     "Test hook removed or renamed: see 'Test hooks were renamed or removed'"),

    # --- webrtc-and-name-clashes.md
    ("webrtc-and-name-clashes.md", "manual", DART, r"package:(dart_webrtc|webrtc_interface)/|package:stream_webrtc_flutter/src/",
     "Use stream_dart_webrtc / stream_webrtc_interface, and the packages' main libraries"),
    ("webrtc-and-name-clashes.md", "manual", DART, r"package:stream_chat(_flutter(_core)?)?/",
     "Stream Chat next to Video: User, Result, Success, CurrentPlatform, StreamUserAvatar and others clash; hide or prefix"),
    ("webrtc-and-name-clashes.md", "manual", DART, r"\bCurrentPlatform\.name\b|\b(androidWebRTCVersion|iosWebRTCVersion)\b|\bNativePeerConnectionFactory\b|\beventStream\b",
     "Moved or renamed: see 'Name clashes' and 'Using the WebRTC plugin directly'"),
]

ORDER = [
    "dart-fix.md", "build.md", "client.md", "results-errors-streams.md", "calls.md",
    "ringing-push.md", "audio.md", "filters-screenshare-e2ee.md", "theming.md",
    "widgets.md", "testing.md", "webrtc-and-name-clashes.md",
]
KIND_ORDER = {"build": 0, "manual": 1, "silent": 2, "fix": 3}


def uses_stream(text: str) -> bool:
    return "stream_video" in text or "stream_webrtc" in text or "webrtc" in text


def wanted(name: str, suffixes: tuple[str, ...]) -> bool:
    return any(name == s or (s.startswith(".") and name.endswith(s)) for s in suffixes)


# Strings come first, so a `//` inside one is not taken for a comment.
STRING_OR_COMMENT = re.compile(
    r"(?P<string>\'\'\'.*?\'\'\'|\"\"\".*?\"\"\"|'(?:\\.|[^'\\\n])*'|\"(?:\\.|[^\"\\\n])*\")"
    r"|//[^\n]*|/\*.*?\*/",
    re.S,
)
# Line breaks the formatter puts around a member access or after a bracket.
FORMATTING = re.compile(r"\s+(?=[?!]?\.\.?[\w$])|(?<=\()\s+|\s+")
DIRECTIVE = re.compile(r"""^\s*(import|export|part\s+of|part)\s+['"]([^'"]+)['"]""", re.M)


def searchable(name: str, text: str) -> tuple[str, list[int]]:
    """Returns the text to search, and the line number of each character in it.

    Comments are dropped. In Dart, code that the formatter split over several
    lines is joined, so a pattern matches it as if it was written on one.
    """
    if name.endswith(DART + NATIVE):
        text = STRING_OR_COMMENT.sub(
            lambda m: m[0] if m["string"] else re.sub(r"[^\n]", " ", m[0]), text)
    else:
        text = re.sub(r"^[ \t]*(#|//|\*|/\*).*$", "", text, flags=re.M)
    line_of, line = [], 1
    for ch in text:
        line_of.append(line)
        line += ch == "\n"
    if not name.endswith(DART):
        return text, line_of
    out: list[str] = []
    lines: list[int] = []
    end = 0
    for m in FORMATTING.finditer(text):
        out.append(text[end:m.start()])
        lines += line_of[end:m.start()]
        after = text[m.end():m.end() + 3]
        if not (re.match(r"[?!]?\.", after) or text[m.start() - 1:m.start()] == "("):
            out.append(" ")
            lines.append(line_of[m.start()])
        end = m.end()
    out.append(text[end:])
    lines += line_of[end:]
    return "".join(out), lines


def files_using_stream(dart: dict[str, str], libs: dict[str, str]) -> set[str]:
    """Returns the Dart files that can use the SDK's API.

    `dart` maps paths to contents, `libs` maps the project's package names to
    their lib directories.
    """
    def resolve(path: str, uri: str) -> str:
        package = re.match(r"package:(\w+)/(.*)", uri)
        if package:
            return os.path.normpath(os.path.join(libs.get(package[1], ""), package[2]))
        return os.path.normpath(os.path.join(os.path.dirname(path), uri))

    links = {
        path: [(kind.split()[-1], uri, resolve(path, uri)) for kind, uri in DIRECTIVE.findall(text)]
        for path, text in dart.items()
    }
    barrels: set[str] = set()
    using = {path for path, text in dart.items() if uses_stream(text)}
    changed = True
    while changed:
        before = len(barrels) + len(using)
        for path, directives in links.items():
            for kind, uri, target in directives:
                if kind == "export" and (target in barrels or re.match(r"package:stream_(video|webrtc)", uri)):
                    barrels.add(path)
                if kind in ("import", "export") and target in barrels:
                    using.add(path)
                if kind == "part" and path in using and target in dart:
                    using.add(target)
                if kind == "of" and target in using:
                    using.add(path)
        changed = len(barrels) + len(using) > before
    return using


def read_files(root: str) -> tuple[dict[str, str], dict[str, str], set[str]]:
    """Returns the files to search, the Dart ones, and those that can use the SDK."""
    suffixes = tuple({s for rule in RULES for s in rule[2]})
    texts: dict[str, str] = {}
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for name in filenames:
            if not wanted(name, suffixes):
                continue
            path = os.path.join(dirpath, name)
            try:
                if os.path.islink(path) or not os.path.isfile(path) or os.path.getsize(path) > MAX_BYTES:
                    continue
                with open(path, encoding="utf-8", errors="ignore") as fh:
                    texts[path] = fh.read()
            except OSError:
                continue

    libs = {}
    for path, text in texts.items():
        package = re.search(r"^name:\s*[\"']?(\w+)", text, re.M) if path.endswith("pubspec.yaml") else None
        if package:
            libs[package[1]] = os.path.join(os.path.dirname(path), "lib")
    dart = {path: text for path, text in texts.items() if path.endswith(DART)}
    return texts, dart, files_using_stream(dart, libs)


def scan(root: str, every_file: bool = False) -> tuple[list[dict], int]:
    """Returns the findings, and how many Dart files were not searched."""
    compiled = [(ref, kind, suf, re.compile(rx, re.M), msg) for ref, kind, suf, rx, msg in RULES]
    texts, dart, using = read_files(root)
    if every_file:
        using = set(dart)

    findings: dict[tuple[str, str, str], list[str]] = {}
    not_searched = 0
    for path, text in sorted(texts.items()):
        name = os.path.basename(path)
        if name.endswith(GENERATED):
            continue
        rules = [r for r in compiled if wanted(name, r[2])]
        if path in dart and path not in using:
            not_searched += 1
            rules = [r for r in rules if r[3].pattern == MATERIAL_UI]
        text, line_of = searchable(name, text)
        rel = os.path.relpath(path, root)
        for ref, kind, _suf, rx, msg in rules:
            for line in sorted({line_of[start_of(m)] for m in rx.finditer(text)}):
                findings.setdefault((ref, kind, msg), []).append(f"{rel}:{line}")
    return [
        {"reference": ref, "kind": kind, "what": msg, "locations": locs}
        for (ref, kind, msg), locs in findings.items()
    ], not_searched


def start_of(match: re.Match) -> int:
    """The first character of a match that is not white space."""
    return match.start() + len(match[0]) - len(match[0].lstrip())


def main() -> int:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    root = os.path.abspath(args[0] if args else ".")
    unknown = {a for a in sys.argv[1:] if a.startswith("--")} - {"--json", "--all", "--every-file", "--files"}
    if unknown or len(args) > 1:
        print("Usage: scan.py [project_dir] [--json] [--all] [--every-file] [--files]", file=sys.stderr)
        return 2
    as_json = "--json" in sys.argv
    show_all = "--all" in sys.argv
    if not os.path.isdir(root):
        print(f"Not a directory: {root}", file=sys.stderr)
        return 2
    if not os.path.isfile(os.path.join(root, "pubspec.yaml")):
        print(f"No pubspec.yaml in {root}: pass the app's root directory", file=sys.stderr)
        return 2
    if "--files" in sys.argv:
        for path in sorted(read_files(root)[2]):
            if not path.endswith(GENERATED):
                print(os.path.relpath(path, root))
        return 0
    results, not_searched = scan(root, every_file="--every-file" in sys.argv)
    results.sort(key=lambda f: (ORDER.index(f["reference"]), KIND_ORDER[f["kind"]], f["what"]))
    if as_json:
        if not_searched:
            print(f"{not_searched} Dart files not searched, see --every-file", file=sys.stderr)
        print(json.dumps(results, indent=2))
        return 0

    counts = {k: sum(1 for f in results if f["kind"] == k) for k in KIND_ORDER}
    print(f"# stream_video_flutter 2.0 migration scan: {root}\n")
    if not_searched:
        print(f"{not_searched} Dart file(s) do not reach the SDK through their imports and were not searched "
              "(--every-file searches them).\n")
    if not results:
        print("No 1.x patterns found. Check that this is the app's root and that it uses stream_video_flutter.")
        return 0
    print(
        f"{len(results)} kinds of finding: {counts['build']} build, {counts['manual']} manual, "
        f"{counts['silent']} silent (compiles, behaves differently), {counts['fix']} handled by dart fix.\n"
    )
    limit = None if show_all else 6
    for ref in ORDER:
        group = [f for f in results if f["reference"] == ref]
        if not group:
            continue
        print(f"## references/{ref}\n")
        for f in group:
            locs = f["locations"]
            shown = locs if limit is None else locs[:limit]
            more = "" if len(shown) == len(locs) else f" (+{len(locs) - len(shown)} more, --all shows them)"
            print(f"- [{f['kind']}] {f['what']}")
            print(f"  {', '.join(shown)}{more}")
        print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
