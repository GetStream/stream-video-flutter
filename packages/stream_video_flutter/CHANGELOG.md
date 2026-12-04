## Upcoming (major)

### ✅ Added

- Added HLS playback to the livestream UI: `LivestreamPlayer(enableHlsPlayback: true, hlsVideoBuilder: ...)` joins with HLS allowed and shows the HLS video in the player's video fit, with tap to pause, a loading spinner, a failure message and a tap-to-play prompt on web; `LivestreamContent.hlsVideoBuilder` and `LivestreamHlsContent` do the same for custom layouts.
- On HLS, the livestream UI's picture-in-picture window shows the HLS video in the stream's shape.
- `resolveVideoFit` is public, so other renderers can resolve `VideoFit.adaptive` the same way.
- A `LivestreamPlayer` without `allowDiagnostics` no longer waits for a possible double tap before handling a tap.
- Added `StreamDisplayFold`, `StreamFoldBuilder` and `SplitAtFold`, which find and measure the fold of a half-open foldable in both the book and the tabletop posture.
- Added `StreamFoldLayoutStyle`, as `foldStyle` on `StreamCallParticipantsGridThemeData` and `StreamCallParticipantsSpotlightThemeData`, to tune how the participant layouts keep off a fold.
- Added `StreamCallParticipantsGridThemeData.maxExtraTilesOnSmallerSide` and `foldSplitResolver`, and `solveParticipantFoldSplit`, the default rule for sharing a page between the sides of a fold.
- Added `StreamParticipantGridDetails.fold`, the fold a side of the grid is arranged beside.
- Added `StreamWaitingForParticipants` and `StreamCallParticipants.foldPlaceholderBuilder`, shown beside the local participant on a half-open foldable while they are alone in the call.
- Added `participantsWaitingForOthers` to the localizations, in English and Dutch.
- Added `StreamCallReactionPicker`, the row of reactions and the raise-hand button `StreamAddReactionButton` opens, for use in other menus.
- Added `callControlsRaiseHand` to the localizations, in English and Dutch.
- Added `CallControlButton.isSelected`; `StreamAddReactionButton` sets it while its picker is open.
- Added `StreamAddReactionButton.menuDirection`, for which way the picker opens.
- Added `livestreamEndedTitle` and `livestreamEndedSubtitle` to the localizations, in English and Dutch.
- Added `livestreamEnterFullscreen` and `livestreamExitFullscreen` to the localizations, in English and Dutch.
- Added `includeAnonymousParticipants`, `showLiveIndicator` and `showSpeakerphoneToggle` to `LivestreamPlayer`.
- Added `StreamLivestreamTile`, the livestream's video with its live, viewer count and fullscreen toolbar and an optional speakerphone toggle, used by both host and viewers, with `StreamLivestreamTileThemeData` on `StreamVideoTheme` and a `livestreamTile` builder in `streamVideoComponentBuilders`.
- Added `type` and `size` to `LivestreamSpeakerphoneOption`.
- Added `StreamLiveIndicator` and `StreamSpectatorsIndicator`, the livestream's LIVE pill and viewer count, with `StreamLiveIndicatorThemeData` and `StreamSpectatorsIndicatorThemeData` on `StreamVideoTheme`.
- Added `StreamCallParticipantsBadge` and `StreamCallLatencyBadge`, with `StreamCallParticipantsBadgeThemeData` and `StreamCallLatencyBadgeThemeData` on `StreamVideoTheme`.
- Added `StreamCallBadgeThemeData` on `StreamVideoTheme`, and `StreamCallBadgeTheme`, to restyle the duration, participants and latency badges in one place.
- Added `callParticipantsSpoken`, `callLatencySpoken`, `callLatencyUnknownSpoken` and `callLatencyUnit` to the localizations, in English and Dutch.
- Registers the WebRTC plugin's `WebRtcEngine` for `stream_video` on Android, iOS, macOS, Windows and Linux.
- Exports the native WebRTC version constants, which moved here from `stream_video`.
- Exports `NativeWebRtcEngine`, for a test to register as `WebRtcEngine.instance`.
- Added `StreamLobbyController.setVideoFilter`, which filters the preview and the camera the call publishes.
- Added `StreamMediaDevicesController.supportsAudioOutputSelection`; `audioOutputs` is empty where it is false.
- Added `anchorPoint` to `showStreamModalDialog`, which picks the half of a folded window the dialog goes to.
- Added `StreamCallConnectionBanner`, which says what the call's connection is doing while it reconnects.
- Added `callConnectionConnecting`, `callConnectionReconnecting`, `callConnectionReconnectingAttempt`, `callConnectionJoining`, `callConnectionJoiningAttempt`, `callConnectionOffline`, `callConnectionMigrating` and `callConnectionReconnectFailed` to the localizations, in English and Dutch.
- Added `StreamAdaptiveMenuAnchorThemeData` on `StreamVideoTheme`, and `StreamAdaptiveMenuAnchorTheme` to restyle the menu's sheet and anchored rows over a subtree.
- Added `DesktopScreenSharePickerType` and `StreamScreenShareButton.desktopScreenPickerType` to share with the macOS system picker instead of the built-in selector.
- Added `isDesktopSystemContentPickerSupported`, true on macOS 14 or newer.
- Added `solveParticipantGrid`, the rule the participants grid arranges a page by, and `StreamCallParticipantsGridThemeData.columnResolver` to override it.
- Added `StreamCallParticipantsGridThemeData.maxTileAspectRatio`, `compactPageSize` and `pageSize`.
- Added `StreamCallParticipantsSpotlightThemeData` on `StreamVideoTheme`, and `StreamCallParticipantsSpotlightTheme` to restyle the speaker layouts over a subtree.
- Added `StreamMenuOption.trailing`, the value a menu row reports at its far end.
- Added `StreamMenuSection.content`, which draws arbitrary content in place of a section's rows.
- Added `StreamAdaptiveMenuAnchorThemeData.useSheet`, which picks a menu's presentation for a subtree; `StreamModalWindow` sets it to false for its tabs.
- Added `StreamMenuSection.collapsible`, whose heading folds the section away, and `initiallyCollapsed` for how it starts.
- Added `StreamMenuOption.closesMenu`, so a row reporting state the menu shows can leave it up.
- `StreamContextMenuHeading` takes a `trailing` and an `onTap`.
- Added `toggleScreenShare`, the action `StreamScreenShareButton` performs, so another control can offer the same one.
- Added `StreamParticipantTileChrome`, the levels of chrome a participant tile draws, and `StreamParticipantTileChromePolicy` to choose between them — `bySize` (the default), `always`, `none` or `custom`.
- Added `StreamParticipantTileThemeData.chromePolicy` and `styleResolver`, which restyle a tile against the size it came out at.
- `StreamParticipantTileProps` carries the `size` the tile was measured at and the `chrome` resolved for it, so a component registered on the factory lays out against the same numbers the default tile uses.
- Added `StreamParticipantLabelStyle.minNameWidth`, the narrowest the name may be drawn at before the pill drops out.
- Added `StreamPictureInPictureThemeData` on `StreamVideoTheme`, whose `StreamPictureInPictureStyle.tileStyle` restyles the participant tile the Android picture-in-picture window draws.
- Added `StreamParticipantLabelStyle.showVideoOffIcon`, to leave the camera-off icon out of the name pill.
- Added `StreamModalDialog` and `showStreamModalDialog`, a centered modal surface with a title, header actions and a footer, over a blurred `StreamBlurScrim`.
- Added `StreamTabBar`, a row of equal-width tabs whose selected index the caller owns. It, `StreamModalDialog` and `StreamBlurScrim` are design-system candidates, living in `src/widgets/design_system_candidates` until they graduate to core.
- Added `StreamModalWindow`, a modal window with a sidebar of `StreamModalWindowTab`s that shows one tab at a time. It is a design-system candidate.
- Added `StreamModalWindowThemeData` on `StreamVideoTheme`, and `StreamModalWindowTheme` to restyle the window over a subtree.
- Added `StreamRecordingsSettingsTab`, a ready-made `StreamModalWindowTab` with the call's recordings, `StreamRecordingsSettings`, its content, which loads them and follows new ones, and `StreamCallRecordingList`, a table of recordings with a download button each, and an error with a retry button when listing them failed.
- Added `StreamEmptyState`, an icon over a title, description and optional action for a place with nothing in it. It is a design-system candidate.
- Added `StreamCaptionsSettingsTab`, a ready-made `StreamModalWindowTab` with a switch for closed captions and the language spoken in the call, and `StreamCaptionsSettings`, its content.
- Added `TranscriptionSettingsLanguage.label`, the language's name in the app's language.
- Added `StreamDeviceSettingsTab`, a ready-made `StreamModalWindowTab` with the call's device settings, and `StreamDeviceSettings`, its content: a local preview, the camera, microphone and speaker, noise cancellation and the incoming video quality.
- Added `StreamEffectsSettingsTab`, a ready-made `StreamModalWindowTab` with the video effects on offer, and `StreamEffectsSettings`, its content: a local preview over a row of `StreamVideoFilter`s and a grid of `StreamVideoBackground`s. Nothing is offered unless the app passes it.
- Added `StreamVideoEffect`, sealed over `StreamVideoFilter` and `StreamVideoBackground`, the effects `StreamEffectsSettings` offers.
- Added `StreamIncomingVideoQualityButton`, which shows the incoming video quality and opens a menu to pick another.
- Added `IncomingVideoQuality.label` and `shortLabel`, the quality's name in the app's language.
- Added `microphoneSections` and `speakerSections` to `LobbyDeviceMenus`, the two halves of `audioSections`.
- Added device, effects, captions and recordings settings, incoming video quality and transcription language strings to the localizations, in English and Dutch.
- Added `StreamDesktopScreenShareDialog`, the desktop screen share picker as a widget, so it can be presented some way other than through `showDefaultScreenSelectionDialog`.
- Added `StreamDesktopScreenShareSelector`, the redesigned grid of screens and windows behind the desktop screen share picker, and `StreamDesktopScreenShareThumbnail`, one tile of it.
- Added `DesktopScreenShareSourceController`, which holds the screens and windows on offer and the one that is picked.
- Added `StreamDesktopScreenShareSelectorThemeData` on `StreamVideoTheme`, and `StreamDesktopScreenShareSelectorTheme` to restyle the selector over a subtree.
- Added `desktopScreenShareRefresh`, `desktopScreenShareNoSources`, `desktopScreenShareLoadFailed` and `desktopScreenShareRetry` to the localizations, in English and Dutch.
- Added `ViewportVisibilityReporter`, which measures how much of its child is on screen and reports it to `Call.viewportVisibility`.
- Redesigned the incoming and outgoing ringing screens. Both are an avatar over a name and a status line, with the call controls below. The incoming screen sits on the app surface; the outgoing one is drawn on top of the caller's own camera, blurred behind a scrim, and falls back to the flat scrim when the camera is off.
- Added `CallRingingButton`, the 64px round button answering, declining and cancelling are drawn with. It is `CallControlButton` at the size the ringing designs give it, optionally with a label under it.
- Added `CallControlNotificationBadge`, a `CallControlBadge` that draws a count as a `StreamBadgeNotification`, optionally in a `StreamBadgeNotificationType`.
- `CallControlButton` takes a `themeStyle`, handed to the button as `props.themeStyle`. It resolves after the ambient `StreamButtonTheme`, so it reaches that one button — where a nested `StreamButtonTheme` would be dropped for the `positive` tone, which brings one of its own.
- Added `StreamRingingCameraController`, which opens the camera the outgoing screen previews and hands it to the call as `TrackOption.provided`, so the call carries on with the camera the caller was already previewing rather than opening a second one. `StreamOutgoingCallContent` makes one unless it is given one.
- Added `StreamIncomingCallThemeData` and `StreamOutgoingCallThemeData` on `StreamVideoTheme`, with `StreamIncomingCallTheme` and `StreamOutgoingCallTheme` to restyle either over a subtree. Both carry a `StreamRingingCallStyle`, which `StreamIncomingCallContent.style` and `StreamOutgoingCallContent.style` override per call site.
- Added `RingingCallBackground`, the outgoing screen's default background, so a `callBackgroundWidgetBuilder` has something to build on.
- Added ringing strings to the localizations, in English and Dutch: `ringingIncomingCall`, `ringingCalling`, `ringingAccept`, `ringingDecline`, `ringingNobody`, `ringingTwoCallers` and `ringingManyCallers`. The ringing screens' text was hardcoded English.
- `StreamLayoutButton` draws the participant layout in effect and offers the rest through a `StreamAdaptiveMenuAnchor`.
- `StreamLayoutButton.defaultLayouts` is `auto` and `speakerBottom`, so the button toggles unless it is given more.
- Added layout strings to the localizations, in English and Dutch: `layoutMenuTitle`, `layoutSelectTooltip`, `layoutDefault`, `layoutGrid`, `layoutSpeakerTop`, `layoutSpeakerBottom`, `layoutSpeakerLeft`, `layoutSpeakerRight` and `layoutSpeakerOneToOne`.
- `ParticipantLayoutMode` offers `auto`, `grid`, `speakerTop`, `speakerBottom`, `speakerLeft`, `speakerRight` and `speakerOneToOne`.
- `ParticipantLayoutMode` carries its own presentation: `selectable`, `canonical`, `barAlignment`, `isSpeakerLayout`, `icon` and `label`.
- `StreamLayoutButton` takes `layouts`, to choose what it offers, and `menuDirection`, for which way the menu opens.
- `CallParticipantsSpotlightView` and `ParticipantsBarAlignment` are exported.
- `StreamAdaptiveMenuAnchor` fills the row of the selected option in the anchored menu.
- Added `StreamContextMenuAnchor.defaultActionStyle`, the design's menu row metrics.
- `CallFeatureButton` takes a `tone`, so a selected feature can paint destructive red instead of accent blue. `StreamRecordingButton` uses it.
- `StreamMicrophoneButton` and `StreamCameraButton` take an `onError`, called with a typed `VideoError` and the action that failed when the call refuses the change. The split buttons take the same.
- `StreamMicrophoneButton` and `StreamMicrophoneSplitButton` take `stopTrackOnMute`, passed on to `Call.setMicrophoneEnabled`.
- `StreamMicrophoneButton` and `StreamCameraButton` take an optional `devices`, and badge a device the platform does not report.
- Added `CallControlBar`, which lays a call's controls out per screen size from a `CallControlBarLayout` of `leading`, `center` and `trailing` slots, falling back to the next smaller layout that was given.
- Added `CallControlBarThemeData` on `StreamVideoTheme`, and `CallControlBarTheme` to restyle the bar over a subtree.
- Added `StreamDeviceAvailability.enumerationFailed`, which tells an enumeration the platform refused from one that found no device.
- Added `CallParticipantState.trackEnabled`, null for a track nothing has reported, and `TrackOption.wantsOn` for the intent a call was joined with.
- Added `StreamCallButtonBadge`, the badge on the call control buttons, with `StreamCallButtonBadgeTheme`, `StreamCallButtonBadgeThemeData` and `StreamCallButtonBadgeStyle` served from `StreamVideoTheme.callButtonBadgeTheme`.
- `CallControlButton` no longer overrides `StreamButtonTheme` for every tone. Only `positive` repaints the primary background — there is no success button style in the design system — and wrapping the other two overrode an app's own primary style for buttons that never use it.
- `StreamMenuHandle` is an `abstract interface class`, so it cannot be accidentally extended.
- Added `hasNoOptions` on an `Iterable<StreamMenuSection>`, and `StreamAdaptiveMenuAnchor` now drops a heading with no rows under it. Every caller had to know both — "is there anything to open" was recomputed at each of two call sites, and an empty section drew a label over nothing.
- `StreamLobbyScope.of` throws a `FlutterError` instead of asserting and then force-unwrapping. In a release build the assert is compiled out, so the old code failed as a bare null-check with none of the explanation.
- Added `liveDuration` to `StreamCallDurationBadge`, to show how long the call has been live.

- Supplying `StreamLobbyView` a controller is a separate constructor now. `StreamLobbyView(call: a, controller: StreamLobbyController(call: b))` used to compile, with the preview and the connect options coming from `b` while the host joined `a` — `call` was required and then ignored. `StreamLobbyView({required call})` owns and disposes a controller of its own; `StreamLobbyView.withController({required controller})` takes one the caller keeps, and reads the call from it, so there is no second call to disagree. `StreamLobbyView.call` is still there and still non-null, resolved from whichever was given. It also handles being rebuilt: a changed call, or a controller arriving where the view had been making its own, disposes the one it owns instead of leaving it running against the old call.

- `StreamLobbyViewStyle`'s preview geometry is named for the layout rather than the breakpoint: `compactPreviewAspectRatio` and `expandedPreviewSize`, previously `smallPreviewAspectRatio` and `largePreviewSize`. `largePreviewSize` applied to `StreamScreenSize.medium` as well as `large`, so the word "large" meant two different things across two public types. `expandedPreviewSize` is also documented as the cap it is — a window past the breakpoint but narrower than 640 gets a smaller preview — rather than a fixed size, and `maxOverlaidControls` now says that it interpolates as a step.

- `StreamLobbyController.hasOpenedMicrophone` and `hasOpenedCamera` are what `hasMicrophonePermission` and `hasCameraPermission` are called now. They never asked the platform what it would grant: they say the device has been opened once, which is what makes the platform name it. An integrator wiring a permission prompt off the old name would have got it wrong.

- `CallControlButton` takes a `tone`, not a `state`, and the enum behind it is `CallControlTone`. The old name read as "is this on", which is exactly what a control's tone is *not* about — that is `CallFeatureButton.selected`.

- Split the call control button in two, matching the design system. `CallControlButton` carries the three tones a control can have — `CallControlTone.positive`, `.neutral`, `.negative` — and covers the microphone and camera toggles, answering, declining and leaving. `CallFeatureButton` carries a `selected` flag and covers a feature that is off by default and prominent when on: screen sharing, closed captions, recording, and the members and chat panels. The split exists because the two paint differently: a turned-off control is destructive red, while a selected feature is accent blue.

  ```dart
  CallControlButton(
    icon: Icon(context.streamIcons.voiceFill),
    tone: isMuted ? .negative : .neutral,
    onPressed: () => call.setMicrophoneEnabled(enabled: isMuted),
  )

  CallFeatureButton(
    icon: Icon(context.streamIcons.presentDesktopFill),
    selected: isScreenSharing,
    onPressed: toggleScreenShare,
  )
  ```
- Both buttons take a `badge`, a `CallControlBadge`. A `CallControlErrorBadge` draws a `StreamErrorBadge` on the top-end corner. It is independent of the tone and of whether the button can be pressed, so a control can be red, badged and still tappable — a microphone whose permission was refused, say. A button that simply cannot be used takes a null `onPressed`.
- The lobby theme follows the `@themeGen` pattern the other component themes use: `StreamLobbyViewThemeData` carries one nullable `StreamLobbyViewStyle`, every property of which means "no override", and `StreamLobbyViewTheme` is an `InheritedTheme` that merges with the ambient theme instead of replacing it. The style is deliberately small — the preview's appearance belongs to `StreamParticipantTileTheme`, the gaps between rows to `StreamSpacing` and the headings to `StreamTextTheme`, so an app restyles them by restyling those. What is left is the lobby's own geometry: `previewTileStyle`, `compactPreviewAspectRatio`, `expandedPreviewSize`, `maxOverlaidControls` and `joinButtonWidth`.

