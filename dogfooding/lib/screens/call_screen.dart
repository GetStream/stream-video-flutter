// 🎯 Dart imports:
import 'dart:async';
import 'dart:convert';

// � Package imports:
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
// �🐦 Flutter imports:
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart'
    hide CurrentPlatform, StreamUserAvatar;
import 'package:stream_video_filters/stream_video_filters.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' hide User;
import 'package:stream_video_flutter/stream_video_flutter_l10n.dart';

// 🌎 Project imports:
import '../app/user_auth_controller.dart';
import '../core/repos/app_preferences.dart';
import '../core/repos/user_chat_repository.dart';
import '../di/injector.dart';
import '../utils/consts.dart';
import '../utils/feedback_dialog.dart';
import '../widgets/closed_captions_widget.dart';
import '../widgets/e2ee_key_notification.dart';
import '../widgets/livestream_go_live_button.dart';
import '../widgets/minimum_top_inset.dart';
import '../widgets/settings_menu/developer_options_menu.dart';
import '../widgets/settings_menu/more_menu.dart';
import '../widgets/settings_window/settings_tabs.dart';
import '../widgets/share_call_card.dart';
import '../widgets/side_panel/call_side_panel.dart';
import '../widgets/side_panel/call_side_panel_layout.dart';
import '../widgets/side_panel/chat_panel_body.dart';
import 'call_participants_list.dart';
import 'call_stats_screen.dart';

class CallScreen extends StatefulWidget {
  const CallScreen({
    super.key,
    required this.call,
    this.connectOptions,
    this.encryptionKey,
  });

  final Call call;
  final CallConnectOptions? connectOptions;

