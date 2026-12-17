import 'dart:async';

import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';
import 'package:stream_video/stream_video.dart';
import '../stream_video_push_notification.dart';
import '../stream_video_push_notification_platform_interface.dart';
import 'manager/native_call_controller.dart';
import 'manager/push_device_registrar.dart';
import 'manager/push_token_source.dart';
import 'manager/ringing_event_broadcaster.dart';
import 'manager/ringing_sync_observer.dart';
import 'outgoing_call_reporter.dart';

/// Implementation of [PushNotificationManager] for Stream Video.
///
/// Composes the parts that do the work: [PushDeviceRegistrar] for the device
/// tokens, [NativeCallController] for the commands to the native call UI,
/// [RingingSyncObserver] for keeping that UI in step with the backend and
/// the app, and the shared [RingingEventBroadcaster] for the native events.
class StreamVideoPushNotificationManager implements PushNotificationManager {
  StreamVideoPushNotificationManager._({
    required CoordinatorClient client,
    required StreamVideo streamVideo,
    required this.iosPushProvider,
    required this.androidPushProvider,
    required this.pushConfiguration,
    this.registerApnDeviceToken = false,
  }) {
    _registrar = PushDeviceRegistrar(
      client: client,
      iosPushProvider: iosPushProvider,
      androidPushProvider: androidPushProvider,
      registerApnDeviceToken: registerApnDeviceToken,
      currentDeviceToken: getDevicePushTokenVoIP,
    );
    _controller = NativeCallController(
      configuration: pushConfiguration,
      broadcaster: _broadcaster,
    );

    if (!CurrentPlatform.isMobile) return;

    _observer = RingingSyncObserver(
      streamVideo: streamVideo,
      client: client,
      controller: _controller,
      ringingEvents: onCallEvent,
      onTelecomCallsChanged: _onTelecomCallsChanged,
      onTelecomAudioOutput: _onTelecomAudioOutput,
    )..start();

    if (CurrentPlatform.isAndroid) unawaited(_readTelecomCalls());

    // Takes the foreground pushes the plugin routes here for an app that
    // registered a background handler. Android only, as the plugin knows.
    final pushHandler = _pushHandler = (data) =>
        streamVideo.ringing.handleRingingFlowNotifications(data);
    StreamVideoPushNotificationPlatform.instance.setPushHandler(pushHandler);

    final reportOutgoingCalls = CurrentPlatform.isIos
        ? pushConfiguration.ios?.reportOutgoingCalls
        : pushConfiguration.android?.reportOutgoingCalls;
    if (reportOutgoingCalls ?? false) {
      _outgoingCallReporter = OutgoingCallReporter(
        manager: this,
        outgoingCalls: streamVideo.state.outgoingCall,
        isActive: (call) => streamVideo.state.activeCalls.value.any(
          (active) => identical(active, call),
        ),
      );
    }
  }

  /// Preferences key of the last APNs token registered.
  static const userDeviceTokenKey = PushDeviceRegistrar.userDeviceTokenKey;

  /// Preferences key of the last provider token registered.
  static const userDeviceTokenVoIPKey =
      PushDeviceRegistrar.userDeviceTokenVoIPKey;

  /// Factory for creating a new instance of [StreamVideoPushNotificationManager].
  static StreamVideoPushNotificationManager Function(
    CoordinatorClient client,
    StreamVideo streamVideo,
  )
  create({
    required StreamVideoPushProvider iosPushProvider,
    required StreamVideoPushProvider androidPushProvider,
    StreamVideoPushConfiguration? pushConfiguration,
    bool registerApnDeviceToken = false,
  }) {
    return (CoordinatorClient client, StreamVideo streamVideo) {
      final configuration = _defaultPushConfiguration.merge(pushConfiguration);

      StreamVideoPushNotificationPlatform.instance.init(
        _nativePushConfiguration(
          configuration,
          streamVideo.options,
          registerApnDeviceToken: registerApnDeviceToken,
        ),
      );

      return StreamVideoPushNotificationManager._(
        client: client,
        streamVideo: streamVideo,
        iosPushProvider: iosPushProvider,
        androidPushProvider: androidPushProvider,
        pushConfiguration: configuration,
        registerApnDeviceToken: registerApnDeviceToken,
      );
    };
  }

