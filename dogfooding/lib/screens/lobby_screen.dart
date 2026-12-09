// 🎯 Dart imports:
import 'dart:async';

// 📦 Package imports:
import 'package:flutter/material.dart';
import 'package:stream_video_filters/stream_video_filters.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../app/user_auth_controller.dart';
import '../di/injector.dart';
import '../utils/app_features.dart';
import '../utils/call_encryption.dart';
import '../utils/e2ee.dart';
import '../utils/random_words.dart';
import '../widgets/lobby_encryption.dart';
import '../widgets/lobby_hifi_audio.dart';
import '../widgets/minimum_top_inset.dart';
import '../widgets/user_actions_avatar.dart';

/// Hands the call over to the call screen once the lobby is done with it.
///
/// [encryptionKey] is the passphrase the call's shared key was derived from,
/// null for a call that is not encrypted or whose key arrived as raw bytes. It
/// travels with the call because the key itself cannot: the encryption manager
/// takes the derived bytes and never gives them back, so the passphrase has to
/// be carried by whoever wants to show it again.
typedef OnJoinCallPressed =
    void Function({
      required Call call,
      required CallConnectOptions connectOptions,
      String? encryptionKey,
    });

/// The dogfooding lobby: the SDK's [StreamLobbyView] under this app's own
/// chrome, with a background-blur toggle spliced into the control row and the
/// encryption settings in the footer.
class LobbyScreen extends StatefulWidget {
  const LobbyScreen({
    super.key,
    required this.onJoinCallPressed,
    required this.call,
    this.callExists = true,
    this.initialEncryptionKey,
    this.onEncryptionKeyChanged,
  });

  final OnJoinCallPressed onJoinCallPressed;
  final Call call;

  /// A shared passphrase that arrived with an invite — a scanned QR code or a
  /// followed link.
  final String? initialEncryptionKey;

  /// Called with the shared passphrase whenever the user changes it, null
  /// when there is none.
  final ValueChanged<String?>? onEncryptionKeyChanged;

  /// Whether [call] has already been created on the backend.
  ///
  /// When false this screen owns its creation, which happens on the way to
  /// joining.
  final bool callExists;

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  late final _logger = taggedLogger(tag: 'SV:Dogfooding:LobbyScreen');

  final _userAuthController = locator.get<UserAuthController>();

  /// Whether this platform can encrypt and decrypt at all.
  ///
  /// Only Android, iOS, macOS and the web ship the encryption manager, so
  /// everywhere else the switch is gone and an encrypted call cannot be
  /// joined.
  final bool _encryptionSupported = EncryptionManager.isSupported;

  /// Whether the device can blur the background, which shows the blur toggle.
  bool _blurSupported = false;

  /// Whether to create the call encrypted. Only meaningful until the call
  /// exists, after which the call itself is the answer.
  bool _encryptionEnabled = false;

  /// The shared passphrase, empty when encryption is off.
  String _encryptionKey = '';

  /// Whether the invite brought the key and it was not unlocked since. For a
  /// call that already exists, that key is the one it was encrypted with, so
  /// it is locked against accidental edits.
  bool _keyFromInvite = false;
  final _encryptionKeyController = TextEditingController();

  /// Whether the call is being created; both the switch and the join button
  /// are inert meanwhile.
  bool _creatingCall = false;

  /// Whether the call has been created from this screen.
  bool _created = false;

  /// Whether the call exists: either it already did, or this screen made it.
  bool get _callExists => widget.callExists || _created;

  /// Whether the call being joined is encrypted: its own setting once it
  /// exists, the switch until then.
  bool get _willBeEncrypted => _callExists
      ? isCallEncrypted(widget.call.state.value.settings)
      : _encryptionEnabled;

  /// Set once the call has been handed to the call screen, which owns the
  /// encryption manager from then on.
  bool _joining = false;

  /// The lobby's controller, kept here so the HiFi switch can close the
  /// preview tracks and open them again on the call's new factory.
  late StreamLobbyController _lobbyController;

  /// Whether the call is joined with the HiFi audio policy. Off by default.
  bool _hiFiAudioEnabled = false;

  /// Whether the HiFi policy is being changed. Join and the switch are inert
  /// meanwhile, since the preview tracks are closed and not yet reopened.
  bool _changingHiFiAudio = false;

