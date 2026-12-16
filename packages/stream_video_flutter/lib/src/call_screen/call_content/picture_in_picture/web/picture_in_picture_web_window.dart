import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show internal, visibleForTesting;
import 'package:flutter/material.dart';

import '../../../../../stream_video_flutter.dart';

/// What the web picture-in-picture window shows: the call's participants in
/// a grid sized from the window, and the microphone and camera buttons.
///
/// Built in the window's own view, below the call screen, so it reads the
/// same theme and localizations.
@internal
class PictureInPictureWebWindow extends StatelessWidget {
  const PictureInPictureWebWindow({
    super.key,
    required this.call,
    required this.configuration,
  });

  final Call call;
  final PictureInPictureConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final background =
        StreamVideoTheme.of(
          context,
        ).callContentTheme.callContentBackgroundColor ??
        context.streamColorScheme.backgroundApp;
    final builder = configuration.webPiPConfiguration.windowBuilder;

    // A click in the window focuses the view the way a Tab into it does, and
    // the view then focuses the first widget it can. The scope takes that
    // focus, as a route does, so no button is focused until the user tabs to
    // it.
    //
    // The window's own overlay, so tooltips and menus open in the window
    // rather than in the page behind it.
    return Material(
      color: background,
      child: FocusScope(
        child: Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (context) =>
                  builder?.call(context, call) ??
                  _DefaultWindowContent(
                    call: call,
                    configuration: configuration,
                  ),
            ),
          ],
        ),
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
            child: CallParticipantsBuilder(
              call: call,
              builder: (context, participants) => _ParticipantGrid(
                call: call,
                participants: participants,
                sort: configuration.sort ?? CallParticipantSorts.regular,
                spacing: spacing.sm,
              ),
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

/// The participants in as many rows and columns as fill the window best,
/// leaving out those that would make every tile too small to read.
///
/// Sorted with [sortParticipants], where a participant is on screen when
/// their tile is in this grid: the tiles keep their places, and a participant
/// left out who earns a place takes the place of a single tile.
class _ParticipantGrid extends StatefulWidget {
  const _ParticipantGrid({
    required this.call,
    required this.participants,
    required this.sort,
    required this.spacing,
  });

  final Call call;
  final List<CallParticipantState> participants;
  final CallParticipantSort<CallParticipantState> sort;
  final double spacing;

  @override
  State<_ParticipantGrid> createState() => _ParticipantGridState();
}

class _ParticipantGridState extends State<_ParticipantGrid> {
  static const _minTileSize = Size(120, 90);
  static const _tileAspectRatio = 4 / 3;

  // The order of the last layout, by participant key.
  List<String> _order = const [];

  // [participants], from the order of the last layout, sorted with the first
  // [shown] of them on screen.
  List<CallParticipantState> _sorted(
    List<CallParticipantState> participants,
    int shown,
  ) {
    final byKey = {
      for (final participant in participants)
        participant.uniqueParticipantKey: participant,
    };
    final incoming = {...byKey};
    final previous = [
      for (final key in _order)
        if (incoming.remove(key) case final participant?) participant,
      // Whoever the last layout has not seen, in the order they arrived.
      ...incoming.values,
    ];

    // The grid's own visibility rather than the page's, which is hidden
    // behind another tab while the window is open.
    final placed = [
      for (final (index, participant) in previous.indexed)
        participant.copyWith(
          viewportVisibility: index < shown
              ? ViewportVisibility.visible
              : ViewportVisibility.hidden,
        ),
    ];
    final sorted = [
      for (final participant in sortParticipants(
        placed,
        sort: widget.sort.compare,
      ))
        byKey[participant.uniqueParticipantKey]!,
    ];
    _order = [for (final it in sorted) it.uniqueParticipantKey];
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final spacing = widget.spacing;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final grid = pictureInPictureGrid(
          size: size,
          count: widget.participants.length,
          spacing: spacing,
          minTileSize: _minTileSize,
          tileAspectRatio: _tileAspectRatio,
        );
        if (grid.columns == 0) return const SizedBox.shrink();

        final capacity = grid.columns * grid.rows;
        final shown = _sorted(
          widget.participants,
          capacity,
        ).take(capacity).toList();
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
