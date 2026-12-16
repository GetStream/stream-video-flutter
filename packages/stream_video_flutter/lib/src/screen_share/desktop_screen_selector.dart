// These design system components are still experimental in stream_core_flutter.
// ignore_for_file: experimental_member_use

import 'package:material_ui/material_ui.dart';

import '../../stream_video_flutter.dart';
import '../l10n/localization_extension.dart';
import 'screen_share_selector_defaults.dart';

/// Picks the screen or window to share, on a platform that offers no chooser
/// of its own.
typedef DesktopScreenSelectorBuilder =
    Future<DesktopCapturerSource?> Function(
      BuildContext context,
    );

/// Shows the default screen selection dialog: the screens and windows on
/// offer, in two tabs, over a blurred scrim.
///
/// Resolves to the picked source, or null when the dialog was cancelled or
/// dismissed.
///
/// Style it through [StreamDesktopScreenShareSelectorTheme]. For a picker of a
/// different shape, build one out of [StreamDesktopScreenShareDialog],
/// [StreamDesktopScreenShareSelector] or [StreamDesktopScreenShareThumbnail] and pass it to
/// [StreamScreenShareButton.desktopScreenSelectorBuilder].
Future<DesktopCapturerSource?> showDefaultScreenSelectionDialog(
  BuildContext context,
) {
  return showStreamModalDialog<DesktopCapturerSource>(
    context: context,
    builder: (context) => const StreamDesktopScreenShareDialog(),
  );
}

/// The default desktop screen share picker, as a widget: a [StreamModalDialog]
/// around a [StreamDesktopScreenShareSelector], with a refresh action in the
/// header and Cancel and Share in the footer.
///
/// Pops the [Navigator] with the picked source, or with nothing when
/// cancelled. [showDefaultScreenSelectionDialog] shows it over a scrim; use
/// this directly to present it some other way.
class StreamDesktopScreenShareDialog extends StatefulWidget {
  /// Creates a screen share dialog.
  const StreamDesktopScreenShareDialog({super.key, this.controller});

  /// Holds the sources on offer and the one that is picked.
  ///
  /// Null builds one — and disposes it — for the life of the dialog, which is
  /// what [showDefaultScreenSelectionDialog] does. A controller passed here
  /// belongs to the caller, who disposes it.
  final DesktopScreenShareSourceController? controller;

  @override
  State<StreamDesktopScreenShareDialog> createState() =>
      _StreamScreenShareDialogState();
}

class _StreamScreenShareDialogState
    extends State<StreamDesktopScreenShareDialog> {
  DesktopScreenShareSourceController? _ownedController;

  DesktopScreenShareSourceController get _controller =>
      widget.controller ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    // A controller starts reading the platform as soon as it exists, so it is
    // built here rather than during build.
    if (widget.controller == null) {
      _ownedController = DesktopScreenShareSourceController();
    }
  }

  @override
  void didUpdateWidget(StreamDesktopScreenShareDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller == oldWidget.controller) return;

    if (widget.controller == null) {
      _ownedController ??= DesktopScreenShareSourceController();
    } else {
      // A controller arriving where the dialog had been making its own leaves
      // the owned one with nothing to drive.
      _ownedController?.dispose();
      _ownedController = null;
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.translations;
    final controller = _controller;

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, state, _) => StreamModalDialog(
        header: StreamModalHeader(
          title: Text(translations.desktopScreenShareChooseDialogTitle),
          trailing: StreamButton.icon(
            icon: Icon(context.streamIcons.refresh),
            style: StreamButtonStyle.secondary,
            type: StreamButtonType.ghost,
            tooltip: translations.desktopScreenShareRefresh,
            onPressed: state.isLoading ? null : controller.refresh,
          ),
        ),
        actions: [
          StreamButton(
            style: StreamButtonStyle.secondary,
            type: StreamButtonType.ghost,
            onPressed: () => Navigator.pop<DesktopCapturerSource>(context),
            child: Text(translations.desktopScreenShareChooseDialogCancel),
          ),
          StreamButton(
            onPressed: switch (state.selectedSource) {
              final source? => () => Navigator.pop<DesktopCapturerSource>(
                context,
                source,
              ),
              null => null,
            },
            child: Text(translations.desktopScreenShareChooseDialogShare),
          ),
        ],
        content: StreamDesktopScreenShareSelector(controller: controller),
      ),
    );
  }
}