- The lobby's preview is a `StreamParticipantTile` — the same component the call draws — so its surface, corner radius, name pill and placeholder avatar cannot drift from the tiles it leads to, and an app that themes its participant tiles themes the lobby too. The tile is handed its renderer directly, because the lobby's camera track is warmed up locally and never registered with the call, so the tile's usual lookup by session id would find nothing. The overflow menu, sound indicator, connection quality and reactions are switched off — nobody has joined, so there is nothing to pin or mute, no connection to rate, no reactions to receive, and no local audio level for an indicator to animate. The overflow button is suppressed through the tile's style rather than its props, so it stays suppressed even under an app-wide `participantTile` builder that adds actions to every tile. The speaking outline is left on but never triggers yet: the in-call speaking state comes from the SFU, and a local microphone level pre-join is still to come. `StreamLobbyController.localParticipant` exposes the `CallParticipantState` this is built from.
- `StreamLobbyView` is rebuilt around `StreamLobbyActions` and the lobby controller. It lays itself out per the window's `StreamScreenSize` — at `StreamScreenSize.small` the controls sit below the preview, above it a short row is overlaid on the preview itself. A row of more than `StreamLobbyViewStyle.maxOverlaidControls` (3 by default) always sits below it instead: the overlaid row is centred on a preview whose bottom-start corner is already taken by the participant label, so a longer row runs into it, and the preview goes from a 370×264 aspect to 640×360 at most — while *which* actions are shown does not follow the screen: `actions` defaults to `StreamLobbyActions.simple()` at every width, and choosing a richer preset for a roomier window is the host's call. A landscape window shorter than `StreamLobbyView.sideBySideMaxHeight` (900) puts the preview beside the rest. On a small window the preview takes at most 40% of the window height. The lobby keeps clear of the safe-area insets.
- `StreamLobbyView` takes a `footer`, drawn between the controls and the join button, and a `joinEnabled` flag that says whether the join button can be pressed. Together they let a lobby ask for something the SDK knows nothing about — a shared encryption key, a display name — and refuse to join until it is there. The footer is laid out at the join button's width.

- Added `StreamLobbyHeader`, the heading above the lobby's preview: the design's icon, a title and a line below it. It is registered as `lobbyHeader` on `streamVideoComponentBuilders`, so an app can replace the whole heading — a logo, a call name, a countdown — without touching the rest of the lobby. `StreamLobbyView`'s `title` and `subtitle` are passed through to it. The title falls back to a localized default; the subtitle has none, because the design puts a single line under the icon — pass one to get a second.

- `StreamLobbyActions` carries the `Stream` prefix every other public type in this package has, and its two lanes are unmodifiable where it builds them — `StreamLobbyActions.simple().controls.add(...)` used to quietly mutate something annotated `@immutable`. `StreamLobbyActions.custom` still passes the lists it is given straight through, and is still `const`.

- Added `StreamLobbyFooter`, the slot between the lobby's controls and its join button. It draws `StreamLobbyView.footer`, and is registered as `lobbyFooter` on `streamVideoComponentBuilders`, so an app can put something in every lobby's footer — a consent notice, an encryption key field — without touching the call sites. Nothing is drawn when neither is supplied.

- Added `StreamLobbyActions`, which says which controls a `StreamLobbyView` shows, in two lanes: **controls** are the icon buttons that turn the microphone and camera on and off, **settings** are the fields that pick which device to use. A lane whose list is empty is not drawn at all. Three presets — `.simple()` (toggles only), `.regular()` (toggles with a caret that picks the device) and `.full()` (toggles above a row of device fields) — each take `extraControls` and `extraSettings`, so a host adds one button or one field without respelling the list. `.custom()` shows exactly what it is given.

- The lobby marks a device it cannot use. When the camera or microphone is refused permission, or the platform reports none at all, its control is drawn disabled with an error badge rather than in the negative state a deliberate mute gets, so a permission problem is not mistaken for a choice the user made. Both the plain toggles and the split buttons do it, and joining stays possible with the unavailable device disabled. `StreamLobbyController` exposes `microphoneUnavailable` and `cameraUnavailable`.

- The device split buttons and the participants control are call controls rather than lobby widgets, and their default constructor takes the call — like `StreamScreenShareButton` and every other control in this package.

  `StreamMicrophoneSplitButton(call: call)` and `StreamCameraSplitButton(call: call)` read the call's own microphone or camera state, toggle it, build and dispose a `StreamMediaDevicesController` for it, and disable themselves when the platform names no such device. `StreamParticipantsButton(call: call)` badges and lists the call's participants, falling back to a user's id where the call has no name for them. All three still take the optional extras that matter at a call site: `menuDirection` — a control bar along the bottom of a call opens its menus upwards, and the caret should say so — `onError`, and `onTap`.

  ```dart
  StreamMicrophoneSplitButton(call: call, menuDirection: StreamMenuDirection.up)
  StreamParticipantsButton(call: call, onTap: openParticipantsPanel)
  ```

  Pass `devices` to a split button to share one controller with every other picker on the screen — a settings menu's selects as well as this caret — so they never disagree about which device is in use.

  Where the state and the action are the caller's, `StreamMicrophoneSplitButton.withDevices` and `StreamCameraSplitButton.withDevices` take a controller, an `enabled` flag and an `onPressed`, and `StreamParticipantsButton.forParticipants` takes a `List<UserInfo>`. That is what a lobby needs, where nobody has joined and there is no call state to read; the `StreamLobby*` wrappers use them, so a preset can still list them without wiring anything up.

- Added the lobby's action widgets: `StreamLobbyMicrophoneToggle` and `StreamLobbyCameraToggle`, `StreamLobbyMicrophoneSplitButton` and `StreamLobbyCameraSplitButton` (a toggle with a caret that picks the device), `StreamLobbyMicrophoneSelect` and `StreamLobbyCameraSelect` for a settings row, and `StreamLobbyParticipantsButton`, which badges the number of people already in the call and opens the list — an anchored menu on desktop and a bottom sheet on Android and iOS, like the device pickers. Each reads its state from `StreamLobbyScope`, so none of them has to be wired up at the call site. The split button and the select input open the same sections over the same controller, so a lobby showing both never disagrees with itself, and on Android and iOS both open a bottom sheet without either knowing it.
- Added lobby strings to the localizations, in English and Dutch: the device menu's section headings, its system-default option, the tooltips on the toggles and pickers, and the permission messages shown before a device can be named.

- Added `StreamMediaDevicesController`, which loads the available microphones, speakers and cameras and remembers which one is picked. It is what lets a split button on a toggle's caret and a select input in a settings row read and write one selection instead of each keeping their own. The controller owns *which* device is picked; its owner supplies *what picking it does*, through `onAudioInputSelected`, `onAudioOutputSelected` and `onVideoInputSelected` — the lobby hands in a camera restart, an in-call switcher would hand in the call's own setter, and neither widget has to know which it is driving. It also reports `hasEnumerated`, so a control that disables itself for want of a device can tell "the platform found none" from "the platform has not answered yet" and not flash an error badge on startup.
- Added `StreamLobbyController` and `StreamLobbyScope`, holding everything the lobby knows before a call is joined: the warmed-up microphone and camera tracks, the devices they run on, the last failure per track, and who is already in the call. Lobby actions are handed to the view as a plain list of widgets, so they read this from the tree rather than taking callbacks through their constructors. Its `connectOptions` hands the tracks over as `TrackOption.provided` and carries the picked devices, so joining continues on the microphone and camera the user was previewing instead of opening a second pair. Who owns those tracks is `handOverTracks()`, `reclaimTracks()` and `tracksHandedOver`: while the lobby owns them, disposing it stops them; once handed over they keep running for the call.

- Added golden coverage for the lobby: each of the three `StreamLobbyActions` presets swept across all three breakpoints, in both brightnesses. The sweep is what proves the two axes are independent — the preset decides which widgets exist, the width decides where the control row sits and how big the preview is.

- Added `StreamAdaptiveMenuAnchor`, which presents a list of `StreamMenuSection`s as an anchored context menu on desktop and web and as a bottom sheet on Android and iOS. A popup pinned to a 32px caret is awkward to hit with a thumb and out of place next to the rest of a phone's chrome, so the presentation follows the platform rather than the call site — nothing that uses it has to branch. Its builder receives a `StreamMenuHandle` with `isOpen`, `open()`, `close()` and `toggle()`, so the same builder drives both presentations. `menuItemStyle` widens the anchored menu's rows, which are otherwise sized for the design's 16px icon beside a caption. A row is a choice when `StreamMenuOption.selected` is set and pickable when `onSelected` is, so a list that only shows something — the people already in a call — carries neither, takes its own `leading`, and a section with no `heading` draws none. Pass `menuElevation` to change how high the anchored menu floats — 0 for one separated from the page by its border alone — `useSheet` to force a presentation, and `matchAnchorWidth` to make the anchored menu exactly as wide as its anchor — which the lobby's device fields do, since a narrow popup under a wide field reads as belonging to something else.

- `StreamIcons` from the design system is now exported. It used to be hidden from the barrel because this package shipped a three-icon class of the same name; that class is gone, so `context.streamIcons` finally has a nameable type.

- Redesigned the participant tile onto the design system, and split its theme into one per component. The tile is now a 20px-radius surface with two toolbars: the overflow button and any live reaction at the top, the participant's name and connection quality at the bottom. `StreamParticipantTileTheme`, `StreamParticipantLabelTheme`, `StreamConnectionQualityIndicatorTheme` and `StreamCallParticipantsGridTheme` replace `StreamCallParticipantThemeData`; each has all-nullable properties, merges with the ambient theme instead of replacing it, and leaves defaults to the widget, which derives them from `StreamTheme`.
- Added an overflow menu to the participant tile. Supply `actions`, or `actionsBuilder` for a menu that depends on the participant, and the SDK renders them; supply nothing and the button is not drawn at all. Passing both is an error, and a fixed list reaches `StreamParticipantTileProps` as a builder, so a replacement component has one field to substitute. `StreamParticipantTileAction` is an icon, a label and a callback, so what an action does — pinning, muting, blocking, removing — stays with the integrator:

  ```dart
  StreamParticipantTile(
    call: call,
    participant: participant,
    actionsBuilder: (context, participant) => [
      StreamParticipantTileAction(
        icon: context.streamIcons.pin,
        label: participant.isPinned ? 'Unpin' : 'Pin',
        onPressed: () => call.setParticipantPinnedLocally(
          sessionId: participant.sessionId,
          userId: participant.userId,
          pinned: !participant.isPinned,
        ),
      ),
    ],
  )
  ```
- Added `StreamFloatingParticipantTile`, the draggable self-view as a component of its own, with `StreamFloatingParticipantTileTheme` for its size, corner radius, hairline and elevation. `StreamLocalVideo` now only positions it. Its shadow comes from `StreamElevation` through a `Material` rather than a hand-painted `BoxShadow`, and it is registered as `floatingParticipantTile` on `streamVideoComponentBuilders`.
- `StreamUserAvatar` is now built on the design system's `StreamAvatar`, and is replaceable through a `userAvatar` builder on `streamVideoComponentBuilders`. Its props carry the whole `UserInfo`, so a replacement can draw from fields the SDK never reads — a team badge, a role ring, an identicon from `extraData` — and because every avatar in the SDK routes through it, one registration changes the participant tile, the lobby, the participants list and the incoming and outgoing call screens together. Size, colors and border come from `StreamAvatarTheme`; with no color set, the initials take a pair from `StreamColorScheme.avatarPalette` chosen by user id, so one person keeps one color everywhere.
- Added `StreamParticipantVideo`, the video area of a tile, with a `participantVideo` builder for replacing it. A `videoRendererBuilder` passed to a single tile still wins over an app-wide one. A replacement is responsible for forwarding `onSizeChanged`, which is what drives dynascale — drop it and the call negotiates quality against stale dimensions.
- The name pill still reports a participant whose inbound video the SFU has paused, which `StreamParticipantLabelStyle.videoPausedColor` and `videoPausedIconSize` style.
- Added `StreamParticipantPlaceholder`, what a tile shows in place of video, with a `participantPlaceholder` builder for replacing it. It stands in for the participant rather than the video, so it is drawn whenever there is no picture — camera off, track not yet arrived, or paused.
- `StreamParticipantLabelStyle` takes a `showAudioIndicator`, defaulting to true. Turn it off where there is no speaking state to show — the lobby does, since nothing reports a local audio level before joining. A muted participant goes without one whatever it says.
- `StreamParticipantLabelStyle` takes a `minHeight`, defaulting to the height the sound indicator gives the pill — its own size plus the vertical padding — so a pill without one keeps that height and the same breathing room around its text rather than collapsing onto it. Its trailing inset follows the same rule: the indicator's box carries its own padding, so a pill drawing something else in its place insets that edge itself instead of letting a bare icon crowd it.
- Added `participantLabel` and `connectionQualityIndicator` to `streamVideoComponentBuilders`, so both can be replaced app-wide. `StreamParticipantLabel` and `StreamConnectionQualityIndicator` are exported for the first time, along with `StreamAudioIndicator`.
- Added component factory support, so the Stream Video UI components can be replaced app-wide instead of threading widget builders through the widget tree. Register the components you want to replace with `streamVideoComponentBuilders` and wrap your app in a `StreamComponentFactory`:

  ```dart
  class _MyAppState extends State<MyApp> {
    // Build the builders once and hold on to them: a newly created
    // StreamComponentBuilders is never equal to the previous one, so building
    // it inline rebuilds every Stream component below the factory whenever the
    // surrounding widget rebuilds.
    late final _componentBuilders = StreamComponentBuilders(
      extensions: streamVideoComponentBuilders(
        // Decorate the default, or return your own widget entirely.
        participantTile: (context, props) => DefaultStreamParticipantTile(
          props: props.copyWith(showParticipantLabel: false),
        ),
      ),
    );

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        builder: (context, child) => StreamComponentFactory(
          builders: _componentBuilders,
          child: child!,
        ),
        // ...
      );
    }
  }
  ```

  Every component follows the same shape: `StreamX` resolves the registered builder and falls back to `DefaultX`, which holds the default implementation. The parameters of `StreamX` are carried in a `StreamXProps`, exposed as `StreamX.props`, so a custom builder can read them and `copyWith` them to decorate the default rather than reimplement it.
- Added `StreamParticipantTile`, the participant tile as a replaceable component: register a `participantTile` builder to replace it, or use `DefaultStreamParticipantTile` for the default implementation.
- Added `CallAppBarThemeData` on `StreamVideoTheme`, and `CallAppBarTheme` to restyle the bar over a subtree.
- `CallAppBar` takes a `style` and a `primary`, and reports its themed height through `CallAppBar.heightOf`.
- Added `StreamFlipCameraButton.isSupported`, false off iOS and Android.
- Added `StreamCallDurationBadge`, the pill showing how long a call has been running, with encryption, recording and screen-share indicators.
- Added `StreamCallDurationBadgeThemeData` on `StreamVideoTheme`, and `StreamCallDurationBadgeTheme` to restyle the badge over a subtree.
- Added `callEncryptedTooltip`, `callRecordingTooltip` and `callScreenSharingTooltip` to the localizations, in English and Dutch.
- Added `callDurationSpoken`, `callDurationHours`, `callDurationMinutes` and `callDurationSeconds` to the localizations, in English and Dutch.
- Added `participantsPrevious` and `participantsNext` to the localizations, in English and Dutch.

### 🔄 Changed

- `CallAppBar` runs along the top edge beside a status pill reported as a cutout in a top corner, as on an iPhone Duo held upright, rather than below the full-width top inset.
- On a half-open foldable the call app bar moves its title to the trailing half, and the lobby and the ringing screens split at the fold, in both the book and the tabletop posture.
- The participant layouts keep every tile off the fold of a half-open foldable, centred on it, in both the book and the tabletop posture; `auto` gives everybody a tile there instead of floating the self-view.
- `StreamAddReactionButton` opens its reactions in the design system's menu, with raising a hand as a button below the emoji, and as a bottom sheet on Android and iOS. A `:raise-hand:` reaction shows the raise-hand icon and a localized label instead of its own emoji.
- Updated WebRTC to 156.0.7 on Android, iOS and macOS, and to m150.7871.09 on Windows and Linux.
- `LivestreamInfo`'s fullscreen toggle uses the design system's `fullscreen` and `fullscreenExit` icons instead of Material's.
- [Android] A call runs in the foreground service of the audio policy it uses, `Call.audioConfigurationPolicy`, so a ringing call follows `StreamVideoOptions.ringingAudioConfigurationPolicy`. An app whose `audioConfigurationPolicy` is `AudioConfigurationPolicy.viewer` and whose ringing policy is `AudioConfigurationPolicy.broadcaster` rings its calls in the `phoneCall` service rather than the `mediaPlayback` one.
- `LivestreamPlayer` follows the new design: the video sits in a `StreamLivestreamTile` under a `CallAppBar` with the call duration, fullscreen fills the screen, and the ended, backstage and waiting states are drawn on the tile's surface.
- `LivestreamPlayer.videoFit` and `LivestreamContent.videoFit` default to `VideoFit.adaptive`. Pass `VideoFit.contain` to keep the previous fit.
- `LivestreamPlayer` shows the ended screen when the call disconnects because it ended, and by default stays on it instead of closing the route. Without a `backButtonBuilder`, the ended screen shows a back button.
- The ended screen shows `livestreamEndedTitle` and `livestreamEndedSubtitle`; `livestreamEndedStatus` is no longer shown.
- Back leaves the `LivestreamPlayer`'s fullscreen before it leaves the screen.
- `LivestreamPlayer` shows the hosts' avatars while none of them has video; `livestreamHostsUnavailableBuilder` now only shows while no host is in the call.
- On desktop and web, `StreamCallDurationBadge` uses `captionEmphasis` and 16px indicators; its content height defaults to 20 rather than the indicator size.
- On a folded window, `showStreamModalDialog` goes to the trailing half by default, and `StreamAdaptiveMenuAnchor`'s sheet to the half its button is in.
- On a window folded down the middle, `StreamLobbyView` puts the preview and the rest of the lobby on either side of the fold, and `CallControlBar` splits its centre controls between its two sides.
- `StreamCallContent` keeps showing the participants during a reconnect, and after one fails until the call has left, with a `StreamCallConnectionBanner` above them instead of the centred "Reconnecting" text.
- `StreamSelectInput` draws its `labelText` in `headingXs`, the size the design gives it.
- `StreamParticipantTileStyle.topToolbarPadding` defaults to none.
- A microphone or camera change on the ringing screens made just as the call is picked up now reaches the call, instead of being dropped.
- The participants bar in `CallParticipantsSpotlightView` carries a button at either end for the tiles it cannot fit.
- `StreamEffectsSettingsTab` shows the `effectsFill` icon instead of `blurFill`.
- `CallParticipantsGridView` pages with the same button as the participants bar.
- Above the small breakpoint, the grid's page buttons sit either side of the grid rather than over it.
- The badge on the call control buttons is amber with no border, where it used to be red with one.
- The count on `StreamParticipantsButton` uses the design system's neutral badge instead of `accentSuccess`.
- `accentWarning` is a lighter amber, which also repaints the fair bars on `StreamConnectionQualityIndicator`.
- `CallAppBar` is laid out by `StreamToolbar` at the design system's 72 with `spacing.sm` edge padding, matching `CallControlBar`'s horizontal inset.
- `CallAppBar.backgroundColor` colours a floating bar as well as a docked one.
- `StreamCallDurationBadgeStyle.textStyle` merges onto the default rather than replacing it.
- [Android] On Android 12 and above the system now enters picture-in-picture by itself when the user leaves the app during a call, with a smoother transition, and dialogs or permission prompts no longer trigger it.
- [Android] `StreamCallContent` no longer builds its app bar and controls while in picture-in-picture, where the overlay covers them and the window is too small to lay them out. A custom `callAppBarWidgetBuilder` or `callControlsWidgetBuilder` is disposed on entering picture-in-picture and built again on leaving it, so any state it holds is lost.
- [Android] The picture-in-picture overlay, and a custom `callPictureInPictureWidgetBuilder`, are built in the root overlay, so a route on an outer navigator is no longer drawn over them. They keep the call screen's themes, but no longer see other inherited widgets placed between the root navigator and the call screen, such as a `Provider`.

