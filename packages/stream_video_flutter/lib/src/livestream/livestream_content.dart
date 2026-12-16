import 'package:material_ui/material_ui.dart';

import '../../stream_video_flutter.dart';
import '../call_participants/screen_share_call_participants_content.dart';
import '../call_screen/call_diagnostics_content/call_diagnostics_content.dart';
import '../l10n/localization_extension.dart';
import 'livestream_status_card.dart';

typedef LivestreamHostsUnavailableBuilder =
    Widget Function(
      BuildContext context,
      LivestreamHostsUnavailableProperties properties,
    );

class LivestreamHostsUnavailableProperties {
  LivestreamHostsUnavailableProperties(this.call);

  final Call call;
}

class LivestreamFastReconnectingProperties {
  LivestreamFastReconnectingProperties(this.call);

  final Call call;
}

class LivestreamHostsParticipantProperties {
  LivestreamHostsParticipantProperties({
    required this.call,
    required this.hosts,
  });

  final Call call;
  final List<CallParticipantState> hosts;
}

typedef LivestreamNotConnectedBuilder =
    Widget Function(
      BuildContext context,
      LivestreamNotConnectedProperties properties,
    );

typedef LivestreamFastReconnectingOverlayBuilder =
    Widget Function(
      BuildContext context,
      LivestreamFastReconnectingProperties properties,
    );

typedef LivestreamHostsParticipantBuilder =
    Widget Function(
      BuildContext context,
      LivestreamHostsParticipantProperties properties,
    );

typedef LivestreamHostsParticipantsFilter =
    List<CallParticipantState> Function(
      List<CallParticipantState> allCallParticipants,
    );

class LivestreamNotConnectedProperties {
  LivestreamNotConnectedProperties(
    this.call, {
    required this.isMigrating,
    required this.isReconnecting,
  });

  final Call call;
  final bool isMigrating;
  final bool isReconnecting;
}

/// The video renderer widget associated with [LivestreamPlayer].
///
/// It shows call diagnostics over the video while [displayDiagnostics] is
/// true.
///
/// Additionally, there is an action button meant for a back/close action
/// implemented in this widget.
class LivestreamContent extends StatefulWidget {
  /// Creates a [LivestreamContent] widget.
  ///
  /// * [call] is the livestream call intended to be viewed.
  ///
  /// * [backButtonBuilder] allows you to build a back/close button for closing
  /// the livestream.
  ///
  /// * [videoPlaceholderBuilder] allows you to build a video placeholder for the
  /// video renderer. This is useful when the video is not available or
  /// disconnected. By default, it uses the [StreamUserAvatar] widget
  ///
  /// * [videoRendererBuilder] allows you to build a custom video renderer
  ///
  /// * [livestreamHostsUnavailableBuilder] allows you to build a custom widget when
  /// a livestream is connected but no host is in it.
  ///
  /// * [livestreamNotConnectedBuilder] allows you to build a custom widget when
  /// the livestream is not connected. Provides connection state information.
  ///
  /// * [displayDiagnostics] displays call diagnostics over the video.
  ///
  /// * [videoFit] is how the video is fitted, by orientation by default.
  const LivestreamContent({
    super.key,
    required this.call,
    this.backButtonBuilder,
    this.videoPlaceholderBuilder,
    this.videoRendererBuilder,
    this.livestreamHostsUnavailableBuilder,
    this.livestreamNotConnectedBuilder,
    this.livestreamFastReconnectingOverlayBuilder,
    this.livestreamHostsParticipantBuilder,
    this.livestreamHostsParticipantsFilter,
    this.displayDiagnostics = false,
    this.videoFit = VideoFit.adaptive,
    this.showMultipleHosts = false,
    this.layoutMode = ParticipantLayoutMode.grid,
    this.screenShareMode = LivestreamScreenShareMode.spotlight,
    this.pictureInPictureConfiguration = const PictureInPictureConfiguration(),
    this.hls,
  });

  /// Represents a call.
  final Call call;

  /// How the livestream is shown while the call plays it over HLS, when the
  /// call has no participants to show. A call on HLS without it shows that
  /// the livestream cannot be played, and reports the missing options.
  final LivestreamHlsOptions? hls;

  /// [WidgetBuilder] used to build an action button over the top start
  /// corner.
  final WidgetBuilder? backButtonBuilder;

  /// The builder used to create a custom widget for the video placeholder.
  final VideoPlaceholderBuilder? videoPlaceholderBuilder;

  /// Builder function used to build a video renderer.
  final VideoRendererBuilder? videoRendererBuilder;

  /// Builder function used to create a custom widget when a livestream is
  /// connected but no host is in it.
  final LivestreamHostsUnavailableBuilder? livestreamHostsUnavailableBuilder;

