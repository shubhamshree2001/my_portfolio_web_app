{{flutter_js}}
{{flutter_build_config}}

// Same as Flutter's default start-up, but reports each step to the loading
// screen in index.html.
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    window.splash?.progress(0.6);
    const app = await engineInitializer.initializeEngine();
    window.splash?.progress(0.85);
    await app.runApp();
  },
});