### 🐞 Fixed

- `LivestreamInfo` no longer counts anonymous viewers twice once the call is joined.
- Every call control button shows a tooltip.
- `CallFeatureButton` reports a feature that is on as selected, to assistive technology and to a custom `button` builder.
- `StreamCallContainer` reports a call's disconnect once. A status the call settled on after it, such as a second disconnect from a race, no longer calls `onCallDisconnected`, or leaves, a second time.
- The lobby no longer offers a speaker choice on Safari and other WebKit browsers, which play every call on the system default output.
- The screen share layout puts the participant strip beside or under the share by the space it is given, not by the window.
- The reaction picker stays above `StreamAddReactionButton` when the window changes while it is open.
- `StreamCallContent` keeps the call body clear of side safe-area insets, such as a status rail in landscape.
- The floating local video keeps clear of the safe-area insets on every edge.
- `OverlayAppBar` now clears the right safe-area inset.
- Fixed picking an option in a `StreamContextMenuAnchor`, or an anchored `StreamAdaptiveMenuAnchor`, closing the dialog it is shown in.
- The participant tile's overflow menu lines up with the edge of its button.
- `StreamAdaptiveMenuAnchor` sheet rows are 48px tall.
- The lobby control buttons are 8px apart.
- A participant moving between the spotlight and the bar no longer loses their picture on the way. Their tile carries its element across the move rather than being built again where it lands.
- The iOS picture-in-picture window keeps its participant's track subscribed while the app is backgrounded.
- The picture-in-picture views follow the call they are given when it changes, rather than the one they were built with.
- A picture-in-picture overlay no longer unsubscribes a participant the grid is showing, or pulls their subscription down to its own size.
- Fixed the participant grid rearranging itself when a participant nobody can see starts speaking. They take the place of the tile with the least claim to one — the last one on screen — instead of the first, which used to move every tile below it down one.
- Fixed a participant tile on screen being recorded as not visible, which kept it out of the running for a speaker's tile and could get its track unsubscribed.
- A small participant tile no longer covers its video with chrome it has no room for: the sound indicator, the camera-off icon and the overflow button go first, then the name, and a pill with nothing left to say is dropped.
- Below that size the name pill and the connection quality indicator sit in the tile's bottom corners rather than inset from it, rounded on the corner they share with the tile and the one facing its middle. The inset they give up goes to the name.
- A participant tile no longer draws a name pill with no name in it. Tiles between 92 and 100px wide did.
- Growing a participant tile no longer costs it its name pill.
- The Android picture-in-picture window draws the name and the connection quality in its corners, and no other chrome.
- The name pill draws nothing at all when it has neither a name nor an indicator, instead of an empty rounded rectangle over the video.
- The floating self-view draws no name pill, whatever an app-wide participant tile theme asks for. `StreamFloatingParticipantTileStyle.tileStyle` still can.
- The floating self-view keeps the full chrome at its own size: the connection quality indicator is all it draws, so it stays round and inset rather than anchored in a corner.
- A participant tile keeps the name in its label at every size it draws the label at, truncating with an ellipsis.
- The participant label stops growing at 268px, set by `StreamParticipantLabelStyle.maxWidth`.
- `StreamCallParticipants` re-sorts when the layout changes, so a speaker layout spotlights the speaker instead of whoever the previous layout put first.
- A speaker layout with no participants bar spotlights a remote participant rather than the local one.
- An in-call device menu marks the device the call is using, instead of leaving every row unselected.
- A device menu no longer offers the platform's own choice twice on web, once as "Default" and once as the browser's own entry.
- The microphone and camera controls no longer flash the muted look while a call is being joined.
- The sample's in-call microphone and camera buttons now say when the call refuses them. `setMicrophoneEnabled` and `setCameraEnabled` return a `Result` that was dropped, and the buttons take their state from the call's own participant state, which does not change on a failure — so a user without permission to send video tapped the camera button and watched nothing happen, with nothing logged either.
- The sample's background-blur toggle no longer applies its filter from inside `build()`. It recorded the track as filtered before the platform call had returned, and swallowed whatever that call threw, so switching camera to a device the filter could not handle left the button claiming blur over an unblurred preview with no way to retry. It runs from `didChangeDependencies` now and puts the toggle back on failure.
- The `LivestreamPlayer` duration badge shows the live time, and starts again when the livestream goes live again.

- The lobby now honours the call's own device defaults. `micDefaultOn` and `cameraDefaultOn` were read from `call.state` one microtask after the controller was constructed, but a `CallState` starts life with `const CallSettings()` — both defaults on — and the real settings only arrive with the call's metadata, a network round trip later. A call configured to start muted had its microphone opened anyway. They are applied from the fetched metadata now, falling back to the call state if the fetch fails, so a lobby that cannot reach the coordinator still opens.
- A failed `getOrCreate` is no longer only a log line. `StreamLobbyController.fetchError` records it, so a host can tell "nobody is here" from "we could not ask" and offer a retry; the participant list is empty in both cases. The stack trace is logged with it.

- The people in a `StreamParticipantsButton`'s list are no longer greyed out. `StreamAdaptiveMenuAnchor` derived the design system's `enabled` flag from whether a row had anything to press, but `enabled: false` is the *unavailable* look — it paints the label in `textDisabled` — so every name in the list read as though that person could not be reached. A row with no `onSelected` is still inert, and still gets a non-interactive cursor; it just looks like text now. Asserted in a widget test, since the CI golden capture path drops anything painted into an `Overlay`.

- A picked device the platform stops reporting no longer lingers in the selection. `StreamMediaDevicesController` reconciles its three selections whenever the device list changes: unplugging a chosen webcam or headset used to leave the selection naming it, so the menu drew no selected row at all, the select field kept the old label, and the dead device id was carried into `call.join`. The selection falls back to the system default, and is re-read from the new list, so a device the platform has since named loses its blank label.
- Picking "System default" in a call is no longer a no-op that moves the radio button. `Call`'s device setters take a device, so there is nothing to hand the choice back to — `StreamMediaDevicesController.forCall` reports `supportsSystemDefault: false` and the menu leaves the row out rather than offering a choice it cannot apply.
- A device switch the hardware refuses no longer leaves the picker claiming it. `StreamMediaDevicesController.forCall` folds the `Result` from the call's setters, and a rejected selection is put back — previously all three `Result`s were awaited and discarded, with no logger in the file at all, so "switching camera doesn't work" left no trace. A `StreamMediaDeviceSelected` hook can now throw to reject a selection.
- A failed device enumeration is no longer silent. It was launched with `unawaited` and its `Result` dropped, so on the throwing path `hasEnumerated` stayed false, every picker stayed inert, and the select field blamed permissions for something else entirely. `StreamMediaDevicesController.enumerationError` records it, separately from the platform having found nothing.

- A participant's video no longer throws when their track changes before its renderer has finished initialising.

- A device that would not open is no longer written off for good. `StreamLobbyController.microphoneUnavailable` said how the control should look and, through the same flag, whether it could be pressed — so the one method that clears the failure was the one the button refused to call. A camera another app was holding, or a permission refused and since granted in system settings, left the control dead for the rest of the lobby's life. The two questions are now separate: `microphoneUnavailable` and `cameraUnavailable` still drive the error badge, while the new `microphoneMissing` and `cameraMissing` — a device the platform does not report at all — are what disable the button. `StreamMicrophoneSplitButton.unavailable` and its camera counterpart are appearance only for the same reason; pass a null `onPressed` for a control that genuinely cannot be pressed.
- A live microphone is no longer badged as unavailable. `microphoneUnavailable` was true whenever the enumeration came back empty and the device had been opened once, so a platform that names no device while streaming from one showed an error badge on a working microphone and took away the only way to mute it. A track the lobby holds is now taken as proof its device exists.

- Leaving the lobby while a device is still opening no longer leaves the camera or microphone running. `StreamLobbyController` guards every `await` on its own disposal: a track that arrives after the lobby is gone is stopped, since nothing is left to hand it to a call, and the deferred "apply the call's defaults" step is cancelled rather than opening two devices nobody will close. It also no longer notifies after disposal, which threw in debug and was an unhandled async error in release. The hand-over to the call is unaffected — `StreamLobbyController.tracksHandedOver` now exposes it, so a test can prove the tracks the call is publishing survive the lobby's disposal.
- A control no longer opens two tracks when its button is tapped twice while the permission prompt is up. The second tap is a no-op until the first open finishes.

- A device menu no longer offers "System default" where the platform names no device at all. On a simulator with no camera the caret opened a menu whose only entry could not pick anything; the section is dropped now, and with nothing left to offer the caret is disabled.

- The anchored context menu's shadow is no longer clipped away. `MenuAnchor` clips its panel to the panel's own bounds by default, which cut off the shadow the menu's `Material` draws outside them: the shadow stopped dead along the bottom edge instead of fading out, and raising the elevation changed nothing because the extra shadow was clipped too. `StreamContextMenuAnchor` also takes an `elevation` now, defaulting to `StreamContextMenuTheme`'s.

- The lobby no longer lists someone twice. `getOrCreate` returns a snapshot of the session while the event subscription is already live, so a join already reflected in that snapshot still arrives as a `ParticipantJoined` event — and the lobby appended it blindly. Participants are now upserted by session id, which leaves a genuine second session of the same user (a phone and a laptop) listed separately, as it should be. A join event for the local user is ignored, matching the snapshot, which always filtered them out.
- The lobby no longer adds and drops people on another call's events.
- [iOS] Picture-in-picture now opens in the video's aspect ratio and shows rotated video, such as the local camera, upright.
- [iOS] A participant's video no longer stays black after returning from picture-in-picture.
- [Android] The picture-in-picture window now takes the aspect ratio of the video it shows, within Android's 2.39:1 limit, and reshapes when that video's size or orientation changes. It used to be 9:16 or 16:9 depending on how the phone was held. It still falls back to that when the video's size isn't known yet or a custom `callPictureInPictureWidgetBuilder` is set.
- [Android] The picture-in-picture window animates in from the tile of the participant it shows, instead of showing the app's icon until the app draws in the small window.
- The incoming call screen shows the microphone and camera as on when the call settings turn them on, as the call then joins. It used to show them off. Toggling the microphone there no longer makes the join turn the camera off and switch it to the front camera.

### ⚠️ Deprecated

- Deprecated `LivestreamInfo`; use `StreamLivestreamTile` instead.
- Deprecated the `StreamLivestreamThemeData` colours, text styles, icon themes and `playPauseIconSize`.
- Deprecated `StreamColorTheme.livestreamBackground`.
- `StreamIncomingOutgoingCallThemeData`, `StreamIncomingOutgoingCallTheme` and `StreamVideoTheme.incomingCallTheme` / `outgoingCallTheme` are deprecated in favour of `StreamIncomingCallThemeData` and `StreamOutgoingCallThemeData`. The ringing screens are built on the design system now and no longer read them, so a theme set through them has no effect. The old pair also shared one inherited widget, so the two screens could never be themed apart.

- `ParticipantLayoutMode.spotlight` is `speakerTop` now, and `pictureInPicture` is `speakerOneToOne`. `dart fix --apply` migrates both.
- `StreamLocalVideoThemeData`, `StreamLocalVideoTheme` and `StreamVideoTheme.localVideoTheme` are deprecated in favour of `StreamFloatingParticipantTileThemeData`. `StreamLocalVideo` only positions the self-view now, so nothing reads them.
- Every call control is named `Stream<Thing>Button` now, matching the split buttons, the `CallControlButton` / `CallFeatureButton` primitives, and the design system's own components. `ToggleMicrophoneOption` is `StreamMicrophoneButton`, and alongside it `ToggleCameraOption`, `ToggleScreenShareOption`, `ToggleRecordingOption`, `ToggleClosedCaptionsOption`, `ToggleLayoutOption`, `ToggleSpeakerphoneOption`, `FlipCameraOption`, `AddReactionOption` and `LeaveCallOption` become `StreamCameraButton`, `StreamScreenShareButton`, `StreamRecordingButton`, `StreamClosedCaptionsButton`, `StreamLayoutButton`, `StreamSpeakerphoneButton`, `StreamFlipCameraButton`, `StreamAddReactionButton` and `StreamLeaveCallButton`.

  Each old name survives as a deprecated typedef, so an unmigrated call site keeps compiling. `dart fix --apply` renames them all.

- `CallControlOption` is deprecated in favour of `CallControlButton` and `CallFeatureButton`, and has been restored to the shape it has in the last release: it takes `iconColor`, `disabledIconColor`, `elevation`, `backgroundColor`, `disabledBackgroundColor`, `shape` and `padding`, and draws an `ElevatedButton` styled from `StreamCallControlsTheme`. Code written against the released SDK keeps compiling and keeps looking the way it did. Migrating is manual rather than a `dart fix`: neither replacement takes per-instance colours, so a rename would drop whatever the call site passed. Map `state`-free call sites and the old `on` state onto `CallControlButton(tone: .neutral)`, `off` onto `.negative`, `positive` onto `.positive` for a control or `CallFeatureButton(selected: true)` for a feature, `negative` onto `.negative`, and `disabled` onto `CallControlButton(tone: .negative, badge: CallControlErrorBadge())`.
- `StreamCallParticipantThemeData` and `StreamCallParticipantTheme` are deprecated. Their properties now live in `StreamParticipantTileThemeData`, `StreamParticipantLabelThemeData`, `StreamConnectionQualityIndicatorThemeData` and `StreamCallParticipantsGridThemeData`. A theme passed to `StreamVideoTheme(callParticipantTheme: ...)` is still applied — in full, so a tile styled the old way keeps looking the way it did. Stop passing it to pick up the redesign, and pass a theme in the new shape to replace it outright. The translation runs in that factory only: setting `callParticipantTheme` through `copyWith`, or wrapping a subtree in the `StreamCallParticipantTheme` widget, changes the field without restyling anything.
- `StreamCallParticipant` is deprecated in favour of `StreamParticipantTile`, matching the component name in the design system. It keeps its own full parameter list and now only wraps `DefaultStreamParticipantTile`. Swapping the name is a manual migration rather than a `dart fix`: `StreamParticipantTile` replaces the visual parameters with a single `style:` (see the Breaking entry below), so a rename would drop whatever a call site passed. `dart fix --apply` does still strip the parameters that no longer have any effect.

### ⚠️ Breaking

- [Android] WebRTC's classes moved from `org.webrtc` to `io.getstream.webrtc`; native code that uses them, such as a custom video filter or audio processor, has to update its imports.
- [Android] An app that declares its Maven repositories in `settings.gradle`, for example with `FAIL_ON_PROJECT_REPOS` or through a Maven mirror, has to add `maven { url "https://stream-io-repo.com" }` there; the Android WebRTC build is only published to that repository.
- [iOS] CocoaPods is no longer supported; enable Flutter's Swift Package Manager.
- `StreamCallContainer` ends its call when it is disposed, for example when the back button pops its route. Before, the call stayed joined and kept publishing audio and video behind the closed screen. The container joins the call it is given, so it ends that call even when the app joined it first; an incoming call the user has not accepted is rejected as declined, since a leave would not tell the server. `LivestreamPlayer` does the same only for a call it joined itself through an auto-join `joinBehaviour`, as the Swift and JS players do; a call the app joined, or started joining, is still the app's to leave. A left call cannot be joined again, so anything that disposes the widget and builds a new one for the same call now ends the call: a page without keep-alive in a `PageView` or `TabBarView`, an `AnimatedSwitcher`, a parent that changes type, or `pushReplacement` to another screen with the same call. Keep the widget mounted or give it a `GlobalKey`. To keep the call running after the widget is gone, for example in an in-app picture-in-picture overlay, or to run your own cleanup before the leave, pass `leaveCallOnDispose: false` and call `Call.leave` yourself.
- `LivestreamPlayer.backButtonBuilder` sits at the start of the app bar, and fullscreen hides it.
- `LivestreamPlayer.livestreamControlsWidgetBuilder`'s controls cover the tile only; the call duration sits in the app bar above it.
- `LivestreamPlayer.showParticipantCount` is nullable and falls back to `StreamLivestreamTileStyle.showSpectatorsIndicator`.
- Removed `LivestreamPlayer.livestreamEndedBuilder`, `livestreamBackstageBuilder` and `livestreamControlsBuilder` with their typedefs, and `LivestreamContent.callState`. Use `livestreamEndedWidgetBuilder`, `livestreamBackstageWidgetBuilder` and `livestreamControlsWidgetBuilder` instead.
- `LivestreamEndedContent`, `LivestreamBackstageContent` and `LivestreamContent` no longer bring their own `Scaffold`.
- `LivestreamPlayer.showRecordingsWhenEnded` and `LivestreamEndedContent.showRecordings` default to false. Pass true to list the recordings when a livestream ends.
- `isMobileLandscape` and `isMobilePortrait` are removed.
- `StreamScreenSize` is `small` for any window shorter than 480, and `StreamScreenSize.fromSize` buckets a size by both axes.
- `StreamCallContent.callFastReconnectingOverlayBuilder`, `CallFastReconnectingOverlayBuilder` and `CallFastReconnectingProperties` are removed; use `callConnectionBannerBuilder`, which is drawn for every reconnect and gets the call status through `CallConnectionBannerProperties`. `CallNotConnectedProperties.isMigrating` and `isReconnecting` are removed, since `callNotConnectedBuilder` is only used before the call first connects.
- The `Sort` and `Filter` typedefs in `call_participants.dart` have been renamed to `CallParticipantSort` and `CallParticipantFilter` respectively.
- `CallParticipantSort` is a class rather than an alias for `Comparator`. It pairs the comparator with an `identity`, which is what `StreamCallParticipants` compares to notice the sorting has changed — a bare closure is a new function on every build, so comparing those reordered the list every time. Wrap an existing comparator as `CallParticipantSort(compare, identity: 'my-sort')`; without an identity a sort is only equal to itself. The SDK's own sorts are on `CallParticipantSorts`. `PictureInPictureConfiguration.sort` and `StreamPictureInPictureUiKitView.participantSort` take one too.
- The desktop screen share picker is rebuilt on the design system. `TabbedScreenSelectWidget`, `ThumbnailGrid`, `ScreenSelectorStateNotifier` and `ScreenSelectorState` are gone; `StreamDesktopScreenShareSelector` and `DesktopScreenShareSourceController` replace them. `showDefaultScreenSelectionDialog` keeps its signature.
- `ScreenShareThumbnailWidget` is `StreamDesktopScreenShareThumbnail` now, and takes the thumbnail from the source it is given rather than subscribing for one.
- `StreamVideoRenderer` is a `StatelessWidget` and wraps its child in a `ViewportVisibilityReporter`, which does the measuring.
- `CallParticipantsSpotlightView.padding` is a nullable `EdgeInsetsGeometry?` rather than a non-nullable `EdgeInsets`, and falls back to `StreamCallParticipantsSpotlightStyle.padding` (8px horizontal) when it is null. Code reading the field needs to handle null; code passing one is unaffected. A new `spacing` sets the gaps.
- `StreamIncomingCallContent` and `StreamOutgoingCallContent` no longer take `singleParticipantAvatarTheme`, `multipleParticipantAvatarTheme`, `singleParticipantTextStyle`, `multipleParticipantTextStyle` or `callingLabelTextStyle`. The redesigned screens style one name and many the same, and size a group avatar on its own scale, so there is nothing left for a separate "multiple" theme to reach. Pass a `StreamRingingCallStyle` through `style:` or the new themes instead.
- More than one person ringing is drawn as a `StreamAvatarGroup` rather than two or three separate avatars, and named "A, B, and N others" rather than "A, B and +N more".
- The outgoing screen reads its camera state from `StreamRingingCameraController` rather than from `CallConnectOptions.camera.isEnabled`, which is false for a provided track.

