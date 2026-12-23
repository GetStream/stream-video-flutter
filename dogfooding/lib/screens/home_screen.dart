// 🎯 Dart imports:
import 'dart:async';
import 'dart:math' as math;

// 📦 Package imports:
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter_background.dart';
import 'package:stream_video_push_notification/stream_video_push_notification.dart';

// 🌎 Project imports:
import '../app/user_auth_controller.dart';
import '../core/model/environment.dart';
import '../core/repos/app_preferences.dart';
import '../di/injector.dart';
import '../router/routes.dart';
import '../utils/app_call.dart';
import '../utils/assets.dart';
import '../utils/consts.dart';
import '../utils/dialog_anchor.dart';
import '../utils/loading_dialog.dart';
import '../utils/ring_members.dart';
import '../widgets/environment_switcher.dart';
import '../widgets/minimum_top_inset.dart';
import '../widgets/user_actions_avatar.dart';
import 'call_route_page.dart';
import 'qr_code_scanner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _appPreferences = locator.get<AppPreferences>();
  late final _userAuthController = locator.get<UserAuthController>();
  late final _callIdController = TextEditingController();

  /// A shared passphrase that came in with a scanned or followed invite, and
  /// the call id it was for.
  ({String callId, String key})? _invitedEncryptionKey;

  @override
  void initState() {
    if (CurrentPlatform.isMobile || CurrentPlatform.isWeb) {
      () async {
        await [
          Permission.camera,
          Permission.microphone,
          Permission.notification,
        ].request();
      }();

      StreamVideoPushNotificationManager.ensureFullScreenIntentPermission();
    }

    StreamBackgroundService.init(
      StreamVideo.instance,
      onButtonClick: (call, type, serviceType) async {
        switch (serviceType) {
          case ServiceType.call:
            await call.reject(reason: CallRejectReason.cancel());
          case ServiceType.screenSharing:
            await StreamVideoFlutterBackground.stopService(
              ServiceType.screenSharing,
              callCid: call.callCid.value,
            );

            await call.setScreenShareEnabled(enabled: false);
        }
      },
    );

    super.initState();
  }

  /// The call types the join field takes as a `<type>:<id>` prefix.
  static const _prefixTypes = {
    'default',
    'livestream',
    'audio_room',
    'development',
  };

  /// Splits a known call type off [input], such as `livestream:<id>`, where
  /// `livestream:` alone starts a new one. Anything else is the call id as
  /// typed, colons included.
  static ({StreamCallType? callType, String callId}) _parseCallId(
    String input,
  ) {
    final colon = input.indexOf(':');
    final prefix = colon > 0 ? input.substring(0, colon) : null;
    if (prefix == null || !_prefixTypes.contains(prefix)) {
      return (callType: null, callId: input);
    }

    return (
      callType: StreamCallType.fromString(prefix),
      callId: input.substring(colon + 1),
    );
  }

  Future<void> _getOrCreateCall({List<String> memberIds = const []}) async {
    var (:callType, :callId) = _parseCallId(_callIdController.text.trim());

    // Always generate a new call id for ringing
    if (callId.isEmpty || memberIds.isNotEmpty) {
      callId = generateAlphanumericString(12);
    }

    if (memberIds.isEmpty) {
      final invited = _invitedEncryptionKey;
      final encryptionKey = invited?.callId == callId ? invited?.key : null;
      unawaited(
        context.push<void>(
          JoinRoute(callId: callId).locationFor(
            callType: callType,
            encryptionKey: encryptionKey,
          ),
        ),
      );
      return;
    }

    unawaited(showLoadingIndicator(context));

    // Ringing always makes a default call.
    final call = makeAppCall(callId);

    try {
      final result = await call.getOrCreate(
        memberIds: memberIds,
        ringing: true,
        video: true,
      );

      if (!mounted) return;

      result.foldResult(
        success: (_) {
          // The page opens on the call screen, since the call is ringing.
          CallRoutePage.handOff(call);
          unawaited(
            context.push<void>(
              JoinRoute(callId: callId).locationFor(callType: call.type),
            ),
          );
        },
        failure: (failure) => _showError(failure.videoError.message),
      );
    } catch (e, stk) {
      debugPrint('Error creating ringing call: $e');
      debugPrint(stk.toString());
      if (mounted) _showError(e.toString());
    } finally {
      if (mounted) {
        hideLoadingIndicator(context);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 20),
        content: Text('Error: $message'),
      ),
    );
  }

  Future<void> _directCall(BuildContext context) async {
    final controller = TextEditingController();
    final theme = Theme.of(context);

    return showDialog(
      context: context,
      anchorPoint: trailingTopAnchor(context),
      builder: (context) {
        return AlertDialog(
          backgroundColor: theme.scaffoldBackgroundColor,
          title: Text(
            'Enter the IDs of users you want to call (separated by commas)',
            style: context.streamTextTheme.headingSm,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamTextInput(
                controller: controller,
                hintText: 'User IDs',
                // A user id is looked up verbatim, so iOS auto-capitalizing
                // the first letter turns a valid id into one that misses.
                textCapitalization: .none,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 150,
                  child: StreamButton(
                    iconLeft: Icon(context.streamIcons.video),
                    onPressed: () {
                      Navigator.of(context).pop();

                      final memberIds = ringMemberIds(
                        controller.text,
                        currentUserId: _userAuthController.currentUser!.id,
                      );
                      // An empty list would open a call that rings nobody,
                      // not a ringing one, so it is refused instead.
                      if (memberIds.isEmpty) {
                        _showError(
                          'Enter the ID of at least one other user to call.',
                        );
                        return;
                      }

                      _getOrCreateCall(memberIds: memberIds);
                    },
                    child: const Text('Call'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout({bool force = false}) async {
    unawaited(showLoadingIndicator(context));

    var loggedOut = false;
    try {
      final result = await _userAuthController.logout(force: force);
      loggedOut = result.isSuccess;
    } finally {
      if (!loggedOut && mounted) hideLoadingIndicator(context);
    }
    if (loggedOut || !mounted) return;

    final signOutAnyway = await _askToSignOutAnyway();
    if (signOutAnyway == null || !mounted) return;

    await _logout(force: signOutAnyway);
  }

  // The client is disconnected, so the app cannot be used until this is
  // settled.
  Future<bool?> _askToSignOutAnyway() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      anchorPoint: trailingTopAnchor(context),
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Could not sign out'),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          content: const Text(
            'Calls may still ring on this device. '
            'Check your connection and try again.',
          ),
          buttonPadding: const EdgeInsets.all(16),
          actions: [
            StreamButton(
              style: StreamButtonStyle.secondary,
              type: StreamButtonType.outline,
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sign out anyway'),
            ),
            StreamButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _callIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _userAuthController.currentUser;
    assert(currentUser != null, 'User must be logged in to access home screen');

    final textTheme = context.streamTextTheme;
    final colors = context.streamColorScheme;
    final spacing = context.streamSpacing;
    final size = MediaQuery.sizeOf(context);
    final name = currentUser!.name;

    // A short window in landscape has no height for the logo and the form
    // stacked, so the two go side by side and the logo shrinks.
    final compactHeight =
        size.height < StreamScreenSize.smallMaxHeight &&
        size.width > size.height;
    // A half-open foldable puts the intro and the form on either side of the
    // fold, each with half the screen.
    final fold = StreamDisplayFold.maybeOf(context);
    final logoWidth = compactHeight || fold != null
        ? 120.0
        : math.min<double>(
            math.min(size.width, kMaxWidthRegularScreen) * 0.6,
            220,
          );

    final logo = Hero(
      tag: 'stream_logo',
      child: Image.asset(streamVideoIconAsset, width: logoWidth),
    );

    final appTitle = Text('Stream Video Calling', style: textTheme.headingLg);

    final intro = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(height: 24),
        appTitle,
        const SizedBox(height: 24),
        Text(
          'Start a new call, join a meeting by\n'
          'entering the call ID or by scanning\n'
          'a QR code.',
          textAlign: TextAlign.center,
          style: textTheme.bodyDefault.apply(color: colors.textSecondary),
        ),
      ],
    );

    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _JoinForm(
          callIdController: _callIdController,
          onJoinPressed: _getOrCreateCall,
          onEncryptionKeyScanned: (invited) => _invitedEncryptionKey = invited,
          onLogoutPressed: _logout,
          currentEnvironment: _appPreferences.environment,
        ),
        SizedBox(height: spacing.xxl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(child: Container(height: 1, color: colors.borderSubtle)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'OR',
                  style: TextStyle(color: colors.textDisabled),
                ),
              ),
              Expanded(child: Container(height: 1, color: colors.borderSubtle)),
            ],
          ),
        ),
        SizedBox(height: spacing.xxl),
        SizedBox(
          width: double.infinity,
          child: StreamButton(
            onPressed: _getOrCreateCall,
            child: const Text('Start New Call'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: StreamButton(
            style: StreamButtonStyle.secondary,
            type: StreamButtonType.outline,
            onPressed: () => _directCall(context),
            child: const Text('Direct Call'),
          ),
        ),
      ],
    );

    return MinimumTopInset(
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: colors.backgroundApp,
          leading: UserActionsAvatar(currentUser: currentUser),
          leadingWidth: kAppBarAvatarLeadingWidth,
          titleSpacing: 4,
          centerTitle: false,
          title: Text(name, style: textTheme.bodyDefault),
          actions: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: EnvironmentBanner(
                    currentEnvironment: _appPreferences.environment,
                  ),
                ),
                StreamButton.icon(
                  type: .ghost,
                  style: .secondary,
                  icon: const Icon(Icons.logout),
                  onPressed: _logout,
                ),
              ],
            ),
          ],
        ),
        // The app bar clears the top inset. The sides are cleared here, and the
        // bottom inside the scroll view so the content can scroll past it.
        body: SafeArea(
          top: false,
          bottom: false,
          child: fold != null
              ? SplitAtFold(
                  posture: fold.posture,
                  gap: spacing.md * 2,
                  start: _foldHalf(context, intro),
                  end: _foldHalf(
                    context,
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: kMaxWidthRegularScreen,
                      ),
                      child: actions,
                    ),
                  ),
                )
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(14).add(
                      EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom,
                      ),
                    ),
                    child: compactHeight
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: kMaxWidthRegularScreen * 2,
                            ),
                            child: Row(
                              spacing: spacing.xl,
                              children: [
                                Expanded(child: intro),
                                Expanded(child: actions),
                              ],
                            ),
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: kMaxWidthRegularScreen,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                intro,
                                const SizedBox(height: 44),
                                actions,
                              ],
                            ),
                          ),
                  ),
                ),
        ),
      ),
    );
  }

  /// One half of a folded screen, its content centred and scrolling when it
  /// does not fit.
  Widget _foldHalf(BuildContext context, Widget child) => Center(
    child: SingleChildScrollView(
      padding: EdgeInsets.all(context.streamSpacing.md),
      child: child,
    ),
  );
}

