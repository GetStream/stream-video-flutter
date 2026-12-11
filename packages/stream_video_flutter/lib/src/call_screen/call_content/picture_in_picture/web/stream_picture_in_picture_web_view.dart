import 'dart:async';
import 'dart:ui' show FlutterView;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:meta/meta.dart' show sealed;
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
@sealed
class StreamPictureInPictureWebController extends ChangeNotifier {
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
  bool get isOpen => _state._window.isOpen;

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
  /// A participants window that is open closes once the video is ready to
  /// take its place; a video window that is open switches to [participant].
  /// Otherwise, like [open], the browser only allows this from a user's tap
  /// or click.
  ///
  /// Does not open while the local participant shares their screen and
  /// [PictureInPictureConfiguration.disablePictureInPictureWhenScreenSharing]
  /// is on.
  Future<bool> openFor(CallParticipantState participant) =>
      _state._openFor(participant);

  /// Whether the window is open for [participant], through [openFor].
  bool isOpenFor(CallParticipantState participant) {
    final window = _state._window;
    return window is _VideoWindow &&
        window.participantKey == participant.uniqueParticipantKey;
  }

  /// Closes the window.
  void close() => _state._close();

  void _changed() => notifyListeners();
}

class _ControllerScope
    extends InheritedNotifier<StreamPictureInPictureWebController> {
  const _ControllerScope({required super.notifier, required super.child});
}

// The window, and what exists only while it is in that state.
sealed class _WindowState {
  const _WindowState();

  bool get isOpen => false;

  // The view of the participants window on screen, which is drawn.
  FlutterView? get view => null;
}

final class _NoWindow extends _WindowState {
  const _NoWindow();
}

// A window the browser was asked for and has not answered yet. With [view],
// a video window that takes the place of the participants window, which
// stays until the video has loaded.
final class _OpeningWindow extends _WindowState {
  const _OpeningWindow({this.view});

  @override
  final FlutterView? view;

  @override
  bool get isOpen => view != null;
}

final class _DocumentWindow extends _WindowState {
  const _DocumentWindow(this.view);

  @override
  final FlutterView view;

  @override
  bool get isOpen => true;
}

final class _VideoWindow extends _WindowState {
  const _VideoWindow({this.participantKey});

  // The participant the window was opened for, or null when it shows the
  // first participant by the configured sort.
  final String? participantKey;

  @override
  bool get isOpen => true;
}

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

