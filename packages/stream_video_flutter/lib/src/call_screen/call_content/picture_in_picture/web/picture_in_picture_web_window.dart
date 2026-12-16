import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show internal, visibleForTesting;
import 'package:flutter/material.dart';

import '../../../../../stream_video_flutter.dart';
import '../../../../call_participants/participant_order.dart';

final _logger = taggedLogger(tag: 'SV:PictureInPictureWebWindow');

/// What the web picture-in-picture window shows: the call's participants in
/// a grid sized from the window, and the microphone and camera buttons.
///
/// Built in the window's own view, below the call screen, so it reads the
/// same theme and localizations.
@internal
class PictureInPictureWebWindow extends StatefulWidget {
  const PictureInPictureWebWindow({
    super.key,
    required this.call,
    required this.configuration,
  });

  final Call call;
  final PictureInPictureConfiguration configuration;

  @override
  State<PictureInPictureWebWindow> createState() =>
      _PictureInPictureWebWindowState();
}

class _PictureInPictureWebWindowState extends State<PictureInPictureWebWindow> {
  // Holds the focus a click gives the window, which would otherwise go to its
  // first button. Tab leaves the window after its last button, as it leaves a
  // route on the web.
  final _focusScope = FocusScopeNode(
    debugLabel: 'PictureInPictureWebWindow',
    traversalEdgeBehavior: TraversalEdgeBehavior.leaveFlutterView,
  );

  // What the window shows, in its own overlay so tooltips and menus open in
  // the window rather than in the page behind it. The overlay keeps the
  // entry, so it is built again when the call or the configuration changes.
  late final _content = OverlayEntry(
    builder: (context) =>
        widget.configuration.webPiPConfiguration.windowBuilder?.call(
          context,
          widget.call,
        ) ??
        _DefaultWindowContent(
          call: widget.call,
          configuration: widget.configuration,
        ),
  );

  @override
  void didUpdateWidget(covariant PictureInPictureWebWindow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _content.markNeedsBuild();
  }

  @override
  void dispose() {
    _content
      ..remove()
      ..dispose();
    _focusScope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final background =
        StreamVideoTheme.of(
          context,
        ).callContentTheme.callContentBackgroundColor ??
        context.streamColorScheme.backgroundApp;

    return Material(
      color: background,
      child: FocusScope(
        node: _focusScope,
        child: Overlay(initialEntries: [_content]),
      ),
    );
  }
}

class _DefaultWindowContent extends StatelessWidget {
  const _DefaultWindowContent({
    required this.call,
    required this.configuration,
  });

  final Call call;
  final PictureInPictureConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final spacing = context.streamSpacing;

