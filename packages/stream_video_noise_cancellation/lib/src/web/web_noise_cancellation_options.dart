/// Where noise cancellation loads its browser implementation from, and
/// which engine it runs. Used on web only.
///
/// Noise cancellation on web runs `@stream-io/audio-filters-web`, with the
/// engine the call type selects, or [defaultEngine]: Krisp or Stream's own.
/// By default the library loads from jsDelivr, and the models from unpkg.
/// An app that serves the files itself sets [moduleUrl] and the model URLs.
///
/// A page with a Content-Security-Policy has to allow the hosts it loads
/// from, `blob:` in `script-src`, for the audio worklet, and
/// `'wasm-unsafe-eval'`.
final class WebNoiseCancellationOptions {
  const WebNoiseCancellationOptions({
    this.moduleUrl = defaultModuleUrl,
    this.krispModelsUrl,
    this.fastEnhancerModelsUrl,
    this.withSafariSupport,
    this.defaultEngine = WebNoiseCancellationEngine.krisp,
    this.fastEnhancerModel = FastEnhancerModel.small,
  });

  /// The version of `@stream-io/audio-filters-web` this package runs.
  static const audioFiltersWebVersion = '1.0.0-beta.4';

  /// `@stream-io/audio-filters-web` as an ES module, from jsDelivr.
  static const defaultModuleUrl =
      'https://cdn.jsdelivr.net/npm/@stream-io/audio-filters-web@'
      '$audioFiltersWebVersion/+esm';

  /// The ES module exporting `NoiseCancellation` of
  /// `@stream-io/audio-filters-web`. A relative URL is resolved against the
  /// page's base URL.
  final String moduleUrl;

  /// The folder holding the Krisp model, `krisp-nc-o-med-v7.kef`. Null
  /// loads it from unpkg. A `model_path` the call type sets wins.
  final String? krispModelsUrl;

  /// The folder holding the models of the Stream engine. Null loads them
  /// from unpkg.
  final String? fastEnhancerModelsUrl;

  /// Whether noise cancellation runs on Safari and the other WebKit
  /// browsers, such as every iOS browser. Null follows the call type's
  /// `enabled_in_safari` option; without it, the Krisp engine does not run
  /// there and the Stream engine does.
  final bool? withSafariSupport;

  /// The engine to run when the call type does not select one with its
  /// `engine` option.
  final WebNoiseCancellationEngine defaultEngine;

  /// The model the Stream engine runs.
  final FastEnhancerModel fastEnhancerModel;
}

/// The noise cancellation engines that run in the browser.
enum WebNoiseCancellationEngine {
  /// Krisp.
  krisp,

  /// Stream's own engine, based on the FastEnhancer model. Experimental.
  stream,
}

/// The models of the Stream engine, from the cheapest to the one that
/// suppresses noise best.
enum FastEnhancerModel {
  /// The cheapest model, for low-end devices.
  tiny,

  /// A model between [tiny] and [small].
  base,

  /// The model that suppresses noise best.
  small,
}
