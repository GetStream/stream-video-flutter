// ignore_for_file: avoid_dynamic_calls

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:stream_video/stream_video.dart';
import 'src/stream_video_call_event.dart';
import 'src/stream_video_push_params.dart';
import 'stream_video_push_notification_platform_interface.dart';

/// An implementation of [StreamVideoPushNotificationPlatform] that uses method channels.
class MethodChannelStreamVideoPushNotification
    extends StreamVideoPushNotificationPlatform {
  final _logger = taggedLogger(tag: 'SV:PNMethodChannel');

  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('stream_video_push_notification');
  final eventChannel = const EventChannel(
    'stream_video_push_notification_events',
  );

  @override
  Future<void> init(Map<String, dynamic> pushConfiguration) async {
    // iOS uses this to configure CallKit, Android to configure the optional
    // Telecom integration.
    if (!CurrentPlatform.isMobile) return;
    await methodChannel.invokeMethod<void>('initData', pushConfiguration);
  }

  /// Only Android: show request permission for ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT
  @override
  Future<void> ensureFullScreenIntentPermission() async {
    if (!CurrentPlatform.isAndroid) return;

    await methodChannel.invokeMethod<void>('ensureFullScreenIntentPermission');
  }

  /// Everything the native sides send on [eventChannel]. One stream, shared
  /// by [onEvent] and [onPushTokenUpdated]: the native side keeps one listener
  /// per channel, so a second subscription to the channel would end the first.
  /// The native sides never end it; a stream that ended would stay ended.
  late final Stream<dynamic> _nativeEvents = eventChannel
      .receiveBroadcastStream();

  @override
  Stream<RingingEvent?> get onEvent => _nativeEvents.map(_receiveRingingEvent);

  @override
  Stream<PushTokenUpdate> get onPushTokenUpdated => _nativeEvents
      // An error on the channel is about the ringing events, which [onEvent]
      // reports; it says nothing about the tokens.
      .handleError((Object _) {})
      .expand((data) => [?_receivePushToken(data)]);

  /// Show Incoming ringing call.
  /// On iOS, using Callkit. On Android, using a custom UI.
  @override
  Future<void> showIncomingCall(StreamVideoPushParams params) async {
    await methodChannel.invokeMethod('showIncomingCall', params.toJson());
  }

  /// Show Miss Call Notification.
  /// Only Android
  @override
  Future<void> showMissCallNotification(StreamVideoPushParams params) async {
    if (!CurrentPlatform.isAndroid) {
      return;
    }

    await methodChannel.invokeMethod(
      'showMissCallNotification',
      params.toJson(),
    );
  }

  /// Start an Outgoing call.
  /// On iOS, using Callkit(create a history into the Phone app).
  /// On Android, Nothing(only callback event listener).
  @override
  Future<void> startCall(StreamVideoPushParams params) async {
    await methodChannel.invokeMethod('startCall', params.toJson());
  }

  @override
  Future<void> muteCall(String id, {bool isMuted = true}) async {
    await methodChannel.invokeMethod('muteCall', {
      'id': id,
      'isMuted': isMuted,
    });
  }

  @override
  Future<List<String>> telecomCallCids() async {
    if (!CurrentPlatform.isAndroid) return const [];

    final cids = await methodChannel.invokeListMethod<String>(
      'telecomCallCids',
    );
    return cids ?? const [];
  }

  @override
  Future<bool> isMuted(String id) async {
    return (await methodChannel.invokeMethod('isMuted', {'id': id})) as bool? ??
        false;
  }

  @override
  Future<void> holdCall(String id, {bool isOnHold = true}) async {
    await methodChannel.invokeMethod('holdCall', {
      'id': id,
      'isOnHold': isOnHold,
    });
  }

  @override
  Future<bool> requestAudioEndpoint(
    String cid,
    TelecomAudioEndpoint endpoint, {
    String? name,
  }) async {
    if (!CurrentPlatform.isAndroid) return false;

    final routed = await methodChannel.invokeMethod<bool>(
      'requestAudioEndpoint',
      {'cid': cid, 'type': endpoint.wireName, 'name': ?name},
    );
    return routed ?? false;
  }

  /// End an Incoming/Outgoing call.
  /// On iOS, using Callkit(update a history into the Phone app).
  /// On Android, Nothing(only callback event listener).
  @override
  Future<void> endCall(String id) async {
    await methodChannel.invokeMethod('endCall', {'id': id});
  }

  /// Set call has been connected successfully.
  /// On iOS, using Callkit(update a history into the Phone app).
  /// On Android, Nothing(only callback event listener).
  @override
  Future<void> setCallConnected(String id) async {
    await methodChannel.invokeMethod('callConnected', {'id': id});
  }

  /// End all calls.
  @override
  Future<void> endAllCalls() async {
    await methodChannel.invokeMethod('endAllCalls');
  }

  @override
  Future<void> dismissRingingCall(
    String cid, {
    CallDismissReason reason = CallDismissReason.accepted,
  }) async {
    await methodChannel.invokeMethod('dismissRingingCall', {
      'id': cid,
      'reason': reason.name,
    });
  }

  @override
  Future<List<CallData>> activeCalls() async {
    final result = await methodChannel.invokeMethod<List<dynamic>>(
      'activeCalls',
    );
    if (result == null) return const [];

    final calls = <CallData>[];
    for (final call in result) {
      try {
        calls.add(CallData.fromJson(call.cast<String, dynamic>()));
      } catch (error) {
        // Entries that cannot be read are skipped.
        _logger.w(() => 'Skipping an active call it cannot read: $error');
      }
    }
    return calls;
  }

  @override
  Future<String?> getPushToken(PushTokenKind kind) async {
    if (!CurrentPlatform.isMobile) return null;
    final token = await methodChannel.invokeMethod<String>('getPushToken', {
      'kind': kind.name,
    });
    // The native sides answer an empty string for no token.
    return token == null || token.isEmpty ? null : token;
  }

  @override
  Future<bool> receivesPushTokenUpdates(PushTokenKind kind) async {
    if (CurrentPlatform.isIos) {
      return kind == PushTokenKind.voip || kind == PushTokenKind.apns;
    }
    if (!CurrentPlatform.isAndroid) return false;

    final receives = await methodChannel.invokeMethod<bool>(
      'receivesPushTokenUpdates',
      {'kind': kind.name},
    );
    return receives ?? false;
  }

  @override
  Future<void> registerBackgroundHandler({
    required int dispatcher,
    required int factory,
    int? onDispose,
  }) async {
    if (!CurrentPlatform.isAndroid) return;
    await methodChannel.invokeMethod<void>('registerBackgroundHandler', {
      'dispatcher': dispatcher,
      'factory': factory,
      'onDispose': ?onDispose,
    });
  }

  /// The handler taking foreground pushes, if any.
  PushHandler? _pushHandler;

  /// Answers the plugin's `handlePush` calls. Without a handler the channel
  /// answers `notImplemented`, and the plugin runs the push in its background
  /// engine instead.
  @override
  void setPushHandler(PushHandler handler) {
    if (!CurrentPlatform.isAndroid) return;

    _pushHandler = handler;
    methodChannel.setMethodCallHandler((call) async {
      if (call.method != 'handlePush') {
        throw MissingPluginException('No ${call.method} on Dart');
      }
      final arguments = call.arguments as Map;
      return handler(Map<String, dynamic>.from(arguments));
    });
  }

  @override
  void removePushHandler(PushHandler handler) {
    if (!CurrentPlatform.isAndroid || !identical(_pushHandler, handler)) return;

    _pushHandler = null;
    methodChannel.setMethodCallHandler(null);
  }

  @override
  Future<PushClaim> pushClaim({required String callCid, String? type}) async {
    if (!CurrentPlatform.isAndroid) return PushClaim.unknown;

    final claim = await methodChannel.invokeMethod<String>('pushClaim', {
      'callCid': callCid,
      'type': ?type,
    });
    return PushClaim.fromName(claim);
  }

  @override
  Future<void> unregisterBackgroundHandler() async {
    if (!CurrentPlatform.isAndroid) return;
    await methodChannel.invokeMethod<void>('unregisterBackgroundHandler');
  }

  /// Silence Ringing events
  @override
  Future<void> silenceEvents() async {
    return methodChannel.invokeMethod('silenceEvents', true);
  }

  /// Unsilence Ringing events
  @override
  Future<void> unsilenceEvents() async {
    return methodChannel.invokeMethod('silenceEvents', false);
  }

  /// Request permission show notification for Android(13)
  /// Only Android: show request permission post notification for Android 13+
  @override
  Future<void> requestNotificationPermission(dynamic data) async {
    if (!CurrentPlatform.isAndroid) {
      throw UnimplementedError(
        'requestNotificationPermission() is only implemented for Android.',
      );
    }

    return methodChannel.invokeMethod(
      'requestNotificationPermission',
      data,
    );
  }

  /// Check can use full screen intent for Android(14)+
  /// Only Android: canUseFullScreenIntent permission for ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT
  @override
  Future<bool> canUseFullScreenIntent() async {
    if (!CurrentPlatform.isAndroid) {
      throw UnimplementedError(
        'canUseFullScreenIntent() is only implemented for Android.',
      );
    }

    final allowed = await methodChannel.invokeMethod<bool>(
      'canUseFullScreenIntent',
    );
    return allowed ?? false;
  }

  /// Report how a call ended so it is listed correctly in the system call history.
  /// Only iOS: writes the outcome to CallKit, which decides how the call appears in Recents.
  @override
  Future<void> reportCallEnded(String uuid, CallEndedReason reason) async {
    if (!CurrentPlatform.isIos) return;

    await methodChannel.invokeMethod('reportCallEnded', {
      'id': uuid,
      'reason': reason.rawValue,
    });
  }

  RingingEvent? _receiveRingingEvent(dynamic data) {
    if (data is Map) {
      final name = data['event'];
      final event = name is String ? Event.fromWireName(name) : null;
      if (event == null) {
        // Unknown event names are logged and dropped.
        _logger.w(() => 'Ignoring unknown ringing event: $name');
        return null;
      }
      final body = Map<String, dynamic>.from(data['body']);
      final callData = CallData.fromJson(body);

      return switch (event) {
        Event.actionCallIncoming => ActionCallIncoming(data: callData),
        Event.actionCallIncomingFailed => ActionCallIncomingFailed(
          data: callData,
          reason: IncomingCallFailureReason.fromName(
            body['errorCode'] as String?,
          ),
          error: body['error'] as String?,
        ),
        Event.actionCallStart => ActionCallStart(data: callData),
        Event.actionCallAccept => ActionCallAccept(data: callData),
        Event.actionCallDecline => ActionCallDecline(data: callData),
        Event.actionCallEnded => ActionCallEnded(data: callData),
        Event.actionCallTimeout => ActionCallTimeout(data: callData),
        Event.actionCallDismissed => ActionCallDismissed(
          data: callData,
          reason: CallDismissReason.fromName(body['reason'] as String?),
        ),
        Event.actionCallCallback => ActionCallCallback(data: callData),
        Event.actionCallConnected => ActionCallConnected(data: callData),
        // Not a ringing event: read by [onPushTokenUpdated].
        Event.actionDidUpdatePushToken => null,
        Event.actionDidUpdateDevicePushTokenVoip =>
          ActionDidUpdateDevicePushTokenVoip(
            token: body['deviceTokenVoIP'] as String,
          ),
        Event.actionCallToggleHold => ActionCallToggleHold(
          uuid: body['id'] as String,
          isOnHold: body['isOnHold'] as bool,
          callCid: body['callCid'] as String?,
        ),
        Event.actionCallToggleMute => ActionCallToggleMute(
          uuid: body['id'] as String,
          isMuted: body['isMuted'] as bool,
        ),
        Event.actionCallToggleDtmf => ActionCallToggleDtmf(
          uuid: body['id'] as String,
          digits: body['digits'] as String,
        ),
        Event.actionCallToggleAudioSession => ActionCallToggleAudioSession(
          isActive: body['isActive'] as bool,
        ),
        Event.actionCallCustom => ActionCallCustom(body),
      };
    }

    return null;
  }

  /// The token a `DID_UPDATE_PUSH_TOKEN` or `DID_UPDATE_DEVICE_PUSH_TOKEN_VOIP`
  /// event carries, or null for any other message and for a token of a kind
  /// this version does not know. An event that carries why the platform
  /// refused a token is logged as an error.
  PushTokenUpdate? _receivePushToken(dynamic data) {
    if (data is! Map) return null;
    final body = data['body'];

    if (data['event'] == Event.actionDidUpdateDevicePushTokenVoip.wireName) {
      final token = body is Map ? body['deviceTokenVoIP'] : null;
      if (token is! String) {
        _logger.w(() => 'Ignoring unreadable VoIP push token');
        return null;
      }
      return (kind: PushTokenKind.voip, token: token);
    }

    if (data['event'] != Event.actionDidUpdatePushToken.wireName) return null;
    if (body is! Map) return null;
    final error = body['error'];
    if (error is String) {
      _logger.e(
        () => 'The platform refused a ${body['kind']} push token: $error',
      );
      return null;
    }
    final kind = PushTokenKind.fromName(body['kind']);
    final token = body['token'];
    if (kind == null) {
      _logger.w(() => 'Ignoring a push token of unknown kind ${body['kind']}');
      return null;
    }
    if (token is! String) {
      _logger.w(() => 'Ignoring an unreadable ${kind.name} push token');
      return null;
    }

    return (kind: kind, token: token);
  }
}
