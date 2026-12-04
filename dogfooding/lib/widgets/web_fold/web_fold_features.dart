import 'dart:async';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';

import 'web_fold_stub.dart' if (dart.library.js_interop) 'web_fold_web.dart';

/// A fold the browser reports through the Viewport Segments API.
@immutable
class WebFold {
  /// Creates a fold at [position] along [axis], [extent] wide.
  const WebFold({
    required this.axis,
    required this.position,
    required this.extent,
    required this.halfOpened,
  });

  /// The axis the two halves are laid out along: horizontal when they sit
  /// side by side, vertical when one sits above the other.
  final Axis axis;

  /// Where the fold crosses [axis], in logical pixels from the window's
  /// leading or top edge.
  final double position;

  /// The gap between the two halves along [axis]: zero for a fold in a
  /// flexible screen, wider for a hinge between two screens.
  final double extent;

  /// Whether the device reports the folded posture.
  final bool halfOpened;

  @override
  bool operator ==(Object other) =>
      other is WebFold &&
      other.axis == axis &&
      other.position == position &&
      other.extent == extent &&
      other.halfOpened == halfOpened;

  @override
  int get hashCode => Object.hash(axis, position, extent, halfOpened);
}

/// Publishes the browser's fold in [MediaQueryData.displayFeatures], as Flutter
/// does for a native app on a foldable.
///
/// Reads the Viewport Segments and Device Posture APIs. Without them, or
/// outside the web, [child] is built unchanged.
class WebFoldFeatures extends StatefulWidget {
  /// Creates a scope that adds the browser's fold above [child].
  const WebFoldFeatures({super.key, required this.child});

  /// The subtree that sees the fold.
  final Widget child;

  @override
  State<WebFoldFeatures> createState() => _WebFoldFeaturesState();
}

class _WebFoldFeaturesState extends State<WebFoldFeatures> {
  WebFold? _fold;
  StreamSubscription<WebFold?>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = webFolds().listen((fold) {
      if (fold != _fold) setState(() => _fold = fold);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fold = _fold;
    if (fold == null) return widget.child;

    final data = MediaQuery.of(context);
    final size = data.size;
    final bounds = switch (fold.axis) {
      Axis.horizontal => Rect.fromLTWH(
        fold.position,
        0,
        fold.extent,
        size.height,
      ),
      Axis.vertical => Rect.fromLTWH(0, fold.position, size.width, fold.extent),
    };

    return MediaQuery(
      data: data.copyWith(
        displayFeatures: [
          ...data.displayFeatures,
          DisplayFeature(
            bounds: bounds,
            type: DisplayFeatureType.fold,
            state: fold.halfOpened
                ? DisplayFeatureState.postureHalfOpened
                : DisplayFeatureState.postureFlat,
          ),
        ],
      ),
      child: widget.child,
    );
  }
}
