# Widgets

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

Contents:
    - Call container and content
    - Call controls
    - Participants and layouts
    - Lobby
    - Ringing screens
    - Livestream
    - Picture-in-picture
    - Component builders

Many files moved, so imports of files under `package:stream_video_flutter/src/` break. Import `package:stream_video_flutter/stream_video_flutter.dart`.

### Call container and content

- **The builders of `StreamCallContainer` take `(context, props)`**, not `(context, call)`: `callContentWidgetBuilder`, `incomingCallWidgetBuilder` and `outgoingCallWidgetBuilder`. There is no `dart fix` for it. The props carry the call and what the container would give its own screen. Pass all of it on, or the buttons and picture-in-picture of your screen stop working:

  ```dart
  StreamCallContainer(
    call: call,
    callContentWidgetBuilder: (context, props) => StreamCallContent(
      call: props.call,
      onBackPressed: props.onBackPressed,
      onLeaveCallTap: props.onLeaveCallTap,
      pictureInPictureConfiguration: props.pictureInPictureConfiguration,
    ),
    incomingCallWidgetBuilder: (context, props) => StreamIncomingCallContent(
      call: props.call,
      onAcceptCallTap: props.onAcceptCallTap,
      onDeclineCallTap: props.onDeclineCallTap,
    ),
    outgoingCallWidgetBuilder: (context, props) => StreamOutgoingCallContent(
      call: props.call,
      onCancelCallTap: props.onCancelCallTap,
    ),
  );
  ```

- `StreamCallContent.callFastReconnectingOverlayBuilder` is removed. Use `callConnectionBannerBuilder`, which gets the call status in `CallConnectionBannerProperties`. It is built for every status, connected included, so return an empty widget, such as `SizedBox.shrink()`, when there is nothing to show. Its result is not a direct child of a `Stack` any more, so it cannot be a `Positioned`. `CallFastReconnectingOverlayBuilder` and `CallFastReconnectingProperties` are removed with it.
- `CallNotConnectedProperties.isMigrating` and `isReconnecting` are removed. Read `call.state.value.status`.
- `CallAppBar` no longer takes `elevation` or `leadingWidth`. It has a `style`, and a `primary` flag that makes it pad itself for the status bar.

**Behaviour changes**