  /// Builder function used to create a custom widget when the livestream is not connected.
  /// Provides connection state information (isMigrating, isReconnecting) that can be
  /// used to show appropriate status messages.
  final LivestreamNotConnectedBuilder? livestreamNotConnectedBuilder;

  /// Builder function used to create a custom widget when the livestream is fast reconnecting.
  final LivestreamFastReconnectingOverlayBuilder?
  livestreamFastReconnectingOverlayBuilder;

  /// Builder function used to create a custom widget displaying the hosts video.
  final LivestreamHostsParticipantBuilder? livestreamHostsParticipantBuilder;

  /// Function used to select the hosts from all the call participants.
  ///
  /// If null, the participants with video enabled are the hosts. While none
  /// has video, the participants with the `host` role and the call's creator
  /// are, and their tiles show their avatar.
  /// If [showMultipleHosts] is false, only the first host is shown.
  final LivestreamHostsParticipantsFilter? livestreamHostsParticipantsFilter;

  /// Whether call diagnostics are shown over the video.
  ///
  /// Defaults to false.
  final bool displayDiagnostics;

  /// How the video is fitted.
  ///
  /// Defaults to [VideoFit.adaptive]: the video fills the widget when it
  /// shares the widget's orientation, and is letterboxed when it does not.
  final VideoFit videoFit;

  /// Configuration for picture-in-picture mode.
  final PictureInPictureConfiguration pictureInPictureConfiguration;

  /// Denotes if multiple hosts are allowed to be displayed.
  /// Used with default [livestreamHostsParticipantBuilder] to display the hosts video.
  ///
  /// If yes, use [layoutMode] to set the participants layout.
  /// If no, only the first streaming participant will be shown.
  ///
  /// Defaults to false.
  final bool showMultipleHosts;

  /// The layout mode used to display the hosts when [showMultipleHosts] is true.
  final ParticipantLayoutMode layoutMode;

  /// The screen share mode used to display the screen share host.
  final LivestreamScreenShareMode screenShareMode;

  @override
  State<LivestreamContent> createState() => _LivestreamContentState();
}

class _LivestreamContentState extends State<LivestreamContent> {
  /// Represents a call.
  Call get call => widget.call;

  /// How the video is fitted.
  VideoFit get videoFit => widget.videoFit;

  /// The participants sharing video, or, while none is, the hosts: their
  /// tile then shows their avatar.
  LivestreamHostsParticipantsFilter get _defaultStreamingParticipantsFilter =>
      (allCallParticipants) {
        final streaming = allCallParticipants
            .where((it) => it.isVideoEnabled)
            .toList();
        if (streaming.isNotEmpty) return streaming;

        final createdBy = call.state.value.createdByUserId;
        return allCallParticipants
            .where(
              (it) => it.roles.contains('host') || it.userId == createdBy,
            )
            .toList();
      };

  CallParticipantBuilder get _defaultParticipantBuilder =>
      (context, call, participant) => StreamParticipantTile(
        key: ValueKey(
          '${participant.uniqueParticipantKey}-livecontent-video',
        ),
        rendererScopePrefix: 'livecontent',
        call: call,
        participant: participant,
        // The livestream tile's toolbar is the only chrome over the video.
        style: const StreamParticipantTileStyle(showMoreButton: false),
        showConnectionQualityIndicator: false,
        showParticipantLabel: false,
        showSpeakerBorder: false,
        videoFit: videoFit,
        videoRendererBuilder: widget.videoRendererBuilder,
        videoPlaceholderBuilder: widget.videoPlaceholderBuilder,
      );

  LivestreamHostsParticipantBuilder get _defaultHostsParticipantBuilder =>
      (context, properties) => StreamLivestreamHosts(
        call: properties.call,
        layoutMode: widget.showMultipleHosts
            ? widget.layoutMode
            : ParticipantLayoutMode.speakerTop,
        screenShareMode: widget.screenShareMode,
        hosts: widget.showMultipleHosts
            ? properties.hosts
            : [properties.hosts.first],
        callParticipantBuilder: _defaultParticipantBuilder,
        screenShareContentBuilder: (context, call, participant) =>
            ScreenShareContent(
              key: ValueKey(
                '${participant.uniqueParticipantKey}-livecontent-screenshare',
              ),
              rendererScopePrefix: 'livecontent',
              call: call,
              participant: participant,
            ),
      );

  static CallStatus _status(CallState state) => state.status;

  static bool _isHls(CallState state) => state.playbackType.isHls;