class _JoinForm extends StatelessWidget {
  const _JoinForm({
    required this.callIdController,
    required this.onJoinPressed,
    required this.onEncryptionKeyScanned,
    required this.onLogoutPressed,
    required this.currentEnvironment,
  });

  final TextEditingController callIdController;
  final VoidCallback onJoinPressed;

  final ValueChanged<({String callId, String key})?> onEncryptionKeyScanned;
  final VoidCallback onLogoutPressed;
  final Environment currentEnvironment;

  @override
  Widget build(BuildContext context) {
    final spacing = context.streamSpacing;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Flexible(
              child: StreamTextInput(
                controller: callIdController,
                hintText: 'Enter call id',
                // A call id is matched verbatim, so iOS auto-capitalizing the
                // first letter sends you to a different call — or to one that
                // does not exist.
                textCapitalization: .none,
                style: .new(
                  contentPadding: .only(left: spacing.md),
                ),
                trailing: CurrentPlatform.isMobile
                    ? _scanQRButton(context)
                    : _refreshIconButton(),
              ),
            ),
            const SizedBox(width: 12),
            ValueListenableBuilder(
              valueListenable: callIdController,
              builder: (context, value, _) {
                final hasText = value.text.isNotEmpty;
                return StreamButton(
                  type: StreamButtonType.ghost,
                  onPressed: hasText ? onJoinPressed : () {},
                  child: const Text('Join call'),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _refreshIconButton() => StreamButton.icon(
    style: .secondary,
    type: .ghost,
    icon: const Icon(Icons.refresh),
    onPressed: () {
      // generate a 10 character nanoId for call id
      final callId = generateAlphanumericString(10);
      callIdController.value = TextEditingValue(
        text: callId,
        selection: TextSelection.collapsed(offset: callId.length),
      );
    },
  );

  Widget _scanQRButton(BuildContext context) => StreamButton.icon(
    icon: Icon(context.streamIcons.qrCodeFill),
    style: .secondary,
    type: .ghost,
    onPressed: () async {
      final result = await QrCodeScanner.scan(context);

      if (context.mounted && result != null) {
        await _handleJoinUrl(context, result);
      }
    },
  );

  Future<void> _handleJoinUrl(BuildContext context, String url) async {
    Uri uri;
    try {
      uri = Uri.parse(url);
    } on FormatException catch (_) {
      return;
    }

    final Environment environment;
    try {
      environment = Environment.fromBaseUrl(uri.origin);
    } on Exception catch (_) {
      return;
    }

    if (environment == Environment.livestream) {
      // Example: https://livestream-react-demo.vercel.app/?id=6G9bxsMaFbMiGvLWWP85d&type=livestream
      final callId = uri.queryParameters['id'];
      if (callId != null) {
        await LivestreamRoute(callId: callId).push<void>(context);
      }
      return;
    }

    if (environment != currentEnvironment) {
      if (!kIsProd) {
        await showDialog<void>(
          context: context,
          anchorPoint: trailingTopAnchor(context),
          builder: (context) {
            return AlertDialog(
              title: const Text('Invalid environment'),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              content: Text(
                'To join this call you have to switch to "${environment.displayName}" environment',
              ),
              buttonPadding: const EdgeInsets.all(16),
              actions: [
                StreamButton(
                  style: StreamButtonStyle.secondary,
                  type: StreamButtonType.outline,
                  onPressed: Navigator.of(context).pop,
                  child: const Text('Cancel'),
                ),
                const SizedBox(height: 8),
                StreamButton(
                  onPressed: onLogoutPressed,
                  child: const Text('Logout'),
                ),
              ],
            );
          },
        );
      }
      return;
    }

    // Fetch the callId from the path components
    // e.g https://getstream.io/join/path-call-id
    final pathSegmentsLength = uri.pathSegments.length;
    final callPathId =
        pathSegmentsLength >= 2 &&
            uri.pathSegments[pathSegmentsLength - 2] == 'join'
        ? uri.pathSegments.last
        : null;

    // Fetch the callId from the query parameters
    // e.g https://getstream.io/video/demos?id=parameter-call-id
    final callParameterId = uri.queryParameters['id'];

    final callId = callPathId ?? callParameterId;

    if (callId == null) return;

    callIdController.value = TextEditingValue(
      text: callId,
      selection: TextSelection.collapsed(offset: callId.length),
    );

    // An encrypted call's invite carries the shared key.
    final encryptionKey = uri.queryParameters['encryption_key'];
    onEncryptionKeyScanned(
      encryptionKey == null || encryptionKey.isEmpty
          ? null
          : (callId: callId, key: encryptionKey),
    );
  }
}
