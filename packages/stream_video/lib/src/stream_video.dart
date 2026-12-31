import 'dart:async';
import 'dart:collection';

import 'package:collection/collection.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:meta/meta.dart';
import 'package:rxdart/rxdart.dart' show CompositeSubscription, Rx;
import 'package:stream_core/stream_core.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart'
    show AudioProcessor;

import '../globals.dart';
import '../open_api/video/coordinator/api.dart' hide User;
import 'audio/platform_audio_controller.dart';
import 'call/call.dart';
import 'call/call_host.dart';
import 'call/call_ringing_state.dart';
import 'call/call_type.dart';
import 'call/hls/hls_player.dart';
import 'call/media/ios_broadcast_screen_share.dart';
import 'coordinator/coordinator_client.dart';
import 'coordinator/models/coordinator_events.dart';
import 'coordinator/open_api/coordinator_client_open_api.dart';
import 'core/client_state.dart';
import 'core/coordinator_connection.dart';
import 'core/internet_connection_network_state_provider.dart';
import 'errors/stream_video_exception.dart';
import 'errors/stream_video_exception_composer.dart';
import 'internal/_instance_holder.dart';
import 'latency/latency_service.dart';
import 'latency/latency_settings.dart';
import 'lifecycle/app_lifecycle_controller.dart';
import 'lifecycle/video_lifecycle_state.dart';
import 'logger/core_log_bridge.dart';
import 'logger/impl/console_logger.dart';
import 'logger/impl/external_logger.dart';
import 'logger/impl/tagged_logger.dart';
import 'logger/logger_api.dart';
import 'logger/stream_log.dart';
import 'logger/webrtc_log_bridge.dart';
import 'models/audio_configuration_policy.dart';
import 'models/call_cid.dart';
import 'models/call_metadata.dart';
import 'models/call_preferences.dart';
import 'models/call_ringing_data.dart';
import 'models/multi_call_audio_policy.dart';
import 'models/push_device.dart';
import 'models/push_provider.dart';
import 'models/queried_calls.dart';
import 'models/stream_video_event.dart';
import 'models/user.dart';
import 'models/user_info.dart';
import 'network_monitor_settings.dart';
import 'platform/stream_video_platform.dart';
import 'push_notification/push_notification_manager.dart';
import 'retry/retry_policy.dart';
import 'ring_state_polling_settings.dart';
import 'ringing/ringing_flow_coordinator.dart';
import 'ringing/ringing_flow_coordinator_impl.dart';
import 'telemetry/client_event_reporter.dart';
import 'token/token.dart';
import 'token/token_provider_factory.dart';
import 'token/token_source.dart';
import 'utils/none.dart';
import 'utils/result.dart';
import 'utils/subscriptions.dart';
import 'webrtc/rtc_media_device/rtc_media_device.dart';
import 'webrtc/sdp/policy/sdp_policy.dart';
import 'webrtc/webrtc_engine.dart';

const _tag = 'SV:Client';

const _idEvents = 1;
const _idAppState = 2;

const _defaultCoordinatorRpcUrl = 'https://video.stream-io-api.com';
const _defaultCoordinatorWsUrl = 'wss://video.stream-io-api.com/video/connect';

/// The scope of one [StreamVideo.runWithoutMedia], open until a client is
/// built in it or its body completes.
class _WithoutMediaScope {
  bool open = true;
}

/// Handler function used for logging.
typedef LogHandlerFunction =
    void Function(
      Priority priority,
      String tag,
      MessageBuilder message, [
      Object? error,
      StackTrace? stk,
    ]);

/// The client responsible for handling config and maintaining calls
class StreamVideo extends Disposable implements CallHost {
  /// Creates the Stream Video client and installs it as [instance].
  ///
  /// As the app's client, it also sets up the SDK's logging from
  /// [StreamVideoOptions.logPriority] and [StreamVideoOptions.logHandlerFunction].
  ///
  /// When a client is installed already, this throws, unless
  /// [onInstanceReplaced] is given: then the new client replaces it as the
  /// singleton, and [onInstanceReplaced] is called with the old one, which is
  /// left as it is otherwise. It is not awaited. To dispose the old client:
  ///
  /// ```dart
  /// StreamVideo(
  ///   apiKey,
  ///   user: user,
  ///   onInstanceReplaced: (previous) => previous.dispose(),
  /// );
  /// ```
  factory StreamVideo(
    String apiKey, {
    StreamVideoOptions? options,
    required User user,
    String? userToken,
    TokenLoader? tokenLoader,
    OnTokenUpdated? onTokenUpdated,
    FutureOr<void> Function(StreamVideo previous)? onInstanceReplaced,
    PNManagerProvider? pushNotificationManagerProvider,
  }) {
    // Before anything is built or configured, so a rejected client leaves
    // nothing running.
    if (onInstanceReplaced == null && _instanceHolder.isInitialized()) {
      throw _instanceHolder.alreadyInstalled();
    }

    final resolvedOptions = options ?? StreamVideoOptions();
    configureLogging(
      priority: resolvedOptions.logPriority,
      handler: resolvedOptions.logHandlerFunction,
    );

    final instance = StreamVideo.create(
      apiKey,
      user: user,
      options: resolvedOptions,
      userToken: userToken,
      tokenLoader: tokenLoader,
      onTokenUpdated: onTokenUpdated,
      pushNotificationManagerProvider: pushNotificationManagerProvider,
    );

    final previous = _instanceHolder.install(
      instance,
      replace: onInstanceReplaced != null,
    );
    if (previous != null) {
      unawaited(
        Future.sync(() => onInstanceReplaced!(previous)).catchError(
          (Object e, StackTrace stk) => streamLog.e(
            _tag,
            () => '[onInstanceReplaced] failed: $e\n$stk',
          ),
        ),
      );
    }

    return instance;
  }

