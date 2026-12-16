import 'dart:async';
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

/// The participants in as many rows and columns as fill the window best,
/// leaving out those that would make every tile too small to read.
///
/// Sorted with [sortParticipants], where a participant is on screen when
/// their tile is in this grid: the tiles keep their places, and a participant
/// left out who earns a place takes the place of a single tile.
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
  List<CallParticipantState> _participants = const [];

  // How many of [_participants] the last layout showed. Until the first
  // layout, none, so the sort orders everybody.
  int _shown = 0;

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
      _participants = const [];
      _follow();
    } else if (widget.sort != oldWidget.sort) {
      _participants = _sorted(_participants, _shown);
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _follow() {
    _participants = _sorted(widget.call.state.value.callParticipants, _shown);
    _subscription = widget.call.participantsStream.listen(_onParticipants);
  }

  void _onParticipants(List<CallParticipantState> participants) {
    final sorted = _sorted(participants, _shown);
    // The call hands back the same instance for a participant an update
    // leaves untouched, so the same instances in the same order mean the
    // grid has nothing to redraw.
    final unchanged =
        sorted.length == _participants.length &&
        sorted.indexed.every((it) => identical(it.$2, _participants[it.$1]));
    if (unchanged || !mounted) return;
    setState(() => _participants = sorted);
  }

  // [participants], from the order of the grid, sorted with the first [shown]
  // of them on screen.
  List<CallParticipantState> _sorted(
    List<CallParticipantState> participants,
    int shown,
  ) {
    final incoming = {
      for (final participant in participants)
        participant.uniqueParticipantKey: participant,
    };
    final placed = [
      for (final participant in _participants)
        if (incoming.remove(participant.uniqueParticipantKey)
            case final participant?)
          participant,
      // Whoever the grid has not had yet, in the order they arrived.
      ...incoming.values,
    ];

    // The grid's own visibility rather than the page's, which is hidden
    // behind another tab while the window is open. Only those whose
    // visibility differs are copied.
    final originals = <String, CallParticipantState>{};
    for (var i = 0; i < placed.length; i++) {
      final participant = placed[i];
      final visibility = i < shown
          ? ViewportVisibility.visible
          : ViewportVisibility.hidden;
      if (participant.viewportVisibility == visibility) continue;
      final copy = participant.copyWith(viewportVisibility: visibility);
      originals[participant.uniqueParticipantKey] = participant;
      placed[i] = copy;
    }

    return [
      for (final participant in sortParticipants(
        placed,
        sort: widget.sort.compare,
      ))
        originals[participant.uniqueParticipantKey] ?? participant,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final spacing = widget.spacing;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final grid = pictureInPictureGrid(
          size: size,
          count: _participants.length,
          spacing: spacing,
          minTileSize: _minTileSize,
          tileAspectRatio: _tileAspectRatio,
        );
        if (grid.columns == 0) return const SizedBox.shrink();

        // The grid holds a different number of tiles once the window or the
        // call changes size, which changes who is on screen.
        final capacity = grid.columns * grid.rows;
        if (capacity != _shown) {
          _shown = capacity;
          _participants = _sorted(_participants, capacity);
        }
        final shown = _participants.take(capacity).toList();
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