- `ParticipantLayoutMode.auto` is the default layout of `StreamCallContent`, `StreamCallParticipants` and `RegularCallParticipantsContent`, and renders what `grid` used to. The livestream widgets still default to `grid`.
- `ParticipantLayoutMode.grid` gives the local participant a tile of its own instead of floating them over the grid.
- `ParticipantLayoutMode.auto` floats the self-view on mobile only while at most two other people are in the call, and gives the local participant a tile beyond that.
- `speakerOneToOne` floats the self-view on desktop too. Passing `enableLocalVideo: false` still suppresses it.
- `ParticipantLayoutMode.pictureInPicture` spotlights the speaker alone under its new name, where it used to draw a grid.
- `enableLocalVideo` is `enableFloatingSelfView` now, and `localVideoParticipantBuilder` is `floatingSelfViewBuilder`. `dart fix --apply` renames both.
- `enableFloatingSelfView` is read only by `auto` and `speakerOneToOne`; on `grid` and the four bar layouts the local participant takes a tile and an explicit `true` is ignored.
- `translations.defaultDevice` replaces `lobbySystemDefaultDevice` and `lobbyDefaultDeviceHint`, and reads "Default" rather than "System default". The two strings were shown side by side — the menu's row and the field's placeholder — so a translation could make them disagree about the same choice.
- `StreamLayoutButton` takes `layout` instead of `initialLayout` and keeps no state, so the caller passes the mode back in through it. `dart fix --apply` renames the parameter.
- `onError` on the device controls takes a `StreamDeviceErrorCallback`, receiving a typed `VideoError` and the action that failed.
- `CallAppBar` no longer takes `elevation` or `leadingWidth`.
- `StreamCallContent` no longer shows `CallDiagnosticsContent` on a double tap. The gesture held the pointer arena for `kDoubleTapTimeout`, so every tap in the call body — a participant tile's overflow menu above all — waited 300ms to be recognized, and the overlay it toggled only ever appeared in debug builds. `CallDiagnosticsContent` is still public: show it from an affordance of your own, the way `StreamLivestreamContent` does with `displayDiagnostics`.
- `StreamLobbyViewThemeData`'s properties are replaced by a single `style:` taking a `StreamLobbyViewStyle`. `backgroundColor` and `cardBackgroundColor` are gone — the lobby paints no background of its own now that it builds no `Scaffold`, and the preview's fill is `previewBackgroundColor`. `userAvatarTheme` and `participantAvatarTheme` are gone with them; size and colour the avatars through `StreamAvatarTheme`. `participantListHeight` went with the participants card, and `optionOffBackgroundColor` / `optionOffIconColor` were already read by nothing.
- `StreamLobbyViewThemeData`'s properties are replaced by a single `style:` taking a `StreamLobbyViewStyle`. `backgroundColor` and `cardBackgroundColor` are gone — the lobby paints no background of its own now that it builds no `Scaffold`, and the preview's fill comes from `StreamParticipantTileTheme` along with the rest of the tile, with `previewTileStyle` to make the preview differ from the call's tiles. `userAvatarTheme` and `participantAvatarTheme` are gone with them; size and colour the avatars through `StreamAvatarTheme`. `participantListHeight` went with the participants card, and `optionOffBackgroundColor` / `optionOffIconColor` were already read by nothing.
- `StreamLobbyViewThemeData`'s properties are replaced by a single `style:` taking a `StreamLobbyViewStyle`. `backgroundColor` and `cardBackgroundColor` are gone — the lobby paints no background of its own now that it builds no `Scaffold`, and the preview's fill comes from `StreamParticipantTileTheme` along with the rest of the tile, with `previewTileStyle` to make the preview differ from the call's tiles. `previewBorderColor` and `previewBorderWidth` are gone too: the ring around the preview is the tile's speaking outline, which the tile draws itself. `userAvatarTheme` and `participantAvatarTheme` are gone with them; size and colour the avatars through `StreamAvatarTheme`. `participantListHeight` went with the participants card, and `optionOffBackgroundColor` / `optionOffIconColor` were already read by nothing.

- `StreamLobbyVideo` is removed. Its track handling moved into `StreamLobbyController` and its rendering into `StreamLobbyView`, which now draws the preview itself.
- `StreamLobbyView` reads the call it is a waiting room for and no longer creates one that is not there. Create the call before showing the lobby, or from `onJoinCallPressed` — which is what a host that decides something at creation time, an encryption mode above all, has to do. A call that does not exist yet leaves `StreamLobbyController.fetchError` set and its participant list empty.
- `StreamLobbyView` builds no `Scaffold` or `AppBar` of its own, so it can be embedded in a screen that already has one — wrap it in whatever chrome the app needs. `onCloseTap` is therefore gone, along with `backgroundColor`, `cardBackgroundColor`, `userAvatarTheme` and `participantAvatarTheme`; appearance comes from the theme, and extra buttons from `StreamLobbyActions`. It gains `actions`, `title`, `subtitle`, `joinButtonLabel`, `footer`, `joinEnabled` and `controller`.
- `StreamLobbyView.onJoinCallPressed` is a `StreamLobbyJoinCallback`: it may be async and returns whether the join happened. Return true once the call has been joined, or once whoever joins it has the options; return false and the lobby takes its tracks back and carries on previewing, so a call that could not be created leaves the user where they were. An existing callback needs a `return true`.
- The lobby's card listing who is already in the call is gone, and `StreamLobbyParticipantsView` with it. `StreamLobbyParticipantsButton` replaces it: a badge with the number waiting, opening the list on tap.
- The lobby's hardcoded English moved into the localizations, so the heading, subheading and join button follow the app's locale. Pass `title`, `subtitle` or `joinButtonLabel` to override them.

- Every icon the SDK draws now resolves from the design system's icon set through `context.streamIcons`, instead of from Material. A microphone is `voiceFill` / `voiceOffFill`, a camera `videoFill` / `videoOffFill`, hanging up `phoneDownFill`, answering `phoneFill`, screen sharing `presentDesktopFill`, captions `captionFill`, recording `recordingFill` / `recordingStopFill`.
- The `IconData` parameters on the control widgets — `enabledMicrophoneIcon`, `disabledCameraIcon`, `icon` on `StreamLeaveCallButton` and the rest — are now nullable and default to null, resolving from `context.streamIcons` at build time. Passing an icon still works; the defaults could not stay in the constructor because reading the theme needs a context.
- This package's own three-icon `StreamIcons` class and its bundled font are removed. It was never exported from the barrel, and its `grid`, `spotlight` and `fullscreen` are covered by `context.streamIcons.gridFill`, `.speakerLeftFill` and `.fullscreenFill`.
- The dead colour parameters on `StreamMicrophoneButton`, `StreamCameraButton`, `StreamRecordingButton`, `StreamClosedCaptionsButton` and `StreamScreenShareButton` (`enabled*IconColor`, `disabled*IconColor`, `enabled*BackgroundColor`, `disabled*BackgroundColor`) are removed. They stopped having any effect when those widgets moved onto `StreamButton`, so dropping them changes nothing at runtime. Run `dart fix --apply`.
- The participant tile follows the redesigned design system. Its corner radius is 20 (was 0 on mobile and 12 on desktop), the speaking outline is 2px (was 4px), a tile showing no video draws a hairline over a subtle surface instead of a solid grey fill, the placeholder avatar is 80px with a white ring, and the name and connection quality indicator share one 48px toolbar along the bottom.
- The participant name can no longer overlap the connection quality indicator. The two were independent `Stack` children aligned to opposite corners; they are now laid out in a single row, so a long name ellipsizes rather than running underneath. As a consequence `StreamCallParticipantThemeData.participantLabelAlignment` and `connectionLevelAlignment` no longer have any effect, and the same parameters on `StreamCallParticipant` are accepted and ignored. Run `dart fix --apply` to drop them.
- The tile now sheds chrome on tiles too small to carry it, rather than overflowing: the name goes first, then the name pill, then the connection quality indicator. The pill is measured against what this participant makes it draw, so a muted camera-off participant loses it earlier than a plain one. The overflow button and the reaction are dropped on a tile too small to carry them beside each other, or too short for the top toolbar to clear the bottom one. A spotlight thumbnail or a floating self-view will show less than a full-size tile does.
- The name pill draws one of the sound indicator and the microphone icon, never both. While the participant's microphone is open the sound indicator is shown, animating only while they are speaking; muting replaces it with a microphone icon. There is no unmuted icon, so `enabledMicrophoneColor` on `StreamCallParticipant` has no effect — run `dart fix --apply` to drop it. The pill's state icons are 16px (were 20px) and sit `spacing.xxs` apart as one group after the name, which `StreamParticipantLabelStyle.indicatorSpacing` sets.
- The connection quality indicator colors each level apart — `accentError`, `accentWarning`, `accentSuccess` — where it previously painted every lit bar one color. `connectionLevelActiveColor` maps onto all three, so an app that set it still gets one flat color.
- `StreamParticipantTile`'s visual parameters (`backgroundColor`, `borderRadius`, `userAvatarTheme`, `speakerBorder*`, `participantLabel*`, `audioLevelIndicatorColor`, `*MicrophoneColor`, `pausedVideoIndicatorColor`, `connectionLevel*`) are replaced by a single `style:` taking a `StreamParticipantTileStyle`. `StreamParticipantTile` was introduced in this same unreleased version, so there is no deprecation period; `StreamCallParticipant` keeps its full parameter list.
- The floating self-view is 140x228 with a 12px radius (was 125x150 with a 16px radius), a noticeably taller aspect. It shows only the connection quality indicator: the name pill, speaking outline and overflow button are suppressed at that size. It is configured through `StreamFloatingParticipantTileThemeData`. `StreamLocalVideo`'s own deprecated parameters still win where they are given, but `StreamLocalVideoThemeData` is no longer read at all — an app that sized the self-view through that theme has to move to `StreamFloatingParticipantTileThemeData` or to the parameters. `StreamLocalVideo.userAvatarTheme` is likewise accepted and ignored; run `dart fix --apply` to drop it.
- `StreamUserAvatar` is always circular and sized from `StreamAvatarSize`. Its `constraints`, `borderRadius`, `initialsTextStyle`, `initialsBackground`, `selected`, `selectionColor`, `selectionThickness` and the `imageBuilder` / `placeholderBuilder` / `errorBuilder` / `fallbackBuilder` parameters are gone, along with the typedefs for those builders. A `StreamUserAvatarTheme` still sizes and colors the avatars beneath it — its constraints round up to the nearest `StreamAvatarSize`, and anything above the largest lands on `xxl` at 80px — but a `StreamAvatarTheme` takes precedence, and is what new code should use.
- `StreamVideoTheme.callParticipantTheme` is nullable and no longer populated by `fromColorAndTextTheme`. Reading it returns `null` unless an app set one.
- The participants grid reads its `padding`, `mainAxisSpacing` and `crossAxisSpacing` from `StreamCallParticipantsGridThemeData` rather than taking them from the participant theme through `StreamCallParticipants`. The gap between tiles defaults to 8 where it was 16: the grid widgets defaulted to 16 and nothing passed the participant theme's spacing down, so only the outer padding was themeable. Set `mainAxisSpacing` and `crossAxisSpacing` on the new theme to keep the wider gap.
- `StreamCallParticipantThemeData.copyWith` accepted `showDominantSpeakerBorder`, `dominantSpeakerBorderThickness` and `dominantSpeakerBorderColor` for fields named `showSpeakerBorder`, `speakerBorderThickness` and `speakerBorderColor`, so the field names — the only names discoverable from the class — were a compile error. The parameters now match the fields. Run `dart fix --apply`.
- `StreamCallParticipantThemeData.merge` dropped `pausedVideoIndicatorColor`, and `StreamVideoTheme.merge` dropped `callControlsTheme` and `localVideoTheme`. All three are fixed, so themes that set those values now take effect where they previously did not.
- Requires the `StreamColorScheme.backgroundOverlayDarkStrong` color added in `stream_core_flutter`.
- Call controls are now rendered with the shared `StreamButton` from `stream_core_flutter` instead of a raw Material `ElevatedButton`, and are styled by state rather than by colour. Appearance comes from the button styling in `StreamTheme` rather than from `StreamCallControlsThemeData`'s `optionElevation`/`optionShape`/`optionPadding` and `optionOff*` colours, so controls that relied on those look different, and every control is now the same size — the accept/decline buttons of the incoming and outgoing call controls are no longer enlarged. See the `CallControlButton` / `CallFeatureButton` entries above for what replaces `CallControlOption`.
- `StreamCallContentThemeData.callContentBackgroundColor` is now nullable and defaults to `null`, which resolves to the design system's `backgroundApp` colour instead of the hard-coded `0xFF272A30`. Set it explicitly to keep a fixed background.
- `CallAppBar` now defaults to `elevation: 0` (was `1`), and its background falls back to the design system's `backgroundApp` colour instead of `StreamVideoTheme`'s `colorTheme.barsBg`.
- You must now provide a `StreamTheme` to your app for the Stream Video UI components to be styled correctly. Add it as a `ThemeData` extension on the `MaterialApp` you wrap the Stream Video widgets with:

  ```dart
  MaterialApp(
    theme: ThemeData(brightness: Brightness.light).copyWith(
      extensions: [
        StreamTheme.light(),
        StreamVideoTheme.light(),
      ],
    ),
    // ...
  );
  ```

  When no `StreamTheme` is found in the widget tree, components fall back to a default theme derived from the ambient `Brightness`, so add your own `StreamTheme` to control their look.

### ✅ Added

- Added `StreamSelectInput`, `StreamContextMenuAnchor`, `StreamContextMenuHeading` and `StreamRadioIndicator`. These are design-system candidates: they implement components from the Stream design system that `stream_core_flutter` does not ship yet, and live in `src/widgets/design_system_candidates` until they graduate to core. `StreamSelectInput` is the select field (label, leading widget, value or placeholder, caret) with the design's hover/focus rings and disabled, error and active states; `StreamContextMenuAnchor` anchors a `StreamContextMenu` to a widget and sizes its items like the design's menu; `StreamContextMenuHeading` labels a section inside such a menu; `StreamRadioIndicator` marks the selected entry of a group.

### 🔄 Changed

- The desktop screen share picker reads the platform's screens and windows once, and again on its refresh button, instead of re-enumerating and re-capturing all of them every two seconds.
- The picker asks the platform for 480x300 thumbnails where the platform honours a size; macOS captures at its own.
- The picker's sources are released whichever way it is dismissed, including the escape key and a tap outside.
- The picker says when it could not read the screens and windows, and offers a retry, instead of showing its empty state.
- The participants grid arranges itself against the shape of the space it is given rather than the platform it runs on, so a short wide window puts its tiles in a row instead of a square.
- The grid pages with chevrons at every size, and also by swipe, wheel or trackpad.
- The speaker layouts give the bar its edge and the spotlight everything else, never drawing the spotlight wider than 16:9.
- The participants bar draws 222x125 tiles, centred until they overflow and scaled down only where they would take more than a third of the view.
- `StreamLobbyView` is restyled onto the design system — its typography, spacing and icons come from `StreamTheme`, and the close action is a ghost `StreamButton` instead of a Material `IconButton`.
- Requires `stream_core_flutter` 0.5.0 for the button styles, error badge and theme accessors the components above use.

## 1.8.0

### ✅ Added

- Added `StreamLobbyVideo.initialMicrophoneEnabled` and `initialCameraEnabled` to override the call's `micDefaultOn` and `cameraDefaultOn` in the preview.
- Added `Call.setAudioConfigurationPolicy` to set a call's audio policy before joining. Pass `null` to fall back to `StreamVideoOptions.audioConfigurationPolicy`. Stop lobby preview tracks before changing it.
- Added `CallPreferences.withAudioConfigurationPolicy`, which returns a copy with a different audio policy.
- `StreamVideoEffectsManager.unregisterAllFilters()` to release native effect processors.

### 🔄 Changed

- `Call.setAudioBitrateProfile` now always allows switching back to `voiceStandard`, and setting the current profile no longer restarts the microphone.
- Leaving `musicHighQuality` restores noise cancellation only if it was on before. Joining with `musicHighQuality` no longer turns it on for `autoOn` call types.
- `AudioConfigurationPolicy` values now compare by value.
- `ActionCallToggleGroup.callUUIDToGroupWith` is now nullable (null when CallKit ungroups the call).
- `StreamVideo.connect()` now respects `StreamVideoOptions.includeUserDetailsForAutoConnect` when `includeUserDetails` isn't passed.
- Improved the edge quality and performance of background filters.

### 🐞 Fixed

