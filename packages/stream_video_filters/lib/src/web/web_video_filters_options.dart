/// Where the filters of this package load their browser implementation from,
/// and on which browsers they run. Used on web only.
///
/// The filters run `@stream-io/video-filters-web` with MediaPipe. This
/// package ships both as web-only Flutter assets, which the app serves at
/// [defaultBaseUrl]. Nothing is loaded from a CDN.
///
/// The background filters do not run on Safari.
final class WebVideoFiltersOptions {
  const WebVideoFiltersOptions({
    this.baseUrl = defaultBaseUrl,
    this.forceMobileSupport = false,
  });

  /// Where the app serves this package's copy of the files, relative to the
  /// page's base URL.
  static const defaultBaseUrl =
      'assets/packages/stream_video_filters/web_files/';

  /// The folder holding `video_filters_web.js` and the `mediapipe` folder,
  /// as in `web_files` of this package. A relative URL is resolved against
  /// the page's base URL.
  final String baseUrl;

  /// Whether the background filters run on mobile browsers, where they are
  /// slow.
  final bool forceMobileSupport;
}