  @override
  void initState() {
    super.initState();
    _lobbyController = StreamLobbyController(call: widget.call);
    if (AppFeature.backgroundBlur.isSupported) {
      unawaited(
        StreamVideoFilters.isSupported().then((supported) {
          if (!supported) return;
          // Downloads the video effects while the user sets up the call, so
          // the first one applies quickly. Only does work on web.
          unawaited(StreamVideoFilters.preload());
          if (mounted) setState(() => _blurSupported = true);
        }),
      );
    }

    // An invite that carries a key is an invite to an encrypted call, so the
    // user has nothing to fill in. For a call that does not exist yet, it also
    // decides that the call is created encrypted — which is why a platform
    // that cannot encrypt ignores the key rather than creating a call it
    // would then be locked out of.
    final invitedKey = widget.initialEncryptionKey;
    if (_encryptionSupported && invitedKey != null && invitedKey.isNotEmpty) {
      _encryptionEnabled = true;
      _keyFromInvite = true;
      _setEncryptionKey(invitedKey);
    }
  }

  @override
  void didUpdateWidget(LobbyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A controller is only good for the call it was made for.
    if (widget.call != oldWidget.call) {
      _lobbyController.dispose();
      _lobbyController = StreamLobbyController(call: widget.call);
    }
  }

  @override
  void dispose() {
    // Leaves the tracks running when the lobby handed them to the call.
    _lobbyController.dispose();
    _encryptionKeyController.dispose();
    if (!_joining) unawaited(widget.call.clearE2EEManager());
    super.dispose();
  }

  /// Creates the call if this screen owns its creation, attaches the
  /// encryption manager, and hands the call to the call screen.
  ///
  /// Returns false without joining when any of that fails, which leaves the
  /// lobby on screen with its preview running.
  Future<bool> _joinCallPressed(CallConnectOptions options) async {
    if (_creatingCall || _changingHiFiAudio) return false;

    // The button is disabled in this state, so this only catches a join that
    // came from somewhere else — a deep link, or a host driving the view.
    if (!_encryptionSupported && _willBeEncrypted) {
      _showError('This call is encrypted, which this platform cannot do.');
      return false;
    }

    // Creation is deferred to here so the encryption switch stays live for as
    // long as it means anything: the mode is fixed at creation, and this is
    // the last moment before it is.
    if (!_callExists) {
      if (!await _createCall() || !mounted) return false;
    }

    // The manager has to be attached before any peer connection exists, and
    // the join happens on the next screen — so this is the last moment.
    final isEncrypted = isCallEncrypted(widget.call.state.value.settings);

    // `getOrCreate` may have found a call somebody else created encrypted,
    // whatever this screen asked for.
    if (isEncrypted && !_encryptionSupported) {
      _showError('This call is encrypted, which this platform cannot do.');
      return false;
    }

    if (isEncrypted && _encryptionKey.isNotEmpty) {
      if (!await _attachE2EE() || !mounted) return false;
    }

    _joining = true;
    widget.onJoinCallPressed(
      call: widget.call,
      connectOptions: options,
      encryptionKey: isEncrypted && _encryptionKey.isNotEmpty
          ? _encryptionKey
          : null,
    );
    return true;
  }

  /// Derives the shared key and attaches a manager to the call.
  Future<bool> _attachE2EE() async {
    if (!_encryptionSupported) {
      _showError('End-to-end encryption is not available on this platform.');
      return false;
    }

    try {
      final keyBytes = await deriveKeyFromPassphrase(_encryptionKey);
      final e2ee = EncryptionManager.create(
        userId: _userAuthController.currentUser!.id,
      );

      await e2ee.setSharedKey(kE2EESharedKeyIndex, keyBytes);
      await widget.call.setE2EEManager(e2ee);
      return true;
    } catch (e, stk) {
      _logger.e(() => 'Failed to enable E2EE: $e\n$stk');
      _showError('Could not enable encryption: $e');
      return false;
    }
  }

