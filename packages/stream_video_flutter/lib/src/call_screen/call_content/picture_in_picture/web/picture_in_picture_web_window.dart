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

    // The window's own overlay, so tooltips and menus open in the window
    // rather than in the page behind it.
    return Material(
      color: background,
      child: Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (context) =>
                builder?.call(context, call) ??
                _DefaultWindowContent(call: call, configuration: configuration),
          ),
        ],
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
            child: PartialCallStateBuilder(
              call: call,
              selector: _participants,
              builder: (context, participants) => _ParticipantGrid(
                call: call,
                participants: _sorted(participants),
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

  static List<CallParticipantState> _participants(CallState state) =>
      state.callParticipants;

  static CallParticipantState? _localParticipant(CallState state) =>
      state.localParticipant;

  List<CallParticipantState> _sorted(List<CallParticipantState> participants) {
    final sorted = [...participants];
    mergeSort(
      sorted,
      compare:
          (configuration.sort ?? CallParticipantSorts.pictureInPicture).compare,
    );
    return sorted;
  }
}

/// The participants in as many rows and columns as fill the window best,
/// leaving out those that would make every tile too small to read.
class _ParticipantGrid extends StatelessWidget {
  const _ParticipantGrid({
    required this.call,
    required this.participants,
    required this.spacing,
  });

  final Call call;
  final List<CallParticipantState> participants;
  final double spacing;

  static const _minTileSize = Size(120, 90);
  static const _tileAspectRatio = 4 / 3;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final grid = pictureInPictureGrid(
          size: size,
          count: participants.length,
          spacing: spacing,
          minTileSize: _minTileSize,
          tileAspectRatio: _tileAspectRatio,
        );
        if (grid.columns == 0) return const SizedBox.shrink();

        final shown = participants.take(grid.columns * grid.rows).toList();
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
                          call: call,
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
