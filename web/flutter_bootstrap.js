{{flutter_js}}
{{flutter_build_config}}

async function startCatalog() {
  const isBuiltApp = _flutter.buildConfig.builds.some(
    (build) => build.compileTarget === 'dart2js' || build.compileTarget === 'dart2wasm',
  );
  if (isBuiltApp && 'serviceWorker' in navigator) {
    try {
      await navigator.serviceWorker.register('offline_worker.js', { updateViaCache: 'none' });
      const registration = await navigator.serviceWorker.ready;
      if (!navigator.serviceWorker.controller) {
        await new Promise((resolve) => {
          navigator.serviceWorker.addEventListener('controllerchange', resolve, { once: true });
          registration.active.postMessage('claim');
          // A hard reload can temporarily bypass an already active worker.
          setTimeout(resolve, 3000);
        });
      }
    } catch (error) {
      console.warn('Offline application storage is unavailable:', error);
    }
  }
  return _flutter.loader.load({
    config: isBuiltApp ? { canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href } : {},
  });
}

startCatalog();
