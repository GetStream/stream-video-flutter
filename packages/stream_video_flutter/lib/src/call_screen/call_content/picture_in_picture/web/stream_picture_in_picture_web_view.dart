import 'dart:async';
import 'dart:ui' show FlutterView;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:stream_webrtc_flutter/stream_webrtc_flutter.dart' as rtc;

import '../../../../../stream_video_flutter.dart';
import 'picture_in_picture_browser.dart';
import 'picture_in_picture_web_window.dart';
import 'video_window_placeholder.dart';
import 'web_picture_in_picture_browser.dart';

final _logger = taggedLogger(tag: 'SV:PictureInPictureWebView');

/// Picture-in-picture for a call on the web.
///
/// Registers the call with the browser's media session, so Chrome and Edge
/// open a picture-in-picture window when the user switches tabs (see
/// [WebPictureInPictureConfiguration] for when they do), and Chromium's own
/// microphone, camera and hang-up buttons act on [call]. The window closes
/// when the call ends.
///
/// When the app runs in multi-view mode and the browser has Document
/// Picture-in-Picture, the window holds a Flutter view showing the
/// participants and the microphone and camera buttons, built below this
/// widget so it sees the same theme and localizations as [child]. Otherwise
/// it shows one participant's video, or their initials while it is off.
///
/// [StreamPictureInPictureWebController.maybeOf] gives the widgets below this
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
///
/// Owned by its [StreamPictureInPictureWebView], which disposes it; listen
/// to it, but do not dispose it.
final class StreamPictureInPictureWebController extends ChangeNotifier {
  StreamPictureInPictureWebController._(this._state);

  final _StreamPictureInPictureWebViewState _state;

