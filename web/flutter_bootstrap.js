{{flutter_js}}
{{flutter_build_config}}

// Custom bootstrap: start Flutter, then fade the loading indicator out once
// the app has painted its first frame.
_flutter.loader.load({
  // Serve Flutter's CanvasKit from this app instead of blocking startup on
  // https://www.gstatic.com. The Flutter web build bundles these assets.
  config: { canvasKitBaseUrl: 'canvaskit' },
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
  },
});

(function () {
  let hidden = false;
  function hideLoading() {
    if (hidden) return;
    hidden = true;
    const el = document.getElementById('loading');
    if (!el) return;
    el.classList.add('hide');
    setTimeout(function () { el.remove(); }, 500);
  }
  window.addEventListener('flutter-first-frame', hideLoading);
  // Safety net: if the engine never reports a frame, stop the spinner anyway.
  setTimeout(hideLoading, 15000);
})();
