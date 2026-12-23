{{flutter_js}}
{{flutter_build_config}}

// Always fetch the freshest app code: add a unique query to the main
// Dart bundle so the browser can never serve a stale cached copy.
(function () {
  var v = 'v=' + Date.now();
  function bust(p) { return p ? p + (p.indexOf('?') < 0 ? '?' : '&') + v : p; }
  (_flutter.buildConfig.builds || []).forEach(function (b) {
    b.mainJsPath = bust(b.mainJsPath);
    b.mainWasmPath = bust(b.mainWasmPath);
    b.jsSupportRuntimePath = bust(b.jsSupportRuntimePath);
  });
})();

// No service worker: it is what keeps old UI cached after a deploy.
_flutter.loader.load();
