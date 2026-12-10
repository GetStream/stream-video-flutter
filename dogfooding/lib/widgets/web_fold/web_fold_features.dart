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

  /// The fold between two viewport [segments], or null when there are not
  /// exactly two, or they neither sit side by side nor one above the other.
  ///
  /// [posture] is the Device Posture API's type, or null when the browser
  /// has no such API.
  static WebFold? fromSegments(List<Rect> segments, {String? posture}) {
    if (segments.length != 2) return null;

    final [first, second] = segments;
    // Two segments only appear on a bent screen, so they count as half open
    // when the browser reports no posture.
    final halfOpened = posture == null || posture == 'folded';

    if (second.left >= first.right) {
      return WebFold(
        axis: Axis.horizontal,
        position: first.right,
        extent: second.left - first.right,
        halfOpened: halfOpened,
      );
    }
    if (second.top >= first.bottom) {
      return WebFold(
        axis: Axis.vertical,
        position: first.bottom,
        extent: second.top - first.bottom,
        halfOpened: halfOpened,
      );
    }
    return null;
  }

  /// The axis the two halves are laid out along: horizontal when they sit
  /// side by side, vertical when one sits above the other.
  final Axis axis;

  /// Where the fold crosses [axis], in logical pixels from the window's left
  /// or top edge, whatever the text direction.
  final double position;

  /// The gap between the two halves along [axis]: zero for a fold in a
  /// flexible screen, wider for a hinge between two screens.
  final double extent;

  /// Whether the device is half open: it reports the folded posture, or the
  /// browser has no Device Posture API.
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
/// Reads the fold from the Viewport Segments API, and its posture from the
/// Device Posture API when the browser has one. Without the Viewport Segments
/// API, or outside the web, no fold is added.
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
    final data = MediaQuery.of(context);
    final fold = _fold;

    // Always wrapped in a MediaQuery, so a fold appearing or going away
    // doesn't move the child to another depth and rebuild it from scratch.
    return MediaQuery(
      data: fold == null
          ? data
          : data.copyWith(
              displayFeatures: [
                ...data.displayFeatures,
                _displayFeature(fold, data.size),
              ],
            ),
      child: widget.child,
    );
  }

  static DisplayFeature _displayFeature(WebFold fold, Size size) {
    return DisplayFeature(
      bounds: switch (fold.axis) {
        Axis.horizontal => Rect.fromLTWH(
          fold.position,
          0,
          fold.extent,
          size.height,
        ),
        Axis.vertical => Rect.fromLTWH(
          0,
          fold.position,
          size.width,
          fold.extent,
        ),
      },
      type: DisplayFeatureType.fold,
      state: fold.halfOpened
          ? DisplayFeatureState.postureHalfOpened
          : DisplayFeatureState.postureFlat,
    );
  }
}