  /// The controller of the closest [StreamPictureInPictureWebView], if any.
  ///
  /// Rebuilds the caller when the window opens or closes.
  static StreamPictureInPictureWebController? maybeOf(BuildContext context) {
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

  /// Opens the window, returning whether it opened. The browser only allows
  /// this from a user's tap or click, or when it asks for the window itself.
  ///
  /// Does not open while the local participant shares their screen and
  /// [PictureInPictureConfiguration.disablePictureInPictureWhenScreenSharing]
  /// is on.
  Future<bool> open() => _state._open();

  /// Opens a video window showing only [participant]'s video, or their
  /// initials while their video is off, instead of the first participant by
  /// [PictureInPictureConfiguration.sort]. Returns whether it opened, and
  /// false in browsers without `<video>` picture-in-picture.
  ///
  /// A participants window that is open closes first; a video window that is
  /// open switches to [participant]. Otherwise, like [open], the browser only
  /// allows this from a user's tap or click.
  Future<bool> openFor(CallParticipantState participant) =>
      _state._openFor(participant);

  /// Whether the window is open for [participant], through [openFor].
  bool isOpenFor(CallParticipantState participant) =>
      isOpen && _state._participantKey == participant.uniqueParticipantKey;

  /// Closes the window.
  void close() => _state._close();

  void _changed() => notifyListeners();
}

class _ControllerScope
    extends InheritedNotifier<StreamPictureInPictureWebController> {
  const _ControllerScope({required super.notifier, required super.child});
}

enum _WindowMode { none, document, video }

typedef _VideoWindowTrack = ({
  SfuTrackTypeVideo type,
  rtc.MediaStreamTrack track,
});

// What the video window shows: [participant]'s [video], or [placeholder]
// while it is off.
typedef _VideoWindowSource = ({
  CallParticipantState? participant,
  _VideoWindowTrack? video,
  VideoWindowPlaceholder? placeholder,
});

const _VideoWindowSource _noVideoWindowSource = (
  participant: null,
  video: null,
  placeholder: null,
);

// The size the user left the last window at, which the next one opens at.
Size? _lastWindowSize;

const _actions = [
  'enterpictureinpicture',
  'togglemicrophone',
  'togglecamera',
  'hangup',
];

class _StreamPictureInPictureWebViewState
    extends State<StreamPictureInPictureWebView> {
  // The media session's handlers belong to the page, not to a view, so only
  // the view that registered them last clears them: a call screen replacing
  // another registers before the old one is disposed.
  static _StreamPictureInPictureWebViewState? _handlersOwner;

  late final PictureInPictureBrowser _browser = createPictureInPictureBrowser(
    flutterAppProperty: _webConfiguration.flutterAppProperty,
  )..onWindowClosed = _onWindowClosed;

  late final _controller = StreamPictureInPictureWebController._(this);

  StreamSubscription<CallState>? _callStateSubscription;

  // Keeps the participant the video window shows subscribed, whether or not
  // their tile is on the page.
  late ViewportHandle _viewport = widget.call.viewportVisibility.attach();

  _WindowMode _mode = _WindowMode.none;
  FlutterView? _windowView;
  bool _opening = false;
  bool _callEnded = false;
  bool _disposing = false;

  // The participant the window was opened for, or null when it shows the
  // first participant by the configured sort.
  String? _participantKey;

  WebPictureInPictureConfiguration get _webConfiguration =>
      widget.configuration.webPiPConfiguration;

  @override
  void initState() {
    super.initState();
    _registerActionHandlers();
  }

  // Call state is followed from here rather than from initState: it reads
  // the theme, and the call's state is replayed to a new listener at once.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_callStateSubscription == null) {
      _callStateSubscription = widget.call.state.listen(_onCallState);
    } else {
      // The theme may have changed, which the placeholder is drawn in.
      _onCallState(widget.call.state.value);
    }
  }

  @override
  void didUpdateWidget(covariant StreamPictureInPictureWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldConfiguration = oldWidget.configuration.webPiPConfiguration;
    _browser.flutterAppProperty = _webConfiguration.flutterAppProperty;

    if (widget.call != oldWidget.call) {
      _browser.dispose();
      _viewport.dispose();
      _viewport = widget.call.viewportVisibility.attach();
      unawaited(_callStateSubscription?.cancel());
      _callEnded = false;
      _participantKey = null;
      _callStateSubscription = widget.call.state.listen(_onCallState);
      _registerActionHandlers();
    } else if (!_callEnded &&
        oldConfiguration.enableAutomaticPictureInPicture !=
            _webConfiguration.enableAutomaticPictureInPicture) {
      _registerActionHandlers();
    }
  }

  @override
  void dispose() {
    _disposing = true;
    unawaited(_callStateSubscription?.cancel());
    _clearActionHandlers();
    _browser.dispose();
    _viewport.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _registerActionHandlers() {
    _handlersOwner = this;
    _browser
      ..setActionHandler(
        'enterpictureinpicture',
        _webConfiguration.enableAutomaticPictureInPicture
            ? () {
                _logger.d(
                  () => '[enterpictureinpicture] requested by the browser',
                );
                unawaited(_open());
              }
            : null,
      )
      ..setActionHandler('togglemicrophone', _toggleMicrophone)
      ..setActionHandler('togglecamera', _toggleCamera)
      ..setActionHandler('hangup', _hangUp);
  }

  void _clearActionHandlers() {
    if (_handlersOwner != this) return;
    _handlersOwner = null;
    for (final action in _actions) {
      _browser.setActionHandler(action, null);
    }
  }

  void _toggleMicrophone() {
    final enabled = widget.call.state.value.localParticipant?.isAudioEnabled;
    _logFailure(
      'togglemicrophone',
      widget.call.setMicrophoneEnabled(enabled: !(enabled ?? false)),
    );
  }

  void _toggleCamera() {
    final enabled = widget.call.state.value.localParticipant?.isVideoEnabled;
    _logFailure(
      'togglecamera',
      widget.call.setCameraEnabled(enabled: !(enabled ?? false)),
    );
  }

  void _hangUp() => _logFailure('hangup', widget.call.leave());

  void _logFailure(String action, Future<Result<Object?>> result) {
    unawaited(
      result.then((result) {
        if (result is Failure) _logger.w(() => '[$action] failed: $result');
      }),
    );
  }

  // Follows the call rather than this widget: with the tab hidden Flutter
  // draws no frames, so a screen left from the window is not taken down until
  // the tab is shown again.
  void _onCallState(CallState state) {
    if (_callEnded) return;
    if (state.status.isDisconnected) {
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
      _showInVideoWindow(_videoWindowSource());
    }
  }

  Future<bool> _open() async {
    if (!mounted || _opening || _mode != _WindowMode.none || _callEnded) {
      return false;
    }
    final sharing =
        widget.call.state.value.localParticipant?.isScreenShareEnabled ?? false;
    if (sharing &&
        widget.configuration.disablePictureInPictureWhenScreenSharing) {
      _logger.d(() => '[open] not while sharing the screen');
      return false;
    }
    _opening = true;
    try {
      if (_browser.isDocumentWindowSupported) {
        return await _openDocumentWindow();
      }
      if (_browser.isVideoWindowSupported) return await _openVideoWindow();
      return false;
    } catch (e, stackTrace) {
      _logger.e(() => '[open] failed: $e\n$stackTrace');
      return false;
    } finally {
      _opening = false;
    }
  }

  Future<bool> _openFor(CallParticipantState participant) async {
    if (!mounted ||
        _opening ||
        _callEnded ||
        !_browser.isVideoWindowSupported) {
      return false;
    }

    // One window at a time: a Document Picture-in-Picture window gives way.
    // Closed before the participant is set, since closing clears it.
    if (_mode == _WindowMode.document) _close();

    final previous = _participantKey;
    _participantKey = participant.uniqueParticipantKey;

    // A video window already open only changes what it shows.
    if (_mode == _WindowMode.video) {
      _showInVideoWindow(_videoWindowSource());
      _controller._changed();
      return true;
    }

    _opening = true;
    try {
      if (await _openVideoWindow()) return true;
    } catch (e, stackTrace) {
      _logger.e(() => '[openFor] failed: $e\n$stackTrace');
    } finally {
      _opening = false;
    }
    _participantKey = previous;
    return false;
  }

  Future<bool> _openDocumentWindow() async {
    final background =
        StreamVideoTheme.of(
          context,
        ).callContentTheme.callContentBackgroundColor ??
        context.streamColorScheme.backgroundApp;
    final viewId = await _browser.openDocumentWindow(
      size: _lastWindowSize ?? _webConfiguration.windowSize,
      background: background,
    );
    if (viewId == null) return false;

    final view = WidgetsBinding.instance.platformDispatcher.view(id: viewId);
    if (view == null) {
      _logger.w(() => '[openDocumentWindow] the engine has no view $viewId');
    }
    // Nothing to show it for any more.
    if (view == null || !mounted || _callEnded) {
      _browser
        ..close()
        ..removeView(viewId);
      return false;
    }
    setState(() {
      _mode = _WindowMode.document;
      _windowView = view;
    });
    _controller._changed();
    return true;
  }

  Future<bool> _openVideoWindow() async {
    final source = _videoWindowSource();
    _reportViewport(source);
    final opened = await _browser.openVideoWindow(
      source.video?.track,
      source.placeholder,
    );
    if (!opened) {
      if (!_disposing) _viewport.release();
      return false;
    }
    // Nothing to show it for any more.
    if (!mounted || _callEnded) {
      _browser.close();
      return false;
    }
    setState(() => _mode = _WindowMode.video);
    _controller._changed();
    return true;
  }

  // For a window opened for one participant, their video, or their
  // placeholder while it is off. Otherwise the track of the first participant
  // by the configured sort with video on, and with nobody's video on, a
  // placeholder for the first participant.
  _VideoWindowSource _videoWindowSource() {
    final participants = [...widget.call.state.value.callParticipants];

    if (_participantKey case final key?) {
      final participant = participants.firstWhereOrNull(
        (p) => p.uniqueParticipantKey == key,
      );
      if (participant == null) return _noVideoWindowSource;
      return (
        participant: participant,
        video: _videoTrackOf(participant),
        placeholder: _placeholderFor(participant),
      );
    }

    if (participants.isEmpty) return _noVideoWindowSource;
    mergeSort(
      participants,
      compare:
          (widget.configuration.sort ?? CallParticipantSorts.pictureInPicture)
              .compare,
    );

    for (final participant in participants) {
      if (_videoTrackOf(participant) case final video?) {
        return (participant: participant, video: video, placeholder: null);
      }
    }
    return (
      participant: participants.first,
      video: null,
      placeholder: _placeholderFor(participants.first),
    );
  }

  // Shows [source] in the video window, keeping its track subscribed while
  // the window is open.
  void _showInVideoWindow(_VideoWindowSource source) {
    if (_mode == _WindowMode.video) _reportViewport(source);
    _browser.prepareVideoWindow(source.video?.track, source.placeholder);
  }

  void _reportViewport(_VideoWindowSource source) {
    final participant = source.participant;
    final video = source.video;
    if (participant == null || video == null) {
      _viewport.release();
      return;
    }
    _viewport.report(
      ViewportTrack(
        userId: participant.userId,
        sessionId: participant.sessionId,
        trackIdPrefix: participant.trackIdPrefix,
        trackType: video.type,
      ),
      const ViewportMeasurement(
        visibility: ViewportVisibility.visible,
        dimension: RtcVideoDimensionPresets.h360_169,
        persistWhenHidden: true,
      ),
    );
  }

  // [participant]'s screen share or camera, by
  // [PictureInPictureConfiguration.pipTrackPriority], when it is on.
  _VideoWindowTrack? _videoTrackOf(CallParticipantState participant) {
    final hasScreenShare =
        participant.isScreenShareEnabled &&
        participant.screenShareTrack != null;
    final showScreenShare =
        hasScreenShare &&
        (widget.configuration.pipTrackPriority != PipTrackPriority.camera ||
            !participant.isVideoEnabled);
    // A camera that is off has a track that never draws a frame.
    if (!showScreenShare && !participant.isVideoEnabled) return null;
    final type = showScreenShare
        ? SfuTrackType.screenShare
        : SfuTrackType.video;
    final track = widget.call
        .getTrack(participant.trackIdPrefix, type)
        ?.mediaTrack;
    if (track == null) return null;
    return (type: type, track: track);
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
    if (!_disposing) _viewport.release();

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
