import 'browser_noise_cancellation_base.dart';
import 'web_noise_cancellation_options.dart';

export 'browser_noise_cancellation_base.dart';

/// Null outside a browser, where noise cancellation runs natively.
BrowserNoiseCancellation? createBrowserNoiseCancellation(
  WebNoiseCancellationOptions options,
) => null;
