import 'package:flutter/material.dart';

import '../../../../stream_video_flutter.dart';

typedef CallPictureInPictureBuilder =
    Widget Function(
      BuildContext context,
      Call call,
      CallState callState,
    );

enum PipTrackPriority { screenShare, camera }

/// Configuration for picture-in-picture mode.
class PictureInPictureConfiguration {
  const PictureInPictureConfiguration({
    this.enablePictureInPicture = false,
    this.disablePictureInPictureWhenScreenSharing = true,
    this.pipTrackPriority = PipTrackPriority.screenShare,
    this.sort,
    this.androidPiPConfiguration = const AndroidPictureInPictureConfiguration(),
    this.iOSPiPConfiguration = const IOSPictureInPictureConfiguration(),
    this.webPiPConfiguration = const WebPictureInPictureConfiguration(),
  });

  /// Whether to enable picture-in-picture mode.
  final bool enablePictureInPicture;

  /// Whether to disable picture-in-picture mode during screen sharing on the device.
  final bool disablePictureInPictureWhenScreenSharing;

  /// Determines which video track to prioritise in the PiP view.
  ///
  /// If [PipTrackPriority.screenShare], the screen sharing track will be
  /// displayed in the PiP view if available for the first participant
  /// determined by the sorting function.
  ///
  /// If [PipTrackPriority.camera], the camera track will be preferred.
  /// However, if the camera track is disabled and screen sharing is available,
  /// the screen share will be shown as a fallback.
  final PipTrackPriority pipTrackPriority;

  /// Sorting function for participants in picture-in-picture mode.
  /// The first participant will be displayed in the PiP view.
  /// If not provided, [CallParticipantSorts.pictureInPicture] is used, except
  /// by the web window's participants grid.
  ///
  /// The web window's participants grid defaults to
  /// [CallParticipantSorts.regular]. Its tiles keep their places only while
  /// the sort's criteria other than pinned and screen sharing use
  /// `ifInvisibleBy`, as regular's do.
  final CallParticipantSort<CallParticipantState>? sort;

  /// Configuration for picture-in-picture mode on Android.
  final AndroidPictureInPictureConfiguration androidPiPConfiguration;

  /// Configuration for picture-in-picture mode on iOS.
  final IOSPictureInPictureConfiguration iOSPiPConfiguration;

  /// Configuration for picture-in-picture mode on the web.
  final WebPictureInPictureConfiguration webPiPConfiguration;

  /// A copy with the given fields replaced.
  PictureInPictureConfiguration copyWith({
    bool? enablePictureInPicture,
    bool? disablePictureInPictureWhenScreenSharing,
    PipTrackPriority? pipTrackPriority,
    CallParticipantSort<CallParticipantState>? sort,
    AndroidPictureInPictureConfiguration? androidPiPConfiguration,
    IOSPictureInPictureConfiguration? iOSPiPConfiguration,
    WebPictureInPictureConfiguration? webPiPConfiguration,
  }) => PictureInPictureConfiguration(
    enablePictureInPicture:
        enablePictureInPicture ?? this.enablePictureInPicture,
    disablePictureInPictureWhenScreenSharing:
        disablePictureInPictureWhenScreenSharing ??
        this.disablePictureInPictureWhenScreenSharing,
    pipTrackPriority: pipTrackPriority ?? this.pipTrackPriority,
    sort: sort ?? this.sort,
    androidPiPConfiguration:
        androidPiPConfiguration ?? this.androidPiPConfiguration,
    iOSPiPConfiguration: iOSPiPConfiguration ?? this.iOSPiPConfiguration,
    webPiPConfiguration: webPiPConfiguration ?? this.webPiPConfiguration,
  );
}