  Future<bool> _createCall() async {
    setState(() => _creatingCall = true);

    try {
      final result = await widget.call.getOrCreate(
        video: true,
        encryption: _encryptionEnabled && _encryptionSupported
            ? const StreamEncryptionSettings(mode: StreamEncryptionMode.autoOn)
            : null,
      );

      if (result is Failure) {
        _showError('Could not create the call: ${result.videoError.message}');
        return false;
      }

      _created = true;
      return true;
    } catch (e) {
      _showError('Could not create the call: $e');
      return false;
    } finally {
      if (mounted) setState(() => _creatingCall = false);
    }
  }

  Future<void> _toggleHiFiAudio(bool enabled) async {
    // Once a join has the tracks, closing them would join with stopped ones.
    if (_changingHiFiAudio ||
        _creatingCall ||
        _lobbyController.tracksHandedOver) {
      return;
    }
    setState(() => _changingHiFiAudio = true);

    // Changing the policy discards the factory the preview tracks run on, so
    // they are closed first and opened again on the new factory, in the state
    // the user left them.
    final controller = _lobbyController;
    final microphoneEnabled = controller.microphoneEnabled;
    final cameraEnabled = controller.cameraEnabled;

    var applied = false;
    try {
      await Future.wait([
        controller.setMicrophoneEnabled(enabled: false),
        controller.setCameraEnabled(enabled: false),
      ]);
      if (!mounted) return;

      applied = _applyHiFiAudio(enabled: enabled);

      if (microphoneEnabled) {
        unawaited(controller.setMicrophoneEnabled(enabled: true));
      }
      if (cameraEnabled) {
        unawaited(controller.setCameraEnabled(enabled: true));
      }
    } finally {
      if (mounted) {
        setState(() {
          if (applied) _hiFiAudioEnabled = enabled;
          _changingHiFiAudio = false;
        });
      }
    }

    if (!applied) {
      _showError('Could not change the audio policy for this call.');
    }
  }

  /// HiFi bypasses voice processing, which on iOS turns on stereo playout and
  /// keeps Bluetooth headphones on A2DP instead of the mono hands-free profile.
  ///
  /// Returns whether the policy was applied.
  bool _applyHiFiAudio({required bool enabled}) {
    final result = widget.call.setAudioConfigurationPolicy(
      enabled ? const AudioConfigurationPolicy.hiFi() : null,
    );
    if (result is Failure) {
      _logger.w(
        () => 'Failed to set the audio policy: ${result.videoError.message}',
      );
      return false;
    }
    return true;
  }

  /// Records the encryption mode to create the call with.
  void _toggleEncryption(bool enabled) {
    setState(() {
      _encryptionEnabled = enabled;
      _setEncryptionKey(
        enabled
            ? (_encryptionKey.isNotEmpty ? _encryptionKey : getRandomWords())
            : '',
      );
    });
    _reportEncryptionKey();
  }

  void _setEncryptionKey(String key) {
    _encryptionKey = key;
    _encryptionKeyController.text = key;
  }

  void _reportEncryptionKey() => widget.onEncryptionKeyChanged?.call(
    _encryptionKey.isEmpty ? null : _encryptionKey,
  );

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.streamTextTheme;
    final spacing = context.streamSpacing;
    final currentUser = _userAuthController.currentUser!;

    // Picking a preset is a demo of what a host can do, not something the SDK
    // does: StreamLobbyView defaults to StreamLobbyActions.simple() everywhere.
    //
    // The choice is by platform, not by window width. A phone has no room for
    // a settings row at any size, so the device choice goes on the toggles'
    // carets; anything with a pointer gets the fields, however narrow the
    // window is. Width still decides the *layout* — whether the control row
    // sits on the preview or below it — but that is StreamLobbyView's business
    // and it needs nothing from here.
    final extras = [
      const StreamLobbyParticipantsButton(),
      if (_blurSupported) const _BlurToggle(),
    ];
    final actions = isMobileDevice
        ? StreamLobbyActions.regular(extraControls: extras)
        : StreamLobbyActions.full(extraControls: extras);