  /// Creates a Stream Video client that is not installed as [instance].
  ///
  /// It does not set up logging; call [configureLogging] for that.
  factory StreamVideo.create(
    String apiKey, {
    required User user,
    StreamVideoOptions? options,
    String? userToken,
    TokenLoader? tokenLoader,
    OnTokenUpdated? onTokenUpdated,
    PNManagerProvider? pushNotificationManagerProvider,
  }) {
    return StreamVideo._(
      apiKey,
      user: user,
      options: options ?? StreamVideoOptions(),
      userToken: userToken,
      tokenLoader: tokenLoader,
      onTokenUpdated: onTokenUpdated,
      pushNotificationManagerProvider: pushNotificationManagerProvider,
    );
  }

  /// Sets up the SDK's logging, which is shared by every client in the
  /// process. [Priority.none] leaves it as it is.
  static void configureLogging({
    required Priority priority,
    LogHandlerFunction handler = _defaultLogHandler,
  }) {
    _setupLogger(priority, handler);
  }

  /// Runs [body], in which the first [StreamVideo] built sets up no media:
  /// it applies no audio configuration, and the calls it creates do not
  /// observe the media device notifier. Clients built after it, or once
  /// [body] completed, set up media as usual.
  ///
  /// For a client that only handles a push in the background, such as the
  /// one `StreamVideoPushHandler.handleBackgroundMessage` builds. Its calls
  /// cannot be joined: [Call.join] fails with [CallWithoutMediaException].
  static Future<T> runWithoutMedia<T>(FutureOr<T> Function() body) async {
    final scope = _WithoutMediaScope();
    try {
      return await runZoned(body, zoneValues: {_withoutMediaKey: scope});
    } finally {
      scope.open = false;
    }
  }

  static final _withoutMediaKey = Object();

  static _WithoutMediaScope? get _openWithoutMediaScope {
    final scope = Zone.current[_withoutMediaKey];
    return scope is _WithoutMediaScope && scope.open ? scope : null;
  }

  /// Whether the next client built in the current zone would set up no
  /// media, as inside [runWithoutMedia].
  @visibleForTesting
  static bool get debugBuildsWithoutMedia => _openWithoutMediaScope != null;

  /// Whether a client built now sets up media. Inside [runWithoutMedia],
  /// the first one does not, and uses the scope up.
  static bool _claimSetsUpMedia() {
    final scope = _openWithoutMediaScope;
    if (scope == null) return true;
    scope.open = false;
    return false;
  }

  /// Creates a client unassociated with the singleton, like
  /// [StreamVideo.create].
  ///
  /// When given, it talks to [coordinatorClient] instead of building one,
  /// hands [networkMonitor] to its calls instead of the one the options
  /// build, and follows the stream [appState] returns instead of the app's
  /// lifecycle. [appState] is called on each connect; unlike the app's
  /// lifecycle, its stream need not emit the current state on listen.
  @visibleForTesting
  factory StreamVideo.forTesting(
    String apiKey, {
    required User user,
    StreamVideoOptions? options,
    String? userToken,
    TokenLoader? tokenLoader,
    OnTokenUpdated? onTokenUpdated,
    PNManagerProvider? pushNotificationManagerProvider,
    CoordinatorClient? coordinatorClient,
    InternetConnection? networkMonitor,
    Stream<VideoLifecycleState> Function()? appState,
  }) {
    return StreamVideo._(
      apiKey,
      user: user,
      options: options ?? StreamVideoOptions(),
      userToken: userToken,
      tokenLoader: tokenLoader,
      onTokenUpdated: onTokenUpdated,
      pushNotificationManagerProvider: pushNotificationManagerProvider,
      coordinatorClient: coordinatorClient,
      networkMonitor: networkMonitor,
      appState: appState,
    );
  }

  StreamVideo._(
    this.apiKey, {
    required User user,
    required StreamVideoOptions options,
    String? userToken,
    TokenLoader? tokenLoader,
    OnTokenUpdated? onTokenUpdated,
    PNManagerProvider? pushNotificationManagerProvider,
    CoordinatorClient? coordinatorClient,
    InternetConnection? networkMonitor,
    Stream<VideoLifecycleState> Function()? appState,
  }) : _options = options,
       _appStateOverride = appState,
       setsUpMedia = _claimSetsUpMedia(),
       _state = MutableClientState(
         user,
         allowMultipleActiveCalls: options.allowMultipleActiveCalls,
         multiCallAudioPolicy: options.multiCallAudioPolicy,
       ) {
    ensureWebRtcEngine();
    if (!StreamVideoPlatform.isRegistered && !_warnedNoPlatform) {
      _warnedNoPlatform = true;
      _logger.w(
        () =>
            'No StreamVideoPlatform registered: the app lifecycle, screen '
            'size, battery, thermal state, device info and connectivity '
            'changes are unknown',
      );
    }
    _networkMonitor = networkMonitor ?? _options.networkMonitorSettings.build();

    _clientEventReporter = ClientEventReporter.create(
      enabled: _options.clientEventsReportingEnabled,
      baseUrl: _options.coordinatorRpcUrl,
      apiKey: apiKey,
      getToken: _clientEventToken,
      resolveUserId: () => _state.currentUser.id,
    );

    if (user.type == UserType.guest) {
      // A guest's identity is assigned by the server, so the manager starts
      // without one and is pointed at the created guest by the first caller
      // that needs a token (see [_establishGuestSession]).
      _tokenManager = TokenManager.unconfigured(onTokenUpdated: onTokenUpdated);
      _tokens = TokenSource(
        _tokenManager,
        establishSession: _establishGuestSession,
      );
    } else {
      _tokenManager = TokenManager(
        userId: user.id,
        tokenProvider: buildTokenProvider(
          user,
          userToken: userToken,
          tokenLoader: tokenLoader,
        ),
        onTokenUpdated: onTokenUpdated,
      );
      _tokens = TokenSource(_tokenManager);
    }

    _client =
        coordinatorClient ??
        buildCoordinatorClient(
          user: user,
          apiKey: apiKey,
          tokenSource: _tokens,
          latencySettings: _options.latencySettings,
          retryPolicy: _options.retryPolicy,
          rpcUrl: _options.coordinatorRpcUrl,
          wsUrl: _options.coordinatorWsUrl,
          networkMonitor: _networkMonitor,
          clientEventReporter: _clientEventReporter,
        );

    // Initialize the push notification manager if the provider is provided.
    pushNotificationManager = pushNotificationManagerProvider?.call(
      _client,
      this,
    );
    _observeSystemManagedCalls();
    if (setsUpMedia && CurrentPlatform.isIos) {
      IosBroadcastScreenShare.observeBroadcasts();
    }
    _observeSystemAudioOutputs();

    _state.user.value = user;

    ready = _startUp();
  }

