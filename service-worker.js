/* Pocket Ledger service worker: makes the app open and work with no internet.
   Bump VERSION whenever you change index.html (or any file below) so phones pick up the update. */
const VERSION = "pocket-ledger-v10";
// The app itself: must be saved for offline use.
const APP_SHELL = ["./", "./index.html", "./manifest.webmanifest"];
// Icons: saved when present, but a missing icon never stops the app working offline.
const OPTIONAL = [
  "./icons/icon.svg",
  "./icons/icon-192.png",
  "./icons/icon-512.png",
  "./icons/icon-maskable-512.png",
  "./icons/apple-touch-icon.png",
];
const FONT_CACHE = "pocket-ledger-fonts";

self.addEventListener("install", event => {
  event.waitUntil(
    caches.open(VERSION)
      .then(cache => cache.addAll(APP_SHELL).then(() => Promise.allSettled(OPTIONAL.map(u => cache.add(u)))))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", event => {
  event.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => k !== VERSION && k !== FONT_CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", event => {
  const req = event.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);

  // Google Fonts: serve from cache, refresh in the background.
  if (url.hostname === "fonts.googleapis.com" || url.hostname === "fonts.gstatic.com") {
    event.respondWith(
      caches.open(FONT_CACHE).then(async cache => {
        const hit = await cache.match(req);
        const fresh = fetch(req).then(res => { if (res.ok || res.type === "opaque") cache.put(req, res.clone()); return res; }).catch(() => hit);
        return hit || fresh;
      })
    );
    return;
  }

  if (url.origin !== self.location.origin) return;

  // Opening the app: try the network for the newest version, fall back to the saved copy offline.
  if (req.mode === "navigate") {
    event.respondWith(
      fetch(req)
        .then(res => {
          // Only a good response for the app page itself may replace the saved copy (never a 404 or error page).
          const path = new URL(res.url || req.url).pathname;
          const isApp = path === new URL("./", self.location).pathname || path.endsWith("/index.html");
          if (res.ok && !res.redirected && isApp) { const copy = res.clone(); caches.open(VERSION).then(c => c.put("./index.html", copy)); }
          return res;
        })
        .catch(() => caches.match("./index.html"))
    );
    return;
  }

  // Everything else (icons, manifest): saved copy first.
  event.respondWith(caches.match(req).then(hit => hit || fetch(req)));
});
