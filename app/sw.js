// Client Desk service worker: lets the app open offline and picks up new versions automatically.
// Bump VERSION whenever app files change so phones and computers fetch the update.
const VERSION = 'cd-2026-12-15-1';
const SHELL = ['./', './index.html', './config.js', './manifest.webmanifest', './icon.png', './icon-192.png', './icon-512.png'];
self.addEventListener('install', e => { e.waitUntil(caches.open(VERSION).then(c => c.addAll(SHELL))); self.skipWaiting(); });
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== VERSION).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET' || u.origin !== location.origin) return; // never touch Google sign-in or Drive traffic
  if (u.pathname.includes('/lib/')) { // big PDF library: cache first
    e.respondWith(caches.match(e.request).then(r => r || fetch(e.request).then(res => { const c = res.clone(); caches.open(VERSION).then(x => x.put(e.request, c)); return res; })));
    return;
  }
  // app files: network first (and skip the browser's 10-minute cache) so updates show up, cache when offline
  e.respondWith(fetch(e.request.url, { cache: 'no-cache' }).then(res => { const c = res.clone(); caches.open(VERSION).then(x => x.put(e.request, c)); return res; }).catch(() => caches.match(e.request).then(r => r || caches.match('./index.html'))));
});