  /// The passphrase [call]'s shared key was derived from.
  final String? encryptionKey;

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen>
    with SingleTickerProviderStateMixin {
  late final _logger = taggedLogger(tag: 'SV:Dogfooding:CallScreen');

  late final _userChatRepo = locator.get<UserChatRepository>();

  late String? _encryptionKey = widget.encryptionKey;

  /// Backs the mic and camera split buttons' carets. One controller, so the
  /// two agree about which device is in use.
  late final _devices = StreamMediaDevicesController.forCall(widget.call);

  /// Whether the device can apply video effects, which decides whether the
  /// settings window has an effects tab.
  late final Future<bool> _effectsSupported = StreamVideoFilters.isSupported();

  /// Whether the settings window is open, which the settings button shows.
  bool _settingsOpen = false;

  late final _speakingWhileMuted = SpeakingWhileMutedRecognition(
    call: widget.call,
  );
  late final StreamSubscription<SpeakingWhileMutedState>
  _speakingWhileMutedSubscription;
  Timer? _speakingWhileMutedDebounce;
  DateTime? _lastSnackbarShownAt;

  /// Shows snackbars floating above the control bar rather than over it.
  final _controlsMessenger = StreamSnackbarMessenger();

  static const _snackbarDebounce = Duration(seconds: 1);
  static const _snackbarCooldown = Duration(seconds: 5);

  Channel? _channel;
  StreamSubscription<Event>? _chatConnectionRecoverySubscription;
  ParticipantLayoutMode _currentLayoutMode = ParticipantLayoutMode.auto;

  /// The panel the user asked for, or null once it starts closing.
  ///
  /// Drives the control bar's selected states, which let go as soon as the
  /// panel starts leaving. What the screen is still *holding* open is
  /// [_mountedPanel]; what is actually painted is [_panelOnScreen].
  CallSidePanel? _openPanel;

  /// The panel the screen is holding open, or null when there is none.
  ///
  /// Outlives [_openPanel] by the length of the exit animation, and is what
  /// the back button dismisses. It is not the same as being painted — see
  /// [_panelOnScreen], which the app bar asks before making room.
  CallSidePanel? _mountedPanel;

  late final _panelController = AnimationController(
    duration: const Duration(milliseconds: 250),
    vsync: this,
  )..addStatusListener(_onPanelStatusChanged);

  late final _panelAnimation = CurvedAnimation(
    parent: _panelController,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  /// Whether this screen has asked to close and is waiting its turn.
  var _closeRequested = false;

  /// Carries the panel's own state across the breakpoint: the docked and the
  /// full-screen layout hang it in different places, and without a global key
  /// crossing the [StreamScreenSize.small] boundary would remount it and lose
  /// the chat's scroll offset.
  final _panelKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _connectChatChannel();
    _speakingWhileMutedSubscription = _speakingWhileMuted.stream.listen(
      _onSpeakingWhileMutedChanged,
    );
  }

  /// Whether a panel is on screen, rather than merely asked for.
  ///
  /// The SDK builds the slot the panel lives in only while the call is
  /// connected, so through a reconnect the panel is gone while [_mountedPanel]
  /// still names one. Anything that gives the panel room — the collapsed app
  /// bar, and the height handed back to the grid — has to ask this instead, or
  /// it makes room for a panel that is not there.
  ///
  /// Reading the status rather than listening to it is enough: the SDK rebuilds
  /// its content, and with it these builders, whenever the status changes.
  bool _panelOnScreen(Call call) {
    if (_mountedPanel == null) return false;

    final status = call.state.value.status;
    return status.isConnected ||
        status.isFastReconnecting ||
        status.isMigrating;
  }

  void _onSpeakingWhileMutedChanged(SpeakingWhileMutedState state) {
    if (!state.isSpeakingWhileMuted) {
      _speakingWhileMutedDebounce?.cancel();
      _speakingWhileMutedDebounce = null;
      return;
    }

    if (_speakingWhileMutedDebounce?.isActive ?? false) return;

    _speakingWhileMutedDebounce = Timer(_snackbarDebounce, () {
      if (!mounted) return;

      final now = DateTime.now();
      if (_lastSnackbarShownAt != null &&
          now.difference(_lastSnackbarShownAt!) < _snackbarCooldown) {
        return;
      }

      _lastSnackbarShownAt = now;
      _controlsMessenger.show(
        StreamSnackbar(message: const Text('You are muted. Unmute to speak.')),
        replace: true,
      );
    });
  }

  @override
  void dispose() {
    _speakingWhileMutedDebounce?.cancel();
    _speakingWhileMutedSubscription.cancel();
    _speakingWhileMuted.dispose();
    _controlsMessenger.dispose();
    _chatConnectionRecoverySubscription?.cancel();
    _devices.dispose();
    _panelAnimation.dispose();
    _panelController.dispose();
    // Covers every way out of the screen (host ended the call, connection
    // lost, back navigation), not only the leave button.
    unawaited(_leaveCall(widget.call, initiator: LeaveInitiator.app));
    _userChatRepo.disconnectUser();
    super.dispose();
  }

  /// Whether muting should keep the audio track alive instead of releasing
  /// it.
  ///
  /// Speaking-while-muted detection needs the track on iOS and macOS. Null
  /// everywhere else leaves the call's own default, which releases it.
  bool? get _stopTrackOnMute =>
      CurrentPlatform.isIos || CurrentPlatform.isMacOS ? false : null;

  /// Says so on screen when the call refuses to change a device.
  ///
  /// The SDK controls log a refusal and report it here; without a listener the
  /// press is invisible, because a control's state comes from the call's own
  /// participant state and that does not change on failure.
  void _reportDeviceFailure(VideoError error, String description) {
    final message = 'Could not $description';
    _logger.e(() => '$message: $error');
    if (!mounted) return;

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('$message: ${error.message}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Leaves the call, then releases the natively registered filter
  /// processors; they are registered again the next time a filter is
  /// applied. Leaving detaches the filters from the call's tracks first. A
  /// failed release is logged.
  Future<void> _leaveCall(
    Call call, {
    required LeaveInitiator initiator,
  }) async {
    await call.leave(reason: DisconnectReason.left(initiator: initiator));
    try {
      await StreamVideoFilters.unregisterAllFilters();
    } catch (e, st) {
      _logger.e(() => 'Failed to release video effects: $e\n$st');
    }
  }

  Future<void> _connectChatChannel() async {
    final userAuthController = locator.get<UserAuthController>();
    final appPreferences = locator.get<AppPreferences>();

    // return if the video user is not yet logged in.
    final currentUser = userAuthController.currentUser;
    if (currentUser == null) return;

    // Connect the video user to the chat client if they are not already
    // connected.
    if (_userChatRepo.currentUser == null) {
      final chatUID = md5.convert(utf8.encode(currentUser.id));
      await _userChatRepo.connectUser(
        User(
          id: chatUID.toString(),
          name: currentUser.name,
          image: currentUser.image,
        ),
        appPreferences.environment,
      );
    }

    // Create and watch channel for the call.
    _channel = await _userChatRepo.createChannel(
      widget.call.id,
      appPreferences.environment,
    );

    if (!mounted) return;

    // A channel watch is bound to the chat websocket connection id, and
    // StreamChatCore disables the client-level state recovery. After a
    // reconnect (e.g. the network blip that also triggers a video fast
    // reconnect) nothing re-watches the channel, so new messages silently stop
    // reaching the device. Re-watch it ourselves.
    _chatConnectionRecoverySubscription = _userChatRepo.chatClient
        .on(EventType.connectionRecovered)
        .listen((_) async {
          try {
            await _channel?.watch();
          } catch (e) {
            _logger.e(
              () => 'Failed to re-watch chat channel after reconnect: $e',
            );
          }
        });

    // Rebuild the widget to enable the chat button.
    setState(() {});
  }

  void _onPanelStatusChanged(AnimationStatus status) {
    // _mountedPanel is held until the exit finishes: unmounting the panel any
    // earlier would take the app bar's height back while it is still on
    // screen.
    if (status == AnimationStatus.dismissed) {
      setState(() => _mountedPanel = null);
    }
  }

  /// Opens [panel], or closes it if it is already the open one.
  void _togglePanel(CallSidePanel panel) {
    if (_openPanel == panel) return _closePanel();

    setState(() => _openPanel = _mountedPanel = panel);
    _panelController.forward();
  }

  /// Closes whichever panel is up, animating it out.
  void _closePanel() {
    if (_mountedPanel == null) return;

    setState(() => _openPanel = null);
    _panelController.reverse();
  }

  /// The panel's chrome and content, or null when nothing is open or closing.
  Widget? _panelContent(Call call, {required bool fullScreen}) {
    final panel = _mountedPanel;
    if (panel == null) return null;

    return CallSidePanelSurface(
      key: _panelKey,
      docked: !fullScreen,
      dockedPadding: _dockedPanelPadding(context),
      onClose: _closePanel,
      title: switch (panel) {
        CallSidePanel.participants => PartialCallStateBuilder(
          call: call,
          selector: (state) => state.callParticipants.length,
          builder: (context, count) => Text('Participants ($count)'),
        ),
        CallSidePanel.chat => const Text('Chat'),
        CallSidePanel.stats => const Text('Stats'),
      },
      child: switch (panel) {
        CallSidePanel.participants => CallParticipantsPanelBody(call: call),
        CallSidePanel.chat => switch (_channel) {
          final channel? => ChatPanelBody(channel: channel),
          // Shown while the channel is still connecting. The control that
          // opens this panel is disabled until it arrives, so this is only
          // reached if the connection never lands.
          null => const Center(child: CircularProgressIndicator()),
        },
        CallSidePanel.stats => CallStatsPanelBody(call: call),
      },
    );
  }

  /// The room around a docked side panel: the grid's padding on every side
  /// but the one facing the call, so the card lines up with the tiles beside
  /// it. The grid's own padding already makes the gap on that side.
  EdgeInsetsGeometry _dockedPanelPadding(BuildContext context) {
    final grid =
        StreamCallParticipantsGridTheme.of(context).padding?.resolve(
          Directionality.of(context),
        ) ??
        EdgeInsets.all(context.streamSpacing.xs);

    // Tabletop docks the panel below the fold, so the call is above it.
    if (StreamDisplayFold.maybeOf(context)?.posture ==
        StreamFoldPosture.tabletop) {
      return grid.copyWith(top: 0);
    }

    return Directionality.of(context) == TextDirection.rtl
        ? grid.copyWith(right: 0)
        : grid.copyWith(left: 0);
  }

  /// The default tile, with the share card over the local participant's while
  /// nobody else has joined.
  Widget _participantTile(
    BuildContext context,
    Call call,
    CallParticipantState participant,
  ) {
    final key = Key(participant.uniqueParticipantKey);
    // A livestream's audience joins from its link rather than the call
    // screen, and the card would cover the tile's toolbar.
    if (!participant.isLocal || _isLivestream) {
      return StreamParticipantTile(
        key: key,
        call: call,
        participant: participant,
      );
    }

    return PartialCallStateBuilder(
      key: key,
      call: call,
      selector: _isAlone,
      builder: (context, isAlone) => LayoutBuilder(
        builder: (context, constraints) {
          final inset = context.streamSpacing.xs;
          // Across most tiles the card runs from edge to edge, as far in as
          // the labels it covers. A tile at least twice its width has room
          // for the labels beside it, so it keeps its own width there.
          final spansTile = constraints.maxWidth < _shareCardWidth * 2;
          final showToolbar = !isAlone || !spansTile;

          return Stack(
            fit: StackFit.expand,
            // An expanded card may grow past the top of a short tile.
            clipBehavior: Clip.none,
            children: [
              StreamParticipantTile(
                call: call,
                participant: participant,
                showParticipantLabel: showToolbar,
                showConnectionQualityIndicator: showToolbar,
              ),
              if (isAlone)
                Positioned(
                  left: inset,
                  right: inset,
                  bottom: inset,
                  child: Center(
                    child: SizedBox(
                      width: spansTile ? null : _shareCardWidth,
                      child: ShareCallWelcomeCard(
                        call: call,
                        encryptionKey: _encryptionKey,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// The share card's width over a tile with room to spare.
  static const _shareCardWidth = 360.0;

  static bool _isAlone(CallState state) => state.otherParticipants.isEmpty;

  /// Whether a side panel covers the call rather than docking beside it: in a
  /// small window, unless a half-open fold gives it a half of its own.
  bool _panelCoversCall(BuildContext context) =>
      context.streamScreenSize.isSmall &&
      StreamDisplayFold.maybeOf(context) == null;

  // The controls the two bar layouts have in common. Built per call rather
  // than held as fields: they close over the call the content builder hands
  // in, and a bar rebuilds whenever the window crosses a breakpoint anyway.

  // The menu opens away from wherever the button sits: upwards out of the
  // control bar along the bottom, downwards out of the app bar.
  StreamLayoutButton _layoutToggle({
    StreamMenuDirection menuDirection = StreamMenuDirection.up,
  }) {
    // By width alone: a phone in landscape is small, but it is the speaker
    // strip at the side that suits its shape.
    final narrow = StreamScreenSize.fromWidth(
      MediaQuery.sizeOf(context).width,
    ).isSmall;
    final blocked = narrow
        ? const [
            ParticipantLayoutMode.speakerLeft,
            ParticipantLayoutMode.speakerRight,
          ]
        : const <ParticipantLayoutMode>[];

    return StreamLayoutButton(
      layout: _currentLayoutMode,
      layouts: ParticipantLayoutModeX.selectable
          .whereNot(blocked.contains)
          .toList(),
      menuDirection: menuDirection,
      onLayoutModeChanged: (layout) {
        setState(() {
          _currentLayoutMode = layout;
        });
      },
    );
  }

  static const _screenShareConstraints = ScreenShareConstraints(
    useiOSBroadcastExtension: true,
    captureScreenAudio: true,
  );

  StreamScreenShareButton _screenShareOption(Call call) =>
      StreamScreenShareButton(
        call: call,
        desktopScreenPickerType: DesktopScreenSharePickerType.system,
        screenShareConstraints: _screenShareConstraints,
      );

  /// The overflow menu, drawn with [icon] because the design gives the wide
  /// bar a gear where the narrow one has a kebab.
  CallMoreMenu _moreMenu(Call call, IconData icon) => CallMoreMenu(
    call: call,
    devices: _devices,
    icon: icon,
    screenShareConstraints: _screenShareConstraints,
    onStatsPressed: () => _togglePanel(CallSidePanel.stats),
    snackbarMessenger: _controlsMessenger,
  );

  /// Opens the settings window. Only the wide bar has this button: on a
  /// smaller screen the same settings live in the more menu.
  Widget _settingsButton(Call call) => CallFeatureButton(
    icon: Icon(context.streamIcons.settingsFill),
    tooltip: 'Settings',
    selected: _settingsOpen,
    onPressed: () => _openSettings(call),
  );

  Future<void> _openSettings(Call call) async {
    setState(() => _settingsOpen = true);
    try {
      // Settled before the window opens, so its tabs don't change under it.
      final effectsSupported = await _effectsSupported;
      if (!mounted) return;
      await showStreamModalDialog<void>(
        context: context,
        builder: (context) => StreamModalWindow(
          tabs: settingsTabs(
            context,
            call: call,
            devices: _devices,
            effectsSupported: effectsSupported,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _settingsOpen = false);
    }
  }

  Widget _feedbackButton(Call call) => CallFeatureButton(
    icon: Icon(context.streamIcons.megaphone),
    tooltip: 'Provide feedback',
    onPressed: () => showFeedbackDialog(context, call: call),
  );

  // The phone bar's microphone and camera: plain round buttons, no caret. A
  // phone has one microphone and two cameras, and the design gives the narrow
  // bar five controls in total — the device picker lives in the more menu
  // there instead.
  //
  // Still handed this screen's device controller, so a microphone the platform
  // does not report is badged and inert here as it is on the split buttons.
  StreamMicrophoneButton _microphoneToggle(Call call) => StreamMicrophoneButton(
    call: call,
    devices: _devices,
    stopTrackOnMute: _stopTrackOnMute,
    onError: _reportDeviceFailure,
  );

  /// The phone bar's camera. See [_microphoneToggle].
  StreamCameraButton _cameraToggle(Call call) => StreamCameraButton(
    call: call,
    devices: _devices,
    onError: _reportDeviceFailure,
  );

  // Split buttons rather than plain toggles, so the device can be changed
  // mid-call without opening the settings menu.
  //
  // Sharing this screen's one controller with the plain toggles, so the two
  // never disagree about which device is in use.
  StreamMicrophoneSplitButton _microphoneButton(Call call) =>
      StreamMicrophoneSplitButton(
        call: call,
        devices: _devices,
        // The bar sits along the bottom, so its menus come up rather than
        // down.
        menuDirection: StreamMenuDirection.up,
        stopTrackOnMute: _stopTrackOnMute,
        onError: _reportDeviceFailure,
      );

  /// The camera's split button. See [_microphoneButton].
  StreamCameraSplitButton _cameraButton(Call call) => StreamCameraSplitButton(
    call: call,
    devices: _devices,
    menuDirection: StreamMenuDirection.up,
    onError: _reportDeviceFailure,
  );

  // CallFeatureButton rather than StreamParticipantsButton, which has no
  // selected state to show that the panel is up.
  Widget _participantsControl(Call call) => PartialCallStateBuilder(
    call: call,
    selector: (state) => state.callParticipants.length,
    builder: (context, count) => CallFeatureButton(
      icon: Icon(context.streamIcons.usersFill),
      tooltip: 'Participants',
      selected: _openPanel == CallSidePanel.participants,
      badge: CallControlNotificationBadge(count: count, type: .neutral),
      onPressed: () => _togglePanel(CallSidePanel.participants),
    ),
  );

  /// The flip camera button, once the call has a local participant to flip.
  Widget _flipCameraButton(Call call) => PartialCallStateBuilder(
    call: call,
    selector: (state) => state.localParticipant != null,
    builder: (context, hasLocalParticipant) => hasLocalParticipant
        ? StreamFlipCameraButton(call: call)
        : const SizedBox.shrink(),
  );

  /// The app bar on a large screen: the current user, the go live button of
  /// a livestream host and the flip camera button on the left, and the
  /// participant count, duration and latency on the right.
  PreferredSizeWidget _largeAppBar(BuildContext context, Call call) {
    final spacing = context.streamSpacing;
    final currentUser = locator.get<UserAuthController>().currentUser;

    // A control's 40 visible box sits inside a 48 tap target, so the bar's
    // padding leaves it 16 from the edge. Avatars and badges have no tap
    // target around them, so they take the missing 4 here.
    final edgeInset = spacing.xxs;

    return CallAppBar(
      call: call,
      showLeaveCallAction: false,
      leading: Padding(
        padding: EdgeInsetsDirectional.only(start: edgeInset),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (currentUser != null)
              Flexible(child: _CurrentUserLabel(user: currentUser)),
            if (_isLivestream) LivestreamGoLiveButton(call: call),
            if (StreamFlipCameraButton.isSupported) _flipCameraButton(call),
          ],
        ),
      ),
      title: const SizedBox.shrink(),
      actions: [
        Padding(
          padding: EdgeInsetsDirectional.only(end: edgeInset),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: spacing.xs,
            children: [
              StreamCallParticipantsBadge(call: call),
              StreamCallDurationBadge(call: call),
              StreamCallLatencyBadge(call: call),
            ],
          ),
        ),
      ],
    );
  }

  /// The call's control bar, laid out per screen size.
  Widget _callControls(BuildContext context, Call call) {
    final moreButton = _moreMenu(call, context.streamIcons.moreVerticalFill);

    final panels = [
      _participantsControl(call),
      _ShowChatButton(
        channel: _channel,
        selected: _openPanel == CallSidePanel.chat,
        onPressed: () => _togglePanel(CallSidePanel.chat),
      ),
    ];

    final controlBar = CallControlBar(
      // A phone splits its controls between the two edges: there
      // is not enough width for a centre row and sides both. Five
      // controls, as the design draws it — screen sharing and the
      // device pickers are reachable from the more menu.
      small: CallControlBarLayout(
        leading: [
          moreButton,
          _microphoneToggle(call),
          _cameraToggle(call),
        ],
        trailing: panels,
      ),
      // A tablet keeps the phone's shape but has the width for
      // screen sharing and a caret on each device, so it gets
      // them: picking a microphone mid-call without opening a menu
      // is worth one extra control and a caret at this size.
      medium: CallControlBarLayout(
        leading: [
          moreButton,
          _screenShareOption(call),
          _microphoneButton(call),
          _cameraButton(call),
        ],
        trailing: [
          if (CurrentPlatform.isWeb) const _PictureInPictureButton(),
          ...panels,
        ],
      ),
      large: CallControlBarLayout(
        // The settings window takes over from the more menu here, and the
        // developer tools get buttons of their own, as in the web app.
        leading: [
          _settingsButton(call),
          if (!kIsProd) _feedbackButton(call),
          // The livestream tile has one layout.
          if (!_isLivestream) _layoutToggle(),
          if (!kIsProd)
            DeveloperOptionsMenu(
              call: call,
              snackbarMessenger: _controlsMessenger,
            ),
        ],
        center: [
          _microphoneButton(call),
          _cameraButton(call),
          StreamClosedCaptionsButton(call: call),
          StreamAddReactionButton(call: call),
          _screenShareOption(call),
          StreamIncomingVideoQualityButton(
            call: call,
            menuDirection: StreamMenuDirection.up,
          ),
          StreamRecordingButton(call: call),
          StreamLeaveCallButton(
            call: call,
            onLeaveCallTap: () =>
                unawaited(_leaveCall(call, initiator: LeaveInitiator.user)),
          ),
        ],
        trailing: [
          if (CurrentPlatform.isWeb) const _PictureInPictureButton(),
          CallFeatureButton(
            icon: Icon(context.streamIcons.statsFill),
            tooltip: 'Stats',
            selected: _openPanel == CallSidePanel.stats,
            onPressed: () => _togglePanel(CallSidePanel.stats),
          ),
          ...panels,
        ],
      ),
    );

    return StreamSnackbarPopup.withState(
      messenger: _controlsMessenger,
      child: controlBar,
    );
  }

  bool get _isLivestream => widget.call.type == StreamCallType.liveStream();

  @override
  Widget build(BuildContext context) {
    if (_closeRequested) {
      // `ModalRoute.of` depends on the route's own status, so this rebuilds
      // when the screen becomes the top one and can finally close. A plain
      // Scaffold rather than nothing, so a frame spent waiting shows the
      // app's background instead of bare black.
      final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
      if (isCurrent) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.mounted) context.pop();
        });
      }

      return const Scaffold();
    }

    // ignore: deprecated_member_use
    final screen = WillPopScope(
      onWillPop: () async {
        // Any panel the screen is holding, not just one being painted: a
        // panel is still visible while it animates out, and through a
        // reconnect it is off screen but still open. Either way back should
        // dismiss it rather than fall through and leave the call — the one
        // outcome no press of back should reach by accident.
        if (_mountedPanel != null) {
          _closePanel();
          return false;
        }

        return !Navigator.of(context).userGestureInProgress;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: StreamCallContainer(
          call: widget.call,
          callConnectOptions: widget.connectOptions,
          // This screen leaves the call on dispose itself, after releasing
          // the video filters, which has to happen before the leave.
          leaveCallOnDispose: false,
          onCancelCallTap: () async {
            await widget.call.reject(reason: CallRejectReason.cancel());
          },
          onCallDisconnected: (disconnectedProperties) {
            final reason = disconnectedProperties.reason;
            // The app's messenger outlives this screen, so what went wrong
            // can still be said on the one the pop lands on.
            final messenger = ScaffoldMessenger.maybeOf(context);

            // `pop` closes the topmost route, which is not always this
            // screen: a dialog can sit above it, and so can a second call
            // screen. Closing that instead would take down whatever the user
            // is actually looking at.
            if (!(ModalRoute.of(context)?.isCurrent ?? false)) {
              setState(() => _closeRequested = true);
              return;
            }

            context.pop();

            final failure = switch (reason) {
              DisconnectReasonReconnectionFailed() =>
                "Couldn't restore the connection to the call.",
              DisconnectReasonUnsupportedNetwork() =>
                'This network blocks calls. Try another network, or turn '
                    'off your VPN.',
              _ => null,
            };
            if (failure != null) {
              messenger?.showSnackBar(
                SnackBar(
                  content: Text(failure),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }

            if (kIsProd &&
                (reason is DisconnectReasonLeft ||
                    reason is DisconnectReasonEnded ||
                    reason is DisconnectReasonLastParticipantLeft)) {
              showFeedbackDialog(context, call: widget.call);
            }
          },
          callContentWidgetBuilder: (BuildContext context, Call call) {
            return StreamCallContent(
              call: call,
              layoutMode: _currentLayoutMode,
              pictureInPictureConfiguration:
                  const PictureInPictureConfiguration(
                    enablePictureInPicture: true,
                  ),
              callParticipantsWidgetBuilder: (context, call) {
                // A small window has no room beside the grid, so the panel
                // covers it instead of docking next to it. A half-open
                // foldable docks it in the half past the fold instead.
                final fullScreen = _panelCoversCall(context);

                final layout = CallSidePanelLayout(
                  animation: _panelAnimation,
                  panel: _panelContent(call, fullScreen: fullScreen),
                  fullScreen: fullScreen,
                  // What the collapsed app bar gave up, handed back to the
                  // grid so it neither moves nor re-tiles while a panel is up.
                  coveredTopExtent: _panelOnScreen(call) ? kToolbarHeight : 0,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_isLivestream)
                        // The host sees the same tile as the viewers.
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.streamSpacing.xs,
                          ),
                          child: StreamLivestreamTile(
                            call: call,
                            child: LivestreamContent(call: call),
                          ),
                        )
                      else
                        StreamCallParticipants(
                          call: call,
                          layoutMode: _currentLayoutMode,
                          callParticipantBuilder: _participantTile,
                        ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: E2eeKeyNotification(
                          call: call,
                          onKeyApplied: (key) =>
                              setState(() => _encryptionKey = key),
                        ),
                      ),
                    ],
                  ),
                );

                // Below a docked panel as well as the call, so the two share
                // a bottom edge. A panel covering the call covers them too.
                return Column(
                  children: [
                    Expanded(child: layout),
                    if (!fullScreen || !_panelOnScreen(call))
                      ClosedCaptionsWidget(call: call),
                  ],
                );
              },
              callAppBarWidgetBuilder: (context, call) {
                // A small window gives the whole body to the panel, the app
                // bar's row included. A zero-height bar rather than null,
                // because null falls back to the SDK's own.
                if (_panelCoversCall(context) && _panelOnScreen(call)) {
                  return PreferredSize(
                    preferredSize: Size.zero,
                    // Scaffold sizes this slot from the child rather than the
                    // preferred size, and strips the top inset from the body's
                    // MediaQuery either way — so the status bar's strip has to
                    // be held open here or the panel runs under the notch.
                    child: SizedBox(height: MediaQuery.paddingOf(context).top),
                  );
                }

                // A wide window carries the layout toggle and leaving in the
                // control bar, which is where the design puts them, so the app
                // bar only holds them below that breakpoint. Otherwise both
                // ends of the screen offer the same two controls, and the call
                // has two ways to hang up a few hundred pixels apart.
                final isCompact = !context.streamScreenSize.isLarge;

                if (!isCompact) return _largeAppBar(context, call);

                return CallAppBar(
                  call: call,
                  showLeaveCallAction: isCompact,
                  onLeaveCallTap: () => unawaited(
                    _leaveCall(call, initiator: LeaveInitiator.user),
                  ),
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isCompact && !_isLivestream)
                        _layoutToggle(
                          menuDirection: StreamMenuDirection.down,
                        ),
                      // A livestream host gets the go live button instead of
                      // the layout toggle.
                      if (_isLivestream) LivestreamGoLiveButton(call: call),
                      if (StreamFlipCameraButton.isSupported)
                        _flipCameraButton(call),
                    ],
                  ),
                  title: StreamCallDurationBadge(call: call),
                );
              },
              callControlsWidgetBuilder: _callControls,
            );
          },
        ),
      ),
    );

    // Keeps the call app bar clear of a rounded display corner where iOS
    // reports no top inset, as the home and lobby screens do.
    return MinimumTopInset(child: screen);
  }
}

/// The current user's avatar and name, for the app bar on a large screen.
class _CurrentUserLabel extends StatelessWidget {
  const _CurrentUserLabel({required this.user});

  final UserInfo user;

  @override
  Widget build(BuildContext context) {
    final name = user.name.isNotEmpty ? user.name : user.id;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: context.streamSpacing.sm,
      children: [
        StreamAvatarTheme(
          data: const StreamAvatarThemeData(size: StreamAvatarSize.lg),
          child: StreamUserAvatar(user: user),
        ),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.streamTextTheme.bodyEmphasis.copyWith(
              color: context.streamColorScheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Opens and closes the call's picture-in-picture window on the web.
class _PictureInPictureButton extends StatelessWidget {
  const _PictureInPictureButton();

  @override
  Widget build(BuildContext context) {
    final controller = StreamPictureInPictureWebController.maybeOf(context);
    if (controller == null || !controller.isSupported) {
      return const SizedBox.shrink();
    }

    final isOpen = controller.isOpen;
    final strings = context.streamVideoTranslations;
    return CallFeatureButton(
      icon: Icon(context.streamIcons.pipFill),
      tooltip: isOpen
          ? strings.pictureInPictureClose
          : strings.pictureInPictureOpen,
      selected: isOpen,
      onPressed: isOpen ? controller.close : () => unawaited(controller.open()),
    );
  }
}

class _ShowChatButton extends StatefulWidget {
  const _ShowChatButton({
    required this.channel,
    required this.selected,
    required this.onPressed,
  });

  /// The call's chat channel, or null while it is still connecting — the
  /// button is disabled until it arrives.
  final Channel? channel;

  /// Whether the chat panel is the one currently open.
  final bool selected;

  /// Called to open or close the chat panel.
  final VoidCallback onPressed;

  @override
  State<_ShowChatButton> createState() => __ShowChatButtonState();
}

class __ShowChatButtonState extends State<_ShowChatButton> {
  StreamSubscription<int>? _unreadCountSubscription;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _listenToUnreadCount();
  }

  void _listenToUnreadCount() {
    _unreadCountSubscription = widget.channel?.state?.unreadCountStream.listen(
      (count) => setState(() => _unreadCount = count),
    );
  }

  @override
  void didUpdateWidget(covariant _ShowChatButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.channel?.state != oldWidget.channel?.state) {
      _unreadCountSubscription?.cancel();
      _listenToUnreadCount();
    }
  }

  @override
  void dispose() {
    _unreadCountSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CallFeatureButton(
      icon: Icon(context.streamIcons.messageBubblesFill),
      tooltip: 'Chat',
      selected: widget.selected,
      badge: CallControlNotificationBadge(count: _unreadCount),
      onPressed: widget.channel != null ? widget.onPressed : null,
    );
  }
}