  @override
  Widget build(BuildContext context) {
    // The frame stays while the body changes. Status stays on the raw state
    // so a disconnect is acted on at once; the participants come through the
    // throttled stream.
    return _framed(
      context,
      PartialCallStateBuilder(
        call: call,
        selector: _status,
        builder: (context, status) {
          final isLive =
              status.isConnected ||
              status.isFastReconnecting ||
              status.isMigrating;
          if (!isLive) return _notConnectedBody(context, status);

          return PartialCallStateBuilder(
            call: call,
            selector: _isHls,
            builder: (context, isHls) {
              if (!isHls) {
                return CallParticipantsBuilder(
                  call: call,
                  builder: (context, participants) =>
                      _liveBody(context, status, participants),
                );
              }
              final hls = widget.hls;
              if (hls == null) return const _HlsWithoutOptions();
              return LivestreamHlsContent(
                call: call,
                hls: hls,
                videoFit: widget.videoFit,
                pictureInPictureConfiguration:
                    widget.pictureInPictureConfiguration,
              );
            },
          );
        },
      ),
    );
  }

  /// [body] with the back button and, on WebRTC, the diagnostics over it.
  Widget _framed(BuildContext context, Widget body) {
    final backButtonBuilder = widget.backButtonBuilder;
    return Stack(
      fit: StackFit.expand,
      children: [
        body,
        if (backButtonBuilder != null)
          PositionedDirectional(
            top: 0,
            start: 0,
            child: SafeArea(child: backButtonBuilder(context)),
          ),
        if (widget.displayDiagnostics)
          PartialCallStateBuilder(
            call: call,
            selector: _isHls,
            builder: (context, isHls) => isHls
                ? const SizedBox.shrink()
                : CallDiagnosticsContent(call: call),
          ),
      ],
    );
  }

  /// The hosts' video while the call is connected, or a status card while no
  /// host is in it.
  Widget _liveBody(
    BuildContext context,
    CallStatus status,
    List<CallParticipantState> participants,
  ) {
    final hosts =
        widget.livestreamHostsParticipantsFilter?.call(participants) ??
        _defaultStreamingParticipantsFilter(participants);

    if (hosts.isEmpty) {
      return widget.livestreamHostsUnavailableBuilder?.call(
            context,
            LivestreamHostsUnavailableProperties(call),
          ) ??
          LivestreamStatusCard(
            title: context.translations.livestreamHostNotAvailable,
          );
    }

    final pipEnabled =
        widget.pictureInPictureConfiguration.enablePictureInPicture;
    final hostsProperties = LivestreamHostsParticipantProperties(
      call: call,
      hosts: hosts,
    );

    return Stack(
      children: [
        if (CurrentPlatform.isIos && pipEnabled)
          SizedBox(
            height: 600,
            width: 300,
            child: StreamPictureInPictureUiKitView(
              call: call,
              pictureInPictureConfiguration:
                  widget.pictureInPictureConfiguration,
            ),
          ),
        if (CurrentPlatform.isAndroid && pipEnabled)
          StreamPictureInPictureAndroidView(
            call: call,
            configuration: widget.pictureInPictureConfiguration,
          ),
        widget.livestreamHostsParticipantBuilder?.call(
              context,
              hostsProperties,
            ) ??
            _defaultHostsParticipantBuilder(context, hostsProperties),
        if (status.isFastReconnecting)
          widget.livestreamFastReconnectingOverlayBuilder?.call(
                context,
                LivestreamFastReconnectingProperties(call),
              ) ??
              PositionedDirectional(
                top: context.streamSpacing.md,
                start: context.streamSpacing.md,
                child: StreamLoadingSpinner(),
              ),
      ],
    );
  }

  /// A status card while the call connects or reconnects.
  Widget _notConnectedBody(BuildContext context, CallStatus status) {
    final translations = context.translations;
    final isReconnecting = status.isReconnecting;

    return widget.livestreamNotConnectedBuilder?.call(
          context,
          LivestreamNotConnectedProperties(
            call,
            isMigrating: status.isMigrating,
            isReconnecting: isReconnecting,
          ),
        ) ??
        LivestreamStatusCard(
          title: isReconnecting
              ? translations.callConnectionReconnecting
              : translations.callConnectionConnecting,
        );
  }
}

/// The body of a call on HLS while the content has no HLS options: says the
/// livestream cannot be played and reports the missing options once.
class _HlsWithoutOptions extends StatefulWidget {
  const _HlsWithoutOptions();

  @override
  State<_HlsWithoutOptions> createState() => _HlsWithoutOptionsState();
}

class _HlsWithoutOptionsState extends State<_HlsWithoutOptions> {
  static const _message =
      'The call plays the livestream over HLS, but LivestreamContent has no '
      '`hls` options to show it. Pass LivestreamHlsOptions as '
      '`LivestreamPlayer.hls` or `LivestreamContent.hls`.';

  @override
  void initState() {
    super.initState();
    streamLog.e('SV:LivestreamContent', () => _message);
    assert(() {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: FlutterError(_message),
          library: 'stream_video_flutter',
        ),
      );
      return true;
    }());
  }

  @override
  Widget build(BuildContext context) {
    return LivestreamStatusCard(
      title: context.translations.livestreamPlaybackFailed,
    );
  }
}
