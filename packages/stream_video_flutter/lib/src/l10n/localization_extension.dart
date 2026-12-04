import 'package:flutter/widgets.dart';

import 'localizations/stream_video_flutter_localizations.dart';
import 'stream_video_translations.dart';

extension LocalizationExtension on BuildContext {
  /// The SDK's strings for this context's locale; see
  /// [StreamVideoTranslations.streamVideoTranslations].
  StreamVideoFlutterLocalizations get translations => streamVideoTranslations;
}
