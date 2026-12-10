import 'dart:async';

import 'package:flutter/material.dart';

import '../../../stream_video_flutter.dart';

/// A livestream control that mutes and unmutes playback of the stream's
/// audio, like the speaker button of a video player.
///
/// Muting pauses remote audio playout through
/// [PlatformAudioController.pauseAudioPlayout]; it does not change the audio
/// output device, so audio keeps following the system route (speaker,
/// headphones or Bluetooth). The icon follows
/// [PlatformAudioController.isAudioPlayoutPaused], so it also reflects playout
/// paused or resumed elsewhere in the app.
///
/// Playout is app-wide. If this widget muted it, it unmutes it again when it
/// is removed from the tree, so leaving the livestream does not leave the next
/// call silent. This includes the livestream going backstage, which removes
/// the controls: a viewer who muted hears the stream again when it goes live.
///
/// Pausing playout is supported on Android, iOS, macOS and web
/// ([PlatformAudioController.isAudioPlayoutPauseSupported]); elsewhere the
/// button is not shown.
class StreamLivestreamMuteButton extends StatefulWidget {
  /// Creates a new instance of [StreamLivestreamMuteButton].
  const StreamLivestreamMuteButton({
    super.key,
    required this.call,
    this.unmutedIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    this.mutedIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    this.type = StreamButtonType.ghost,
    this.size = StreamButtonSize.large,
  });

  /// Represents a call.
  final Call call;

  /// The theme that is applied while the stream's audio is playing.
  final IconThemeData unmutedIconTheme;

  /// The theme that is applied while the stream's audio is muted.
  final IconThemeData mutedIconTheme;

  /// The variant of the button.
  ///
  /// Defaults to [StreamButtonType.ghost].
  final StreamButtonType type;

  /// The size of the button.
  ///
  /// Defaults to [StreamButtonSize.large].
  final StreamButtonSize size;

  @override
  State<StreamLivestreamMuteButton> createState() =>
      _StreamLivestreamMuteButtonState();
}

class _StreamLivestreamMuteButtonState
    extends State<StreamLivestreamMuteButton> {
  late final _logger = taggedLogger(tag: 'SV:LivestreamMuteButton');

  final _audioController = PlatformAudioController.instance;
  StreamSubscription<bool>? _pausedSubscription;

  late var _muted = _audioController.isAudioPlayoutPaused;

  /// Whether this widget is the one that paused playout, so it only undoes
  /// its own mute on dispose. Set before the pause is sent, so leaving while
  /// it is in flight still unmutes, and cleared whenever playout is resumed,
  /// by anyone, so a later pause from elsewhere is left alone.
  var _pausedByThisWidget = false;

  /// The pause or resume currently in flight. Taps are ignored while it runs,
  /// and dispose waits for it before unmuting.
  Future<void>? _inFlight;

  @override
  void initState() {
    super.initState();
    _pausedSubscription = _audioController.audioPlayoutPausedChanges.listen((
      paused,
    ) {
      if (!paused) _pausedByThisWidget = false;
      if (paused != _muted) setState(() => _muted = paused);
    });
  }

  Future<void> _toggle() async {
    if (_inFlight != null) return;

    final mute = !_muted;
    final previouslyPausedByThisWidget = _pausedByThisWidget;
    _pausedByThisWidget = mute;

    final operation = mute
        ? _audioController.pauseAudioPlayout()
        : _audioController.resumeAudioPlayout();
    _inFlight = operation;

    try {
      await operation;
    } catch (e, stk) {
      _logger.e(
        () => '[toggle] failed to ${mute ? 'mute' : 'unmute'}: $e\n$stk',
      );
      _pausedByThisWidget = previouslyPausedByThisWidget;
    } finally {
      _inFlight = null;
    }
  }

  @override
  void dispose() {
    _pausedSubscription?.cancel();
    if (_pausedByThisWidget) {
      final inFlight = _inFlight ?? Future<void>.value();
      unawaited(
        inFlight
            .catchError((_) {})
            .then((_) => _audioController.resumeAudioPlayout())
            .catchError((Object e, StackTrace stk) {
              // Playout stays paused for the whole app, so the next call
              // starts silent.
              _logger.w(() => '[dispose] failed to unmute: $e\n$stk');
            }),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_audioController.isAudioPlayoutPauseSupported) {
      return const SizedBox.shrink();
    }

    final iconTheme = _muted ? widget.mutedIconTheme : widget.unmutedIconTheme;
    return StreamButton.icon(
      icon: Icon(_muted ? context.streamIcons.mute : context.streamIcons.audio),
      style: StreamButtonStyle.secondary,
      type: widget.type,
      size: widget.size,
      themeStyle: StreamButtonThemeStyle.from(
        foregroundColor: iconTheme.color,
      ),
      onPressed: _toggle,
    );
  }
}

/// LivestreamSpeakerphoneOption is [StreamLivestreamMuteButton] now.
@Deprecated('Use StreamLivestreamMuteButton instead.')
class LivestreamSpeakerphoneOption extends StatelessWidget {
  /// Creates a new instance of [LivestreamSpeakerphoneOption].
  @Deprecated('Use StreamLivestreamMuteButton instead.')
  const LivestreamSpeakerphoneOption({
    super.key,
    required this.call,
    @Deprecated('Use unmutedIconTheme instead.')
    this.enabledSpeakerphoneIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    @Deprecated('Use mutedIconTheme instead.')
    this.disabledSpeakerphoneIconTheme = const IconThemeData(
      color: Colors.white,
    ),
    this.type = StreamButtonType.ghost,
    this.size = StreamButtonSize.large,
  });

  /// Represents a call.
  final Call call;

  /// The theme that is applied while the stream's audio is playing.
  @Deprecated('Use unmutedIconTheme instead.')
  final IconThemeData enabledSpeakerphoneIconTheme;

  /// The theme that is applied while the stream's audio is muted.
  @Deprecated('Use mutedIconTheme instead.')
  final IconThemeData disabledSpeakerphoneIconTheme;

  /// The variant of the button.
  final StreamButtonType type;

  /// The size of the button.
  final StreamButtonSize size;

  @override
  Widget build(BuildContext context) {
    return StreamLivestreamMuteButton(
      call: call,
      unmutedIconTheme: enabledSpeakerphoneIconTheme,
      mutedIconTheme: disabledSpeakerphoneIconTheme,
      type: type,
      size: size,
    );
  }
}