- **`StreamCallContainer` ends its call on dispose.** It now ends its call when it is disposed, for example when the back button pops its route. An incoming call the user has not accepted is rejected; any other call is left.

  A left call cannot be joined again, so anything that disposes the container and builds a new one for the same call now ends the call: a page without keep-alive in a `PageView` or `TabBarView`, an `AnimatedSwitcher`, or `pushReplacement` to another screen with the same call. Keep one container mounted for the call, give it a `GlobalKey` when it moves within the tree, and build it only on the call screen, not in a lobby before it. To keep the call running after the container is gone, pass `leaveCallOnDispose: false` and call `Call.leave` yourself. See [Call Container](https://getstream.io/video/docs/flutter/v2/call-container/#leaving-the-call-when-the-screen-closes).

- **Call screens close their own route.** When a call ends and you have not passed `onCallDisconnected`, `StreamCallContainer` and `LivestreamPlayer` close the route they are in, instead of whichever route is on top. A dialog or another screen above them is left open, and a screen that is not on top when its call ends waits until it is. See [Call Container](https://getstream.io/video/docs/flutter/v2/call-container/#when-the-call-ends).
- **Participants stay on screen during a reconnect.** `StreamCallContent` shows a connection banner over them instead of replacing the screen, and `callNotConnectedBuilder` is only used before the call first connects and after it has disconnected. The default "Connecting" and "Reconnecting" text is replaced by the banner.
- **The default layout is `auto`**, not `grid`. See Participants and layouts.
- **The app bar is 72 high** instead of 56, and takes the app background color. `CallAppBar` still works in your own `Scaffold.appBar`. If you set its height through `CallAppBarTheme`, wrap it in a `PreferredSize` of `CallAppBar.heightOf(context, primary: false)`, because a `Scaffold` reads the height before the theme is available.
- **The debug overlay on double tap is removed** from `StreamCallContent`.

### Call controls

The controls are renamed. The old names are deprecated aliases, and `dart fix` renames them.

`ToggleMicrophoneOption`, `ToggleCameraOption`, `ToggleScreenShareOption`, `ToggleRecordingOption`, `ToggleClosedCaptionsOption`, `ToggleLayoutOption`, `ToggleSpeakerphoneOption`, `FlipCameraOption`, `AddReactionOption` and `LeaveCallOption` are now `StreamMicrophoneButton`, `StreamCameraButton`, `StreamScreenShareButton`, `StreamRecordingButton`, `StreamClosedCaptionsButton`, `StreamLayoutButton`, `StreamSpeakerphoneButton`, `StreamFlipCameraButton`, `StreamAddReactionButton` and `StreamLeaveCallButton`.

- **The color parameters are removed** from the microphone, camera, screen share, recording and closed captions buttons: `enabled*IconColor`, `disabled*IconColor`, `enabled*BackgroundColor` and `disabled*BackgroundColor`. `dart fix` deletes the arguments. The buttons are drawn by the design system's button, so style them through `buttonTheme` on `StreamTheme`. There is no color per button instance.
- **Icon parameters are nullable** and default to the design system's icons. Passing an icon still works.
- **`CallControlOption` is deprecated.** It still draws the 1.x button, which no longer matches the SDK's own controls. Use `CallControlButton`, or `CallFeatureButton` for a toggle. Both take an icon widget: `CallControlButton(icon: Icon(context.streamIcons.settings), onPressed: ...)`.
- **`StreamLayoutButton` keeps no state.** `ToggleLayoutOption` remembered the layout and switched between `grid` and `spotlight`. `StreamLayoutButton` shows the layout you pass and reports the next one, so hold the layout in your own state. Without a `layout`, the button always reports the same layout and its icon never changes. By default it switches between `auto` and `speakerBottom`. Pass `layouts` to choose which layouts it offers; with three or more it opens a menu:

  ```dart
  StreamLayoutButton(
    layout: _layout,
    layouts: const [
      ParticipantLayoutMode.grid,
      ParticipantLayoutMode.speakerTop,
    ],
    onLayoutModeChanged: (layout) => setState(() => _layout = layout),
  );
  ```

**Behaviour changes**

- The reaction picker opens in the design system's menu, as a bottom sheet on phones, with a button to raise a hand.
- The buttons have localized tooltips.

See [Call controls](https://getstream.io/video/docs/flutter/v2/ui-cookbook/replacing-call-controls/).

### Participants and layouts

- **`sort:` takes a `CallParticipantSort`**, not a bare comparator, on `StreamCallParticipants`, `StreamLivestreamHosts` and `PictureInPictureConfiguration`. Use one of the SDK's sorts from `CallParticipantSorts`, or wrap your comparator with an `identity`. The widgets compare the identity to notice that the sorting changed:

  ```dart
  final sort = CallParticipantSort<CallParticipantState>(
    comparator,
    identity: 'hosts-first',
  );
  ```

  The `Filter` typedef is renamed to `CallParticipantFilter`. `Sort` was a typedef for a comparator, and the `CallParticipantSort` class replaces it.

- **`ParticipantLayoutMode` has new values:** `auto`, `speakerTop`, `speakerBottom`, `speakerLeft`, `speakerRight` and `speakerOneToOne`, next to `grid`. `spotlight` and `pictureInPicture` are deprecated names for `speakerTop` and `speakerOneToOne`; `dart fix` renames both. An exhaustive `switch` needs a `default`, or a case for every value. The two deprecated names are still values of their own, and `dart fix` renames their cases away, so with only the new names it does not compile. The `index` of each value changed, so if you store a layout by index, store it by name.
- **`enableLocalVideo` is `enableFloatingSelfView`**, and `localVideoParticipantBuilder` is `floatingSelfViewBuilder`. `dart fix` renames both.
- **`StreamCallParticipant` is deprecated** in favour of `StreamParticipantTile`. Its constructor is no longer `const`, and its parameters are no longer fields: read `tile.props.participant`. `StreamParticipantTile` takes its look from one `style`, a `StreamParticipantTileStyle`.
- **`StreamUserAvatar` takes only `user`, `onTap` and `onLongPress`.** Its constructor is no longer `const`, and `avatar.user` is `avatar.props.user`. The size, shape, color and builder parameters are removed: the avatar is always a circle, sized and colored through `avatarTheme` on `StreamTheme`. To draw avatars yourself, replace the avatar with a component builder.
- **`isMobileLandscape`, `isMobilePortrait` and `compareScreenShareMode` are removed.** Replace the first two with `isMobileDevice && MediaQuery.orientationOf(context) == Orientation.landscape`, or `Orientation.portrait`. Keep `isMobileDevice`: the old functions were always false on desktop.
- **`StreamVideoRenderer` is a `StatelessWidget`.** This only breaks a subclass, or a `GlobalKey` typed to its state.

**Behaviour changes**

- **The default layout is `auto`.** `StreamCallContent` and `StreamCallParticipants` used `grid`. With one other participant, `auto` shows them full screen with your own video floating over it, on desktop too. In 1.x a desktop call between two people showed two equal tiles. With more participants `auto` shows a grid, and floats your own video only on mobile with at most two other participants. Pass `layoutMode: ParticipantLayoutMode.grid` for equal tiles.
- **`grid` gives the local participant a tile.** In 1.x the local video floated over the grid on mobile. `enableFloatingSelfView` is only read by `auto` and `speakerOneToOne`. An app that passed `grid` itself and relied on the floating self-view has to pass `auto` or `speakerOneToOne` to keep it. Add `enableFloatingSelfView: false` for a one-on-one view without it.
- **A small call panel needs its own padding, corners and self-view size.** This applies to `StreamCallParticipants` in a small fixed-size box, such as a floating call over a livestream. With one other participant, `auto` and `speakerOneToOne` pad the video by 8 on the left and right only, where the 1.x grid padded all sides, and tiles have large rounded corners, so the panel's background shows as bands beside the video. The default self-view, 140 by 228, can cover the whole panel. For a panel with a corner radius of 16:

  ```dart
  StreamCallParticipantsSpotlightTheme(
    data: const StreamCallParticipantsSpotlightThemeData(
      style: StreamCallParticipantsSpotlightStyle(padding: EdgeInsets.zero),
    ),
    child: StreamCallParticipants(
      call: call,
      layoutMode: ParticipantLayoutMode.speakerOneToOne,
      // Or keep it, and size it with StreamFloatingParticipantTileTheme.
      enableFloatingSelfView: false,
      callParticipantBuilder: (context, call, participant) =>
          StreamParticipantTile(
            key: Key(participant.uniqueParticipantKey),
            call: call,
            participant: participant,
            style: const StreamParticipantTileStyle(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
    ),
  );
  ```

  The analyzer and a build show none of this: compare the panel on a device.
- **`pictureInPicture` drew a grid** in 1.x. Under its new name, `speakerOneToOne`, it shows one participant with a floating self-view. If you used it to get a grid, pass `grid`.
- **The grid changed.** It chooses its small or large form by window size, not by platform: a window of at least 768 by 480 shows 12 tiles per page, where 1.x showed 16 on desktop, and a smaller one 6. Set `pageSize`, `compactPageSize`, `mainAxisSpacing` and `crossAxisSpacing` on `StreamCallParticipantsGridThemeData` to change them.
- **The floating self-view is 140 by 228** instead of 125 by 150, and keeps clear of the safe area by itself. If your layout added the safe-area inset to its padding, remove that.
- **The participant tile is redesigned:** rounded corners, a thinner speaking outline, and one toolbar with the name and the connection quality. On a small tile it hides the parts that do not fit. `participantLabelAlignment`, `connectionLevelAlignment` and `enabledMicrophoneColor` are ignored; `dart fix` removes them from `StreamCallParticipant`.

See [Call participants](https://getstream.io/video/docs/flutter/v2/call-participants/).

### Lobby

`StreamLobbyVideo` and `StreamLobbyParticipantsView` are removed, and `StreamLobbyView` has a new constructor:

```dart
StreamLobbyView(
  call: call,
  onJoinCallPressed: (options) async {
    final result = await call.getOrCreate();
    if (result.isFailure) return false;
    // Open the call screen and pass it `options`.
    return true;
  },
);
```

- `onJoinCallPressed` returns whether the join happened, and can be async. Return `true` once the call is joined or the options are handed over, or `false` to keep the preview. An existing callback needs a `return true`.
- `onCloseTap`, `backgroundColor`, `cardBackgroundColor`, `userAvatarTheme`, `participantAvatarTheme` and `streamVideo` are removed. New are `actions`, `title`, `subtitle`, `joinButtonLabel`, `joinEnabled` and `footer`.
- For a custom lobby, build on `StreamLobbyController` instead of `StreamLobbyVideo`, and pass it to `StreamLobbyView.withController`. Set the first camera and microphone state on the controller, with `setCameraEnabled` and `setMicrophoneEnabled`.

**Behaviour changes**

- `StreamLobbyView` builds no `Scaffold`, app bar, close button or background. Wrap it in your own screen.
- It no longer creates the call. It reads a call that exists, so create the call before you show the lobby, or in `onJoinCallPressed` as above.
- The options passed to `onJoinCallPressed` carry the preview's camera and microphone tracks. `isEnabled` is false for such an option, so check `!options.camera.isDisabled` to know whether the camera is on. Pass them on to `call.join` or `StreamCallContainer(callConnectOptions:)` unchanged, and do not use those tracks yourself afterwards.

See [Call lobby](https://getstream.io/video/docs/flutter/v2/ui-cookbook/call-lobby/).

### Ringing screens

`StreamIncomingCallContent` and `StreamOutgoingCallContent` no longer take `singleParticipantAvatarTheme`, `multipleParticipantAvatarTheme`, `singleParticipantTextStyle`, `multipleParticipantTextStyle` or `callingLabelTextStyle`. Pass a `StreamRingingCallStyle` as `style`, or set `incomingCallContentTheme` and `outgoingCallContentTheme` on `StreamVideoTheme`.

**Behaviour changes**

- The outgoing call screen opens the camera while the call rings, when the call's connect options have the camera enabled, and shows it blurred as the background. The camera permission prompt can therefore appear during ringing. To avoid that, place the call with the camera off: disable it in the connect options with `call.setConnectOptions` before the screen is shown, as in `calls.md`. The camera then stays off after the call is answered, until the user or your code turns it on.
- Both screens are redesigned, and their texts are localized.

See [Outgoing call](https://getstream.io/video/docs/flutter/v2/outgoing-call/) and [Incoming call](https://getstream.io/video/docs/flutter/v2/ui-cookbook/incoming-call/).

### Livestream

- `LivestreamPlayer.livestreamEndedBuilder`, `livestreamBackstageBuilder` and `livestreamControlsBuilder` are removed. Use `livestreamEndedWidgetBuilder`, `livestreamBackstageWidgetBuilder` and `livestreamControlsWidgetBuilder`, which take `(context, call)`, without the call state. There is no `dart fix` for them.
- `LivestreamContent.callState` is removed, and `LivestreamPlayer.showParticipantCount` is nullable.
- `LivestreamSpeakerphoneOption` is `StreamLivestreamMuteButton`. `dart fix` renames it.
- `LivestreamInfo` is deprecated. Use `StreamLivestreamTile`.

**Behaviour changes**

- **`LivestreamPlayer` stays on its ended view.** When the host ends the livestream and you have not passed `onCallDisconnected`, `LivestreamPlayer` now shows its ended view and stays on it, instead of closing the route. For any other disconnect it closes its own route. Without a `backButtonBuilder`, the ended view shows a back button. See [Watching a livestream](https://getstream.io/video/docs/flutter/v2/ui-cookbook/watching-a-livestream/#when-the-livestream-ends).
- **`LivestreamPlayer` leaves on dispose**, but only a call it joined itself through an auto-join `joinBehaviour`. Pass `leaveCallOnDispose: false` for a mini player that outlives the screen, and when the app swaps the player for a view of its own while the call is backstage: the swap disposes the player, and the call it left cannot be joined again when the host goes live. Then call `Call.leave` yourself when the screen closes.
- **Defaults changed.** `showRecordingsWhenEnded` is `false` (was `true`), and `videoFit` is `VideoFit.adaptive` (was `VideoFit.contain`). Fullscreen has its own `fullscreenVideoFit`, also `VideoFit.adaptive`, where 1.x always used `VideoFit.cover`. `showRecordings` of `LivestreamEndedContent` is `false` too. Pass the old values to keep the 1.x behaviour.
- **The mute button is off by default.** 1.x always showed it. Pass `showMuteToggle: true` to `LivestreamPlayer`.
- **A host without video is shown as an avatar.** `livestreamHostsUnavailableBuilder` runs only when neither a participant with the `host` role nor the creator of the call is in it.
- **The layout is new.** The video sits in a tile under an app bar that shows the duration, and `backButtonBuilder` is drawn at the start of that app bar. In fullscreen there is no app bar, so no back button either, and the system back leaves fullscreen first. An app that draws its own back button, live badge or viewer count over the player in a `Stack` can now overlap the app bar: check that screen on a device.
- **`LivestreamContent`, `LivestreamEndedContent` and `LivestreamBackstageContent` build no `Scaffold`.** Wrap them when you use them on their own.

### Picture-in-picture

**Behaviour changes**

- On Android 12 and above, the system enters picture-in-picture by itself when the user leaves the app during a call. Dialogs and permission prompts no longer trigger it, and the window takes the shape of the video.
- On Android, the app bar and the call controls are not built while in picture-in-picture, and are built again afterwards. State kept inside widgets from `callAppBarWidgetBuilder` or `callControlsWidgetBuilder` is lost, so keep it above them.
- On Android, the picture-in-picture view and a custom `callPictureInPictureWidgetBuilder` are built in the root overlay. Inherited widgets between the root navigator and the call screen, such as a `Provider`, are not visible to them. Provide those above the root navigator.
- On web, an app that already sets `enablePictureInPicture: true` now gets automatic picture-in-picture in browsers that support it. To turn it off, pass `webPiPConfiguration: WebPictureInPictureConfiguration(enableAutomaticPictureInPicture: false)` in the `PictureInPictureConfiguration`.

See [Picture-in-picture](https://getstream.io/video/docs/flutter/v2/advanced/picture-in-picture/).

### Component builders

New in 2.0, and the replacement for the removed builder parameters of `StreamUserAvatar`: `streamVideoComponentBuilders` replaces a component, such as the participant tile, the participant label or the user avatar, everywhere in the app. It is described on the Component builders page of the UI components section.
