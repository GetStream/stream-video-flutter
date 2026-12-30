## Stream Video Noise Cancellation
Noise cancellation feature implementation for Stream Video Flutter SDK. Please see the official package `stream_video_flutter` for detailed information on how it can be used. 

### Web
On web, noise cancellation runs `@stream-io/audio-filters-web` in the browser, with the engine the call type selects. It loads the library from jsDelivr and its models from unpkg, so a page with a Content-Security-Policy has to allow those hosts, `blob:` in `script-src` for the audio worklet, and `'wasm-unsafe-eval'`. See `WebNoiseCancellationOptions` to serve the files yourself or to run it on Safari.
