import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' as chat;
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_hls/stream_video_hls.dart';

import '../app/user_auth_controller.dart';
import '../core/model/environment.dart';
import '../core/repos/app_preferences.dart';
import '../core/repos/user_chat_repository.dart';
import '../di/injector.dart';
import '../router/routes.dart';
import '../utils/app_call.dart';
import '../utils/call_encryption.dart';
import '../utils/call_lookup.dart';
import '../widgets/side_panel/chat_panel_body.dart';
import 'call_screen.dart';
import 'lobby_screen.dart';

/// The page behind `/join/<callId>`: the lobby for the call, then the call
/// itself.
///
/// The route carries only the call id, so the address always names the call.
/// A call the app is already ringing or in opens on the call screen; any other
/// opens in the lobby. Leaving the lobby for the call stays on this page.
class CallRoutePage extends StatefulWidget {
  const CallRoutePage({
    super.key,
    required this.callId,
    required this.callType,
    this.linkHost,
    this.encryptionKey,
    this.publishOptions,
  });

  /// Id of the call to open.
  final String callId;

  /// Type of the call to open.
  final StreamCallType callType;

  /// Host of the link that opened the app, empty when the navigation did not
  /// come from a link. It is the only place the app learns which environment
  /// the call lives in.
  final String? linkHost;

  /// The shared passphrase that came with the navigation, null when none did.
  final String? encryptionKey;

  /// Codec overrides for a call this page makes, null for none.
  final ClientPublishOptions? publishOptions;

  /// Hands [call] to the next page that opens for its id, so a call the app
  /// already set up — one it is ringing, one ringing in, or one accepted from
  /// a notification — is shown instead of a fresh call with the same id.
  ///
  /// A call that has ended by the time the page opens closes the page.
  static void handOff(Call call) => _handedOff[call.callCid.value] = call;

  /// Handed-off calls by their call cid.
  static final _handedOff = <String, Call>{};

  @override
  State<CallRoutePage> createState() => _CallRoutePageState();
}

typedef _JoinOptions = ({
  CallConnectOptions connectOptions,
  String? encryptionKey,
});

class _CallRoutePageState extends State<CallRoutePage> {
  late final _callCid = StreamCallCid.from(
    type: widget.callType,
    id: widget.callId,
  );

  Call? _call;
  bool _callExists = false;

  /// Whether the user only watches [_call], a livestream: they get the
  /// livestream player instead of the lobby and the call screen.
  bool _isLivestreamViewer = false;

  /// The call's chat channel, shown beside the livestream player once it is
  /// watched.
  chat.Channel? _chatChannel;

  /// Why the call could not be opened, null while it can.
  String? _error;

  /// Whether the call screen is showing rather than the lobby.
  bool _inCall = false;

  /// What the lobby settled on, null when the call skipped the lobby.
  _JoinOptions? _joinOptions;

  @override
  void initState() {
    super.initState();
    _openCall();
  }

  Future<void> _openCall() async {
    try {
      final handedOff = CallRoutePage._handedOff.remove(_callCid.value);
      if (handedOff != null && handedOff.state.value.status.isDisconnected) {
        _close();
        return;
      }

      final existing = handedOff ?? _activeCall();
      if (existing != null && !existing.state.value.status.isIdle) {
        setState(() {
          _call = existing;
          _inCall = true;
          // A joined call already knows its capabilities.
          _isLivestreamViewer = _watchesOnly(existing);
        });
        return;
      }

      await _switchEnvironmentIfNeeded();

      final call =
          existing ??
          makeAppCall(
            widget.callId,
            callType: widget.callType,
            publishOptions: widget.publishOptions,
          );

      // The call may not exist yet. Creation is left to the lobby, because
      // that is where the encryption mode is chosen and the mode is fixed at
      // creation.
      final lookup = await lookupCallExists(call);
      if (lookup is Failure) {
        debugPrint('Could not look up call ${widget.callId}: ${lookup.error}');
        if (mounted) setState(() => _error = lookup.videoError.message);
        return;
      }

      if (!mounted) return;
      final callExists = (lookup as Success<bool>).data;
      setState(() {
        _call = call;
        _callExists = callExists;
        _isLivestreamViewer = callExists && _watchesOnly(call);
      });
      if (_isLivestreamViewer) unawaited(_watchChat(call));
    } catch (e, stk) {
      debugPrint('Could not open call ${widget.callId}: $e');
      debugPrintStack(stackTrace: stk);
      if (mounted) setState(() => _error = e.toString());
    }
  }

  /// Whether [call] is a livestream this user only watches. Hosts, who can
  /// publish video, go through the lobby to the call screen, and so does an
  /// encrypted livestream, since the lobby attaches its key.
  static bool _watchesOnly(Call call) {
    if (call.type != StreamCallType.liveStream()) return false;
    if (isCallEncrypted(call.state.value.settings)) return false;

    final capabilities = call.state.value.ownCapabilities;
    return !capabilities.contains(CallPermission.sendVideo);
  }

  /// Connects the viewer to chat and watches [call]'s chat channel, with the
  /// same chat user as the call screen.
  Future<void> _watchChat(Call call) async {
    try {
      final chatRepo = locator.get<UserChatRepository>();
      final user = locator.get<UserAuthController>().currentUser;
      if (user == null) return;
      final environment = locator.get<AppPreferences>().environment;
      if (chatRepo.currentUser == null) {
        await chatRepo.connectUser(
          chat.User(
            id: md5.convert(utf8.encode(user.id)).toString(),
            name: user.name,
            image: user.image,
          ),
          environment,
        );
      }
      final channel = await chatRepo.createChannel(call.id, environment);
      if (mounted) setState(() => _chatChannel = channel);
    } catch (e, stk) {
      debugPrint('Could not watch the livestream chat: $e');
      debugPrintStack(stackTrace: stk);
    }
  }

