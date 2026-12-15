import 'package:flutter/widgets.dart';

import 'localizations/stream_video_flutter_localizations.dart';
import 'localizations/stream_video_flutter_localizations_en.dart';

/// The SDK's strings for a [BuildContext].
extension StreamVideoTranslations on BuildContext {
  /// The SDK's strings for this context's locale, or the English ones when
  /// the app has not registered [StreamVideoFlutterLocalizations.delegate].
  StreamVideoFlutterLocalizations get streamVideoTranslations =>
      StreamVideoFlutterLocalizations.of(this) ??
      StreamVideoFlutterLocalizationsEn();
}