  /// Completes once the client has started up: the audio configuration is
  /// applied where it applies, the environment is collected and, with
  /// [StreamVideoOptions.autoConnect], the connect has been attempted.
  /// [ClientState.connection] tells whether it succeeded. Never completes with
  /// an error.
  late final Future<void> ready;

  Future<void> _startUp() async {
    final audioConfigured = _configureAudio();

    // Pre-warm the token cache. Failures are logged by the token manager.
    unawaited(_tokens.getToken());

    try {
      await videoEnvironmentManager.collectAndUpdate();
    } catch (error, stackTrace) {
      _logger.e(
        () =>
            '[StreamVideo] failed to collect environment: $error '
            'with stackTrace: $stackTrace',
      );
    }

    if (_options.autoConnect) {
      try {
        await connect(
          includeUserDetails: _options.includeUserDetailsForAutoConnect,
        );
      } catch (error, stackTrace) {
        _logger.e(
          () =>
              '[StreamVideo] failed to auto connect: $error '
              'with stackTrace: $stackTrace',
        );
      }
    }

    await audioConfigured;
  }

  /// Applies the audio configuration on Android and iOS when this client sets
  /// up media, and completes [webrtcInitialized] either way.
  Future<void> _configureAudio() async {
    try {
      if (setsUpMedia && (CurrentPlatform.isAndroid || CurrentPlatform.isIos)) {
        await PlatformAudioController.instance.reinitializeAudioConfiguration(
          _options.audioConfigurationPolicy,
        );
      }
    } catch (e, stk) {
      _logger.e(() => '[StreamVideo] failed to configure audio: $e\n$stk');
    } finally {
      _webrtcInitialized.complete();
    }
  }

  /// Whether this client sets up media. False for the first client built
  /// inside [runWithoutMedia].
  @override
  final bool setsUpMedia;

  static final InstanceHolder _instanceHolder = InstanceHolder();

  /// The singleton instance of the Stream Video client.
  static StreamVideo get instance => _instanceHolder.instance;

  /// Resets the singleton instance of the Stream Video client.
  ///
  /// This is useful if you want to re-initialise the SDK with a different
  /// API key.
  ///
  /// If [disconnect] is true, disconnects the user first and returns the
  /// result of [StreamVideo.disconnect]. The instance is reset even when that
  /// fails, so keep a reference to the client to retry on it. Otherwise this
  /// always succeeds.
  static Future<Result<None>> reset({bool disconnect = false}) async {
    var result = const Result<None>.success(none);
    if (disconnect && _instanceHolder.isInitialized()) {
      result = await _instanceHolder.instance.disconnect();
    }
    _instanceHolder.reset();
    return result;
  }

  /// Return if the singleton instance of the Stream Video Client has already
  /// been initialized.
  static bool isInitialized() {
    return _instanceHolder.isInitialized();
  }

  final _logger = taggedLogger(tag: _tag);

  /// Whether a client already warned that no [StreamVideoPlatform] is
  /// registered.
  static bool _warnedNoPlatform = false;

  final StreamVideoOptions _options;
  @override
  final String apiKey;

  final MutableClientState _state;

  @override
  StreamVideoOptions get options => _options;

  final _webrtcInitialized = Completer<void>();

  @override
  @internal
  Future<void> get webrtcInitialized => _webrtcInitialized.future;

  late final TokenManager _tokenManager;

  /// Every token this client authenticates with comes from here, so a guest's
  /// identity is established by whichever caller needs a token first rather
  /// than only by [connect].
  late final TokenSource _tokens;

  /// Creates this client's guest and adopts the identity the server assigns.
  ///
  /// Called by [_tokens] alone, which shares one exchange between concurrent
  /// callers and retries after a failure.
  Future<Result<UserToken>> _establishGuestSession() {
    return establishGuestSession(
      tokenManager: _tokenManager,
      user: _state.user.value,
      createGuest: ({required id, name, image, required custom}) =>
          _client.loadGuest(id: id, name: name, image: image, custom: custom),
      onGuestUserUpdated: (updatedUser) => _state.user.value = updatedUser,
    );
  }

  final _subscriptions = Subscriptions();

  /// Follows whether the system manages the audio focus of an active call;
  /// lives as long as the client.
  StreamSubscription<bool>? _systemManagedCallsSubscription;

  /// Tells WebRTC that the system manages Android audio focus while one of
  /// the active calls is a call whose focus the system manages, such as one
  /// Telecom holds, and that it no longer does once none is.
  ///
  /// The first value is sent too, so a client set up after another that
  /// told WebRTC the system manages focus, such as before a Flutter engine
  /// restart, does not leave it at that. Being told the system does not
  /// manage it leaves the app's own audio configuration as it is.
  void _observeSystemManagedCalls() {
    final manager = pushNotificationManager;
    if (manager == null ||
        !setsUpMedia ||
        !PlatformAudioController.isSystemManagedAudioFocusSupported) {
      return;
    }

    _systemManagedCallsSubscription =
        Rx.combineLatest2<Set<String>, List<Call>, bool>(
          manager.systemManagedCallCids,
          _state.activeCalls,
          (cids, calls) =>
              calls.any((call) => cids.contains(call.callCid.value)),
        ).distinct().listen(_onSystemManagedCalls);
  }

