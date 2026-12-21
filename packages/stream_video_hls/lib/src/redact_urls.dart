import 'package:meta/meta.dart';

/// [error] as text, with every URL replaced by `<url>`: a playlist URL may
/// carry a signature, and player failure messages reach call state.
@internal
String redactUrls(Object error) => '$error'.replaceAll(_url, '<url>');

final _url = RegExp(r'\b[a-z][a-z0-9+.-]*://\S+', caseSensitive: false);