  @override
  void dispose() {
    // Leaving this page any way at all (system back included) leaves the
    // call as the user, so the player is told not to leave it itself.
    if (_isLivestreamViewer) {
      unawaited(locator.get<UserChatRepository>().disconnectUser());
      unawaited(
        _call?.leave(
          reason: const DisconnectReason.left(initiator: LeaveInitiator.user),
        ),
      );
    }
    super.dispose();
  }

  /// Keeps the page for a livestream that ended, so the viewer sees that it
  /// did; any other disconnect closes it.
  void _onViewerDisconnected(CallDisconnectedProperties properties) {
    final reason = properties.reason;
    if (reason is DisconnectReasonEnded) return;

    final message = switch (reason) {
      DisconnectReasonLeft() => null,
      DisconnectReasonFailure(:final error) =>
        'The livestream disconnected: ${error.message}',
      DisconnectReasonReconnectionFailed() =>
        "Couldn't restore the connection to the livestream.",
      DisconnectReasonUnsupportedNetwork() =>
        'This network blocks calls. Try another network, or turn off your '
            'VPN.',
      _ => 'The livestream disconnected.',
    };
    if (message != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
    }
    _close();
  }

  /// Whether [_close] has been asked for, so a second tap does not pop the
  /// page under this one too.
  bool _closing = false;

  /// Leaves this page once it is on screen.
  void _close() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        HomeRoute().go(context);
      }
    });
  }

  /// The call the client is in with this call cid.
  Call? _activeCall() {
    return locator
        .get<StreamVideo>()
        .activeCalls
        .where((call) => call.callCid == _callCid)
        .firstOrNull;
  }

  /// A link carries its environment in its host, so a link to staging must not
  /// be joined against pronto.
  ///
  /// Re-initialising the injector tears down the video and chat clients and
  /// reconnects them, so it only happens when the link actually points
  /// somewhere other than where the app is already pointing.
  Future<void> _switchEnvironmentIfNeeded() async {
    final host = widget.linkHost;
    if (host == null || host.isEmpty) return;

    final target = Environment.fromHost(host);
    if (locator.get<AppPreferences>().environment == target) return;

    final user = locator.get<UserAuthController>().currentUser;
    if (user == null) return;

    await AppInjector.reset();
    await AppInjector.init(forceEnvironment: target);
    await locator.get<UserAuthController>().login(user.toUser(), target);
  }

  @override
  Widget build(BuildContext context) {
    final call = _call;
    final error = _error;
    if (error != null || call == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: error != null
              ? _JoinFailed(callId: widget.callId, error: error)
              : const CircularProgressIndicator.adaptive(),
        ),
      );
    }

    if (_isLivestreamViewer) {
      final player = LivestreamPlayer(
        call: call,
        onCallDisconnected: _onViewerDisconnected,
        // Closing the page leaves the call; see [dispose].
        leaveCallOnDispose: false,
        hls: const LivestreamHlsOptions(
          videoBuilder: StreamHlsVideoRenderer.builder,
        ),
        pictureInPictureConfiguration: const PictureInPictureConfiguration(
          enablePictureInPicture: true,
        ),
        backButtonBuilder: (context) => StreamToolbarButton.icon(
          icon: Icon(context.streamIcons.xmark),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: _close,
        ),
      );
      final channel = _chatChannel;
      if (channel == null) return player;
      final chatPanel = Material(child: ChatPanelBody(channel: channel));
      return Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth > 700
                ? Row(
                    children: [
                      Expanded(child: player),
                      SizedBox(width: 360, child: chatPanel),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(flex: 3, child: player),
                      Expanded(flex: 2, child: chatPanel),
                    ],
                  ),
          ),
        ),
      );
    }

    if (_inCall) {
      final options = _joinOptions;
      return CallScreen(
        call: call,
        connectOptions: options?.connectOptions,
        encryptionKey: options?.encryptionKey,
      );
    }

    return LobbyScreen(
      call: call,
      callExists: _callExists,
      initialEncryptionKey: widget.encryptionKey,
      onEncryptionKeyChanged: _showEncryptionKeyInAddress,
      onJoinCallPressed:
          ({
            required call,
            required connectOptions,
            encryptionKey,
          }) {
            setState(() {
              _inCall = true;
              _joinOptions = (
                connectOptions: connectOptions,
                // The passphrase the lobby settled on, so the call screen can
                // put it in the invite it offers.
                encryptionKey: encryptionKey,
              );
            });
          },
    );
  }

  /// Puts [key] in the browser's address as `encryption_key`, so the address
  /// is an invite to the call.
  void _showEncryptionKeyInAddress(String? key) {
    if (!kIsWeb) return;
    final current = GoRouter.of(context).routeInformationProvider.value.uri;
    final query = {...current.queryParameters}..remove('encryption_key');
    if (key != null) query['encryption_key'] = key;
    final uri = Uri(
      path: current.path,
      queryParameters: query.isEmpty ? null : query,
    );
    SystemNavigator.routeInformationUpdated(uri: uri, replace: true);
  }
}

class _JoinFailed extends StatelessWidget {
  const _JoinFailed({required this.callId, required this.error});

  final String callId;
  final String error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Could not open call $callId',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Check the call id or your connection, then try again.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => HomeRoute().go(context),
            child: const Text('Go to home'),
          ),
        ],
      ),
    );
  }
}
