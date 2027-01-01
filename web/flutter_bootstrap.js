{{flutter_js}}
{{flutter_build_config}}

// The engine is served from a URL containing its revision, so browsers can
// cache it for good (see vercel.json) and a Flutter upgrade can never pair a
// new app with an old cached engine. That path is a rewrite that only exists
// on the deployed site, so local runs (localhost or an IP address) use the
// plain folder.
var isLocal = /^(localhost|[\d.]+|\[.*\])$/.test(window.location.hostname);

_flutter.loader.load({
  config: isLocal
    ? {}
    : { canvasKitBaseUrl: 'canvaskit/' + _flutter.buildConfig.engineRevision + '/' },
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
});
