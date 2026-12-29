/* LUDO ROYALE — install once, play offline afterwards. */
const CACHE_NAME = "ludo-royale-offline-v7";
const CORE_FILES = [
  "./",
  "./index.html",
  "./manifest.webmanifest",
  "./premium.css",
  "./icon.svg"
];

self.addEventListener("install", event => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);
    // Do not finish installation until every essential game file is stored.
    await cache.addAll(CORE_FILES);
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys
      .filter(key => key.startsWith("ludo-royale-offline-") && key !== CACHE_NAME)
      .map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", event => {
  const request = event.request;
  if (request.method !== "GET") return;
  const url = new URL(request.url);
  // No third-party requests are needed by the game.
  if (url.origin !== self.location.origin) return;

  if (request.mode === "navigate") {
    // Cache-first: after the first successful online load, launching the game
    // does not need a network request. A new service-worker version can update it.
    event.respondWith((async () => {
      const cached = await caches.match("./index.html");
      if (cached) return cached;
      try {
        const response = await fetch(request);
        if (response && response.ok) {
          const cache = await caches.open(CACHE_NAME);
          await cache.put("./index.html", response.clone());
        }
        return response;
      } catch (_) {
        return new Response(
          "Offline copy is not ready. Open LUDO once while connected, then try again.",
          { status: 503, headers: { "Content-Type": "text/plain; charset=utf-8" } }
        );
      }
    })());
    return;
  }

  event.respondWith((async () => {
    const cached = await caches.match(request);
    if (cached) return cached;
    try {
      const response = await fetch(request);
      if (response && response.ok) {
        const cache = await caches.open(CACHE_NAME);
        await cache.put(request, response.clone());
      }
      return response;
    } catch (_) {
      return caches.match("./index.html");
    }
  })());
});
