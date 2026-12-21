import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

/// Keeps the browser's address bar and history in step with a [GoRouter].
///
/// The web app runs in multi-view mode, where Flutter does not connect the
/// router to the browser: the app starts at `/` whatever the address says,
/// navigating leaves the address alone, and back and forward do nothing. This
/// reads the starting route from the address, writes each route the router
/// settles on to the history, and hands back and forward to the router.
class BrowserHistory {
  BrowserHistory._(this._strategy);

  /// The page's history, or null off the web.
  static BrowserHistory? maybeCreate() {
    final strategy = urlStrategy;
    if (!kIsWeb || strategy == null) return null;

    return BrowserHistory._(strategy);
  }

  /// Wraps the router's state in the history entries this writes, so an
  /// entry left by anything else is never decoded as a route.
  static const _stateKey = 'dogfoodingRoute';

  final UrlStrategy _strategy;
  GoRouter? _router;

  /// The location of the current history entry, null until the first one.
  String? _location;

  /// Whether the next write lands on the entry the browser just moved to, as
  /// when a route restored by back or forward redirects.
  bool _replaceNext = true;
  bool _writeScheduled = false;

  /// The route in the address bar, relative to the page's base href.
  String get initialLocation => _strategy.getPath();

  /// Starts following [router]. The history lives as long as the page, so
  /// nothing is detached again.
  void attach(GoRouter router) {
    _router = router;
    router.routerDelegate.addListener(_scheduleWrite);
    _strategy.addPopStateListener(_onPopState);
  }

  /// Writes once per frame, after the router has settled, as the engine does.
  void _scheduleWrite() {
    if (_writeScheduled) return;
    _writeScheduled = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _writeScheduled = false;
        _write();
      })
      ..ensureVisualUpdate();
  }

  void _write() {
    final router = _router;
    if (router == null) return;

    final info = router.routeInformationParser.restoreRouteInformation(
      router.routerDelegate.currentConfiguration,
    );
    if (info == null) return;

    final location = info.uri.toString();
    final state = {_stateKey: info.state};
    // The page's first entry is replaced, as are the entry back or forward
    // moved to and one whose location stays.
    if (_replaceNext || _location == location) {
      _strategy.replaceState(state, '', location);
    } else {
      _strategy.pushState(state, '', location);
    }
    _location = location;
    _replaceNext = false;
  }

  void _onPopState(Object? state) {
    final router = _router;
    if (router == null) return;

    final location = _strategy.getPath();
    _location = location;
    _replaceNext = true;
    final routerState = state is Map ? state[_stateKey] : null;
    unawaited(
      router.routeInformationProvider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse(location), state: routerState),
      ),
    );
    // A restored route that redirects to the route already showing does not
    // notify, yet the address has to show where the redirect went.
    _scheduleWrite();
  }
}
