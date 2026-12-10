import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:stream_video/stream_video.dart';
import 'src/stream_video_push_params.dart';

import 'stream_video_push_notification_method_channel.dart';

abstract class StreamVideoPushNotificationPlatform extends PlatformInterface {
  StreamVideoPushNotificationPlatform() : super(token: _token);

  static final Object _token = Object();

  static StreamVideoPushNotificationPlatform _instance =
      MethodChannelStreamVideoPushNotification();

  /// The default instance of [StreamVideoPushNotificationPlatform] to use.
  ///
  /// Defaults to [MethodChannelStreamVideoPushNotification].
  static StreamVideoPushNotificationPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [StreamVideoPushNotificationPlatform] when
  /// they register themselves.
  static set instance(StreamVideoPushNotificationPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<void> init(Map<String, dynamic> pushConfiguration) {
    throw UnimplementedError('init() has not been implemented.');
  }

  Future<void> ensureFullScreenIntentPermission() {
    throw UnimplementedError(
      'ensureFullScreenIntentPermission() has not been implemented.',
    );
  }

  /// Listen to event callback from Ringing flow.
  Stream<RingingEvent?> get onEvent {
    throw UnimplementedError('onEvent has not been implemented.');
  }

  /// Show Incoming ringing call.
  /// On iOS, using Callkit. On Android, using a custom UI.
  Future<void> showIncomingCall(StreamVideoPushParams params) {
    throw UnimplementedError('showIncomingCall() has not been implemented.');
  }

  /// Show Miss Call Notification.
  /// Only Android
  Future<void> showMissCallNotification(StreamVideoPushParams params) {
    throw UnimplementedError(
      'showMissCallNotification() has not been implemented.',
    );
  }

  /// Reports an outgoing call to the system: to CallKit on iOS, and on
  /// Android to Telecom while the Telecom integration is on.
  Future<void> startCall(StreamVideoPushParams params) {
    throw UnimplementedError('startCall() has not been implemented.');
  }

  /// Mutes or unmutes an ongoing call on the system call UI.
  ///
  /// On iOS through CallKit, which reports an [ActionCallToggleMute] once it
  /// has changed the mute state. On Android it does nothing: Telecom takes no
  /// mute request. There an [ActionCallToggleMute] comes only from Telecom,
  /// when the system UI mutes or unmutes a call the Telecom integration holds.
  Future<void> muteCall(String id, {bool isMuted = true}) {
    throw UnimplementedError('muteCall() has not been implemented.');
  }

  /// Whether the system call UI has the call muted.
  ///
  /// On iOS this is CallKit's mute state, which [muteCall] sets. On Android it
  /// is the mute state Telecom reports while the Telecom integration holds the
  /// call, and `false` otherwise; [muteCall] does not change it there.
  Future<bool> isMuted(String id) {
    throw UnimplementedError('isMuted() has not been implemented.');
  }

  /// The cids of the calls the Telecom integration holds now, from their
  /// registration until Telecom drops them. Telecom manages the audio focus
  /// of these calls.
  ///
  /// Android only; none elsewhere, and none by default.
  Future<List<String>> telecomCallCids() async => const [];

  /// Asks the system to route the audio of the calls with [cid] to
  /// [endpoint], and answers whether it did. Among several endpoints of that
  /// type, such as two Bluetooth headsets, the one called [name] is preferred.
  ///
  /// Android only, while the Telecom integration holds the call: Telecom owns
  /// the audio route of a call it holds. `false` without the integration, for
  /// a call it does not hold, when Telecom offers no such endpoint and when it
  /// refuses the change. Always `false` on iOS.
  Future<bool> requestAudioEndpoint(
    String cid,
    TelecomAudioEndpoint endpoint, {
    String? name,
  }) {
    throw UnimplementedError(
      'requestAudioEndpoint() has not been implemented.',
    );
  }

  /// Holds or resumes an ongoing call.
  ///
  /// On iOS through CallKit. On Android through Telecom, for a call the
  /// Telecom integration has registered; without the integration it does
  /// nothing there. An [ActionCallToggleHold] follows once the system has
  /// held or resumed the call.
  Future<void> holdCall(String id, {bool isOnHold = true}) {
    throw UnimplementedError('holdCall() has not been implemented.');
  }

  /// Ends the incoming or outgoing call [id] on the system call UI: CallKit
  /// on iOS, and on Android the ringing notification, and Telecom while the
  /// Telecom integration is on.
  Future<void> endCall(String id) {
    throw UnimplementedError('endCall() has not been implemented.');
  }

  /// Tells the system call UI that the call [id] connected: CallKit on iOS,
  /// and on Android Telecom while the Telecom integration is on.
  Future<void> setCallConnected(String id) {
    throw UnimplementedError('setCallConnected() has not been implemented.');
  }

  /// End all calls.
  Future<void> endAllCalls() {
    throw UnimplementedError('endAllCalls() has not been implemented.');
  }

  /// Ends the ring of the calls with [cid] for [reason], and reports it as an
  /// [ActionCallDismissed] carrying the reason. Android only.
  ///
  /// For [CallDismissReason.accepted], the default, the call itself goes on:
  /// the incoming notification and ringtone stop, but the call stays
  /// registered with the Telecom stack, so hanging up from a watch, headset or
  /// car head unit keeps working. For the other reasons the call is
  /// disconnected from Telecom with the matching cause.
  Future<void> dismissRingingCall(
    String cid, {
    CallDismissReason reason = CallDismissReason.accepted,
  }) {
    throw UnimplementedError('dismissRingingCall() has not been implemented.');
  }

  /// The calls the native side currently shows or tracks.
  ///
  /// On iOS: the calls CallKit knows about. On Android: the plugin's own
  /// active-calls list. Implementations leave out entries they cannot read.
  Future<List<CallData>> activeCalls() {
    throw UnimplementedError('activeCalls() has not been implemented.');
  }

  /// The PushKit VoIP token of this device, or an empty string when there is
  /// none.
  @Deprecated('Use getPushToken(PushTokenKind.voip) instead.')
  Future<String> getDevicePushTokenVoIP() async =>
      await getPushToken(PushTokenKind.voip) ?? '';

  /// The push token of [kind] this device was issued, or null when there is
  /// none yet, or the platform issues no token of [kind]. Throws when the
  /// platform failed to issue one, as Firebase does for an FCM token while
  /// the device is offline.
  Future<String?> getPushToken(PushTokenKind kind) {
    throw UnimplementedError('getPushToken() has not been implemented.');
  }

  /// The push tokens as the platform issues them. iOS sends the VoIP token
  /// whenever PushKit issues one, and an empty one when PushKit invalidates
  /// it, and the APNs token once each time the plugin is configured and
  /// again when it changes. Android sends each FCM token Firebase issues
  /// while the app runs, when [receivesPushTokenUpdates] says it does. A
  /// token the platform refuses to issue is logged, not sent.
  Stream<PushTokenUpdate> get onPushTokenUpdated => const Stream.empty();

  /// Whether [onPushTokenUpdated] sends the tokens of [kind] the platform
  /// issues from now on. On iOS, it always sends the VoIP and APNs tokens. On
  /// Android, it sends the FCM tokens only while the plugin's own Firebase
  /// messaging service is the one Firebase hands new tokens to: an app with
  /// `firebase_messaging`, or a messaging service of its own, gets them there
  /// instead.
  Future<bool> receivesPushTokenUpdates(PushTokenKind kind) async => false;

  /// Stores the callback handles of the background handler the app
  /// registered: the plugin's [dispatcher] and the app's [factory] and
  /// [onDispose]. Android only.
  Future<void> registerBackgroundHandler({
    required int dispatcher,
    required int factory,
    int? onDispose,
  }) {
    throw UnimplementedError(
      'registerBackgroundHandler() has not been implemented.',
    );
  }

  /// Forgets the background handler [registerBackgroundHandler] stored.
  /// Android only.
  Future<void> unregisterBackgroundHandler() {
    throw UnimplementedError(
      'unregisterBackgroundHandler() has not been implemented.',
    );
  }

  /// Takes the Stream pushes the plugin receives while the app is in the
  /// foreground, for an app that registered a background handler. Android
  /// only.
  void setPushHandler(PushHandler handler) {}

  /// Stops taking foreground pushes, if [handler] is the one taking them.
  /// Android only.
  void removePushHandler(PushHandler handler) {}

  /// What became of the Stream push of [type] for [callCid]: whether the
  /// plugin ran it, in which case the app's own Firebase handler leaves it
  /// alone. Waits while the plugin is still deciding. Android only; answers
  /// [PushClaim.unknown] elsewhere.
  Future<PushClaim> pushClaim({required String callCid, String? type}) async =>
      PushClaim.unknown;

  /// Stops ringing events from reaching [onEvent] until [unsilenceEvents].
  /// The native side still acts on them; events that arrive meanwhile are
  /// dropped, not delivered later. On iOS, push token updates are dropped too.
  Future<void> silenceEvents() {
    throw UnimplementedError('silenceEvents() has not been implemented.');
  }

  /// Lets ringing events reach [onEvent] again after [silenceEvents].
  Future<void> unsilenceEvents() {
    throw UnimplementedError('unsilenceEvents() has not been implemented.');
  }

  /// Request permission show notification for Android(13)
  /// Only Android: show request permission post notification for Android 13+
  Future<void> requestNotificationPermission(dynamic data) {
    throw UnimplementedError(
      'requestNotificationPermission() has not been implemented.',
    );
  }

  /// Check can use full screen intent for Android(14)+
  /// Only Android: canUseFullScreenIntent permission for ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT
  Future<bool> canUseFullScreenIntent() {
    throw UnimplementedError(
      'canUseFullScreenIntent() has not been implemented.',
    );
  }

  /// Report how a call ended so it is listed correctly in the system call history.
  /// Only iOS: writes the outcome to CallKit, which decides how the call appears in Recents.
  Future<void> reportCallEnded(String uuid, CallEndedReason reason) {
    throw UnimplementedError('reportCallEnded() has not been implemented.');
  }
}

/// A kind of device push token, by the name the native sides give it.
enum PushTokenKind {
  /// The PushKit VoIP token, for the VoIP pushes that ring a call. iOS only.
  voip,

