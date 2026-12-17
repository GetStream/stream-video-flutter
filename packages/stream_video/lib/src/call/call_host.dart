import 'dart:async';

import 'package:meta/meta.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart'
    show AudioProcessorConfiguration;

import '../core/client_state.dart';
import '../models/user_info.dart';
import '../push_notification/push_notification_manager.dart';
import '../stream_video.dart' show StreamVideo, StreamVideoOptions;
import '../telemetry/client_event_reporter.dart';
import '../utils/none.dart';
import '../utils/result.dart';
import 'call.dart';

/// What a [Call] needs from the client that made it. [StreamVideo]
/// implements it. Implemented only by the SDK.
@sealed
abstract interface class CallHost {
  /// The client's state: its user, and the active, incoming, outgoing and
  /// watched calls.
  ClientState get state;

  /// The user the calls are joined by.
  UserInfo get currentUser;

  StreamVideoOptions get options;

  String get apiKey;

  PushNotificationManager? get pushNotificationManager;

  /// Whether the host sets up media. When it does not, as for a client that
  /// only handles a push in the background, its calls observe no media
  /// devices and cannot be joined.
  bool get setsUpMedia;

  @internal
  ClientEventReporter get clientEventReporter;

  /// Completes once the client has configured WebRTC for the app.
  @internal
  Future<void> get webrtcInitialized;

  /// Clears the way for [call] to be accepted. `null` when there is nothing
  /// to clear.
  @internal
  Future<void>? prepareToAccept(Call call);

  @internal
  bool isAudioProcessorConfigured();

  /// Applies [configuration] to the audio processor, if there is one.
  @internal
  void configureAudioProcessor(AudioProcessorConfiguration configuration);

  @internal
  Future<Result<None>> setAudioProcessingEnabled(bool enabled);

  Future<Result<bool>> deviceSupportsAdvancedAudioProcessing();
}