  void _onSystemManagedCalls(bool systemManaged) {
    _logger.i(
      () => '[observeSystemManagedCalls] systemManaged: $systemManaged',
    );
    unawaited(
      PlatformAudioController.instance
          .setAndroidAudioFocusHandledBySystem(handledBySystem: systemManaged)
          .catchError((Object e, StackTrace stk) {
            _logger.e(
              () => '[observeSystemManagedCalls] not applied: $e\n$stk',
            );
          }),
    );
  }

  /// Follows the outputs the system routes calls to; lives as long as the
  /// client.
  StreamSubscription<({String callCid, RtcMediaDevice device})>?
  _systemAudioOutputsSubscription;

  /// Has each active call follow the output the system routes it to, Telecom
  /// on Android; see [PushNotificationManager.systemAudioOutputs].
  void _observeSystemAudioOutputs() {
    final manager = pushNotificationManager;
    if (manager == null || !setsUpMedia || !CurrentPlatform.isAndroid) return;

    _systemAudioOutputsSubscription = manager.systemAudioOutputs.listen(
      (output) {
        final calls = _state.activeCalls.value.where(
          (call) => call.callCid.value == output.callCid,
        );
        for (final call in calls) {
          unawaited(
            call.followSystemAudioOutput(output.device).catchError((
              Object e,
              StackTrace stk,
            ) {
              _logger.e(
                () => '[observeSystemAudioOutputs] not followed: $e\n$stk',
              );
            }),
          );
        }
      },
      onError: (Object e, StackTrace stk) {
        _logger.e(() => '[observeSystemAudioOutputs] failed: $e\n$stk');
      },
    );
  }

  late final CoordinatorClient _client;

  /// Replaces the app's lifecycle stream in tests.
  final Stream<VideoLifecycleState> Function()? _appStateOverride;
  late final InternetConnection _networkMonitor;
  @override
  late final PushNotificationManager? pushNotificationManager;

  late final ClientEventReporter _clientEventReporter;

  @override
  @internal
  ClientEventReporter get clientEventReporter => _clientEventReporter;

  /// Resolves the current user token for the telemetry transport's auth
  /// interceptor, mirroring the coordinator client's authentication.
  Future<UserToken> _clientEventToken() async {
    final tokenResult = await _tokens.getToken();
    if (tokenResult is! Success<UserToken>) {
      throw (tokenResult as Failure).videoError;
    }
    return tokenResult.data;
  }

  /// Follows the app into the background and back; see
  /// [AppLifecycleController].
  late final AppLifecycleController _lifecycle = AppLifecycleController(
    state: _state,
    keepConnectionAliveInBackground: () =>
        _options.keepConnectionsAliveWhenInBackground,
    isConnected: () => _client.isConnected,
    closeConnection: () => _connection.runWhileUserConnected(() async {
      final result = await _client.closeConnection();
      if (result.isSuccess) _subscriptions.cancel(_idEvents);
      return result;
    }),
    openConnection: () => _connection.runWhileUserConnected(() async {
      final result = await _client.openConnection();
      if (result.isSuccess) {
        _subscriptions.add(_idEvents, _client.events.listen(_onEvent));
      }
      return result;
    }),
  );

  /// Clears the way for [call] to be accepted: cancels the current user's
  /// outgoing ring of another call and, unless several calls may be active,
  /// leaves the active call.
  @override
  @internal
  Future<void>? prepareToAccept(Call call) => _ringing.prepareToAccept(call);

  /// Handles ringing calls: the incoming ring, the native call screen's
  /// actions, the ringing pushes, and the auto-reject of an unanswered call.
  RingingFlowCoordinator get ringing => _ringing;

  late final _ringing = RingingFlowCoordinatorImpl(
    state: _state,
    client: _client,
    pushNotificationManager: () => pushNotificationManager,
    options: _options,
    makeRingingCall: _makeCallFromRinging,
    ensureConnected: connect,
  );

  /// Returns the current user.
  @override
  UserInfo get currentUser => _state.currentUser.toUserInfo();

  /// Returns the current user type.
  UserType get currentUserType => _state.currentUser.type;

  /// Returns the [StreamVideo] state.
  @override
  ClientState get state => _state;

  /// Returns the active call if exists.
  List<Call> get activeCalls => _state.activeCalls.value;

  Call? get activeCall {
    if (_options.allowMultipleActiveCalls) {
      throw Exception(
        'Multiple active calls are enabled, use activeCalls instead',
      );
    }

    return _state.activeCalls.value.singleOrNull;
  }

  /// You can subscribe to WebSocket events provided by the API.
  /// Please note that subscribing to WebSocket events is an advanced use-case,
  /// for most use-cases it should be enough to watch for changes
  /// in the reactive [Call.state].
  Stream<StreamVideoEvent> get events => _client.events;

  /// Connects the user, and disconnects them again.
  late final CoordinatorConnection _connection = CoordinatorConnection(
    client: _client,
    state: _state,
    tokens: _tokens,
    pushNotificationManager: () => pushNotificationManager,
    onConnected: () {
      _subscriptions.add(_idEvents, _client.events.listen(_onEvent));
      _subscriptions.add(
        _idAppState,
        (_appStateOverride?.call() ??
                StreamVideoPlatform.instance.appLifecycleStates())
            .listen(
              _lifecycle.onAppState,
            ),
      );
    },
    onDisconnected: () async {
      _subscriptions.cancelAll();
      unawaited(_lifecycle.reset());
      _ringing.clear();
      await _state.clear();
    },
  );