- [iOS] A participant's video or screen share no longer stays blank after returning from picture-in-picture.
- `StreamLobbyVideo` now stops camera and microphone tracks that finish starting after the preview is removed.
- [iOS] Stereo playout now follows the call's audio policy (`HiFiAudioPolicy`, `ViewerAudioPolicy`) and no longer carries over from an earlier HiFi call.
- Fixed an audio bitrate profile set before joining being ignored, or lost after a reconnect.
- `StreamVideo.disconnect()` now leaves all active calls first, so they no longer keep publishing after disconnect.
- Accepting a call from the native ringing screen on a cold start no longer overwrites the user's name when `includeUserDetailsForAutoConnect` is `false`.
- Fixed stability issues in background blur and virtual background filters on Android and iOS.
- Unrecognized ringing events are now ignored.
- [Android] Fixed a `NoSuchMethodError` crash on Android 5 and 6 (API 21–23).
- [iOS] `setCallConnected` and `endCall` now respect `configureAudioSession: false`, and `setCallConnected` no longer answers outgoing calls.
- [iOS] Fixed an outgoing call losing its options and `ActionCallStart` data when another call changed state while it was starting.
- [iOS] CallKit mute, hold, group and DTMF events now report the call's uuid unchanged instead of uppercased.
- [iOS] Fixed a held or resumed call toggling between held and active.
- [iOS] Fixed an error when decoding `ActionCallToggleGroup` after ungrouping a CallKit call.

## 1.7.2

### 🔄 Changed

- The `LivestreamPlayer` speaker button now mutes and unmutes the stream instead of switching between speaker and earpiece.
- `StreamLobbyView` now says "N people are in the call" instead of "N more people are in the call".
- `VideoFit.adaptive` now compares the video's orientation with the widget's instead of looking at the video alone. The video fills the widget when both are landscape or both are portrait, and is letterboxed when they differ.
- `stream_video` now requires `jose` 0.3.5+2 or newer.

### ✅ Added

- Added `RtcMediaDeviceNotifier.isAudioPlayoutPaused`, `audioPlayoutPausedChanges` and `isAudioPlayoutPauseSupported`.
- [Web] `RtcMediaDeviceNotifier.pauseAudioPlayout()` and `resumeAudioPlayout()` now work on web.
- Added `LivestreamPlayer.fullscreenVideoFit`, the fit used in fullscreen mode. It defaults to `VideoFit.adaptive`. Pass `VideoFit.cover` to restore the previous always-fill behaviour.
- Added `AudioConfigurationPolicy.defaultsToSpeaker`, which is `true` for the viewer policy. `AudioConfigurationPolicy.custom` takes an optional `defaultsToSpeaker`, which otherwise follows the base policy.
- `CallState.participantCount` and `anonymousParticipantCount` are set from the call's session as soon as it is fetched, instead of staying 0 until the first count update. Once you join, the SFU's counts still take over.

### 🐞 Fixed

- `LivestreamBackstageContent` and `StreamLobbyView` show the correct call's participant count for large calls.
- `LivestreamPlayer` fullscreen mode no longer crops a feed whose orientation differs from the player's, such as a landscape stream on a portrait phone. The feed is letterboxed instead, and still fills the player when both share an orientation.
- `CallState.endedAt` is now set when the call ends while you are joined or watching it.
- [iOS] Livestream viewers on `AudioConfigurationPolicy.viewer()` now hear the stream through the loudspeaker instead of the earpiece, whatever the call type's audio settings say. Headphones and Bluetooth devices still take priority, and an output picked with `Call.setAudioOutputDevice` still applies.
- [iOS] `Call.resumeAudio` now restores the audio output the call was using, such as the loudspeaker, instead of falling back to the earpiece.
- Changing the audio output device now uses the call's audio policy instead of the client-wide one.

## 1.7.1

### 🐞 Fixed

- A zoomed-in screen share stays subscribed while it is panned or partly pinched out.
- Fixed `unregisterDevice()` incorrectly trying to delete an APN device token when `registerApnDeviceToken` is `false`.

### ✅ Added

- [Android] Added `StreamLivestreamViewerService`, the foreground service for calls under `AudioConfigurationPolicy.viewer`.
- [Android] `StreamVideoFlutterBackground.startService` takes the `AndroidCallServiceKind` to start a call in.
- Added `AndroidCallServiceKind` and `AudioConfigurationPolicy.androidCallServiceKind`, which pick the Android foreground service a call runs in.

### 🔄 Changed

- [Android] `StreamCallService` no longer requests or declares the `mediaPlayback` foreground service type.
- [Android] On Android 14 and newer, a foreground service type is only requested while its `FOREGROUND_SERVICE_*` permission is declared, so unused ones can be removed with `tools:node="remove"`.
- [Android] A call with no permission-backed foreground service type runs as a `shortService` instead of failing to start.

## 1.7.0

### ✅ Added

- Added `CallParticipantsBuilder`, which builds from `Call.participantsStream`.
- Added `Call.participantsStream`, which emits the participant list at an interval that grows with the participant count.
- Added `CallPreferences.participantsThrottleIntervalResolver` to override that interval, or set it to `null` to emit every change. `DefaultCallPreferences` provides a default. If your app implements `CallPreferences` directly, add the getter to your implementation.

### 🔄 Changed

- `PartialCallStateBuilder` now reports partial state errors to `FlutterError.onError`.
- The iOS picture-in-picture view and the Android background service now update only when the participant list or notification options change, instead of on every call state emission.
- Participant list widgets now subscribe to `Call.participantsStream`, which is throttled by participant count.
- `StreamCallParticipants` and `StreamLivestreamHosts` no longer rebuild when an update leaves the rendered participants unchanged.
- `LivestreamContent` renders participants from `Call.participantsStream` instead of the raw call state.
- `LivestreamBackstageContent` only rebuilds when the participant count changes.
- `ToggleScreenShareOption` and the call controls of `StreamCallContent` no longer rebuild on local participant changes they don't use.
- [Android] Migrated the Android module to AGP's built-in Kotlin. The module no longer applies the Kotlin Gradle Plugin (KGP), whose application Android Gradle Plugin 9.0 removed. Apps on AGP 9 failed to build because of it.
- [Android] Replaced `kotlin-parcelize` with hand-written `Parcelable` implementations for the notification payloads. `kotlin-parcelize` is a Kotlin compiler plugin and does not run under built-in Kotlin: it applies without error but generates no `writeToParcel`, so `@Parcelize` classes fail to compile. Behaviour is unchanged.
- Increased minimum Flutter version to 3.44.0, which is required for the built-in Kotlin migration: from 3.44 Flutter applies the Kotlin Gradle Plugin to plugin modules that no longer declare it, keeping AGP 8 builds working.
- [Android] Added the Stream Maven repository (`https://stream-io-repo.com`) to the Android build repositories.
- `Call.partialState` now compares maps, sets and nested collections by their contents.
- `CallState` keeps its `ownCapabilities`, `blockedUserIds`, `custom`, `capabilitiesByRole` and `callMembers` instances when a call update leaves their contents unchanged.
- Reduced the cost of call updates in calls with many members.
- Stopped sending the deprecated raw WebRTC stats and input device lists in SFU stats reports.
- SFU participant events no longer emit a new call state when they leave every participant unchanged.
- Reduced the cost of participant state updates in large calls.
- `CallParticipantState.audioLevel` and `audioLevels` now hold at their last value while a participant is silent.
- `CallParticipantState.audioLevels` and `CallState.ringingMembers` now return unmodifiable lists, so call `.toList()` before sorting or otherwise mutating them.
- `CallState.localParticipant`, `otherParticipants` and `activeSpeakers` are now computed once per participant list instead of on every read, which keeps them cheap in calls with many participants.
- Simulcast layers are now announced to the SFU and bitrate-capped from the resolution the camera actually captures on iOS and Android, instead of the requested resolution. A camera that captures below the requested size, or at a different aspect ratio, no longer over-reports its layers or over-allocates their bitrate.
- `RtcMediaDeviceNotifier` now enumerates devices once per burst of device-change events, and calls made while an enumeration is running share its result instead of starting another one. The device list emitted by `RtcMediaDeviceNotifier.onDeviceChange` is now unmodifiable, so copy it with `.toList()` before sorting or otherwise mutating it.

### 🐞 Fixed

- Fixed `PartialCallStateBuilder` re-subscribing to the call state on every rebuild with an unchanged `selector`, and showing the previous selector's value after it changed.
- Fixed `PartialCallStateBuilder` throwing a cast error instead of surfacing a partial state error.
- Fixed `StreamCallParticipants` not applying a changed `sort` or `filter` until the participant list changed.
- Fixed a `Call.participantsStream` error reaching the zone uncaught instead of being logged.
- Fixed `LivestreamPlayer` calling `Call.join` again on each call status change while its automatic join was still in progress.
- Fixed `LivestreamPlayer` repainting the whole screen it is embedded in every second as the call duration updates.
- Fixed the call controls, livestream widgets and call screens re-subscribing to the call state each time their parent rebuilt.
- Fixed `Call.partialState` streams staying subscribed to the call state after their last listener cancelled.
- Fixed server-pinned participants being reordered on every pins event.
- Fixed `CallParticipantState.copyWithUpdatedAudioLevels` mutating the audio level history of the previous state.
- Fixed `Call.join` being rejected with "a call with the same cid is in progress" when called again while a join was in progress. A repeated call now returns the result of the join already in flight.
- Fixed leaving a call trying to stop noise cancellation when no audio processor is configured.
- Fixed leaving a call calling `removeTrack` on the publisher for received tracks, which failed and logged `sender is null` on every leave.
- [iOS/Android] Fixed camera video layers being announced in landscape while the phone is held upright.
- Fixed fast reconnect failing for participants who are not publishing any tracks, such as livestream viewers.
- Fixed video layers being given a `maxBitrate` of 0 when the SFU's publish option carries no bitrate, and an empty publish option dimension being used as the bitrate target instead of the 1280x720 default.

## 1.6.0

### ✅ Added

