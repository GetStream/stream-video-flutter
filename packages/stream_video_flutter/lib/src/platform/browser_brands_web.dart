import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import 'web_browser.dart';

/// The brands of the browser's client hints, the `fullVersionList` of
/// `navigator.userAgentData`.
///
/// Null in browsers without client hints, such as Firefox and Safari.
@internal
Future<List<WebBrowser>?> readBrowserBrands() async {
  final userAgentData = _userAgentData;
  if (userAgentData == null) return null;

  final values = await userAgentData
      .getHighEntropyValues(['fullVersionList'.toJS].toJS)
      .toDart;
  final brands = values.fullVersionList?.toDart;
  if (brands == null) return null;

  return [
    for (final brand in brands) WebBrowser(brand.brand, brand.version),
  ];
}

@JS('navigator.userAgentData')
external _NavigatorUAData? get _userAgentData;

extension type _NavigatorUAData._(JSObject _) implements JSObject {
  external JSPromise<_UADataValues> getHighEntropyValues(
    JSArray<JSString> hints,
  );
}

extension type _UADataValues._(JSObject _) implements JSObject {
  external JSArray<_NavigatorUABrandVersion>? get fullVersionList;
}

extension type _NavigatorUABrandVersion._(JSObject _) implements JSObject {
  external String get brand;
  external String get version;
}