    return Padding(
      padding: EdgeInsets.all(spacing.sm),
      child: Column(
        children: [
          Expanded(
            child: _ParticipantGrid(
              call: call,
              sort: configuration.sort ?? CallParticipantSorts.regular,
              spacing: spacing.sm,
            ),
          ),
          SizedBox(height: spacing.sm),
          PartialCallStateBuilder(
            call: call,
            selector: _localParticipant,
            builder: (context, localParticipant) {
              if (localParticipant == null) return const SizedBox.shrink();
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: spacing.sm,
                children: [
                  StreamMicrophoneButton(
                    call: call,
                    localParticipant: localParticipant,
                  ),
                  StreamCameraButton(
                    call: call,
                    localParticipant: localParticipant,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  static CallParticipantState? _localParticipant(CallState state) =>
      state.localParticipant;
}

// The participants in as many rows and columns as fill the window best,
// leaving out those that would make every tile too small to read.
//
// Tiles keep their places unless the sort puts someone first, such as a pin
// or a screen share. A participant left out who sorts ahead of one shown
// takes the place of a single tile.
class _ParticipantGrid extends StatefulWidget {
  const _ParticipantGrid({
    required this.call,
    required this.sort,
    required this.spacing,
  });

  final Call call;
  final CallParticipantSort<CallParticipantState> sort;
  final double spacing;

  @override
  State<_ParticipantGrid> createState() => _ParticipantGridState();
}

class _ParticipantGridState extends State<_ParticipantGrid> {
  static const _minTileSize = Size(120, 90);
  static const _tileAspectRatio = 4 / 3;

  StreamSubscription<List<CallParticipantState>>? _subscription;

  // The participants of the call, in the order of the grid.
  final _order = ParticipantOrder();

  // How many tiles the last layout had room for, which are the ones on
  // screen. None until the first layout, so the first sort orders everybody.
  int _capacity = 0;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(covariant _ParticipantGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.call != oldWidget.call) {
      unawaited(_subscription?.cancel());
      _order.clear();
      _capacity = 0;
      _follow();
    } else if (widget.sort != oldWidget.sort) {
      _sort(_order.participants);
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _follow() {
    _sort(widget.call.state.value.callParticipants);
    _subscription = widget.call.participantsStream.listen(
      _onParticipants,
      // Keeps the participants it has.
      onError: (Object error, StackTrace stackTrace) => _logger.e(
        () => '[participants] failed: $error\n$stackTrace',
      ),
    );
  }

  void _onParticipants(List<CallParticipantState> participants) {
    if (_sort(participants) && mounted) setState(() {});
  }

  bool _sort(Iterable<CallParticipantState> participants) => _order.update(
    participants,
    sort: widget.sort.compare,
    onScreen: _capacity,
  );

  @override
  Widget build(BuildContext context) {
    final spacing = widget.spacing;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final grid = pictureInPictureGrid(
          size: size,
          count: _order.participants.length,
          spacing: spacing,
          minTileSize: _minTileSize,
          tileAspectRatio: _tileAspectRatio,
        );
        if (grid.columns == 0) return const SizedBox.shrink();

        // The grid holds a different number of tiles once the window or the
        // call changes size, which changes who is on screen.
        final capacity = grid.columns * grid.rows;
        if (capacity != _capacity) {
          _capacity = capacity;
          _sort(_order.participants);
        }
        final shown = _order.participants.take(capacity).toList();
        final rows = shown.slices(grid.columns).toList();

        // A tile fills its cell's width, and is no taller than the picture
        // it shows: a taller one would only add bars above and below it.
        final tileWidth =
            (size.width - spacing * (grid.columns - 1)) / grid.columns;
        final cellHeight =
            (size.height - spacing * (grid.rows - 1)) / grid.rows;
        final tileHeight = math.min(cellHeight, tileWidth / _tileAspectRatio);

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: spacing,
            children: [
              for (final row in rows)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: spacing,
                  children: [
                    for (final participant in row)
                      SizedBox(
                        width: tileWidth,
                        height: tileHeight,
                        child: StreamParticipantTile(
                          key: ValueKey(participant.uniqueParticipantKey),
                          call: widget.call,
                          participant: participant,
                          rendererScopePrefix: 'web-pip-',
                          videoFit: VideoFit.cover,
                          style: const StreamParticipantTileStyle(
                            showMoreButton: false,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The columns and rows to lay [count] tiles out in within [size].
///
/// Picks the grid whose tiles hold the largest picture of [tileAspectRatio],
/// among those whose tiles are at least [minTileSize]. When not all of
/// [count] fit at that size, the grid holds as many as do, and a window
/// smaller than [minTileSize] still gets one tile.
@internal
@visibleForTesting
({int columns, int rows}) pictureInPictureGrid({
  required Size size,
  required int count,
  required double spacing,
  required Size minTileSize,
  required double tileAspectRatio,
}) {
  if (count == 0 || size.isEmpty) return (columns: 0, rows: 0);

  final maxColumns = math.max(
    1,
    ((size.width + spacing) / (minTileSize.width + spacing)).floor(),
  );
  final maxRows = math.max(
    1,
    ((size.height + spacing) / (minTileSize.height + spacing)).floor(),
  );
  final shown = math.min(count, maxColumns * maxRows);

  var best = (columns: 1, rows: shown);
  var bestArea = -1.0;
  for (var columns = 1; columns <= math.min(shown, maxColumns); columns++) {
    final rows = (shown / columns).ceil();
    if (rows > maxRows) continue;
    final width = (size.width - spacing * (columns - 1)) / columns;
    final height = (size.height - spacing * (rows - 1)) / rows;
    // The picture letterboxed into the tile.
    final pictureWidth = math.min(width, height * tileAspectRatio);
    final area = pictureWidth * (pictureWidth / tileAspectRatio);
    if (area > bestArea) {
      bestArea = area;
      best = (columns: columns, rows: rows);
    }
  }
  return best;
}