  /// Connects the user to the Stream Video service.
  ///
  /// [includeUserDetails] controls whether the user's name, image and custom
  /// data are sent when connecting. When omitted, it falls back to
  /// [StreamVideoOptions.includeUserDetailsForAutoConnect].
  ///
  /// Connects and disconnects run one at a time, in the order they are
  /// called. A connect while the user is connected opens no second connection
  /// and returns the current token, so [includeUserDetails] only applies to
  /// the connect that opens it; one queued behind a connect that failed tries
  /// again itself. [registerPushDevice] registers the push device, also
  /// while the user is connected.
  ///
  /// If the connect fails on the network, such as while offline, this returns
  /// the failure and the client keeps retrying until the user is connected, an
  /// attempt fails for another reason, or [disconnect] or [dispose] is called.
  /// [ClientState.connection] reports when it connects.
  Future<Result<UserToken>> connect({
    bool? includeUserDetails,
    bool registerPushDevice = true,
  }) {
    return _connection.connect(
      includeUserDetails:
          includeUserDetails ?? _options.includeUserDetailsForAutoConnect,
      registerPushDevice: registerPushDevice,
    );
  }

  /// Disconnects the user and unregisters the push device.
  ///
  /// The user ends up disconnected even when a step fails. The result reports
  /// a failure to close the connection or to unregister the push device.
  ///
  /// If the push device could not be unregistered, the user keeps getting
  /// pushes on it. Call this again on the same client to retry.
  ///
  /// Leaves every active call first, so none keeps publishing audio and
  /// video after the user is gone. This also happens when the connection has
  /// already dropped.
  Future<Result<None>> disconnect() {
    // Inside the connection's turn, so connects and disconnects still run in
    // the order they were called.
    return _connection.disconnect(beforeDisconnect: _leaveAllCalls);
  }

  /// Leaves every active call that has not been left yet. A call that fails
  /// to leave is logged and does not stop the others.
  Future<void> _leaveAllCalls() async {
    for (final call in [..._state.activeCalls.value]) {
      if (call.state.value.status.isDisconnected) continue;

      _logger.i(() => '[disconnect] leaving call: ${call.callCid}');
      try {
        final result = await call.leave();
        if (result is Failure) {
          _logger.e(
            () => '[disconnect] leaving call ${call.callCid} failed: $result',
          );
        }
      } catch (e, stk) {
        _logger.e(
          () => '[disconnect] leaving call ${call.callCid} failed: $e\n$stk',
        );
      }
    }
  }

  @override
  Future<void> dispose() async {
    _logger.i(() => '[dispose]');
    // First, while the push manager still ends the native call of each call
    // that leaves.
    await _disposeCalls(_trackedCalls());

    // Keeps the push device registered: a client disposed after handling a
    // push in the background must not stop the next one.
    await _connection.dispose();

    _ringing.dispose();

    _subscriptions.cancelAll();
    await _systemManagedCallsSubscription?.cancel();
    await _systemAudioOutputsSubscription?.cancel();
    await pushNotificationManager?.dispose();
    _clientEventReporter.dispose();
    await _state.clear();

    return super.dispose();
  }

  /// Every call this client tracks, each once.
  Set<Call> _trackedCalls() {
    final calls = LinkedHashSet<Call>.identity()
      ..addAll(_state.activeCalls.value)
      ..addAll(_ringing.ringingCalls)
      ..addAll(_state.watchedCalls.value);
    if (_state.incomingCall.value case final call?) calls.add(call);
    if (_state.outgoingCall.value case final call?) calls.add(call);
    return calls;
  }

  /// Disposes [calls], which leaves the ones still joined.
  Future<void> _disposeCalls(Set<Call> calls) async {
    for (final call in calls) {
      try {
        await call.dispose();
      } catch (e, stk) {
        _logger.e(() => '[dispose] call ${call.callCid} failed: $e\n$stk');
      }
    }
  }

  /// Routes [event] through the coordinator event handling. Tests only.
  @visibleForTesting
  void debugHandleCoordinatorEvent(StreamVideoEvent event) => _onEvent(event);

  void _onEvent(StreamVideoEvent event) {
    _logger.v(() => '[onCoordinatorEvent] eventType: ${event.runtimeType}');
    if (_ringing.handleCoordinatorEvent(event)) {
      return;
    } else {
      _connection.handleEvent(event);
      if (event is CoordinatorConnectedEvent) _rewatchCalls();
    }
  }

  /// Watches the watched calls again on a new connection, and hands each one
  /// its current state: events sent while the socket was down are lost.
  void _rewatchCalls() {
    final watched = state.watchedCalls.value;
    if (watched.isEmpty) return;

    _logger.d(() => '[rewatchCalls] count: ${watched.length}');
    unawaited(
      queryCalls(
        watch: true,
        filterConditions: {
          'cid': {
            r'$in': watched.map((call) => call.callCid.value).toSet().toList(),
          },
        },
      ).then((result) {
        if (result case Success(:final data)) {
          for (final queried in data.calls) {
            final instances = state.watchedCalls.value.where(
              (call) => call.callCid == queried.call.cid,
            );
            for (final call in instances) {
              call.onRewatched(queried.call);
            }
          }
        } else if (result case Failure(:final error)) {
          _logger.e(
            () =>
                '[rewatchCalls] re-watching ${watched.length} call(s) '
                'failed: $error',
          );
        }
      }),
    );
  }

  StreamSubscription<Call?> listenActiveCall(
    void Function(Call? value)? onActiveCall,
  ) {
    if (_options.allowMultipleActiveCalls) {
      throw Exception(
        'Multiple active calls are enabled, use listenActiveCalls instead',
      );
    }

    return _state.activeCall.listen(onActiveCall);
  }

  StreamSubscription<List<Call>> listenActiveCalls(
    void Function(List<Call> value)? onActiveCalls,
  ) {
    return _state.activeCalls.listen(onActiveCalls);
  }

  Call makeCall({
    required StreamCallType callType,
    required String id,
    CallPreferences? preferences,
  }) {
    return Call(
      callCid: StreamCallCid.from(type: callType, id: id),
      coordinatorClient: _client,
      streamVideo: this,
      networkMonitor: _networkMonitor,
      retryPolicy: _options.retryPolicy,
      sdpPolicy: _options.sdpPolicy,
      preferences: preferences ?? _options.defaultCallPreferences,
    );
  }