- Added support for end-to-end encryption. Calls can now be encrypted by configuring an `EncryptionManager` with `Call.setE2EEManager` prior to joining, or by specifying encryption at call creation using `StreamEncryptionSettings`. Supported on Android, iOS, and macOS. For implementation details and examples, refer to the [encryption guide](https://getstream.io/video/docs/flutter/guides/e2ee-encryption/).
- Added `CallPreferences.encryptionKeyResolver`, which supplies the key for calls your app does not join itself, such as those answered from a ringing notification. See the [documentation](https://getstream.io/video/docs/flutter/guides/e2ee-encryption/#ringing-calls) for details.
- [iOS] Added `ActionCallIncomingFailed` and `IncomingCallFailureReason` to notify when the system blocks showing an incoming call (e.g. due to Do Not Disturb or block list). Listen via `onRingingEvent<ActionCallIncomingFailed>`.
- [Android] Added a Telecom integration for the ringing flow, which registers ringing calls with the platform's [Telecom stack](https://developer.android.com/develop/connectivity/telecom). This gives the call proper audio focus and a place in the system call state, and lets it be answered or hung up from a paired watch, a car head unit or a Bluetooth headset. The incoming call notification and full-screen ringing UI are unchanged. It is on by default on Android 17 and above, where ringing from a push no longer works reliably without it, and off below that, so existing integrations are unaffected. Configure it with `AndroidPushConfiguration(telecom: TelecomPushConfiguration(...))`.

### 🔄 Changed

- Raised the minimum `dart_webrtc` to `1.8.2`, required for WebAssembly builds.

### 🐞 Fixed

- Fixed the call reconnect loop retrying without a delay or an escalation when an unexpected error was thrown before the reconnect strategy ran.
- [iOS] Fixed the CallKit provider configuration being lost when a VoIP push woke the app before any Dart code had run, which dropped the configured ringtone, icon and Recents behaviour on a cold start.
- [Android] Fixed the incoming call ringtone being silently muted on Android 17. The ringtone is now played from a `phoneCall` foreground service, which Android 17's background audio hardening requires for audio played while no activity is visible.
- Fixed an issue where `consumeIncomingCall` could create multiple `Call` instances for the same ringing flow, causing state conflicts and UI issues.
- [iOS] Fixed calls answered on the CallKit screen during a cold start or terminated state not being properly joined, or being incorrectly ended on the device. The SDK now reliably detects and joins answered calls in these scenarios.

## 1.5.0

### ✅ Added

- Added an optional `stopTrackOnMute` parameter to `ToggleMicrophoneOption`, passed through to `Call.setMicrophoneEnabled`. Set it to `false` to keep the audio track alive on mute — required on iOS/macOS for [speaking-while-muted detection](https://getstream.io/video/docs/flutter/ui-cookbook/speaking-while-muted/).
- [Web] Added `CallState.isWebAudioPlaybackBlocked`, which reports whether the browser's autoplay policy is blocking playback of remote audio. Observe it through `call.state` to show a "tap to enable sound" affordance the moment playback is blocked. Always `false` on every other platform.
- [Web] Added `RtcMediaDeviceNotifier.resumeWebAudioPlayback()`, which retries playback of the blocked remote audio elements. Call it from within a user gesture (e.g. a button tap) so the browser allows playback. A no-op on every other platform. Unrelated to the existing `resumeAudioPlayout()`, which unmutes playout paused via `pauseAudioPlayout()`.
- Speaking-while-muted detection (`SpeakingWhileMutedRecognition`) now works on iOS, macOS and web (previously Android-only). On iOS/macOS it requires muting with `stopTrackOnMute: false`. Check the [cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/speaking-while-muted/) for details and per-platform requirements.
- Added an optional `stopTrackOnMute` parameter to `Call.setMicrophoneEnabled`. The default (`true`, unchanged) stops and releases the audio track on mute; `false` keeps the track alive and sends silence instead. See the [documentation](https://getstream.io/video/docs/flutter/guides/camera-and-microphone/microphone-and-audio/) for the trade-offs.

### 🔄 Changed

- [Web] `RtcRemoteTrack.setSinkId` is now asynchronous (`Future<RtcRemoteTrack>` instead of `RtcRemoteTrack`) and throws when the browser cannot route the track to the requested device.
- [Web] `RtcRemoteTrack.stop` takes an optional `disposeWebAudioPlayer` flag (defaults to `true`, no effect on native). Pass `false` when the track may resume on the same transceiver, to keep its `<audio>` element and the selected output device.

### 🐞 Fixed

- [Web] Fixed remote audio staying silent for the rest of the call after the browser's autoplay policy blocked playback, or after an audio element paused on its own (for example when a Bluetooth headset switches profile as the microphone is unmuted). Playback is now started explicitly, watched, and retried with a backoff, instead of relying on the element's `autoplay` attribute and failing with no indication.
- [Web] Fixed the selected audio output device being lost when a remote participant unmuted.
- [Web] Fixed `Call.setAudioOutputDevice` reporting success when the browser rejected the device or did not support output selection at all.
- [Web] Fixed `Call.setAudioOutputDevice` leaving playback split across two output devices when one remote track rejected the switch. The switch is now attempted for every remote audio track, the tracks that accept it are updated, and the selection is only rejected when every track rejected the device.
- Fixed `RtcRemoteTrack.copyWith` dropping the `transceiver`, so a remote track lost it as soon as a copy was made — which on web happens every time an audio output device is applied to the track.
- [Web] Fixed the microphone not being published when Opus RED was enabled for the call, leaving the participant inaudible to everyone while their microphone still appeared active. Opus DTX and RED are no longer munged into the SDP. Both are negotiated by signalling them to the SFU with the published tracks.
- Fixed `Call.setAudioBitrateProfile` unmuting already-muted participants. Muted tracks now stay muted and update constraints on next unmute.
- Fixed `Call.suspendAudio()` resume unintentionally unmuting users who muted while audio was suspended. Resume now preserves mute state.

## 1.4.3

### 🐞 Fixed

- Fixed duplicate publisher tracks: concurrent enable/publish calls of the same type (e.g. a double camera enable racing the join flow) could create two senders for the same track type, which the SFU rejects with a forced rejoin loop. A publish now claims its `(trackType, publishOptionId)` before creating the sender, so a concurrent one reuses that sender instead of adding a second, and a repeated enable joins the media acquisition already in flight rather than opening the camera twice.
- Fixed the incoming call UI (CallKit on iOS) ringing for a call whose ringing flow was already resolved before the push was delivered.
- Fixed the publisher announcing a stale track `mid` after a renegotiation or publish retry. It's now resolved from the current peer-connection state so the SFU can reliably match the track to its media.
- Serialized remote-description and ICE-candidate handling so a candidate arriving mid-negotiation can no longer be dropped.
- Fixed an issue where republishing could reuse a cached publisher transceiver without renegotiating.
- Fixed a `FormatException` when sending requests if the application name (or other device/app info) contains non-ASCII characters. Values included in the `X-Stream-Client` header are now sanitized to valid header characters.

## 1.4.2

### ✅ Added

- Added `VideoFit.adaptive`, which picks between `cover` and `contain` based on the video's own orientation: landscape/square video fills the tile while portrait/tall video is letterboxed so the whole frame stays visible.
- [iOS] `Call.state.audioOutputDevice` now stays in sync with the active native audio route when the output changes outside of `Call.setAudioOutputDevice` (e.g. via the native route-selection UI, or when the system re-routes on device connect/disconnect).
- Added client-side call join telemetry (`ClientEventReporter`).

### 🔄 Changed

- Increased minimum Flutter version to 3.38.1.
- Participant video fit now defaults per-platform when not explicitly set: `VideoFit.adaptive` on web and desktop (so portrait feeds such as phone cameras are shown in full instead of being cropped) and `VideoFit.cover` on mobile. Set `videoFit` explicitly on `StreamCallParticipantThemeData` (or the renderer widgets) to override.

## 1.4.1

### 🐞 Fixed

- Fixed an issue where ringing a member during an ongoing call could prematurely end the call if they declined.
- Fixed an issue where a failed call accept attempt left the CallKit call active on iOS.
- Improved reconnect flow reliability: fixed several issues that could cause reconnection to stall or silently fail, including delayed disconnect detection on broken connections and reconnect strategy hints being dropped while a reconnect was already in progress.
- Fixed fast reconnect escalating to rejoin after every single failure regardless of attempt count or connection health. Escalation now follows the same backoff and strategy-promotion logic used by all other reconnect modes.
- Fixed `X-Stream-Client` header and SFU `ClientDetails` being sent with stale or incomplete device/app info.
- Fixed incoming calls being locally rejected after accept when the coordinator WebSocket event arrived before the HTTP response ([#1254](https://github.com/GetStream/stream-video-flutter/issues/1254)).
- Fixed an Android crash when the push notification `TransparentActivity` is recreated with a null intent action (e.g. after process death or restore from recents) ([#1256](https://github.com/GetStream/stream-video-flutter/pull/1256)).
- [Android] Fixed a crash in `TransparentActivity` when the activity is recreated with a null intent action (e.g. after process death or restore from recents) ([#1256](https://github.com/GetStream/stream-video-flutter/pull/1256)).

## 1.4.0

Each call now owns an isolated native `PeerConnectionFactory`. This fixes cross-call audio interference, sibling-call microphone capture loss, and noise cancellation failing to engage during lobby preview.

### ✅ Added

- Added `Call.ensureNativeFactory()`, which returns the per-call native `NativePeerConnectionFactory`. Use it to pin pre-join media (e.g. lobby-preview tracks created via `RtcLocalTrack.camera(nativeFactory: …)`) to the same factory the call uses after joining.
- Added a per-call `audioConfigurationPolicy` override on `DefaultCallPreferences`. It falls back to `StreamVideoOptions.audioConfigurationPolicy` when null.
- The publisher now respects the SFU `degradationPreference` for video quality, falling back to `maintain-framerate` when it is unspecified.

### 🐞 Fixed

- Fixed connection flickering that caused the rejoin flow to fail in some cases.
- Added safety nets and recovery for cases where the publisher connection fails to establish after a reconnection (e.g. the SFU answer is lost or ICE stays in the `new` state).
- Fixed sibling-call audio capture being silently broken when another concurrently active call ended (e.g. a 1:1 ringing call ending alongside a running livestream, or a previous ringing call ending before a new one was accepted).
- Fixed a sibling call's audio breaking when a ringing 1:1 call ended via `dropIfAloneInRingingFlow` (the remote party hung up first). `Call.end()` and `Call.leave()` now share a single `_disconnect` cleanup path.
- Made the audio processor teardown in `Call._clear` multi-call aware. The audio processor is owned by `StreamVideo` rather than by an individual `Call`, so disabling it during one call's teardown silently dropped noise cancellation on any other still-active call. `_clear` now stops the global processor only when no other active call is configured to use `NoiseCancellationSettingsMode.autoOn`.
- Fixed noise cancellation breaking on iOS after the rejoin reconnection flow.
- Fixed a potential iOS crash on call end when noise cancellation was active.
- [WASM] Fixed integer stats fields failing to parse, where JS numbers arrive as `double`.

### 🔄 Changed

- [iOS/Android] Each call now also owns an isolated native `AudioDeviceModule`. Previously, all calls shared the global ambient factory. This per-call isolation is what enables clean multi-call audio. Integrators building tracks directly should pass `nativeFactory: await call.ensureNativeFactory()` to the `RtcLocalTrack.*` constructors.

## 1.3.3

### 🐞 Fixed

- Fixed `TranscriptionSettingsResponse.fromJson` crashing with a null check error when the backend returns an empty string for the `language` field.

### 🔄 Changed

- Improved disconnect/reject reason propagation.

### ✅ Added

- Support server-side pinning on participant join. When the SFU sends `isPinned: true` on a `ParticipantJoined` event, the participant is now automatically pinned.
- Added `hintHighScaleLivestreamPublisher` parameter to `Call.join()` to allow marking the participant as publishing to a large audience.

## 1.3.2

### 🐞 Fixed

- Fixed `consumeAndAcceptActiveCall` auto-accepting incoming calls on Android when the user opens the app without pressing the Accept button on the notification. The method now only consumes calls that the user explicitly accepted.
- Fixed coordinator REST API calls failing permanently when the JWT token expires.
- Fixed iOS Picture-in-Picture window not dismissing when the call ends during PiP mode.
- Fixed `CallDiagnosticsContent` throwing `failed to call super.dispose` when the widget was disposed while awaiting stats subscription cancellation.

### 🔄 Changed

- Regenerated OpenAPI models to match the latest backend schema.
- Fixed broadcasting status updates not being wired through to call state.
- Updated conditional imports to support WASM.

### ⚠️ Deprecated

- `StreamHlsSettings.qualityTracks` (`List<String>`) is deprecated — use `StreamHlsSettings.qualities` (`List<StreamVideoQuality>`) instead.

### ✨ Refactor

- Refactored call control options to use `PartialCallStateBuilder` for reactive state updates instead of one-shot `call.state.value` reads.

## 1.3.1

### 🐞 Fixed

- Reverted iOS audio session release on call leave ([#1155](https://github.com/GetStream/stream-video-flutter/pull/1155)) due to reports of broken audio playout on some iOS sessions.
- Improved SFU join, recovery and migration logic to reduce failed joins with reconnect loops when joining full or shutting-down SFU
- Fixed race condition in `Call.join` when another connect is already in progress, with proper timeout handling.
- Fixed `consumeAndAcceptActiveCall` to ensure the coordinator WS is connected before consuming incoming calls during cold start.

## 1.3.0

### ✅ Added

- Added video moderation support by providing `VideoModerationConfig` in `CallPreferences`. Check [cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/call-moderation/) for more details.
- Added HiFi audio mode for high-fidelity scenarios such as live music, podcasts, and professional streaming. Use `SfuAudioBitrateProfile` to select an audio quality profile before joining a call:
  - `SfuAudioBitrateProfile.voiceStandard` – Standard voice (64 kbps, default)
  - `SfuAudioBitrateProfile.voiceHighQuality` – High-quality voice (128 kbps)
  - `SfuAudioBitrateProfile.musicHighQuality` – HiFi music mode (128 kbps, audio processing disabled)
- Added stereo playout (iOS and Android) and capture (Android only) support with new `audioConfigurationPolicy` in `StreamVideoOptions`. Includes predefined policies:
  - `AudioConfigurationPolicy.broadcaster()` – Mono playout with voice processing enabled (default)
  - `AudioConfigurationPolicy.viewer()` – Stereo playout with voice processing disabled, ideal for passive listeners
  - `AudioConfigurationPolicy.hiFi()` – Stereo capture and playout with voice processing disabled, ideal for hosts streaming high-fidelity audio
  - `AudioConfigurationPolicy.custom()` – Full control over platform-specific audio settings with optional `basePolicy` fallback
- Added `RtcMediaDeviceNotifier.reinitializeAudioConfiguration()` to switch audio configuration policy at runtime (must be called before starting a call).

See the [documentation](https://getstream.io/video/docs/flutter/guides/camera-and-microphone/high-fidelity-audio/) for details.

### ⚠️ Deprecated

- Deprecated `androidAudioConfiguration` in `StreamVideoOptions`. Use `audioConfigurationPolicy` instead.

### 🐞 Fixed

- Added handling for SFU `iceRestart` event — the client now correctly performs ICE restart and renegotiation when instructed by the SFU, improving fast reconnect reliability.
- Added PeerConnection SDP rollback on failed remote answer to prevent the publisher from getting stuck in an inconsistent signaling state.
- When `dropIfAloneInRingingFlow` is set to true in `CallPreferences` the call will now end when the last participant leaves the call.

## 1.2.4

### 🐞 Fixed

- [Web] Fixed an issue with call being stuck during Connecting state.

## 1.2.3

### ⚡ Performance

- Improved `call.leave()` performance

### ✅ Added

- Added `includesCallsInRecents` to iOS push configuration to control whether CallKit calls appear in Recents.

### 🐞 Fixed

- Fixed race condition where remote tracks could arrive before participant join events, causing track state to be lost.
- Improved reconnection reliability:
  - Added exponential backoff with jitter to fast reconnect attempts.
  - Fixed fast reconnect deadline check to correctly trigger fallback to rejoin.
  - Fixed network availability verification during subsequent fast reconnect attempts.
  - Added `reconnectReason` to reconnect details for sfu logs.
  - Fixed race condition where automatic ICE restart could interfere with fast reconnect, causing subscriber video to not recover.
- [iOS] Fixed audio session not being released when leaving a call, which prevented other audio packages from using the microphone.
- [iOS] Fixed CallKit event suppression to avoid repeated mute toggle loops.
- [Android] Fixed issues when accepting incoming calls from detached state (app exited via back button).
- [Android] Fixed incoming call notifications not showing when the app is in a detached state (e.g., after pressing the back button).
- [Android] Fixed video flickering in Skia renderer by scoping renderer keys with prefix and using stable participant-based keys.

## 1.2.2

### 🐞 Fixed

- [Android] Fixed WebSocket/WebRTC connections persisting after app is killed from recents. Foreground services now properly terminate and leave calls when the app task is removed.

## 1.2.1

### ✅ Added

- Added default sorting preset for Picture-in-Picture mode to prioritize the most relevant participant.

### 🐞 Fixed

- [Android] Fixed screen share notification tap not opening the app.
- [Android] Improved screen sharing foreground service reliability:
  - Added proper synchronization to ensure the foreground service is fully started before initiating media projection.
  - `startScreenSharingNotificationService` now returns a boolean indicating success/failure, preventing screen share attempts when the service fails to start.
- [iOS/macOS] Fixed crash when VoIP push is received before Flutter fully initializes from the terminated state.

## 1.2.0

### ✅ Added

- [Android] Added support for screen audio sharing. To enable it set `captureScreenAudio` to true in `ScreenShareConstraints`. See [documentation](https://getstream.io/video/docs/flutter/advanced/screen_sharing/#screen-audio-sharing) for more details.

### 🐞 Fixed

- Fixed unnecessary video filter reapplication when camera track is disabled.
- [Android] Fixed an issue where the camera freezes for person using screen sharing without PiP enabled.
- [Android] Fixed active foreground service not being started when notification permission is denied.

## 1.1.0

### ✅ Added

- Added `pipTrackPriority` parameter to `PictureInPictureConfiguration` to control whether screen sharing or camera track is preferred in PiP mode. When set to `camera`, the camera track is preferred, but screen share will still be shown as a fallback if the camera is disabled.
- Added multiple-host and screen sharing support in `LivestreamPlayer` and `LivestreamContent`.
  - New flags: `showMultipleHosts`, `layoutMode`, `screenShareMode`.
  - New builders: `livestreamHostsParticipantBuilder` and `livestreamHostsParticipantsFilter` to customize how hosts are selected and rendered.
- Added `videoFit` parameter in `LivestreamPlayer` to control contain/cover behavior when not in fullscreen.
- Livestream reconnect UI customization:
  - `LivestreamPlayer`/`LivestreamContent`: added `livestreamFastReconnectingOverlayBuilder` to customize the UI shown during fast reconnect.
  - `LivestreamContent`: `livestreamNotConnectedBuilder` provides `isMigrating`/`isReconnecting` flags to tailor messaging when not connected.
- Call screen reconnect UI customization:
  - `StreamCallContent`: added `callFastReconnectingOverlayBuilder` to render a custom overlay while fast reconnecting.
  - `StreamCallContent`: `callNotConnectedBuilder` now exposes `CallNotConnectedProperties` with `isMigrating`/`isReconnecting` to customize the not-connected/reconnecting view.

### 🐞 Fixed

- Fixed ANR (Application Not Responding) issue on Android that could happen when starting screen share service.
- Fixed crash on Android versions below API 31 when disabling Picture-in-Picture mode.

### ⚡ Performance

- Improved `call.join()` performance - reduced join time by optimizing WebRTC setup and deferring non-critical operations.
- Improved SFU allocation reliability.

## 1.0.2

🐞 Fixed

- Fixed incoming call timeout handling.
  - Use `streamVideo.observeCoreRingingEventsForBackground()` instead of `streamVideo.observeCallDeclinedRingingEvent()` in `firebaseMessagingBackgroundHandler` to support all necessary events.

## 1.0.1

### ✅ Added

- Added support for changing the camera target resolution during an ongoing call using the `call.setCameraTargetResolution()` method.

#### LivestreamPlayer Improvements

- Added support for Picture in Picture (PiP) mode, configurable via the `pictureInPictureConfiguration` parameter. For platform-specific setup, refer to the [documentation](https://getstream.io/video/docs/flutter/advanced/picture_in_picture/).
- Introduced the `joinBehaviour` parameter, allowing control over whether and when the `LivestreamPlayer` automatically connects the user to a call.
- Added the `showRecordingsWhenEnded` parameter to `LivestreamPlayer`, which enables you to show or hide the recordings list in the default livestream ended UI.
- Refactored `LivestreamPlayer` to leverage `call.partialState` for more efficient state management. New builder methods have been introduced to accommodate this change, and some previous builder methods are now deprecated.

## 1.0.0

### 🚧 Breaking changes

#### CallKit/Ringing

This release removes the dependency on `flutter_callkit_incoming`, resulting in several breaking changes to CallKit and ringing functionality:

- **CallKit/ringing configuration:** The initialization process is updated. Replace the `pushParams` parameter in `StreamVideoPushNotificationManager` with the new `pushConfiguration` field (`StreamVideoPushConfiguration`).
- **Parameter renaming:** The `nameCaller` parameter has been standardized and renamed to `callerName` across all relevant locations.
- **Removed properties:**
  - The deprecated `callerCustomizationCallback` and `backgroundVoipCallHandler` have been fully removed from `StreamVideoPushNotificationManager`.
  - The previously used `appName` field in `pushParams` has been removed as it was deprecated. On iOS, the app’s product name from build settings is now used instead.
- **API renames and type changes**
  - `onCallKitEvent` is now `onRingingEvent`
  - `observeCoreCallKitEvents` is now `observeCoreRingingEvents`
  - `observeCallAcceptCallKitEvent` is now `observeCallAcceptRingingEvent`
  - `observeCallDeclinedCallKitEvent` is now `observeCallDeclinedRingingEvent`
  - `observeCallEndedCallKitEvent` is now `observeCallEndedRingingEvent`
  - The `CallKitEvent` type is now `RingingEvent`

#### Video Filter

- The video filters feature, which enables blur and virtual backgrounds during calls, has been moved to a new package: `stream_video_filters`. To use video filters, add the package to your `pubspec.yaml` and update your relevant imports.

#### Deprecated members

- Removed deprecated APIs and parameters. Migrate as follows:
  - `StreamVideo.muteVideoWhenInBackground` → `StreamVideo.options.muteVideoWhenInBackground`
  - `StreamVideo.muteAudioWhenInBackground` → `StreamVideo.options.muteAudioWhenInBackground`
  - Default `StreamCallType()` constructor → `StreamCallType.defaultType()`
  - `Call.setParticipantPinned()` → `Call.setParticipantPinnedLocally()` (local-only pin)
  - Removed deprecated `startRtmpBroadcasts` parameter from `Call.goLive()`
  - Removed `localParticipant` parameter from `AddReactionOption` constructor
  - Removed multiple deprecated builder callbacks in favor of [callbacks that don't provide the state object](https://github.com/GetStream/stream-video-flutter/pull/983); corresponding state object parameters in affected widgets have been removed.
  - Deprecated `androidAudioAttributesUsageType` and `androidAudioAttributesContentType` parameters in `RtcMediaDeviceNotifier.handleCallInterruptionCallbacks()`

---

### 🍏 **Swift Package Manager (SPM)**

- Added Swift Package Manager (SPM) support for iOS.
  > [!IMPORTANT]  
  > Flutter's iOS SPM is experimental and disabled by default. You can enable it via `flutter config --enable-swift-package-manager`. Flutter will fall back to CocoaPods for plugins that don't support SPM. See the [Flutter SPM docs](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

### ✨ Improvements

- [Android] Significantly improved video filter performance, resulting in smoother frame rates during calls.

### ✅ Added

- Added `Call.ring()` to ring specific members of an existing call. Example: `call.ring(userIds: ['<userId>'], video: true)`. Sends a ringing/VoIP push to the users’ devices. Users must already be members - use `call.addMembers()` first if needed.
- Added `RtcMediaDeviceNotifier.pauseAudioPlayout()` / `RtcMediaDeviceNotifier.resumeAudioPlayout()` to mute and restore remote playback with platform-specific handling for iOS/macOS and Android.
- [Android] Enhanced interruption handling via `RtcMediaDeviceNotifier.handleCallInterruptionCallbacks()`.
- [Android] Added `RtcMediaDeviceNotifier.regainAndroidAudioFocus()` to request audio focus when it was lost without automatic regain.

### 🐞 Fixed

- [iOS] Resolved an issue in Picture in Picture where video tracks might remain disabled after returning the app to the foreground.
- [iOS] Addressed a problem where Picture in Picture was not exited properly if the call ended during PiP mode.
- [iOS] Fixed a bug where quickly backgrounding the app right after ending a call could still activate PiP mode.
- Resolved an issue that could cause the StreamVideo instance to be disposed prematurely before ringing events were fully processed when handling ringing notifications in the terminated state.

## 0.11.2

🐞 Fixed

- [Web] Fixed setting input audio/video device passed by `CallConnectOptions` as well as switching those devices during the call.
- [Web] Fixed changing the output audio device during the call.
- [Android/iOS] Fixed an issue where screen sharing was not stopped correctly when canceled via the system UI on Android or iOS.
- [iOS] Improved broadcast extension handling — the app now waits for the broadcast picker selection before actually starting screen sharing.
- Resolved an issue where the camera wouldn’t flip correctly if the back camera was selected initially.
- Fixed an issue where `callMembers` collection wasn't reflecting the actual members list after starting the call session.
- Fixed an issue with initials creation when multicharacter symbols were used in a user name.

✅ Added

- [Web] Added `checkIfAudioOutputChangeSupported()` to the `Call` class to check whether the browser supports changing the audio output device.

## 0.11.1

🔄 Changed

- The `byParticipantSource` participant sorting now accepts a list of sources. The default sorting for `speaker` and `livestream` presets now include other ingress sources.
- Updated the renderscript dependency on Android to support 16kb page size.

## 0.11.0

🚧 Build breaking changes

> **Important:** This release includes breaking changes for Android development.
>
> **Android Requirements:**
>
> - Minimum compileSDK 36
> - Android Gradle Plugin >=8.12.1
> - Gradle wrapper >=8.13
> - Kotlin 2.2.0

- Updated minimum Flutter version to 3.32.0
- Updated minimum supported Dart SDK version to 3.8.0

🚧 Breaking changes

- **`Call.stats` payload structure changed**
  - **Before:** `({ CallStats publisherStats, CallStats subscriberStats })`
  - **Now:** `({ PeerConnectionStatsBundle publisherStatsBundle, PeerConnectionStatsBundle subscriberStatsBundle })`
  - The record field names and element types have changed to provide more detailed WebRTC statistics

- **Stats-related fields removed from `CallState`**
  - Removed: `publisherStats`, `subscriberStats`, `latencyHistory`
    - For periodic WebRTC stats: Use `call.stats` stream
    - For latest aggregated metrics: Use `call.statsReporter?.currentMetrics`

- **Dependency updates**
  - Updated most dependencies to their latest versions to ensure compatibility and security

✅ Added

- New `call.statsReporter` property provides access to `currentMetrics`
- Battery level tracking now available via `call.statsReporter?.currentMetrics`
- Device thermal status monitoring for better call quality optimization

🔄 Changed

- `Call.stats` record field names and types updated as noted in breaking changes section

🐞 Fixed

- Fixed leave call operation failures when parsing custom data encounters issues
- [Android] Fixed custom Android audio configuration application for participants joining calls
- [Android] Fixed video rendering issue where background textures were incorrectly blended with video content on devices using Impeller rendering engine

## 0.10.4

✅ Added

- Extended `CallParticipantState` with `participantSource`. This indicates the participant's source channel (e.g., WebRTC, RTMP, WHIP) and can be used in filtering and sorting criteria.
- Livestream sorting preset now prioritises RTMP sources in layout sorting.
- Automatic SFU-driven pausing of inbound video to save bandwidth and prevent visual artifacts:
  - New `SfuClientCapability.subscriberVideoPause` (on by default). Control via `Call.enableClientCapabilities()` / `Call.disableClientCapabilities()`.
  - New `SfuInboundStateNotificationEvent` notifies when inbound tracks are paused or resumed.
  - `CallParticipantState.pausedTracks` and `CallParticipantState.isTrackPaused()` let you check which tracks are currently paused.
- Added capability to remove a participant from a call via `call.kickUser()`. Requires the `kick-user` permission.

🐞 Fixed

- Multitasking camera on iOS is now enabled only once and kept enabled. This fixes potential errors when quickly toggling camera.

## 0.10.3

🐞 Fixed

- Handled SFU stats reporting failures gracefully

✅ Added

- Added option to configure android audio configuration when initializing `StreamVideo` instance by providing `androidAudioConfiguration` to `StreamVideoOptions`.

## 0.10.2

✅ Added

- Added support for setting video filters before the video track is created by listening for local participant state changes and applying the filters once the video is enabled.
- Added support for setting video filters on a specific video track before the local participant is available — useful for scenarios like lobby previews with a temporary video track.
- Introduced the `reconnectTimeout` option in `CallPreferences`, allowing you to set the maximum duration the SDK will attempt to reconnect to a call before giving up.

🔄 Changed

- Deprecated `callRejoinTimeout` in `RetryConfig`, instead added `networkAvailabilityTimeout` to `CallPreferences` to control how long the SDK waits for network connectivity to be restored during reconnection attempts before timing out.

🔄 Dependency updates

- Updated `flutter_callkit_incoming` dependency to version 2.5.7. That version contains Android 14 compatibility fixes for ringing notifications and lock screen handling.

🐞 Fixed

- (Android) CircleTransform Argument type mismatch on Bitmap.Config?
- Sorting of participants after screen sharing stopped.
- Fixed an issue where video filters were cleared after toggling the camera.
- (Windows) Fixed `DtlsSrtpKeyAgreement` audio constraint parameter mapping

## 0.10.1

🐞 Fixed

- (iOS) Fixed Picture-in-Picture (PiP) issue where remote participants joining during active PiP mode would not have their video tracks displayed properly.
- (iOS) Fixed a visual issue where the Picture-in-Picture view displayed an empty container when participant name and microphone indicator settings were disabled.
- Fixed an issue where the last reaction was removed too fast when a user sends multiple reactions quickly after each other.
- Fixed an issue where toggling camera enabled quickly could cause AVCaptureMultiCamSession to crash.
- Fixed an issue where the default camera selection would occasionally be incorrect even when properly configured.
- Fixed an issue where changing the audio input device while muted from the start of a call would not apply the new device when unmuting. The selected device will now be correctly set upon unmuting.

✅ Added

- Added support for customization of display name for ringing notifications by providing `display_name` custom data to the call. See the [documentation](https://getstream.io/video/docs/flutter/advanced/incoming-calls/customization/#display-name-customization) for details.

## 0.10.0

🚧 (Android) Picture-in-Picture (PiP) Improvements - Breaking Change

- **Simplified Setup:** Introduced `StreamFlutterActivity` - extend it instead of `FlutterActivity` for automatic PiP support.
- **Automatic Activation:** PiP now triggers automatically when users press home button or background the app during calls.
- **Fixed Overlay Issues:** PiP view can no longer be overlapped by other widgets and will always display the correct video layout.
- **Migration Required:** In your `MainActivity`, remove the manual `onUserLeaveHint()` implementation and extend the MainActivity with `StreamFlutterActivity`. Previously required manually calling `PictureInPictureHelper.enterPictureInPictureIfInCall(this)` - now handled automatically.
- **Removed Deprecated Methods:** Removed the deprecated `setPictureInPictureEnabled` method from `StreamVideoFlutterPlatform`, `StreamVideoFlutterBackground`, and `MethodChannelStreamVideoFlutter` classes, and the deprecated `enterPictureInPictureIfInCall` method from `PictureInPictureHelper` (Android). PiP is now handled automatically by `StreamPictureInPictureAndroidView`.

🔄 Partial State Updates:

For a more detailed explanation check [the dedicated documentation](https://github.com/GetStream/stream-video-flutter/blob/main/packages/stream_video_flutter/doc/partial_state_update_changes.md).

- Added `call.partialState` for more specific and efficient state updates.
- Added callbacks in `StreamCallContainer`, `StreamCallContent`, `StreamIncomingCallContent`, and others that no longer return a state.
  By (only) using these callbacks the root widgets will use more efficient partial state updates.
- Added `PartialCallStateBuilder` to help with making widgets that depend on `partialState`.
- Deprecated old callbacks

✅ Added

- Added `setMirrorVideo` method to `Call` class to control video mirroring for participants.
- Added `maxParticipantsExcludeOwner` and `maxParticipantsExcludeRoles` to Call limits settings, providing finer control over participant limits by allowing exclusion of call owners and specific roles from the maximum count.

🐞 Fixed

- Improved SFU error handling in Call flow and disconnect reason handling. The disconnected call state now accurately reflects the original cause of disconnection.
- Fixed an issue where rejecting a ringing call on one device would incorrectly end the call for all already connected participants.
- Enhanced fast reconnect mechanism with improved PeerConnection issue detection and recovery. The system now attempts multiple fast reconnects before falling back to a full call rejoin.
- Fixed simulcast video quality by correcting resolution calculations and layer selection for optimal video track display.
- Fixed an edge case where a call with the same CID as an incoming call is also an outgoing call to ensure the same Call instance is used.

## 0.9.6

✅ Added

- Added `handleCallInterruptionCallbacks` method to `RtcMediaDeviceNotifier` that provides an option to handle system audio interruption like incoming calls, or other media playing. See the [documentation](https://getstream.io/video/docs/flutter/advanced/handling-system-audio-interruptions/) for details.
- Improved the Picture-in-Picture (PiP) implementation for video calls
  - (iOS) Shows participant avatar instead of black screen when video track is disabled.
  - (iOS) Added overlay with participant name, microphone indicator and connection qualit indicator.
  - (iOS/Android) Added `sort` in `PictureInPictureConfiguration` that enables customization of PiP participant selection.

🐞 Fixed

- Fixed the handling of user blocking event to disconnect the blocked user with a proper reason.

## 0.9.5

✅ Added

- Introduced `extendBody` parameter in `StreamCallContent` that extends the participants view to the bottom edge of the scaffold when enabled.
- Introduced `allowMultipleActiveCalls` option in `StreamVideoOptions` enabling support for concurrent active calls. See the [documentation](https://getstream.io/video/docs/flutter/advanced/multiple-simultaneous-calls-support/) for details.

🐞 Fixed

- Enhanced permission update handling to only process events targeting the current user.
- Improved audio output device selection to prioritize external audio devices during call connection.

## 0.9.4

🐞 Fixed

- Resolved an issue where the screen share track would disappear when zoomed in.
- Fixed screen sharing layout issues on wide screens.
- Fixed `ScreenShareCallParticipantsContent` with Spotlight view on very wide windows.

✅ Added

- Introduced new builder parameters to `LivestreamPlayer` for enhanced customization:
  - `videoRendererBuilder`: Build a custom video renderer.
  - `videoPlaceholderBuilder`: Build a placeholder for the video renderer.
  - `livestreamHostsUnavailableBuilder`: Customize the UI when a livestream is connected but no hosts have video enabled.
  - `livestreamNotConnectedBuilder`: Customize the UI when the livestream is not connected.

## 0.9.3

✅ Added

- Introduced `callDurationStream` to the `Call` class. A `Stream<Duration>` that emits the current call duration.
- Added `createdByUser` property to the `CallState` for better tracking of the initiating user.
- Added `livestreamControlsBuilder` parameter to `LivestreamPlayer` allowing customisation of controls panel.

🐞 Fixed

- Resolved an issue where participants’ tracks would briefly disappear ("blink") or change location when many participants are in the call.
- Fixed a bug where subsequent screen sharing sessions did not end properly when terminated via the browser UI.

## 0.9.2

🐞 Fixed

- Fixed issue with the user feedback collection endpoint.

✅ Added

- Added `ring`, `audio`, `video`, `screenshare`, `session` and `frameRecordings` settings to `Call.getOrCreate()` method.
- Added `members` list parameter to `Call.getOrCreate()` method to allow assigning roles when creating a call.
- Added `session` and `frameRecordings` settings to `Call.update()` method.

🔄 Updated

- Updated `LivestreamPlayer` widget with a refreshed look and feel. Added `livestreamEndedBuilder` and `livestreamBackstageBuilder` for enhanced configuration options.

## 0.9.1

✅ Added

- Introduced camera focus and zoom control features:
  - New `Call.setZoom()` method to adjust the camera’s zoom level.
  - New `Call.focus()` method for setting focus and exposure points on the camera.

🐞 Fixed

- [Android] Fixes the device orientation detection when screen-sharing on some Android devices.
- Addressed minor bugs and improved performance.

## 0.9.0

✅ Added

- Introducing noise cancellation support to enhance call audio quality. Implement this feature easily by following our [documentation](https://getstream.io/video/docs/flutter/guides/noise-cancellation/).
- Added `networkMonitorSettings` to `StreamVideoOptions` for configuring network monitoring, including customization of test URLs for connection checks.

🚧 (Breaking Changes)

- Enhanced the `onCallDisconnected` callback in `StreamCallContainer` to include a `CallDisconnectedProperties` parameter with detailed disconnection reason information.
- Improved `setScreenShareEnabled` method in `CallSession` class to return the screen sharing track.
- Relocated `callPreferences` property from `CallStateNotifier` to `CallState` for better state management.
- Increased minimum platform requirements
  - **Android:** Minimum SDK 21 (Android 5.0 Lollipop)
  - **iOS:** iOS 14.0 or higher

🐞 Fixed

- Enhanced fast reconnect flow for more reliable connection recovery during network interruptions.
- Resolved an issue where video tracks weren't properly subscribed when participants joined calls.
- Fixed multi-device support to properly handle when the same user joins from multiple devices.
- Corrected screen sharing source switching when changing between multiple sources.
- Fixed a bug where `CallPreferences` could be ignored when accepting a ringing call.
- (Android) Resolved compatibility issues with `battery_plus` plugin on older Android devices.
- (Web) Fixed screen sharing termination when using browser UI controls to stop sharing.
- (iOS) Synchronized CallKit microphone mute state with the actual call mute state.

## 0.8.4

🐞 Fixed

- (iOS) Fixed an issue where Picture-in-Picture (PiP) would not stop when bringing the app back to the foreground.

🔄 Changed

- Updated the `device_info_plus` dependency to support a wider range of versions and resolve potential conflicts.
- Deprecated the `setParticipantPinned()` method in the `Call` class — use `setParticipantPinnedLocally()` instead.
- Replaced the `isPinned` parameter in `CallParticipantState` with a `pin` object, which now differentiates between local and remote pinning.

✅ Added

- Introduced a `membersLimit` parameter in the `getOrCreate()` and `join()` methods of the `Call` class to limit the number of members included in the response.
- Added `setParticipantPinnedForEveryone()`, allowing users with the required permissions to pin participants for all. The `setParticipantPinned()` method has been replaced with `setParticipantPinnedLocally()`, which, as before, only pins participants locally.

🔄 Changed

- Update stream_webrtc_flutter and device_info_plus dependencies

## 0.8.3

✅ Added

- Introduced `CallParticipantState.audioLevels`, which stores the last 10 audio levels of a participant.
- Added `CallState.activeSpeakers` to retrieve a list of currently active speakers.
- Enhanced `observeCoreCallKitEvents()` in `StreamVideo` with a new `CallPreferences? preferences` parameter, allowing for configuration of the accepted call.
- Implemented localization support for the SDK's UI components. See the [documentation](https://getstream.io/video/docs/flutter/localization/) for details.
- Added the ability to customize the screen share selector on desktop devices. See the [updated documentation](https://getstream.io/video/docs/flutter/advanced/screen_sharing/) for details.

🐞 Fixed

- Resolved various issues related to screen sharing on desktop devices.

## 0.8.2

✅ Added

- Added `CallPreferences? preferences` parameter to `consumeIncomingCall()` method in `StreamVideo` to make it possible to configure the consumed call.

🐞 Fixed

- Fixed remote participant roles array being empty after joining the call.
- Fixed and issue with `thermal` package throwing exception on Android 9 and lower.

## 0.8.1

✅ Added

- Introduced the `onCallDisconnected` callback in `StreamCallContainer`, enabling customization of the default behavior, which invokes `Navigator.pop` upon call disconnection.
- Made `registerDevice()` and `unregisterDevice()` methods publicly available in `PushNotificationManager`.

## 0.8.0

- Updated minimum Flutter version to 3.27.4
  - Note: If you updated Flutter version and are using `flutterfire_cli` for push notifications you might need to reactivate it by running: `dart pub global activate flutterfire_cli`.

✅ Added

- Introduced `disposeAfterResolvingRinging()` and `consumeAndAcceptActiveCall()` methods in `StreamVideo` to simplify the ringing flow implementation.
  - Refer to the updated [Incoming Call Documentation](https://getstream.io/video/docs/flutter/advanced/incoming-calls/overview/) or the [Ringing Tutorial](https://getstream.io/video/sdk/flutter/tutorial/ringing/) for more details.

🔄 Changed

- Deprecated the `backgroundVoipCallHandler` parameter in `StreamVideoPushNotificationManager`, as it is no longer required for iOS ringing to function in a terminated state.

🐞 Fixed

- Center alignment of buttons in `StreamLobbyVideo` to support more screen sizes.
- **(Windows/Linux)** Fixes compilation issues caused by `stream_webrtc_flutter` package.

🚧 (Breaking) Picture-in-Picture (PiP) Improvements & Fixes

- **Fixed:** PiP not working on Android 15.
- **Fixed:** PiP not displaying other participants' screen sharing.
- **Added support for iOS 18 Multitasking Camera Access changes.** From **iOS 18**, you can easily enable camera usage while the app is in the background (e.g., for PiP). Refer to [Picture in Picture documentation](https://getstream.io/video/docs/flutter/advanced/picture_in_picture/) for details.
- Added `disablePictureInPictureWhenScreenSharing` configuration option to `PictureInPictureConfiguration`. When **true** (default), PiP is disabled if the local device is screen sharing.
- ❗ Breaking Change: `ignoreLocalParticipantVideo` parameter in `IOSPictureInPictureConfiguration` is replaced by `includeLocalParticipantVideo`. By default, local video **is enabled** and will appear in PiP mode if the iOS device supports **Multitasking Camera Access**.
- ❗ Breaking Change: `ignoreLocalParticipantVideo` parameter in `StreamPictureInPictureUiKitView` is also replaced by `includeLocalParticipantVideo`.

## 0.7.2

🐞 Fixed

- Resolved an issue where accepting a second call while already on a call would not open the call screen correctly. [#840](https://github.com/GetStream/stream-video-flutter/pull/840) and [#834](https://github.com/GetStream/stream-video-flutter/pull/834)
- **(Web)** Fixed web compilation issues. [#832](https://github.com/GetStream/stream-video-flutter/pull/832)
- **(Web)** Addressed an issue where `battery_plus` and `thermal` packages were erroneously called on web. [#837](https://github.com/GetStream/stream-video-flutter/pull/837)
- **(iOS)** Fixed an issue where Picture-in-Picture mode was not ended when the call ended. [#840](https://github.com/GetStream/stream-video-flutter/pull/840)
- **(iOS)** Resolved an issue where CallKit calls sometimes were not terminated when the Stream call ended. [#840](https://github.com/GetStream/stream-video-flutter/pull/840)
- **(iOS)** Fixed a missing app icon on the CallKit screen when the app was in a terminated state. [#841](https://github.com/GetStream/stream-video-flutter/pull/841)

🔄 Changed

- Deprecated the `handleVoipPushNotification()` method in the `StreamVideo` class. Use `handleRingingFlowNotifications()` instead.

## 0.7.1

🐞 Fixed

- Resolved an issue where media tracks were not being disabled or enabled correctly. [#828](https://github.com/GetStream/stream-video-flutter/pull/828)
- Fixed a problem causing anonymous users to fail when connecting and joining calls. [#827](https://github.com/GetStream/stream-video-flutter/pull/827)

## 0.7.0

🚧 Breaking changes

- The package is now compatible with Gradle 8. The minimum required Java version is now 17. [#820](https://github.com/GetStream/stream-video-flutter/pull/820)
- Updated the `flutter_callkit_incoming` package to version 2.5.0, which also requires Java 17. [#820](https://github.com/GetStream/stream-video-flutter/pull/820)
- The `resolution` parameter of `Call.setPreferredIncomingVideoResolution()` method changed type from `VideoResolution` to `VideoDimension`.
- The `Call.onPermissionRequest` callback changed the event type passed as an argument from `CoordinatorCallPermissionRequestEvent` to `StreamCallPermissionRequestEvent`

✅ Added

- Added out-of-the-box support for blur background filters and image filters. As well as the option to create custom video filters. For complete documentation of those features please check [here.](https://getstream.io/video/docs/flutter/advanced/apply-video-filters/) [#799](https://github.com/GetStream/stream-video-flutter/pull/799)
- Added support for Closed Captions. [#796](https://github.com/GetStream/stream-video-flutter/pull/796)
  - Listen to the `Call.closedCaptions` stream to overlay captions during your call.
  - Use `CallPreferences` to configure:
    - `closedCaptionsVisibilityDurationMs` for controlling how long captions are displayed.
    - `closedCaptionsVisibleCaptions` for managing the number of captions in the display queue.
  - Easily enable or disable captions with the `ToggleClosedCaptionsOption` widget.
  - Learn More:
    - Check the [guide](https://getstream.io/video/docs/flutter/closed-captions/) for integration steps.
    - Explore the [cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/closed-captions/) for UI tips.
- Dynamic codec negotiation during calls. [#811](https://github.com/GetStream/stream-video-flutter/pull/811)

🐞 Fixed

- Fixed issues when ending the call while in Picture in Picture mode on Android. [#822](https://github.com/GetStream/stream-video-flutter/pull/822)
- Fixes rejecting ringing call when CallEnd, instead of CallDecline, event is triggered by CallKit during ringing. [#824](https://github.com/GetStream/stream-video-flutter/pull/824)

## 0.6.1

- Updated minimum Flutter version to 3.24.5

✅ Added

- Added the `call.collectUserFeedback()` method which allows users to send call quality rating. These ratings are visible on the Dashboard and are aggregated in call stats for easy tracking. For a sample implementation, please refer to the [documentation](https://getstream.io/video/docs/flutter/user-rating/).
- Added device thermal status reporting to better optimize call quality.
- Added the `StreamVideoPushNotificationManager.ensureFullScreenIntentPermission()` method. This resolves an issue on some Android 14 devices where full-screen notifications would not appear due to missing permissions.
  You can now invoke this method to show a settings screen, allowing users to enable the required permission if it's not already enabled.

🐞 Fixed

- Resolved an issue where CallKit calls would not connect when accepted while the screen was locked.
- Fixed a bug where the Android foreground service would not stop when the app was killed, keeping the call connection active.

## 0.6.0

This release introduces a major rework of the join/reconnect flow in the Call class to support Reconnect V2, enhancing reconnection handling across various scenarios. Most updates are within the internals of the Call class, though some changes are outward-facing, including a few breaking changes.

🔄 Changed

- `Call.reject()` method will now always call `Call.leave()` method internally.

🚧 Breaking changes

- Removed the deprecated `Call.joinLobby()` method.
- The `maxDuration` and `maxParticipants` parameters of `Call.getOrCreate()` are now combined into the `StreamLimitsSettings? limits` parameter.

🔄 Dependency updates

- Updated Firebase dependencies to resolve Xcode 16 build issues.

✅ Added

- Added the `registerPushDevice` optional parameter (default is `true`) to the `StreamVideo.connect()` method,allowing the prevention of automatic push token registration.
- Added `participantCount` and `anonymousParticipantCount` to `CallState` reflecting the current number of participants in the call.
- Introduced the `watch` parameter to `Call.get()` and `Call.getOrCreate()` methods (default is `true`). When set to `true`, this enables the `Call` to listen for coordinator events and update its state accordingly, even before the call is joined (`Call.join()`).
- Added support for `targetResolution` setting set on the Dashboard to determine the max resolution the video stream.
- Introduced new API methods to give greater control over incoming video quality. `Call.setPreferredIncomingVideoResolution()` allows you to manually set a preferred video resolution, while `Call.setIncomingVideoEnabled()` enables or disables incoming video. For more details, refer to the [documentation](https://getstream.io/video/docs/flutter/manual-video-quality-selection/).

🐞 Fixed

- Automatic push token registration by `StreamVideo` now stores registered token in `SharedPreferences`, performing an API call only when the token changes.
- Fixed premature ringing termination issues.
- Resolved issues where ringing would not end when the caller terminates the call in an app-terminated state.
- Fixed issue with call not ending in some cases when only one participant is left and `dropIfAloneInRingingFlow` is set to `true`.

## 0.5.5

🐞 Fixed

- Migrated from `internet_connection_checker` to `internet_connection_checker_plus` due to [license issues](https://github.com/github/dmca/blob/master/2024/09/2024-09-04-internet-connection-checker-plus.md).
- `callAppBarBuilder` in `StreamCallContent` can now return null in order to hide the app bar.
- `backgroundColor` field in `StreamCallControls` is now correctly applied.

## 0.5.4

🐞 Fixed

- Fixed an issue where active call foreground service was recreated after being stopped when ringing call was declined and in-app incoming screen was displayed.

🚧 Breaking changes

- The regular push notification handling has been removed from iOS, providing more control over the implementation. VoIP push notifications will continue to be handled as before. For more details, refer to the [documentation](https://getstream.io/video/docs/flutter/push-notifications/).

- Dependency updates
  - **Flutter SDK** constraint updated to >=3.22.0 (**Dart SDK** to >=3.4.0 <4.0.0)
  - **internet_connection_checker** updated from ^1.0.0+1 to ^2.0.0
  - **rxdart** updated from ^0.27.7 to ^0.28.0
  - **web** updated from ^0.5.1 to ^1.0.0
  - **web_socket_channel** updated from ^2.4.0 to ^3.0.1
  - **firebase_core updated** from ^2.15.1 to ^3.4.0
  - **firebase_messaging** updated from ^14.5.0 to ^15.1.1
  - **share_plus** updated from ^7.1.0 to ^10.0.2
  - **json_annotation** updated from ^4.8.0 to ^4.9.0

## 0.5.3

🐞 Fixed

- Improved video quality for a smoother experience.
- Resolved an issue where the participant's state showed an empty roles list.
- Fixed a bug that caused the CallKit ringing notification to continue after a call was accepted.

## 0.5.2

🐞 Fixed

- Fixed CallKit integration on iOS when app is in a terminated state. It now correctly openes the app when the call is accepted.
- Fixed `onLeaveCallTap` callback in `StreamCallContent`. It's now correctly handled.
- (Android) Prevented the app from crashing when microphone permission is not granted and actove call foreground services is started. The service will now not start if no permission is granted.
- (Android) Marked the active call notification channel's lockscreen visibility as public to ensure it shows when the Android device is locked.

🔄 Changed

- `SortParam` changed to `SortParamRequest` in `queryMembers()` method inside `Call` and `StreamVideo` class

## 0.5.1

✅ Added

- Added `backstage` parameter to `call.getOtCreate()` method with backstage settings. For more information, refer to the [documentation](https://getstream.io/video/docs/flutter/joining-and-creating-calls/#backstage-setup)
  - Ability to join call in advance with `joinAheadTimeSeconds` parameter (part of `StreamBackstageSettings`)
- Added `startsAt` parameter to `call.getOtCreate()` method
- Added `maxDuration` and `maxParticipants` parameters to `call.getOtCreate()` method
- Added `video` parameter to `call.getOtCreate()`, `call.getCall()` and `call.join()` methods. This parameter is used to distinguish between audio-only and video calls for ringing purposes.
  - ❗Important❗ the `video` parameter is `false` by default. If you want your call to be treated as a video call while ringing set it to `true`.
- Added `streamVideo` paramter to `StreamLobbyView` and `StreamLobbyVideo` widgets provide a custom `StreamVideo` instance.

🐞 Fixed

- Fixed reaction dismissal: Sent and received reactions are now correctly dismissed after a 5-second timeout (configurable in `CallPreferences`).
- Fixed the cancel button behavior in the screen-sharing notification on Android. It will now correctly stop the screen-sharing process.
- Fixed the issue with the cancel button in the call-in-progress notification was not stopping the call.
- Fixed the connection quality updates for other call participants.
- Fixed an issue where declining a ringing call when the app was in a terminated state did not stop the ringing on the caller's end.

## 0.5.0

✅ Added

- Picture in Picture (PiP) is now also supported on iOS. For more information, refer to the [documentation](https://getstream.io/video/docs/flutter/advanced/picture_in_picture/)

🐞 Fixed

- Fixed an issue where the microphone was being muted when the app was running in the background on Android versions greater than 14.

🚧 Breaking changes

- The implementation of `BroadcastSampleHandler`, used for `broadcast` screen-sharing mode on iOS is now moved from `stream_video_flutter` package to a separate [stream_video_screen_sharing](https://pub.dev/packages/stream_video_screen_sharing) package.
  Migration steps:

* Add `stream_video_screen_sharing` dependency to your `pubspec.yaml` file
* Replace the import in `SampleHandler.swift` file from `stream_video_flutter` to `stream_video_screen_sharing`
* Replace the dependancy added to the extension target in `Podfile` file from `stream_video_flutter` to `stream_video_screen_sharing`

For complete screen-sharing guide please refer to the [documentaiton](https://getstream.io/video/docs/flutter/advanced/screen_sharing/)

- Previously deprecated `String` `type` parameters in `makeCall()` and `getCallRingingState()` methods are now removed. Use `StreamCallType` `callType` parameter now.
- Previously deprecated `events` and `coordinatorEvents` streams are now removed from `Call` class. Use `callEvents` instead.

## 0.4.4

✅ Added

- Added `watch` parameter to `StreamVideo.queryCalls()` method, allowing you to subscribe to queried call events. For more information, refer to the [documentation](https://getstream.io/video/docs/flutter/querying-calls/).
- Introduced `listRecordings()` to `StreamVideo` object, enabling you to query call recordings using a provided call CID.

🔄 Changed

- The default constructor for `StreamCallType` is now deprecated. Instead, use the `StreamCallType.defaultType()` factory constuctor.

🐞 Fixed

- Improved the quality of screen sharing. It now correctly respects the parameters set in `ScreenSharingConstraints` to adjust the quality.
- The `FloatingViewAlignment` enum is now properly exported in the `stream_video_flutter` package.

## 0.4.3

🐞 Fixed

- Fixed reconnection flow.
- Fixed compilation errors on web.
- Fixed screen-sharing not working on some versions of Android.
- Fixed accepting incoming call during another call (or outgoing call).
- Fixed CallKit incoming push label and Android accept call button icons for audio-only calls.

✅ Added

- Added support for missed calls. Push notifications and `CallMissedEvent` event will be sent now when the user misses the call.
- Added support for call transcription [check transcription cookbook](https://getstream.io/video/docs/flutter/ui-cookbook/transcriptions/)
  - Added `startTranscription()`, `stopTranscription()` and `listTranscriptions()` methods to `Call` class.
- Added option to take a screenshot during the call [check screenshot documentation](https://getstream.io/video/docs/flutter/screenshots/)
  - Added `takeScreenshot()` method to `Call` class.
- Added `recordingExternalStorage` optional param to `call.startRecording()` method.
- Added `requestScreenSharePermission()` method to `Call` class that ensures correct permissions are given for screen-sharing on Android.

🔄 Changed

- Changed `role` member to `roles`, to reflect the possibility of the user having multiple roles, in `CallParticipantState` and `CallMember`.
- Changed `SortParamRequest` to `SortParam`.

🔄 Changed some of the signatures

- `listRecordings()` method in PermissionsManager doesn't require `sessionId` param now.
- `setParticipantPinned()` method in `Call` and `CallSession` now requires `sessionId`, `userId`, and `pinned` params instead of `SetParticipantPinned` action.
- `updateViewportVisibility()` method in `CallSession` now requires `visibilityChange` param instead of `UpdateViewportVisibility` action.
- `setSubscriptions()` and `updateSubscription()` methods in `CallSession` now require a list of `subscriptionChanges` param instead of a list of `SetSubscription` actions.
- Added optional `reason` param to `reject()` method in `Call` class.

Removed

- Removed `updateSubscriptions` method from `Call`.

## 0.4.2

✅ Added

- Added `ClientDetails` to SFU's `join` request.

🐞 Fixed

- Tweaked SFU events handling to ensure there is no gap in handling them.
- Fixed camera and microphone toggling on incoming/outgoing screen.
- Fixed screen sharing not working when camera track was enabled.
- Fixed issues with video freezing sometimes.

## 0.4.1

🚧 Build breaking changes

- Bumped `connectivity_plus` dependency to `6.0.3`

> Note, that this changes the plugin requirements:
>
> - compileSDK 34 for Android part
> - Java 17 for Android part
> - Gradle 8.4 for Android part

🐞 Fixed

- Added foreground service type to service declaration in AndroidManifest

## 0.4.0

🚧 Breaking changes

- Updated minimum supported dart SDK version to `3.3.0` (which requires min Flutter SDK `3.19.0`)

- Updated `flutter_webrtc` to 0.10.4

🐞 Fixed

- Fixed an issue where subscriber offer events might be missed causing missing video/audio tracks for call participants.
- Fixed speakerphone/earpiece switching on iOS.
- User is now diconnected immedietaly when leaving the call.

## 0.3.9

- Reverted `flutter_webrtc` dependency version back to `0.9.47` to fix the compilation issues for web in Flutter 3.19.

## 0.3.8

🐞 Fixed

- Fixed application of initial call configuration (via `CallConnectOptions`) and default settings from Stream Dashboard
- Default camera facing is now applied from Dashboard settings (was ignored previously)

✅ Added

- `audioOutputDevice`, `audioInputDevice` and `cameraFacingMode` added to `CallConnectOptions`
- Optional `connectOptions` parameter added to `call.join()` method as a preferred way of setting initial call configuration - check out our [documentation](https://getstream.io/video/docs/flutter/initial-call-configuration/) for more info

## 0.3.7

- Updated minimum supported SDK version to Flutter 3.16

✅ Added

- Added `mirrorMode` parameter to `CameraConstraints`, which determines whether the camera for the given track should be mirrored or not. When set as `defaultMode` the mirroring is set as true, when `facingMode` is set to `user` and false when facingMode is set to `environment`.

🐞 Fixed

- Fixed an issue that might break screen sharing functionality.
- Fixed an issue that caused output audio device not being set correctly.
- Fixed an issue that still caused constant notification sound being triggered during the call on Android.
- Fixed an issue that blocked volume adjastment during the call on Android.

## 0.3.6

✅ Added

- Added `callEvents` stream to `Call` that replaces `events` and `coordinatorEvents` streams (both are now deprecated).
- Added `callBackgroundBuilder` to `StreamOutg/oingCallContent`.

🚧 Breaking changes

- Removed the `callCid` parameter requirement from `sendCustomEvent()` method in `Call` class.

🐞 Fixed

- Fixed an issue that caused an empty Call participants list in CallState during ringing.
- Fixed an issue that caused constant notification sound being triggered during the call on Android.
- Disabled camera mirroring when using back camera and when screensharing.

## 0.3.5

✅ Added

- Added `keepConnectionsAliveWhenInBackground` to `StreamVideoOptions` to allow keeping websocket connections and event subscribtions open when app is in the background (false by default).
- Added support for Picture in Picture feature to Android - check out our [documentation](https://getstream.io/video/docs/flutter/advanced/picture_in_picture/) for more info
- Added usage statictics reporting

🐞 Fixed

- Fixed handling of default audio output device setting from Stream dashboard
- Fixed handling of default camera/microphone state setting from Stream dashboard
- Fixed an issue where call could sometimes loose participants state
- Fixed an issue in `LobbyView` where camera/microphone state selected would not be correctly applied into the call

## 0.3.4

- Fixed the size of the LeaveCall aciton button in `CallAppBar`
- Added `showLeaveCallAction` property to `CallAppBar`

## 0.3.3

🚧 UI changes to SDK components

- `CallParticipantsLabel` - removed internal padding, it sticks to the corner of the video frame by default now
- Extracted `StreamLobbyVideo` widget from `StreamLobbyView` that can be easly reused in custom layout
- `CallAppBar`
  - `LeaveCallOption` moved from default call controls to `CallAppBar`
  - Participants button removed from `CallAppBar` together with `onParticipantsInfoTap` and `participantsInfoBuilder` properties
  - Layout Mode button removed from `CallAppBar` together with `onLayoutModeChanged` property. You can use new `ToggleLayoutOption` instead in custom layout anywhere
- `ToggleLayoutOption` added
- Components related to participants menu item from `CallAppBar` are removed: `CallParticipantsInfoItem`, `StreamCallParticipantsInfoMenu` and `CallParticipantsInfoOptions`
- `StreamCallParticipantsInfoMenuTheme` is removed

Other changes:

- Added `StreamCallType` class that replaces depricated String `type` parameter
- Exapanded `CallStats` class with more structured WebRTC statistics as `stats` field
- Changed `raw` statistics in `CallStats` to be of a Map<Stirng, dynamic> type
- Added `publisherStats`, `subsciberStats` and `latencyHistory` to the `CallState` that hold some of the processed statistcs

Bug fixes

- Fixes incoming call behavior when both CallKit and Stream incoming screen component is used
- Fixes the issue on Android that caused missed call notification when ringing with reused call id

## 0.3.2

🐞 Fixed

- Various fixes to call ringing and push notifications.

* Fixes call ringing cancellation when app is terminated on iOS (requires additional setup - check Step 6 of the [APNS integration](https://getstream.io/video/docs/flutter/advanced/ringing_and_callkit/#integrating-apns-for-ios)) in our documentation.
* Fixes late push notification handling on Android, where already ended call was ringing if the device was offline and the push was delivered with a delay.
* Fixes call ringing cancellation when caller timed out while calling

- Fixed action tap callback on Android call notification.
- Fixed background image for incoming/outgoing call screens when `participant.image` is invalid.
- Fixes possible crashes for Android SDKs versions <26.
- Fixed screen sharing on iOS when screen sharing mode was switched between `in-app` and `broadcast`.
- Changed the version range of `intl` package to >=0.18.1 <=0.19.0 because it was causing isses with other packages.

✅ Added

- Added `custom` field to `CallParticipantState` with custom user data.

## 0.3.1

- Important: Fixes crash for CallKit on iOS.
- Added support for SFU migration to improve video resilience.
- Fixes for streaming flags in `CallState` (backstage, broadcasting, recording).

## 0.3.0

🚧 Breaking changes

- The functionality from `stream_video_flutter_background` is now merged into `stream_video_flutter`. You no longer have to use the background plugin.
- Removed the `incomingCallerNameOverride` and `incomingCallerHandlerOverride` from `StreamVideoPushParams` in favor of the new `callerCustomizationCallback` in `StreamVideoPushNotificationManager`.

✅ Added

- Added `LivestreamPlayer` - a in-built widget that allows you to easily view livestreams.
- Added screen sharing functionality and related toggle option for both Android and iOS. Check [our documentation](https://getstream.io/video/docs/flutter/) for more details
- Exposed call coordinator events through the `coordinatorEvents` stream in the `Call` class.
- Added `StreamCallContentTheme` to video theme.
- `callerCustomizationCallback` to `StreamVideoPushNotificationManager` that allow dynamic customization of CallKit call screen.

Example usage:

```dart
pushNotificationManagerProvider: StreamVideoPushNotificationManager.create(
    ...
    callerCustomizationCallback: ({required callCid, callerHandle, callerName}) =>
          CallerCustomizationResponse(name: "Customized $callerName"),
    ),
```

- Added a `includeUserDetails` field to determine if user details should be passed to backend when connecting user.
- Added `team`, `notify`, and `custom` properties to `getOrCreate()` for `Call`.

🐞 Fixed

- Added Apple audio configuration to make audio work in silent mode.
- Fixed ringing call cancellation issues.

## 0.2.0

✅ Added

- `removeMembers` and `updateCallMembers` to `Call`
- `incomingCallerNameOverride` and `incomingCallerHandlerOverride` to `StreamVideoPushParams` to allow customization of CallKit call screen
- `participantsAvatarBuilder` and `participantsDisplayNameBuilder` to `StreamOutgoingCallContent` and `StreamIncomingCallContent` to allow customiztion of Incoming and Outgoing call screens

Example usage:

```dart
StreamCallContainer(
   ...
   outgoingCallBuilder: (context, call, callState) =>
           StreamOutgoingCallContent(
               call: call,
               callState: callState,
               participantsDisplayNameBuilder:
                   (context, call, callState, participants) => your widget here,
           ),
)
```

🔄 Changed

Breaking changes 🚧

- renamed `inviteUsers` to `addMembers` in `Call`
- renamed parameter name in `getOrCreateCall` from `participantIds` to `memberIds`

## 0.1.1

- Fixed call join bug
- Fixed CallKit call not ending bug
- Anonymous users can no longer connect to WS
- Users can no longer join a call twice
- Fixed landscape call control visibility

## 0.1.0

- Aligned SDK initialization with other SDKs
- Fixed callkit and push implementation for SDK
- Added parsing for CallPermissions
- Fix duplicate participants in call
- Hide debug stats in production
- Display call participants in lobby view
- General bug fixes and improvements

## 0.0.4

- Updated minimum supported `SDK` version to Flutter 3.10/Dart 3.0

## 0.0.3

- Fixed track subscription bug

## 0.0.2

- Updates for backend
- Support for reactions

## 0.0.1+1

- Fixed README

## 0.0.1

- Initial beta release of Stream Video 🚀