    // An `auto-on` call requires every participant to encrypt, so the
    // server rejects a join without a key.
    final lobby = PartialCallStateBuilder(
      call: widget.call,
      selector: (state) => isCallEncrypted(state.settings),
      builder: (context, isEncrypted) {
        final willBeEncrypted = _callExists ? isEncrypted : _encryptionEnabled;
        final needsKey = willBeEncrypted && _encryptionKey.isEmpty;
        // An encrypted call is unreachable from a platform without the
        // encryption manager: every frame would arrive undecryptable.
        final blocked = willBeEncrypted && !_encryptionSupported;

        return StreamLobbyView.withController(
          controller: _lobbyController,
          actions: actions,
          title: Text('Set up your call', style: textTheme.headingLg),
          joinButtonLabel: const Text('Start a test call'),
          joinEnabled:
              !needsKey && !blocked && !_creatingCall && !_changingHiFiAudio,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: spacing.sm,
            children: [
              LobbyEncryption(
                call: widget.call,
                callExists: _callExists,
                supported: _encryptionSupported,
                encryptionEnabled: _encryptionEnabled,
                encryptionKey: _encryptionKey,
                keyReadOnly: _keyFromInvite && _callExists,
                busy: _creatingCall,
                keyController: _encryptionKeyController,
                onEncryptionToggled: _toggleEncryption,
                onEncryptionKeyChanged: (value) {
                  final next = value.trim();
                  final wasEmpty = _encryptionKey.isEmpty;
                  _encryptionKey = next;
                  // Only the join button and the hint depend on the key, and
                  // only on whether there is one at all.
                  if (wasEmpty != next.isEmpty) setState(() {});
                  _reportEncryptionKey();
                },
                onGenerateKey: () {
                  setState(() => _setEncryptionKey(getRandomWords()));
                  _reportEncryptionKey();
                },
                onEditKey: () => setState(() => _keyFromInvite = false),
              ),
              // Inert while a device is still opening: that track
              // would land on the factory the policy change discards.
              ListenableBuilder(
                listenable: _lobbyController,
                builder: (context, _) => LobbyHiFiAudio(
                  enabled: _hiFiAudioEnabled,
                  onChanged:
                      _changingHiFiAudio ||
                          _creatingCall ||
                          _lobbyController.tracksHandedOver ||
                          _lobbyController.isOpeningMicrophone ||
                          _lobbyController.isOpeningCamera
                      ? null
                      : _toggleHiFiAudio,
                ),
              ),
            ],
          ),
          onJoinCallPressed: _joinCallPressed,
        );
      },
    );

    return MinimumTopInset(
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          leading: Padding(
            padding: kAppBarAvatarPadding,
            child: StreamUserAvatar(user: currentUser),
          ),
          leadingWidth: kAppBarAvatarLeadingWidth,
          titleSpacing: 4,
          centerTitle: false,
          title: Text(currentUser.name, style: textTheme.headingXs),
          actions: [
            StreamButton.icon(
              style: .secondary,
              type: .ghost,
              icon: Icon(context.streamIcons.leave),
              onPressed: () => Navigator.maybePop(context),
            ),
          ],
        ),
        // A half-open fold splits the lobby, and each half scrolls on its
        // own, so it is not put in a scroll view of its own here.
        body: StreamDisplayFold.maybeOf(context) != null
            ? lobby
            : Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.md,
                    vertical: spacing.xxl,
                  ),
                  child: lobby,
                ),
              ),
      ),
    );
  }
}

/// Blurs whatever is behind the user in the preview.
///
/// A feature button rather than a control: it is off by default and should
/// read as switched on, not as something taken away.
class _BlurToggle extends StatelessWidget {
  const _BlurToggle();

  static final _logger = taggedLogger(tag: 'SV:Dogfooding:BlurToggle');

  /// The filter the toggle applies, which the lobby carries into the call.
  static final _blur = BackgroundBlurFilter();

  Future<void> _setEnabled(StreamLobbyController lobby, bool enabled) async {
    final result = await lobby.setVideoFilter(enabled ? _blur : null);
    if (result case Failure(:final error)) {
      _logger.e(() => 'Could not change the background blur: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lobby = StreamLobbyScope.of(context);
    final enabled = lobby.videoFilter == _blur;

    return Tooltip(
      message: enabled ? 'Disable background blur' : 'Enable background blur',
      child: CallFeatureButton(
        icon: Icon(
          enabled
              ? context.streamIcons.blurFill
              : context.streamIcons.blurOffFill,
        ),
        selected: enabled,
        onPressed: () => unawaited(_setEnabled(lobby, !enabled)),
      ),
    );
  }
}