  Call _makeCallFromRinging(
    CallRingingData data, {
    CallPreferences? preferences,
  }) {
    return Call.fromRinging(
      data: data,
      coordinatorClient: _client,
      streamVideo: this,
      networkMonitor: _networkMonitor,
      retryPolicy: _options.retryPolicy,
      sdpPolicy: _options.sdpPolicy,
      preferences: preferences ?? _options.defaultCallPreferences,
    );
  }

  /// Queries the API for calls.
  Future<Result<QueriedCalls>> queryCalls({
    required Map<String, Object> filterConditions,
    String? next,
    String? prev,
    int? limit,
    List<SortParamRequest>? sorts,
    bool? watch,
  }) {
    return _client.queryCalls(
      filterConditions: filterConditions,
      next: next,
      limit: limit,
      prev: prev,
      sorts: sorts ?? [],
      watch: watch,
    );
  }

  /// Adds a device that will be used to receive push notifications.
  Future<Result<None>> addDevice({
    required String pushToken,
    required PushProvider pushProvider,
    String? pushProviderName,
    bool? voipToken,
  }) {
    _logger.d(
      () =>
          '[addDevice] pushProvider: $pushProvider'
          ', pushToken: $pushToken, pushProviderName: $pushProviderName'
          ', voipToken: $voipToken',
    );
    return _client.createDevice(
      id: pushToken,
      pushProvider: pushProvider,
      pushProviderName: pushProviderName,
      voipToken: voipToken,
    );
  }

  /// Gets a list of devices used to receive push notifications.
  Future<Result<List<PushDevice>>> getDevices() {
    return _client.listDevices();
  }

  /// Removes a device used to receive push notifications.
  Future<Result<None>> removeDevice({required String pushToken}) {
    _logger.d(() => '[removeDevice] pushToken: $pushToken');
    return _client.deleteDevice(id: pushToken, userId: currentUser.id);
  }

  Future<Result<List<CallRecording>>> listRecordings(
    StreamCallCid callCid,
  ) async {
    _logger.d(() => '[listRecordings] Call $callCid');
    final result = await _client.listRecordings(callCid);
    _logger.v(() => '[listRecordings] result: $result');
    return result;
  }

  /// Forwards to [RingingFlowCoordinator.onRingingEvent].
  @Deprecated('Use ringing.onRingingEvent instead.')
  StreamSubscription<T>? onRingingEvent<T extends RingingEvent>(
    void Function(T event)? onEvent,
  ) => ringing.onRingingEvent<T>(onEvent);

  /// Forwards to [RingingFlowCoordinator.consumeAndAcceptActiveCall].
  @Deprecated('Use ringing.consumeAndAcceptActiveCall instead.')
  Future<bool> consumeAndAcceptActiveCall({
    void Function(Call)? onCallAccepted,
    CallPreferences? callPreferences,
  }) => ringing.consumeAndAcceptActiveCall(
    onCallAccepted: onCallAccepted,
    callPreferences: callPreferences,
  );

  /// Forwards to [RingingFlowCoordinator.observeCoreRingingEvents].
  @Deprecated('Use ringing.observeCoreRingingEvents instead.')
  CompositeSubscription observeCoreRingingEvents({
    void Function(Call)? onCallAccepted,
    CallPreferences? acceptCallPreferences,
  }) => ringing.observeCoreRingingEvents(
    onCallAccepted: onCallAccepted,
    acceptCallPreferences: acceptCallPreferences,
  );

  /// Forwards to
  /// [RingingFlowCoordinator.observeCoreRingingEventsForBackground].
  @Deprecated('Use ringing.observeCoreRingingEventsForBackground instead.')
  CompositeSubscription observeCoreRingingEventsForBackground() =>
      ringing.observeCoreRingingEventsForBackground();

  /// Forwards to [RingingFlowCoordinator.observeCallAcceptRingingEvent].
  @Deprecated('Use ringing.observeCallAcceptRingingEvent instead.')
  StreamSubscription<ActionCallAccept>? observeCallAcceptRingingEvent({
    void Function(Call)? onCallAccepted,
    CallPreferences? acceptCallPreferences,
  }) => ringing.observeCallAcceptRingingEvent(
    onCallAccepted: onCallAccepted,
    acceptCallPreferences: acceptCallPreferences,
  );

  /// Forwards to [RingingFlowCoordinator.observeCallIncomingRingingEvent].
  @Deprecated('Use ringing.observeCallIncomingRingingEvent instead.')
  StreamSubscription<ActionCallIncoming>? observeCallIncomingRingingEvent() =>
      ringing.observeCallIncomingRingingEvent();

  /// Forwards to [RingingFlowCoordinator.observeCallDeclinedRingingEvent].
  @Deprecated('Use ringing.observeCallDeclinedRingingEvent instead.')
  StreamSubscription<ActionCallDecline>? observeCallDeclinedRingingEvent() =>
      ringing.observeCallDeclinedRingingEvent();

  /// Forwards to [RingingFlowCoordinator.observeCallEndedRingingEvent].
  @Deprecated('Use ringing.observeCallEndedRingingEvent instead.')
  StreamSubscription<ActionCallEnded>? observeCallEndedRingingEvent() =>
      ringing.observeCallEndedRingingEvent();

  /// Forwards to [RingingFlowCoordinator.verifyDisplayedIncomingCalls].
  @Deprecated('Use ringing.verifyDisplayedIncomingCalls instead.')
  Future<void> verifyDisplayedIncomingCalls({
    void Function(Call)? onCallAccepted,
    CallPreferences? acceptCallPreferences,
  }) => ringing.verifyDisplayedIncomingCalls(
    onCallAccepted: onCallAccepted,
    acceptCallPreferences: acceptCallPreferences,
  );

  /// Forwards to [RingingFlowCoordinator.isCallAcceptedOnThisDevice].
  @Deprecated('Use ringing.isCallAcceptedOnThisDevice instead.')
  bool isCallAcceptedOnThisDevice(String cid) =>
      ringing.isCallAcceptedOnThisDevice(cid);