  final StreamVideoPushProvider iosPushProvider;
  final StreamVideoPushProvider androidPushProvider;
  final StreamVideoPushConfiguration pushConfiguration;
  final bool registerApnDeviceToken;

  /// Registers and unregisters this device's push tokens.
  late final PushDeviceRegistrar _registrar;

  /// Sends the commands to the native call UI.
  late final NativeCallController _controller;

  /// Keeps the native call UI in step with the backend and the app. Only on
  /// mobile, where there is a native call UI.
  RingingSyncObserver? _observer;

  /// Hands the foreground pushes the plugin routes here to the client. Only
  /// on mobile.
  PushHandler? _pushHandler;

  /// Set when `reportOutgoingCalls` is on for the platform: on iOS
  /// [IOSPushConfiguration.reportOutgoingCalls], on Android
  /// [AndroidPushConfiguration.reportOutgoingCalls].
  OutgoingCallReporter? _outgoingCallReporter;

  /// The one broadcaster of this process's ringing events; see
  /// [RingingEventBroadcaster.shared].
  final _broadcaster = RingingEventBroadcaster.shared;

  final _logger = taggedLogger(tag: 'SV:PNManager');

  final _telecomCallCids = BehaviorSubject<Set<String>>.seeded(const {});

  /// Whether the plugin reported the calls Telecom holds since this manager
  /// was created, which makes the first read out of date.
  bool _telecomCallsReported = false;

  @override
  Stream<Set<String>> get systemManagedCallCids =>
      _telecomCallCids.stream.distinct(const SetEquality<String>().equals);

  final _telecomAudioOutputs =
      StreamController<({String callCid, RtcMediaDevice device})>.broadcast();

  @override
  Stream<({String callCid, RtcMediaDevice device})> get systemAudioOutputs =>
      _telecomAudioOutputs.stream;

  void _onTelecomAudioOutput(String callCid, RtcMediaDevice device) {
    if (_telecomAudioOutputs.isClosed) return;
    _telecomAudioOutputs.add((callCid: callCid, device: device));
  }

  void _onTelecomCallsChanged(Set<String> callCids) {
    _telecomCallsReported = true;
    _telecomCallCids.add(callCids);
  }

  /// Reads the calls Telecom already holds, such as a call answered while the
  /// app was not running, which the plugin reported before this manager
  /// listened.
  Future<void> _readTelecomCalls() async {
    try {
      final callCids = await _controller.telecomCallCids();
      if (_telecomCallsReported || _telecomCallCids.isClosed) return;
      _telecomCallCids.add(callCids.toSet());
    } catch (e, stk) {
      _logger.w(() => '[readTelecomCalls] failed: $e\n$stk');
    }
  }

  @override
  void registerDevice() => _registrar.registerDevice();

  @override
  Future<void> unregisterDevice() => _registrar.unregisterDevice();

  @override
  Stream<RingingEvent> get onCallEvent {
    return _broadcaster.onEvent
        .doOnData((event) => _logger.v(() => '[onCallEvent] event: $event'))
        .share();
  }

