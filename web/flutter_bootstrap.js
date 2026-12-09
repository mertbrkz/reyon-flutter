{{flutter_js}}
{{flutter_build_config}}

const buildVersion = {{flutter_service_worker_version}};
for (const build of _flutter.buildConfig.builds) {
  if (build.mainJsPath) {
    const entrypoint = new URL(build.mainJsPath, document.baseURI);
    entrypoint.searchParams.set('v', buildVersion);
    build.mainJsPath = entrypoint.href;
  }
}

async function startStore() {
  // Flutter gives its tree-shaken icon font the same filename in every release.
  try {
    const key = 'reyon.iconBuild';
    if (localStorage.getItem(key) !== buildVersion) {
      const response = await fetch(new URL('assets/fonts/MaterialIcons-Regular.otf', document.baseURI), {cache: 'reload'});
      if (response.ok) {
        await response.arrayBuffer();
        localStorage.setItem(key, buildVersion);
      }
    }
  } catch {
    // Flutter can still use locally cached assets when storage is unavailable.
  }
  return _flutter.loader.load({
    config: { fontFallbackBaseUrl: new URL('fallback-fonts/', document.baseURI).href },
    serviceWorkerSettings: { serviceWorkerVersion: buildVersion },
  });
}
startStore();