  /// Forwards to [RingingFlowCoordinator.handleRingingFlowNotifications].
  @Deprecated('Use ringing.handleRingingFlowNotifications instead.')
  Future<bool> handleRingingFlowNotifications(
    Map<String, dynamic> payload, {
    bool handleMissedCall = true,
  }) => ringing.handleRingingFlowNotifications(
    payload,
    handleMissedCall: handleMissedCall,
  );

  /// Forwards to [RingingFlowCoordinator.getCallRingingState].
  @Deprecated('Use ringing.getCallRingingState instead.')
  Future<CallRingingState> getCallRingingState({
    required StreamCallType callType,
    required String id,
  }) => ringing.getCallRingingState(callType: callType, id: id);

  /// Forwards to [RingingFlowCoordinator.consumeIncomingCall].
  @Deprecated('Use ringing.consumeIncomingCall instead.')
  Future<Result<Call>> consumeIncomingCall({
    required String uuid,
    required String cid,
    CallPreferences? preferences,
    CallMetadata? metadata,
  }) => ringing.consumeIncomingCall(
    uuid: uuid,
    cid: cid,
    preferences: preferences,
    metadata: metadata,
  );

  /// Disposes this client a second after the ringing flow resolves — once the
  /// user has answered or declined, or the ring ended or was dismissed.
  ///
  /// A native ring timeout ([ActionCallTimeout], from either platform) does
  /// not dispose it: the client's own ring timeout rejects the call, and that
  /// ends the ring.
  ///
  /// [disposingCallback] runs first, for whatever the caller set up alongside
  /// the client.
  @Deprecated(
    'Use StreamVideoPushHandler.handleBackgroundMessage instead, which runs the '
    'whole background lifecycle.',
  )
  StreamSubscription<RingingEvent>? disposeAfterResolvingRinging({
    void Function()? disposingCallback,
  }) {
    return ringing.onRingingEvent((event) {
      if (event is ActionCallAccept ||
          event is ActionCallDecline ||
          event is ActionCallEnded ||
          event is ActionCallDismissed) {
        // Delay the callback to ensure the call is fully resolved.
        Future<void>.delayed(const Duration(seconds: 1), () {
          disposingCallback?.call();
          dispose();
        });
      }
    });
  }

  @override
  @internal
  bool isAudioProcessorConfigured() {
    return _options.audioProcessor != null;
  }

  @internal
  Future<Result<bool>> isAudioProcessingEnabled() {
    return _runAudioProcessor((processor) => processor.isEnabled());
  }

  @override
  @internal
  Future<Result<None>> setAudioProcessingEnabled(bool enabled) {
    return _runAudioProcessor((processor) async {
      await processor.setEnabled(enabled);
      return none;
    });
  }

  /// This method returns true if the iOS device supports Apple's Neural Engine
  /// or if an Android device has the FEATURE_AUDIO_PRO feature enabled.
  /// Devices with this capability are better suited for handling noise cancellation efficiently.
  ///
  /// Returns false on other platforms.
  @override
  Future<Result<bool>> deviceSupportsAdvancedAudioProcessing() {
    return _runAudioProcessor(
      (processor) => processor.deviceSupportsAdvancedAudioProcessing(),
    );
  }

  /// Runs [action] on the audio processor, as a failure when there is none or
  /// it throws.
  Future<Result<T>> _runAudioProcessor<T>(
    Future<T> Function(AudioProcessor processor) action,
  ) async {
    final processor = _options.audioProcessor;
    if (processor == null) {
      return const Result.failure(
        StreamVideoException(message: 'No audio processor found.'),
      );
    }
    try {
      return Result.success(await action(processor));
    } catch (e, stk) {
      _logger.e(() => '[audioProcessor] failed: $e\n$stk');
      return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
    }
  }
}

CoordinatorClient buildCoordinatorClient({
  required User user,
  required String rpcUrl,
  required String wsUrl,
  required String apiKey,
  required TokenSource tokenSource,
  required RetryPolicy retryPolicy,
  required LatencySettings latencySettings,
  required InternetConnection networkMonitor,
  ClientEventReporter clientEventReporter = const ClientEventReporter.noOp(),
}) {
  streamLog.i(_tag, () => '[buildCoordinatorClient] rpcUrl: $rpcUrl');
  streamLog.i(_tag, () => '[buildCoordinatorClient] wsUrl: $wsUrl');
  streamLog.i(_tag, () => '[buildCoordinatorClient] apiKey: $apiKey');

  // Retries live in the HTTP client's interceptor chain, so there is no
  // wrapper around these methods any more.
  return CoordinatorClientOpenApi(
    apiKey: apiKey,
    tokenSource: tokenSource,
    latencyService: LatencyService(settings: latencySettings),
    retryPolicy: retryPolicy,
    rpcUrl: rpcUrl,
    wsUrl: wsUrl,
    isAnonymous: user.type == UserType.anonymous,
    networkStateProvider: InternetConnectionNetworkStateProvider(
      networkMonitor,
    ),
    clientEventReporter: clientEventReporter,
  );
}

void _setupLogger(Priority logPriority, LogHandlerFunction logHandlerFunction) {
  if (logPriority != Priority.none) {
    StreamLog().priority = logPriority;
    StreamLog().logger = CompositeStreamLogger([
      const ConsoleStreamLogger(),
      ExternalStreamLogger(logHandlerFunction),
    ]);

    installCoreLogBridge(logPriority);
    installWebRtcLogBridge();
  }
}

/// Default log handler function for the [StreamVideo] logger.
void _defaultLogHandler(
  Priority priority,
  String tag,
  MessageBuilder message, [
  Object? error,
  StackTrace? stk,
]) {
  /* no-op */
}

