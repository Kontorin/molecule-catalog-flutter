// Only application files are cached here. ChEMBL data stays in the repository's
// local data source, so server errors cannot be replaced with cached responses.
const CACHE = 'molecule-app-shell-v1';
const root = new URL('./', self.location.href);
const index = new URL('index.html', root).href;

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    await cache.addAll(
      ['index.html', 'flutter_bootstrap.js', 'main.dart.js'].map(
        (path) => new Request(new URL(path, root), { cache: 'reload' }),
      ),
    );
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener('message', (event) => {
  if (event.data === 'claim') event.waitUntil(self.clients.claim());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  const appFile = url.origin === root.origin && url.pathname.startsWith(root.pathname);
  const font = url.origin === 'https://fonts.gstatic.com';
  if (request.method !== 'GET' || (!appFile && !font)) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const key = request.mode === 'navigate' ? index : request;
    try {
      const response = await fetch(request, { cache: 'no-store' });
      if (response.ok) await cache.put(key, response.clone());
      return response;
    } catch (error) {
      const stored = await cache.match(key);
      if (stored) return stored;
      throw error;
    }
  })());
});
