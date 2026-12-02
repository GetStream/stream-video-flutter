import 'dart:async';
import 'dart:ui' show FlutterView;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

import '../../../../../stream_video_flutter.dart';
import 'picture_in_picture_web_window.dart';
import 'video_window_placeholder.dart';
import 'web_picture_in_picture_browser.dart';

final _logger = taggedLogger(tag: 'SV:PictureInPictureWebView');

/// Picture-in-picture for a call on the web.
///
/// Registers the call with the browser's media session, so Chrome and Edge
/// open a picture-in-picture window when the user switches tabs (see
/// [WebPictureInPictureConfiguration] for when they do), and the window's own
/// microphone, camera and hang-up buttons act on [call]. The window closes
/// when the call ends.
///
/// When the app runs in multi-view mode, the window holds a Flutter view
/// showing the participants and the microphone and camera buttons, built
/// below this widget so it sees the same theme and localizations as [child].
/// Otherwise it shows one participant's video.
///
/// [StreamWebPictureInPictureController.maybeOf] gives the widgets below this
/// one a way to open and close the window themselves.
class StreamPictureInPictureWebView extends StatefulWidget {
  const StreamPictureInPictureWebView({
    super.key,
    required this.call,
    required this.configuration,
    required this.child,
  });

  final Call call;
  final PictureInPictureConfiguration configuration;

  /// What this widget shows in the page.
  final Widget child;

  /// Whether [view] is the view of a picture-in-picture window.
  ///
  /// An app in multi-view mode builds a [View] for each of its views; it has
  /// to leave these out, since this widget builds them.
  static bool isPictureInPictureView(FlutterView view) =>
      WebPictureInPictureBrowser.isPictureInPictureView(view.viewId);

  @override
  State<StreamPictureInPictureWebView> createState() =>
      _StreamPictureInPictureWebViewState();
}

/// Opens and closes the picture-in-picture window of the call above, and
/// tells whether it is open.
class StreamWebPictureInPictureController extends ChangeNotifier {
  StreamWebPictureInPictureController._(this._state);

  final _StreamPictureInPictureWebViewState _state;

  /// The controller of the closest [StreamPictureInPictureWebView], if any.
  ///
  /// Rebuilds the caller when the window opens or closes.
  static StreamWebPictureInPictureController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ControllerScope>()
        ?.notifier;
  }

  /// Whether this browser can open a picture-in-picture window.
  bool get isSupported =>
      _state._browser.isDocumentWindowSupported ||
      _state._browser.isVideoWindowSupported;

  /// Whether the window is open.
  bool get isOpen => _state._mode != _WindowMode.none;

  /// Opens the window. The browser only allows this from a user's tap or
  /// click, or when it asks for the window itself.
  Future<void> open() => _state._open();

  /// Opens a window showing only [participant]'s video, or their initials
  /// while their video is off, instead of following who is speaking.
  ///
  /// Replaces a window that is already open. Like [open], the browser only
  /// allows this from a user's tap or click.
  Future<void> openFor(CallParticipantState participant) =>
      _state._openFor(participant);

  /// Whether the window is open for [participant], through [openFor].
  bool isOpenFor(CallParticipantState participant) =>
      isOpen && _state._participantKey == participant.uniqueParticipantKey;

  /// Closes the window.
  void close() => _state._close();

  void _changed() => notifyListeners();
}

class _ControllerScope
    extends InheritedNotifier<StreamWebPictureInPictureController> {
  const _ControllerScope({required super.notifier, required super.child});
}

enum _WindowMode { none, document, video }

// The size the user left the last window at, which the next one opens at.
Size? _lastWindowSize;