  /// The APNs device token of the app's regular remote notifications, such
  /// as the missed-call alert, which are not VoIP pushes. iOS only.
  apns,

  /// The Firebase Cloud Messaging token. Android only.
  fcm;

  /// The kind named [name], or null for one this version does not know.
  static PushTokenKind? fromName(Object? name) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return null;
  }
}

/// A push token the platform issued.
typedef PushTokenUpdate = ({PushTokenKind kind, String token});

/// Handles a push's data and answers whether it was handled.
typedef PushHandler = Future<bool> Function(Map<String, dynamic> data);

/// What became of a Stream push, as far as the plugin's own delivery goes.
enum PushClaim {
  /// The plugin did not take the push on, or left it to the asker.
  unknown,

  /// The plugin ran the push and handled it.
  handled,

  /// The plugin ran the push, which needed nothing, such as a ring for a call
  /// that already ended.
  unhandled;

  /// The claim with [name], or [unknown] for one this version does not know.
  static PushClaim fromName(Object? name) {
    for (final claim in values) {
      if (claim.name == name) return claim;
    }
    return unknown;
  }
}

/// How a call ended, as reported to the system call history.
///
/// Values mirror `CXCallEndedReason` on iOS.
enum CallEndedReason {
  /// The call failed, for example because the network dropped.
  failed(1),

