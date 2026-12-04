import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'web_fold_features.dart';

const _segmentQueries = [
  '(horizontal-viewport-segments: 2)',
  '(vertical-viewport-segments: 2)',
];

/// The browser may still report the previous segments when a change is first
/// announced, so each change is read once more after this delay.
const _settleDelay = Duration(milliseconds: 250);

/// The browser's fold as it changes, starting with the current one.
///
/// Emits null when the window is not split.
Stream<WebFold?> webFolds() {
  late final StreamController<WebFold?> controller;
  Timer? settle;

  void read() {
    if (!controller.isClosed) controller.add(_readFold());
  }

  void changed() {
    read();
    settle?.cancel();
    settle = Timer(_settleDelay, read);
  }

  final onChange = ((web.Event _) => changed()).toJS;
  final queries = [
    for (final query in _segmentQueries) web.window.matchMedia(query),
  ];
  final posture = _devicePosture;

  controller = StreamController<WebFold?>(
    onListen: () {
      for (final query in queries) {
        query.addEventListener('change', onChange);
      }
      web.window.addEventListener('resize', onChange);
      posture?.addEventListener('change', onChange);
      changed();
    },
    onCancel: () {
      settle?.cancel();
      for (final query in queries) {
        query.removeEventListener('change', onChange);
      }
      web.window.removeEventListener('resize', onChange);
      posture?.removeEventListener('change', onChange);
      controller.close();
    },
  );

  return controller.stream;
}

WebFold? _readFold() {
  final segments = _viewport?.segments?.toDart;
  if (segments == null) return null;

  return WebFold.fromSegments(
    [
      for (final segment in segments)
        Rect.fromLTWH(segment.left, segment.top, segment.width, segment.height),
    ],
    posture: _devicePosture?.type,
  );
}

/// The `window.viewport` object of the Viewport Segments API.
extension type _Viewport(JSObject _) implements JSObject {
  external JSArray<web.DOMRect>? get segments;
}

/// The `navigator.devicePosture` object of the Device Posture API.
extension type _DevicePosture(JSObject _) implements web.EventTarget {
  external String get type;
}

_Viewport? get _viewport =>
    web.window.getProperty<JSObject?>('viewport'.toJS) as _Viewport?;

_DevicePosture? get _devicePosture =>
    web.window.navigator.getProperty<JSObject?>('devicePosture'.toJS)
        as _DevicePosture?;