  @override
  Future<void> showIncomingCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
    Duration? ringTimeout,
    String? ringId,
  }) {
    return _controller.showIncomingCall(
      uuid: uuid,
      callCid: callCid,
      avatar: avatar,
      handle: handle,
      callerName: callerName,
      hasVideo: hasVideo,
      ringTimeout: ringTimeout,
      ringId: ringId,
    );
  }

  @override
  Future<void> showMissedCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
  }) {
    return _controller.showMissedCall(
      uuid: uuid,
      callCid: callCid,
      avatar: avatar,
      handle: handle,
      callerName: callerName,
      hasVideo: hasVideo,
    );
  }

  /// Reports an outgoing call to the native call UI: to CallKit on iOS, and
  /// on Android to Telecom while the Telecom integration is on. Without it,
  /// the plugin still tracks the call until it ends, so it is listed in
  /// [activeCalls]. With `reportOutgoingCalls` on, the SDK reports the calls
  /// the current user starts itself, so do not call this for them too.
  Future<void> startOutgoingCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
  }) {
    return _controller.startOutgoingCall(
      uuid: uuid,
      callCid: callCid,
      avatar: avatar,
      handle: handle,
      callerName: callerName,
      hasVideo: hasVideo,
    );
  }

  @override
  Future<List<CallData>> activeCalls() => _controller.activeCalls();

  /// Ends every call the native call UI shows.
  Future<void> endAllCalls() => _controller.endAllCalls();

  /// Ends the native call with [uuid].
  Future<void> endCall(String uuid) => _controller.endCall(uuid);

  /// Ends the ring of the calls with [cid] for [reason], by default because
  /// the user accepted the call and is now in it.
  ///
  /// Not [endCallByCid]: on Android, dismissing as accepted leaves the call
  /// registered with the Telecom stack so in-call controls on a watch, headset
  /// or car head unit keep working, and every dismissal is reported as an
  /// [ActionCallDismissed] with its reason. On iOS this ends the call
  /// silently, since CallKit is the ring and the end is not the user
  /// declining or hanging up.
  Future<void> dismissRingingCallByCid(
    String cid, {
    CallDismissReason reason = CallDismissReason.accepted,
  }) => _controller.dismissRingingCallByCid(cid, reason: reason);

  /// Ends the native calls of [cid]. Mobile only.
  ///
  /// When the native side lists no calls at all, or only calls of [cid],
  /// it ends every native call, which on Android also reaches calls only the
  /// Telecom stack still holds. Calls iOS lists without a cid, such as a
  /// CallKit call that outlived the app's process, are ended too.
  ///
  /// With [silent], the reports that they ended (decline, ended, timeout,
  /// dismissed) are suppressed, while events of other calls still arrive, and
  /// nothing is ended when the native side lists no call of [cid]. Use it
  /// when the ringing flow is already resolved and ending the native call
  /// must not trigger the decline or end handling again.
  Future<void> endCallByCid(String cid, {bool silent = false}) =>
      _controller.endCallByCid(cid, silent: silent);

  @override
  Future<void> onRingEnded(String cid) => _controller.ringEnded(cid);

  @override
  Future<void> onCallLeft(String cid) => _controller.callLeft(cid);

  @override
  Future<void> onCallAccepted(String cid) => _controller.callAccepted(cid);

  @override
  Future<void> onCallAcceptFailed(String cid) =>
      _controller.callAcceptFailed(cid);

  @override
  Future<void> setCallMutedByCid(String cid, bool isMuted) =>
      _controller.setCallMutedByCid(cid, isMuted);

  @override
  Future<void> setCallAudioOutputDeviceByCid(
    String cid,
    RtcMediaDevice device,
  ) => _controller.setCallAudioOutputDeviceByCid(cid, device);

  /// The device's push token for ringing: the VoIP token on iOS, the
  /// Firebase token on Android, and null elsewhere.
  Future<String?> getDevicePushTokenVoIP() async {
    if (CurrentPlatform.isIos) {
      return const VoIPTokenSource().token();
    } else if (CurrentPlatform.isAndroid) {
      return const FcmTokenSource().token();
    }

    return null;
  }

  /// Holds or resumes the call in the system call UI.
  ///
  /// On iOS through CallKit. On Android through Telecom, for a call the
  /// Telecom integration has registered, and nothing without the integration.
  /// On Android the SDK leaves a call Telecom holds, so a hold there ends the
  /// call, unless `StreamVideoOptions.allowMultipleActiveCalls` is on.
  Future<void> holdCall(String uuid, {bool isOnHold = true}) =>
      _controller.holdCall(uuid, isOnHold: isOnHold);

  /// Mutes or unmutes the call in the system call UI.
  ///
  /// On iOS through CallKit. On Android it does nothing: Telecom takes no
  /// mute request.
  Future<void> muteCall(String uuid, {bool isMuted = true}) =>
      _controller.muteCall(uuid, isMuted: isMuted);

  /// Tells the native call UI that the call with [uuid] is connected.
  Future<void> setCallConnected(String uuid) =>
      _controller.setCallConnected(uuid);

  /// Reports how a call ended so it shows up correctly in the system call history.
  ///
  /// iOS only. CallKit lists every call it displayed in Recents, and the reason decides how: a
  /// call reported as [CallEndedReason.unanswered] appears as a missed call, while the default
  /// hang-up path lists it as a regular one. Has no effect on Android.
  Future<void> reportCallEnded(
    String uuid, {
    CallEndedReason reason = CallEndedReason.remoteEnded,
  }) => _controller.reportCallEnded(uuid, reason: reason);

  @override
  Future<void> dispose() async {
    // First, so no push reaches a client being disposed.
    final pushHandler = _pushHandler;
    _pushHandler = null;
    if (pushHandler != null) {
      StreamVideoPushNotificationPlatform.instance.removePushHandler(
        pushHandler,
      );
    }
    // Then, so the token subscription does not keep the native event channel
    // open after the ringing events stopped being read.
    await _registrar.dispose();
    _observer?.dispose();
    await _telecomCallCids.close();
    await _telecomAudioOutputs.close();
    await _outgoingCallReporter?.dispose();
    _outgoingCallReporter = null;
  }

  static Future<void> ensureFullScreenIntentPermission() {
    return StreamVideoPushNotificationPlatform.instance
        .ensureFullScreenIntentPermission();
  }
}