/// Configuration for picture-in-picture mode on the web.
///
/// Chrome and Edge open the window by themselves when the user switches to
/// another tab while the call uses the camera or the microphone. They do so
/// only for pages served over `https://` (or opened as `file://`); a page on
/// `http://localhost` never qualifies. The first time, the browser asks the
/// user whether to allow it.
///
/// The window shows the call's participants and the microphone and camera
/// buttons when the app runs Flutter in multi-view mode and keeps its
/// `FlutterApp` in the global named by [flutterAppProperty]. This needs
/// Flutter 3.50 or later, and the app has to leave the picture-in-picture
/// view out of its own views (see
/// [StreamPictureInPictureWebView.isPictureInPictureView]).
///
/// Otherwise, and in browsers without Document Picture-in-Picture such as
/// Safari, the window shows the video of the first participant by
/// [PictureInPictureConfiguration.sort] whose camera or screen share is on,
/// or, while nobody's is, the initials and name of the first participant by
/// the sort. Chromium draws
/// its own microphone, camera and hang-up buttons on that window; Safari does
/// not, and opens it only from a tap.
///
/// While the participants window is open, the page's `visibilitychange`
/// events do not reach the document, or any listener added after the window
/// opened, so that Flutter keeps drawing. When the window closes with the
/// tab hidden, one `visibilitychange` event is sent to the document.
@immutable
class WebPictureInPictureConfiguration {
  const WebPictureInPictureConfiguration({
    this.enableAutomaticPictureInPicture = true,
    this.flutterAppProperty = 'flutterApp',
    this.windowSize = const Size(300, 520),
    this.windowBuilder,
  });

  /// Whether the browser may open the window when the user switches tabs.
  ///
  /// When false, the window only opens through
  /// [StreamPictureInPictureWebController.open] or
  /// [StreamPictureInPictureWebController.openFor].
  final bool enableAutomaticPictureInPicture;

  /// The global the app's `flutter_bootstrap.js` keeps the `FlutterApp` that
  /// `runApp` returns in, as in `window.flutterApp = await
  /// appRunner.runApp();`.
  ///
  /// Null shows the video window even when the app runs in multi-view mode.
  final String? flutterAppProperty;

  /// The size the participants window first opens at. Later ones open at the
  /// size the user left the last one at. The video window takes the video's
  /// shape instead.
  final Size windowSize;

  /// Builds what the participants window shows instead of the participants
  /// and the microphone and camera buttons. The video window is not built
  /// with Flutter, so this does not apply to it.
  final CallWidgetBuilder? windowBuilder;
}

class AndroidPictureInPictureConfiguration {
  const AndroidPictureInPictureConfiguration({
    this.callPictureInPictureWidgetBuilder,
  });

  /// Builder used to create a custom picture in picture mode. (available only on Android)
  final CallWidgetBuilder? callPictureInPictureWidgetBuilder;

  /// A copy with the given fields replaced.
  AndroidPictureInPictureConfiguration copyWith({
    CallWidgetBuilder? callPictureInPictureWidgetBuilder,
  }) => AndroidPictureInPictureConfiguration(
    callPictureInPictureWidgetBuilder:
        callPictureInPictureWidgetBuilder ??
        this.callPictureInPictureWidgetBuilder,
  );
}

/// Configuration options for enabling Picture-in-Picture (PiP) mode on iOS.
///
/// On iOS, **multitasking camera access** must be enabled to allow the user's
/// camera to remain active while the app is in the background.
///
/// If multitasking camera access is enabled, setting `includeLocalParticipantVideo`
/// to `true` allows the local camera feed to be used in PiP mode (`true` by default).
///
/// For more details, visit:
/// https://getstream.io/video/docs/flutter/advanced/picture_in_picture/
class IOSPictureInPictureConfiguration {
  const IOSPictureInPictureConfiguration({
    this.includeLocalParticipantVideo = true,
    this.showParticipantName = true,
    this.showMicrophoneIndicator = true,
    this.showConnectionQualityIndicator = true,
  });

  final bool includeLocalParticipantVideo;
  final bool showParticipantName;
  final bool showMicrophoneIndicator;
  final bool showConnectionQualityIndicator;
}