// What of the call the media session and the window follow, apart from its
// participants.
typedef _CallSelection = ({bool ended, bool? microphoneOn, bool? cameraOn});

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

  // One for each call, so a window of the call before cannot report to this
  // one.
  late PictureInPictureBrowser _browser = _createBrowser();

  late final _controller = StreamPictureInPictureWebController._(this);

  StreamSubscription<_CallSelection>? _callSubscription;
  StreamSubscription<List<CallParticipantState>>? _participantsSubscription;

  // Keeps the participant the video window shows subscribed, whether or not
  // their tile is on the page.
  late ViewportHandle _viewport = widget.call.viewportVisibility.attach();

  _WindowState _window = const _NoWindow();
  bool _callEnded = false;
  bool _disposing = false;

  WebPictureInPictureConfiguration get _webConfiguration =>
      widget.configuration.webPiPConfiguration;

  // Whether the video window's source stays loaded while no window is open:
  // where the browser needs that for a tap, and for the window Chromium asks
  // for itself, which it only allows while its request is being handled.
  bool get _keepsVideoWindowLoaded =>
      _browser.preparesVideoWindow ||
      (_webConfiguration.enableAutomaticPictureInPicture &&
          _browser.isVideoWindowSupported &&
          !_browser.isDocumentWindowSupported);

  static _CallSelection _selectCall(CallState state) => (
    ended: state.status.isDisconnected,
    microphoneOn: state.localParticipant?.isAudioEnabled,
    cameraOn: state.localParticipant?.isVideoEnabled,
  );

  PictureInPictureBrowser _createBrowser() {
    final browser = createPictureInPictureBrowser(
      flutterAppProperty: _webConfiguration.flutterAppProperty,
    );
    return browser..onWindowClosed = () => _onWindowClosed(browser);
  }

  @override
  void initState() {
    super.initState();
    _registerActionHandlers();
    _followCall();
  }

  // Follows the call rather than this widget: with the tab hidden Flutter
  // draws no frames, so a screen left from the window is not taken down until
  // the tab is shown again.
  void _followCall() {
    _callSubscription = widget.call
        .partialState(_selectCall)
        .listen(_onCallChanged);
    _participantsSubscription = widget.call.participantsStream.listen(
      _onParticipants,
    );
  }

  void _unfollowCall() {
    unawaited(_callSubscription?.cancel());
    unawaited(_participantsSubscription?.cancel());
  }

  // The placeholder is drawn in the theme, which may have changed.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateVideoWindow();
  }

  @override
  void didUpdateWidget(covariant StreamPictureInPictureWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldConfiguration = oldWidget.configuration.webPiPConfiguration;
    _browser.flutterAppProperty = _webConfiguration.flutterAppProperty;

    if (widget.call != oldWidget.call) {
      _unfollowCall();
      // A participants window closes at once. A video window closes later,
      // which its browser no longer reports.
      final previous = _browser;
      _browser = _createBrowser();
      previous.dispose();
      previous.onWindowClosed = null;
      _window = const _NoWindow();
      _viewport.dispose();
      _viewport = widget.call.viewportVisibility.attach();
      _callEnded = false;
      _registerActionHandlers();
      _followCall();
    } else if (!_callEnded &&
        oldConfiguration.enableAutomaticPictureInPicture !=
            _webConfiguration.enableAutomaticPictureInPicture) {
      _registerActionHandlers();
      _updateVideoWindow();
    }
  }

  @override
  void dispose() {
    _disposing = true;
    _unfollowCall();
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

  void _onCallChanged(_CallSelection call) {
    if (_callEnded) return;
    if (call.ended) {
      _callEnded = true;
      _clearActionHandlers();
      _browser.dispose();
      return;
    }
    final (microphoneOn, cameraOn) = (call.microphoneOn, call.cameraOn);
    if (microphoneOn != null && cameraOn != null) {
      _browser.setCallState(microphoneOn: microphoneOn, cameraOn: cameraOn);
    }
  }

  void _onParticipants(List<CallParticipantState> participants) {
    if (_callEnded) return;
    if (_window case _VideoWindow(
      participantKey: final key?,
    ) when !participants.any((p) => p.uniqueParticipantKey == key)) {
      _close();
      return;
    }
    _updateVideoWindow();
  }

  // Loads what the video window shows, or would show, into it.
  void _updateVideoWindow() {
    if (_callEnded) return;
    final window = _window;
    if (window is _VideoWindow) {
      _showInVideoWindow(_videoWindowSource(window.participantKey));
    } else if (window is _NoWindow && _keepsVideoWindowLoaded) {
      final source = _videoWindowSource(null);
      _browser.prepareVideoWindow(source.video?.track, source.placeholder);
    }
  }

  bool get _sharingKeepsWindowClosed {
    final sharing =
        widget.call.state.value.localParticipant?.isScreenShareEnabled ?? false;
    return sharing &&
        widget.configuration.disablePictureInPictureWhenScreenSharing;
  }

  // Whether the window [browser] was asked for is still wanted once the
  // browser has answered.
  bool _isStillOpening(PictureInPictureBrowser browser) =>
      mounted &&
      !_callEnded &&
      identical(browser, _browser) &&
      _window is _OpeningWindow;

  // Goes back to the participants window the video window was to replace,
  // when it is still open.
  void _openingFailed(PictureInPictureBrowser browser) {
    if (!identical(browser, _browser)) return;
    if (_window case _OpeningWindow(:final view)) {
      _window = view == null ? const _NoWindow() : _DocumentWindow(view);
    }
  }

  Future<bool> _open() async {
    if (!mounted || _window is! _NoWindow || _callEnded) return false;
    if (_sharingKeepsWindowClosed) {
      _logger.d(() => '[open] not while sharing the screen');
      return false;
    }
    final browser = _browser;
    _window = const _OpeningWindow();
    try {
      if (browser.isDocumentWindowSupported) {
        if (await _openDocumentWindow(browser)) return true;
      } else if (browser.isVideoWindowSupported) {
        if (await _openVideoWindow(browser, null)) return true;
      }
    } catch (e, stackTrace) {
      _logger.e(() => '[open] failed: $e\n$stackTrace');
    }
    _openingFailed(browser);
    return false;
  }

  Future<bool> _openFor(CallParticipantState participant) async {
    final window = _window;
    if (!mounted ||
        window is _OpeningWindow ||
        _callEnded ||
        !_browser.isVideoWindowSupported) {
      return false;
    }
    if (_sharingKeepsWindowClosed) {
      _logger.d(() => '[openFor] not while sharing the screen');
      return false;
    }
    final key = participant.uniqueParticipantKey;

    // A video window already open only changes what it shows.
    if (window is _VideoWindow) {
      _window = _VideoWindow(participantKey: key);
      _showInVideoWindow(_videoWindowSource(key));
      _controller._changed();
      return true;
    }

    final browser = _browser;
    _window = _OpeningWindow(view: window.view);
    try {
      // Nothing is waited for without a participants window, so the video
      // window is asked for while the tap is still being handled.
      final replaced =
          window.view == null || await _replaceDocumentWindow(browser, key);
      if (replaced && await _openVideoWindow(browser, key)) return true;
    } catch (e, stackTrace) {
      _logger.e(() => '[openFor] failed: $e\n$stackTrace');
    }
    _openingFailed(browser);
    return false;
  }

  // One window at a time: the participants window gives way to the video
  // window, once the video has loaded, so a video that does not load leaves
  // the participants window open. Returns whether the video window can open.
  Future<bool> _replaceDocumentWindow(
    PictureInPictureBrowser browser,
    String participantKey,
  ) async {
    final source = _videoWindowSource(participantKey);
    _reportViewport(source);
    final loaded = await browser.loadVideoWindow(
      source.video?.track,
      source.placeholder,
    );
    if (!loaded || !_isStillOpening(browser)) {
      if (!_disposing) _viewport.release();
      return false;
    }
    browser.close();
    return true;
  }

  Future<bool> _openDocumentWindow(PictureInPictureBrowser browser) async {
    final background =
        StreamVideoTheme.of(
          context,
        ).callContentTheme.callContentBackgroundColor ??
        context.streamColorScheme.backgroundApp;
    final viewId = await browser.openDocumentWindow(
      size: _lastWindowSize ?? _webConfiguration.windowSize,
      background: background,
    );
    if (viewId == null) return false;

    final view = WidgetsBinding.instance.platformDispatcher.view(id: viewId);
    if (view == null) {
      _logger.w(() => '[openDocumentWindow] the engine has no view $viewId');
    }
    // Nothing to show it for any more.
    if (view == null || !_isStillOpening(browser)) {
      browser
        ..close()
        ..removeView(viewId);
      return false;
    }
    setState(() => _window = _DocumentWindow(view));
    _controller._changed();
    return true;
  }

  Future<bool> _openVideoWindow(
    PictureInPictureBrowser browser,
    String? participantKey,
  ) async {
    final source = _videoWindowSource(participantKey);
    _reportViewport(source);
    final opened = await browser.openVideoWindow(
      source.video?.track,
      source.placeholder,
    );
    if (!opened) {
      if (!_disposing) _viewport.release();
      return false;
    }
    // Nothing to show it for any more.
    if (!_isStillOpening(browser)) {
      browser.close();
      return false;
    }
    setState(() => _window = _VideoWindow(participantKey: participantKey));
    _controller._changed();
    return true;
  }

  // For a window opened for one participant, their video, or their
  // placeholder while it is off. Otherwise the track of the first participant
  // by the configured sort with video on, and with nobody's video on, a
  // placeholder for the first participant.
  _VideoWindowSource _videoWindowSource(String? participantKey) {
    final participants = widget.call.state.value.callParticipants;

    if (participantKey != null) {
      final participant = participants.firstWhereOrNull(
        (p) => p.uniqueParticipantKey == participantKey,
      );
      if (participant == null) return _noVideoWindowSource;
      return (
        participant: participant,
        video: _videoTrackOf(participant),
        placeholder: _placeholderFor(participant),
      );
    }

    if (participants.isEmpty) return _noVideoWindowSource;
    final sorted = [...participants];
    mergeSort(
      sorted,
      compare:
          (widget.configuration.sort ?? CallParticipantSorts.pictureInPicture)
              .compare,
    );

    for (final participant in sorted) {
      if (_videoTrackOf(participant) case final video?) {
        return (participant: participant, video: video, placeholder: null);
      }
    }
    return (
      participant: sorted.first,
      video: null,
      placeholder: _placeholderFor(sorted.first),
    );
  }

  // Shows [source] in the open video window, keeping its track subscribed.
  void _showInVideoWindow(_VideoWindowSource source) {
    _reportViewport(source);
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

  void _onWindowClosed(PictureInPictureBrowser browser) {
    if (browser.lastWindowSize case final size?) _lastWindowSize = size;
    final window = _window;
    final view = window.view;
    // A participants window closed while a video loads to replace it: the
    // video window still opens.
    _window = window is _OpeningWindow
        ? const _OpeningWindow()
        : const _NoWindow();
    if (!_disposing && window is _VideoWindow) _viewport.release();

    if (view != null) {
      // The view is taken out of the app once the frame that stops drawing
      // it has run. The tab may be hidden, where no frame would come.
      SchedulerBinding.instance
        ..addPostFrameCallback((_) => browser.removeView(view.viewId))
        ..scheduleForcedFrame();
    }
    if (_disposing) return;
    _updateVideoWindow();
    setState(() {});
    _controller._changed();
  }

  @override
  Widget build(BuildContext context) {
    final view = _window.view;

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
