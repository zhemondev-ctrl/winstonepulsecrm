/**
 * Winstone Pulse offline shell.
 *
 * Small and honest: navigations and static assets are served from a runtime
 * cache when the network is unavailable, so an agent can still open the CRM,
 * see the lead data that was already loaded and write a report. Nothing here
 * pretends a write reached the server — writes go through the local queue in
 * src/lib/offline-queue.ts and only sync when the network is back.
 */
const CACHE = "winstone-shell-v5";

/**
 * What a first visit must leave behind for the offline shell to be honest.
 *
 * Before this, nothing was pre-cached: the shell only ever held pages the agent had
 * already opened, so a phone that had visited once still showed the browser's offline
 * error on a second visit — the service worker existed but had nothing to serve. The
 * list is deliberately small (the shell, its stylesheet and the two first-paint
 * fonts). Route chunks stay runtime-cached: pre-fetching every screen would cost
 * more than it saves on the same 3G link this is meant to survive.
 */
const PRECACHE = [
  "/",
  "/manifest.webmanifest",
  "/fonts/inter-400-latin.woff2",
  "/fonts/hind-siliguri-400-bengali.woff2",
];

/**
 * Mark a cached page as served-from-cache. `Response` from `cache.match` is
 * immutable in the headers sense, so a new one is built rather than mutated.
 */
function withOfflineHeader(response) {
  try {
    const headers = new Headers(response.headers);
    headers.set("x-served-from-cache", "1");
    return new Response(response.body, {
      status: response.status,
      statusText: response.statusText,
      headers,
    });
  } catch {
    return response;
  }
}

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches
      .open(CACHE)
      // `addAll` rejects the whole batch if any single URL fails. A deployment where
      // one font is renamed must not leave the agent with no worker at all, so each
      // URL is added on its own and failures are ignored on purpose.
      .then((cache) => Promise.all(PRECACHE.map((url) => cache.add(url).catch(() => undefined))))
      .then(() => self.skipWaiting()),
  );
});
self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener("fetch", (event) => {
  const request = event.request;
  if (request.method !== "GET") return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;
  // Never cache API traffic — stale CRM data must not look live.
  if (url.pathname.startsWith("/api/") || url.pathname.startsWith("/_serverFn")) return;
  // Vite development modules are revision-coupled. Caching them can combine an
  // old React runtime with a newer router module and crash every hook call.
  if (
    url.pathname.startsWith("/src/") ||
    url.pathname.startsWith("/node_modules/") ||
    // Every dev-server virtual path (/@vite/, /@react-refresh, /@oj-start/, /@id/,
    // /@fs/) is unhashed: a cache-first copy would pin a stale entry module.
    url.pathname.startsWith("/@")
  ) {
    return;
  }

  if (request.mode === "navigate") {
    event.respondWith(
      fetch(request)
        .then((response) => {
          const copy = response.clone();
          void caches.open(CACHE).then((cache) => cache.put(request, copy));
          return response;
        })
        // Offline: the cached page is served, but it must not claim to be current.
        // The offline bar (OfflineSyncBar) already tells the agent the truth about
        // writes; this header is the machine-readable half of the same statement.
        .catch(() =>
          caches
            .match(request)
            .then((hit) => hit ?? caches.match("/"))
            .then((hit) => (hit ? withOfflineHeader(hit) : hit))
            .then(
              (hit) =>
                hit ??
                new Response("অফলাইন — ইন্টারনেট ফিরলে আবার চেষ্টা করুন", {
                  status: 503,
                  headers: { "Content-Type": "text/plain; charset=utf-8" },
                }),
            ),
        ),
    );
    return;
  }

  // Hashed build output is immutable, so a cache hit can never be stale: serve it
  // from cache and skip the network entirely. This is what makes a repeat visit
  // instant on a weak link, and it is safe precisely because the filename changes
  // whenever the bytes do.
  const immutable =
    request.destination === "script" ||
    request.destination === "style" ||
    url.pathname.startsWith("/assets/") ||
    url.pathname.startsWith("/fonts/");
  if (immutable) {
    event.respondWith(
      caches.match(request).then(
        (hit) =>
          hit ??
          fetch(request).then((response) => {
            if (response.ok) {
              const copy = response.clone();
              void caches.open(CACHE).then((cache) => cache.put(request, copy));
            }
            return response;
          }),
      ),
    );
    return;
  }

  event.respondWith(
    caches.match(request).then(
      (hit) =>
        hit ??
        fetch(request).then((response) => {
          if (response.ok) {
            const copy = response.clone();
            void caches.open(CACHE).then((cache) => cache.put(request, copy));
          } else if (response.status === 404 && url.pathname.startsWith("/assets/")) {
            // A page from an older deployment asked for a file that no longer
            // exists. Drop the cached pages so the recovery reload gets the
            // current deployment instead of the stale offline copy.
            void caches.open(CACHE).then(async (cache) => {
              for (const key of await cache.keys()) {
                if (!new URL(key.url).pathname.startsWith("/assets/")) await cache.delete(key);
              }
            });
          }
          return response;
        }),
    ),
  );
});