class _StreamPictureInPictureWebViewState
    extends State<StreamPictureInPictureWebView> {
  late final _browser = WebPictureInPictureBrowser(
    flutterAppProperty: _webConfiguration.flutterAppProperty,
  )..onWindowClosed = _onWindowClosed;

  late final _controller = StreamWebPictureInPictureController._(this);

  StreamSubscription<CallState>? _callStateSubscription;

  _WindowMode _mode = _WindowMode.none;
  FlutterView? _windowView;
  bool _opening = false;
  bool _callEnded = false;
  bool _disposing = false;

  // The participant the window was opened for, or null when it follows who
  // is speaking.
  String? _participantKey;

  WebPictureInPictureConfiguration get _webConfiguration =>
      widget.configuration.webPiPConfiguration;

  @override
  void initState() {
    super.initState();
    _registerActionHandlers();
    _callStateSubscription = widget.call.state.listen(_onCallState);
    _onCallState(widget.call.state.value);
  }

  @override
  void didUpdateWidget(covariant StreamPictureInPictureWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.call != oldWidget.call) {
      _browser.dispose();
      unawaited(_callStateSubscription?.cancel());
      _callEnded = false;
      _callStateSubscription = widget.call.state.listen(_onCallState);
      _registerActionHandlers();
    }
  }

  @override
  void dispose() {
    _disposing = true;
    unawaited(_callStateSubscription?.cancel());
    _clearActionHandlers();
    _browser.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _registerActionHandlers() {
    if (_webConfiguration.enableAutomaticPictureInPicture) {
      _browser.setActionHandler('enterpictureinpicture', () {
        _logger.d(() => '[enterpictureinpicture] requested by the browser');
        unawaited(_open());
      });
    }
    _browser
      ..setActionHandler('togglemicrophone', _toggleMicrophone)
      ..setActionHandler('togglecamera', _toggleCamera)
      ..setActionHandler('hangup', _hangUp);
  }

  void _clearActionHandlers() {
    for (final action in const [
      'enterpictureinpicture',
      'togglemicrophone',
      'togglecamera',
      'hangup',
    ]) {
      _browser.setActionHandler(action, null);
    }
  }

  void _toggleMicrophone() {
    final enabled = widget.call.state.value.localParticipant?.isAudioEnabled;
    unawaited(widget.call.setMicrophoneEnabled(enabled: !(enabled ?? false)));
  }

  void _toggleCamera() {
    final enabled = widget.call.state.value.localParticipant?.isVideoEnabled;
    unawaited(widget.call.setCameraEnabled(enabled: !(enabled ?? false)));
  }

  void _hangUp() => unawaited(widget.call.leave());

  // Follows the call rather than this widget: with the tab hidden Flutter
  // draws no frames, so a screen left from the window is not taken down until
  // the tab is shown again.
  void _onCallState(CallState state) {
    if (state.status.isDisconnected) {
      if (_callEnded) return;
      _callEnded = true;
      _clearActionHandlers();
      _browser.dispose();
      return;
    }

    final local = state.localParticipant;
    if (local != null) {
      _browser.setCallState(
        microphoneOn: local.isAudioEnabled,
        cameraOn: local.isVideoEnabled,
      );
    }
    if (_participantKey case final key?
        when !state.callParticipants.any(
          (p) => p.uniqueParticipantKey == key,
        )) {
      _close();
      return;
    }

    if (_mode == _WindowMode.video || _browser.preparesVideoWindow) {
      final source = _videoWindowSource();
      _browser.prepareVideoWindow(source.track, source.placeholder);
    }
  }

  Future<void> _open() async {
    if (_opening || _mode != _WindowMode.none || _callEnded) return;
    final sharing =
        widget.call.state.value.localParticipant?.isScreenShareEnabled ?? false;
    if (sharing &&
        widget.configuration.disablePictureInPictureWhenScreenSharing) {
      return;
    }
    _opening = true;
    try {
      if (_browser.isDocumentWindowSupported) {
        await _openDocumentWindow();
      } else if (_browser.isVideoWindowSupported) {
        await _openVideoWindow();
      }
    } catch (e) {
      _logger.w(() => '[open] failed: $e');
    } finally {
      _opening = false;
    }
  }

  Future<void> _openFor(CallParticipantState participant) async {
    if (_opening || _callEnded || !_browser.isVideoWindowSupported) return;
    final previous = _participantKey;
    _participantKey = participant.uniqueParticipantKey;

    // A video window already open only changes what it shows.
    if (_mode == _WindowMode.video) {
      final source = _videoWindowSource();
      _browser.prepareVideoWindow(source.track, source.placeholder);
      _controller._changed();
      return;
    }

    // One window at a time: a Document Picture-in-Picture window gives way.
    if (_mode == _WindowMode.document) _close();

    _opening = true;
    try {
      await _openVideoWindow();
    } catch (e) {
      _logger.w(() => '[openFor] failed: $e');
    } finally {
      _opening = false;
    }
    if (_mode != _WindowMode.video) _participantKey = previous;
  }

  Future<void> _openDocumentWindow() async {
    final background =
        StreamVideoTheme.of(
          context,
        ).callContentTheme.callContentBackgroundColor ??
        context.streamColorScheme.backgroundApp;
    final viewId = await _browser.openDocumentWindow(
      size: _lastWindowSize ?? _webConfiguration.windowSize,
      background: background,
    );
    if (viewId == null) return;

    final view = WidgetsBinding.instance.platformDispatcher.view(id: viewId);
    if (view == null || !mounted) {
      _browser
        ..close()
        ..removeView(viewId);
      return;
    }
    setState(() {
      _mode = _WindowMode.document;
      _windowView = view;
    });
    _controller._changed();
  }

  Future<void> _openVideoWindow() async {
    final source = _videoWindowSource();
    final opened = await _browser.openVideoWindow(
      source.track,
      source.placeholder,
    );
    if (!opened || !mounted) return;
    setState(() => _mode = _WindowMode.video);
    _controller._changed();
  }

  // For a window opened for one participant, their video, or their
  // placeholder while it is off. Otherwise the track of the first participant
  // by the configured sort with video on, and with nobody's video on, a
  // placeholder for the first participant.
  ({rtc.MediaStreamTrack? track, VideoWindowPlaceholder? placeholder})
  _videoWindowSource() {
    final participants = [...widget.call.state.value.callParticipants];

    if (_participantKey case final key?) {
      final participant = participants.firstWhereOrNull(
        (p) => p.uniqueParticipantKey == key,
      );
      if (participant == null) return (track: null, placeholder: null);
      return (
        track: _videoTrackOf(participant),
        placeholder: _placeholderFor(participant),
      );
    }

    if (participants.isEmpty) return (track: null, placeholder: null);
    mergeSort(
      participants,
      compare:
          (widget.configuration.sort ?? CallParticipantSorts.pictureInPicture)
              .compare,
    );

    for (final participant in participants) {
      if (_videoTrackOf(participant) case final track?) {
        return (track: track, placeholder: null);
      }
    }
    return (track: null, placeholder: _placeholderFor(participants.first));
  }

  // [participant]'s screen share or camera, by
  // [PictureInPictureConfiguration.pipTrackPriority], when it is on.
  rtc.MediaStreamTrack? _videoTrackOf(CallParticipantState participant) {
    final hasScreenShare =
        participant.isScreenShareEnabled &&
        participant.screenShareTrack != null;
    final showScreenShare =
        hasScreenShare &&
        (widget.configuration.pipTrackPriority != PipTrackPriority.camera ||
            !participant.isVideoEnabled);
    // A camera that is off has a track that never draws a frame.
    if (!showScreenShare && !participant.isVideoEnabled) return null;
    return widget.call
        .getTrack(
          participant.trackIdPrefix,
          showScreenShare ? SfuTrackType.screenShare : SfuTrackType.video,
        )
        ?.mediaTrack;
  }

  VideoWindowPlaceholder _placeholderFor(CallParticipantState participant) {
    final colors = context.streamColorScheme;
    return VideoWindowPlaceholder(
      name: participant.name.isNotEmpty ? participant.name : participant.userId,
      background: colors.backgroundElevation1,
      avatarBackground: colors.accentPrimarySubtle,
      avatarForeground: colors.accentPrimary,
      textColor: colors.textPrimary,
    );
  }

  void _close() => _browser.close();

  void _onWindowClosed() {
    final view = _windowView;
    if (_browser.lastWindowSize case final size?) _lastWindowSize = size;
    _windowView = null;
    _mode = _WindowMode.none;
    _participantKey = null;

    if (view != null) {
      // The view is taken out of the app once the frame that stops drawing
      // it has run. The tab may be hidden, where no frame would come.
      SchedulerBinding.instance
        ..addPostFrameCallback((_) => _browser.removeView(view.viewId))
        ..scheduleForcedFrame();
    }
    if (_disposing) return;
    setState(() {});
    _controller._changed();
  }

  @override
  Widget build(BuildContext context) {
    final view = _windowView;

    return _ControllerScope(
      notifier: _controller,
      // Always an anchor, so opening the window does not rebuild the call
      // screen from scratch.
      child: ViewAnchor(
        view: view == null
            ? null
            : View(
                view: view,
                child: PictureInPictureWebWindow(
                  call: widget.call,
                  configuration: widget.configuration,
                ),
              ),
        child: widget.child,
      ),
    );
  }
}
