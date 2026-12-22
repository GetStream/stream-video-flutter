import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:rxdart/rxdart.dart';

import '../coordinator/coordinator_client.dart';
import '../coordinator/open_api/event/event_type.dart';
import '../stream_video.dart';
import '../utils/none.dart';
import '../utils/result.dart';
import '../webrtc/rtc_media_device/rtc_media_device.dart';

part 'call_kit_events.dart';
part 'push_payload.dart';

/// Signature for a function which provides a new instance of
/// [PushNotificationManager].
typedef PNManagerProvider =
    PushNotificationManager Function(
      CoordinatorClient client,
      StreamVideo streamVideo,
    );

/// What the client needs from the native call UI and push notifications: the
/// ringing events, device registration, the calls the native side shows, and
/// what happened to a call as it rings, is answered and ends.
///
/// `StreamVideoPushNotificationManager` implements it, and adds the commands
/// an app calls itself, such as starting, holding or ending a native call.
abstract class PushNotificationManager {
  /// Stream of [RingingEvent] for call-related events.
  Stream<RingingEvent> get onCallEvent;

  /// Registers the device for push notifications.
  ///
  /// Succeeds once the device's push tokens are registered. Fails when one
  /// could not be, also when the platform issues no token or is not supported.
  /// Always completes, and calling it again retries a failed registration.
  Future<Result<None>> registerDevice();

  /// Unregisters the device for push notifications.
  Future<void> unregisterDevice();

  /// Displays an incoming call notification.
  ///
  /// [uuid] is the unique identifier for the call.
  /// [callCid] is the call's unique identifier.
  /// [avatar] is the avatar of the caller.
  /// [handle] is the handle of the caller.
  /// [callerName] is the name of the caller.
  /// [hasVideo] indicates whether the call has video (default is true).
  /// [ringTimeout] is how long the call rings before it times out, the call's
  /// `autoRejectTimeout`; the platform's default when null.
  Future<void> showIncomingCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
    Duration? ringTimeout,
  });

  /// Displays a missed call notification.
  ///
  /// [uuid] is the unique identifier for the call.
  /// [callCid] is the call's unique identifier.
  /// [avatar] is the avatar of the caller.
  /// [handle] is the handle of the caller.
  /// [callerName] is the name of the caller.
  /// [hasVideo] indicates whether the call has video (default is true).
  Future<void> showMissedCall({
    required String uuid,
    required String callCid,
    String? avatar,
    String? handle,
    String? callerName,
    bool hasVideo = true,
  });

  /// Tells the native call UI that the ring of [cid] is over before the user
  /// answered it on this device: the backend ended the call, the caller
  /// cancelled, the user answered or declined it elsewhere, or the app
  /// rejected or dropped the ring.
  ///
  /// The native ring has to end without its end being reported as the user
  /// declining it. A ring the user answered on the native call screen stays,
  /// for the client that takes it over.
  Future<void> onRingEnded(String cid);

  /// Tells the native call UI that this device is done with [cid], a call
  /// this device joined or accepted, so its native call ends.
  Future<void> onCallLeft(String cid);

  /// Tells the native call UI that the user accepted [cid] in the app on
  /// this device. A ring the native side still shows unanswered goes away
  /// while the call goes on. Does nothing by default.
  ///
  /// Called before the accept is sent, so the native side holds the call as
  /// accepted by the time the server reports the accept. Another client in
  /// the same process takes that report for an answer from another device,
  /// and its [onRingEnded] has to leave the call alone.
  Future<void> onCallAccepted(String cid) async {}

  /// Tells the native call UI that the accept [onCallAccepted] announced for
  /// [cid] failed. The call rings on in the app, where the user can accept or
  /// reject it again. A ring [onCallAccepted] dismissed is held as accepted,
  /// which [onRingEnded] leaves alone, so it is ended here without being
  /// reported. A call the user answered on the native call screen is left as
  /// it is: the failed accept ends it through [onCallLeft]. Does nothing by
  /// default, as [onCallAccepted] does.
  Future<void> onCallAcceptFailed(String cid) async {}

  /// Sets call as muted/unmuted (iOS only).
  Future<void> setCallMutedByCid(String cid, bool isMuted);

  /// Routes the audio of the system call with [cid] to [device], where the
  /// system owns the call's audio route: on Android, while the Telecom
  /// integration holds the call.
  ///
  /// `Call.setAudioOutputDevice` calls it once WebRTC uses [device]. Does
  /// nothing by default.
  Future<void> setCallAudioOutputDeviceByCid(
    String cid,
    RtcMediaDevice device,
  ) async {}

  /// The cids of the calls whose audio focus the system manages: on Android,
  /// the calls the Telecom integration holds. A new listener gets the current
  /// calls, and every change after.
  ///
  /// The client stops WebRTC from managing audio focus while one of its
  /// active calls is among them. None by default.
  Stream<Set<String>> get systemManagedCallCids => Stream.value(const {});

  /// The audio outputs the system routes calls to, for the calls whose audio
  /// route the system manages: on Android, the calls the Telecom integration
  /// holds. Each names its call by cid, and one comes as the user picks an
  /// output in the system's switcher or a headset connects.
  ///
  /// A joined call follows them in `CallState.audioOutputDevice` and its
  /// connect options, without asking the system to route it again. None by
  /// default.
  Stream<({String callCid, RtcMediaDevice device})> get systemAudioOutputs =>
      const Stream.empty();

  /// Retrieves a list of active calls.
  Future<List<CallData>> activeCalls();

  /// Disposes of the notification manager.
  Future<void> dispose();
}

extension NotificationManagerExtension on PushNotificationManager {
  StreamSubscription<T> on<T extends RingingEvent>(
    void Function(T event)? onEvent,
  ) {
    return onCallEvent.whereType<T>().listen(onEvent);
  }
}
