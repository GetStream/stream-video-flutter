// 🐦 Flutter imports:
import 'package:flutter/widgets.dart';

// 📦 Package imports:
import 'package:stream_video_flutter/stream_video_flutter.dart';

/// The app's view on the web, where it runs in multi-view mode (see
/// `web/flutter_bootstrap.js`).
///
/// Builds [child] into the page's view. A call's picture-in-picture window is
/// a view of its own, which `StreamPictureInPictureWebView` builds, so it is
/// left out.
class AppViews extends StatefulWidget {
  const AppViews({super.key, required this.child});

  final Widget child;

  @override
  State<AppViews> createState() => _AppViewsState();
}

class _AppViewsState extends State<AppViews> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Views coming and going are reported as a metrics change.
  @override
  void didChangeMetrics() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final pageView = WidgetsBinding.instance.platformDispatcher.views
        .where(
          (view) => !StreamPictureInPictureWebView.isPictureInPictureView(view),
        )
        .firstOrNull;

    return ViewCollection(
      views: [
        if (pageView != null)
          View(
            key: ValueKey(pageView.viewId),
            view: pageView,
            child: widget.child,
          ),
      ],
    );
  }
}