const _defaultPushConfiguration = StreamVideoPushConfiguration(
  android: AndroidPushConfiguration(
    ringtonePath: 'system_ringtone_default',
    incomingCallNotificationChannelName: 'Incoming Call',
    missedCallNotification: MissedCallNotificationParams(
      showNotification: true,
      showCallbackButton: true,
      subtitle: 'Missed call',
      callbackText: 'Call back',
    ),
    // No colours: the plugin's own resources carry the design's, and naming
    // one here would mean the default could only be changed in two places.
    incomingCallNotification: IncomingCallNotificationParams(
      fullScreenShowLogo: false,
    ),
  ),
  ios: IOSPushConfiguration(
    handleType: 'generic',
    supportsVideo: true,
    maximumCallGroups: 1,
    supportsDTMF: false,
    supportsHolding: false,
    ringtonePath: 'system_ringtone_default',
  ),
);

// The push configuration native code gets: [configuration] with, under `ios`,
// the Apple audio configuration of the ringing calls' policy and whether to
// register with APNs. Native code keeps the audio configuration, so a VoIP
// push that arrives before Dart runs has it too, and applies it when CallKit
// answers a call the app has not joined yet.
Map<String, dynamic> _nativePushConfiguration(
  StreamVideoPushConfiguration configuration,
  StreamVideoOptions options, {
  required bool registerApnDeviceToken,
}) {
  final json = configuration.toJson();
  final policy = options.resolvedRingingAudioConfigurationPolicy;
  final audioConfiguration = policy.getAppleConfiguration(
    defaultToSpeaker: policy.defaultsToSpeaker,
  );
  return {
    ...json,
    'ios': <String, dynamic>{
      ...?json['ios'] as Map<String, dynamic>?,
      'ringingAudioConfiguration': audioConfiguration.toMap(),
      'registerApnDeviceToken': registerApnDeviceToken,
    },
  };
}