class StreamVideoOptions {
  StreamVideoOptions({
    this.coordinatorRpcUrl = _defaultCoordinatorRpcUrl,
    this.coordinatorWsUrl = _defaultCoordinatorWsUrl,
    this.latencySettings = const LatencySettings(),
    this.retryPolicy = const RetryPolicy(),
    this.defaultCallPreferences,
    this.sdpPolicy = const SdpPolicy(),
    this.audioProcessor,
    this.logPriority = Priority.none,
    this.logHandlerFunction = _defaultLogHandler,
    this.muteVideoWhenInBackground = false,
    this.muteAudioWhenInBackground = false,
    this.autoConnect = true,
    this.includeUserDetailsForAutoConnect = true,
    this.keepConnectionsAliveWhenInBackground = false,
    this.networkMonitorSettings = const NetworkMonitorSettings(),
    this.allowMultipleActiveCalls = false,
    this.multiCallAudioPolicy = MultiCallAudioPolicy.suspendExisting,
    this.clientEventsReportingEnabled = true,
    this.ringStatePolling = const RingStatePollingSettings(),
    this.audioConfigurationPolicy = const BroadcasterAudioPolicy(),
    this.ringingAudioConfigurationPolicy,
    this.hlsPlayerFactory,
  });

  final String coordinatorRpcUrl;
  final String coordinatorWsUrl;
  final LatencySettings latencySettings;

  /// Returns the current [RetryPolicy].
  final RetryPolicy retryPolicy;
  final CallPreferences? defaultCallPreferences;

  /// Returns the current [SdpPolicy].
  final SdpPolicy sdpPolicy;

  final Priority logPriority;
  final LogHandlerFunction logHandlerFunction;

  final AudioProcessor? audioProcessor;

  /// Mutes the camera track while the app is in the background.
  ///
  /// On iOS devices without multitasking camera access the camera track is
  /// muted in the background regardless of this option.
  final bool muteVideoWhenInBackground;
  final bool muteAudioWhenInBackground;
  final bool autoConnect;
  final bool includeUserDetailsForAutoConnect;
  final bool keepConnectionsAliveWhenInBackground;
  final bool allowMultipleActiveCalls;

  /// Controls automatic audio suspension between calls when
  /// [allowMultipleActiveCalls] is `true`. Defaults to [MultiCallAudioPolicy.suspendExisting].
  ///
  /// Ignored when [allowMultipleActiveCalls] is `false`.
  final MultiCallAudioPolicy multiCallAudioPolicy;

  /// Whether to report join-lifecycle telemetry
  final bool clientEventsReportingEnabled;

  /// Caller-side polling for the ring outcome, used when `call.accepted` or
  /// `call.rejected` never arrives over the WebSocket. Enabled by default; pass
  /// [RingStatePollingSettings.disabled] to turn it off.
  final RingStatePollingSettings ringStatePolling;

  /// Returns the current [NetworkMonitorSettings].
  final NetworkMonitorSettings networkMonitorSettings;

  /// The audio configuration policy for the SDK.
  ///
  /// **Broadcaster Policy** (default) - For active participation:
  /// - Use for: meeting participants, livestream hosts, active speakers
  /// - Enables echo cancellation and noise suppression
  /// - Volume buttons control call volume (Android)
  /// - Optimized for voice clarity
  ///
  /// **Viewer Policy** - For passive consumption:
  /// - Use for: livestream viewers, watch-only audience
  /// - Disables audio processing for higher fidelity
  /// - Volume buttons control media volume (Android)
  /// - Optimized for audio quality
  /// - Enables stereo playout
  ///
  /// Use predefined policies:
  /// - [AudioConfigurationPolicy.broadcaster] - Voice/video calls (default)
  /// - [AudioConfigurationPolicy.viewer] - Livestream playback
  /// - [AudioConfigurationPolicy.custom] - Full control over platform settings
  ///
  /// Defaults to [BroadcasterAudioPolicy].
  /// Once set it will be applied for all calls.
  /// To change the audio configuration policy after initial setup, use [PlatformAudioController.reinitializeAudioConfiguration].
  ///
  /// A ringing call uses [ringingAudioConfigurationPolicy] instead, when set.
  final AudioConfigurationPolicy audioConfigurationPolicy;

  /// The audio configuration policy of ringing calls, incoming and outgoing.
  ///
  /// Null, the default, falls back to [audioConfigurationPolicy]. Consider
  /// setting it when ringing calls need a different policy than the rest, for
  /// example in an app whose [audioConfigurationPolicy] is
  /// [AudioConfigurationPolicy.viewer] for livestreams and whose ringing
  /// calls are voice calls:
  ///
  /// ```dart
  /// StreamVideoOptions(
  ///   audioConfigurationPolicy: const AudioConfigurationPolicy.viewer(),
  ///   ringingAudioConfigurationPolicy:
  ///       const AudioConfigurationPolicy.broadcaster(),
  /// )
  /// ```
  ///
  /// A call's own policy, from [CallPreferences.audioConfigurationPolicy] or
  /// [Call.setAudioConfigurationPolicy], still wins over it.
  ///
  /// A call keeps the policy it had when it first set up its media, at the
  /// join or for a lobby preview. A call previewed before it rang keeps the
  /// policy it had then; [Call.setAudioConfigurationPolicy] gives it another
  /// before the join.
  ///
  /// On iOS, with the push notification package, a call answered from the
  /// CallKit screen before the app joins it gets this policy's audio settings
  /// from the start, with recording allowed even for a policy that does not
  /// record, such as [AudioConfigurationPolicy.viewer], since CallKit needs
  /// it. The package reads the policy when the client is created.
  final AudioConfigurationPolicy? ringingAudioConfigurationPolicy;

  /// Plays the calls the coordinator sends to HLS. Pass
  /// `StreamHlsPlayerFactory()` from the `stream_video_hls` package.
  ///
  /// A join asks for HLS only when it passes `enableHlsPlayback` and this is
  /// set on a platform it supports.
  final HlsPlayerFactory? hlsPlayerFactory;

  /// The policy of a ringing call that sets none of its own:
  /// [ringingAudioConfigurationPolicy], else [audioConfigurationPolicy].
  AudioConfigurationPolicy get resolvedRingingAudioConfigurationPolicy =>
      ringingAudioConfigurationPolicy ?? audioConfigurationPolicy;
}