/// The body of the desktop screen share picker: a tab per source type over a
/// grid of [StreamDesktopScreenShareThumbnail]s.
///
/// Desktop only. Android shares through the system's own picker and iOS
/// through a broadcast extension, neither of which offers a source to choose
/// here.
///
/// Reports a pick to the [controller], which the caller reads to find out what
/// to share. The caller owns the controller and disposes it.
///
/// {@tool snippet}
///
/// ```dart
/// StreamDesktopScreenShareSelector(controller: _controller)
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [showDefaultScreenSelectionDialog], which shows this in a dialog.
///  * [StreamDesktopScreenShareSelectorTheme], for restyling it over a subtree.
class StreamDesktopScreenShareSelector extends StatelessWidget {
  /// Creates a screen share selector.
  const StreamDesktopScreenShareSelector({
    super.key,
    required this.controller,
    this.style,
  });

  /// Holds the sources on offer and the one that is picked.
  final DesktopScreenShareSourceController controller;

  /// Overrides for the selector's styling.
  ///
  /// Merged over the ambient [StreamDesktopScreenShareSelectorTheme].
  final StreamDesktopScreenShareSelectorStyle? style;

  @override
  Widget build(BuildContext context) {
    final translations = context.translations;

    const types = [SourceType.Screen, SourceType.Window];
    final labels = [
      translations.desktopScreenShareEntireScreen,
      translations.desktopScreenShareWindow,
    ];

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, state, _) => Column(
        children: [
          StreamTabBar(
            selectedIndex: types.indexOf(state.sourceType),
            onTap: (index) => controller.setSourceType(types[index]),
            tabs: [
              for (final label in labels) StreamTabBarItem(label: label),
            ],
          ),
          Expanded(
            child: _SourceGrid(
              state: state,
              style: style,
              onSelectSource: controller.setSelectedSource,
              onRetry: controller.refresh,
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceGrid extends StatelessWidget {
  const _SourceGrid({
    required this.state,
    required this.style,
    required this.onSelectSource,
    required this.onRetry,
  });

  final DesktopScreenShareSourceState state;
  final StreamDesktopScreenShareSelectorStyle? style;
  final OnThumbnailTapped onSelectSource;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final style = resolveDesktopScreenShareSelectorStyle(context, this.style);
    final sources = state.visibleSources;

    if (sources.isEmpty) {
      // A first load has nothing to show yet; a refresh keeps the grid it has.
      if (state.isLoading) {
        return const Center(child: CircularProgressIndicator.adaptive());
      }

      // A load that failed says so, rather than borrowing the wording for a
      // machine that genuinely has nothing to share.
      if (state.error != null) {
        return _GridMessage(
          padding: style.padding,
          text: context.translations.desktopScreenShareLoadFailed,
          action: StreamButton(
            style: StreamButtonStyle.secondary,
            type: StreamButtonType.ghost,
            onPressed: onRetry,
            child: Text(context.translations.desktopScreenShareRetry),
          ),
        );
      }

      return _GridMessage(
        padding: style.padding,
        text: context.translations.desktopScreenShareNoSources,
      );
    }

    return GridView.builder(
      padding: style.padding,
      itemCount: sources.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: style.crossAxisCount,
        crossAxisSpacing: style.spacing,
        mainAxisSpacing: style.spacing,
        mainAxisExtent: style.tileHeight,
      ),
      itemBuilder: (context, index) {
        final source = sources[index];
        return StreamDesktopScreenShareThumbnail(
          key: ValueKey(source.id),
          source: source,
          thumbnail: state.thumbnailFor(source),
          selected: state.selectedSourceId == source.id,
          onTap: onSelectSource,
          style: this.style,
        );
      },
    );
  }
}

/// What the grid draws in place of the tiles: a line of text, and an action
/// under it where there is something to do about it.
class _GridMessage extends StatelessWidget {
  const _GridMessage({
    required this.padding,
    required this.text,
    this.action,
  });

  final EdgeInsetsGeometry padding;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: context.streamSpacing.md,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: context.streamTextTheme.bodyDefault.copyWith(
                color: context.streamColorScheme.textSecondary,
              ),
            ),
            if (action case final action?) action,
          ],
        ),
      ),
    );
  }
}
