{{flutter_js}}
{{flutter_build_config}}

// Runs the app in multi-view mode: the page is one view, and a call's
// picture-in-picture window is another. stream_video_flutter adds that one
// through the `FlutterApp` kept in `window.flutterApp`.
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    try {
      const appRunner = await engineInitializer.initializeEngine({
        multiViewEnabled: true,
      });
      const app = await appRunner.runApp();
      window.flutterApp = app;
      app.addView({ hostElement: document.querySelector('#app') });
    } catch (error) {
      console.error('Failed to start the app', error);
      document.querySelector('#app').textContent =
        'The app failed to start. Reload the page to try again.';
    }
  },
});