  /// The remote side ended the call.
  remoteEnded(2),

  /// Nobody picked up before the call timed out. Shows as a missed call.
  unanswered(3),

  /// The call was answered on another of the user's devices.
  answeredElsewhere(4),

  /// The call was declined on another of the user's devices.
  declinedElsewhere(5);

  const CallEndedReason(this.rawValue);

  /// Raw value passed to the platform, matching `CXCallEndedReason`.
  final int rawValue;
}

/// An audio output the Android Telecom stack can route a call to.
enum TelecomAudioEndpoint {
  /// The earpiece.
  earpiece('earpiece'),

  /// The loudspeaker.
  speaker('speaker'),

  /// A wired headset or headphones.
  wiredHeadset('wired_headset'),

  /// A Bluetooth headset.
  bluetooth('bluetooth');

  const TelecomAudioEndpoint(this.wireName);

  /// The name the method channel sends, matching the `type` of the
  /// `telecomAudioEndpointsChanged` event.
  final String wireName;

  /// The Telecom endpoint for [device], an Android audio output, or null
  /// when Telecom has none. Android names an output by its kind, for example
  /// `bluetooth`, in both its id and its group id.
  static TelecomAudioEndpoint? fromAudioOutput(RtcMediaDevice device) {
    if (device.isSpeaker) return speaker;
    if (device.isEarpiece) return earpiece;

    return switch (device.id) {
      'bluetooth' => bluetooth,
      'wired-headset' => wiredHeadset,
      _ => null,
    };
  }

  /// The endpoint the `telecomAudioEndpointsChanged` event calls [wireName],
  /// or null for one it does not know.
  static TelecomAudioEndpoint? fromWireName(String wireName) {
    for (final endpoint in values) {
      if (endpoint.wireName == wireName) return endpoint;
    }
    return null;
  }

  /// The Android audio output of this endpoint, as [fromAudioOutput] reads
  /// one. [name], such as a Bluetooth headset's, labels it; the output's id
  /// does when there is none.
  RtcMediaDevice toAudioOutput({String? name}) {
    final id = switch (this) {
      earpiece => 'earpiece',
      speaker => 'speaker',
      wiredHeadset => 'wired-headset',
      bluetooth => 'bluetooth',
    };
    return RtcMediaDevice(
      id: id,
      label: name ?? id,
      groupId: id,
      kind: RtcMediaDeviceKind.audioOutput,
    );
  }
}
