const CACHE_NAME = 'shu-ch1-web-deaf6da641';
const SHELL_URLS = ['./index.html', './manifest.webmanifest', './icon-192.png', './apple-touch-icon.png'];
self.addEventListener('install', (event) => {
	event.waitUntil(
		caches.open(CACHE_NAME).then((c) => c.addAll(SHELL_URLS)).catch(() => {}).then(() => self.skipWaiting())
	);
});
self.addEventListener('activate', (event) => {
	event.waitUntil(
		caches.keys().then((keys) => Promise.all(
			keys.filter((k) => k.startsWith('shu-ch1-') && k !== CACHE_NAME).map((k) => caches.delete(k))
		)).then(() => self.clients.claim())
	);
});
self.addEventListener('fetch', (event) => {
	const req = event.request;
	if (req.method !== 'GET') return;
	const url = new URL(req.url);
	if (url.origin !== location.origin) return;
	// Skip giant on-demand city packs in SW CacheStorage to avoid iOS Safari 50MB quota eviction.
	if (/(chengdu|hangzhou)\.pck$/i.test(url.pathname)) return;
	// Skip external streaming voice packs, OST/foley audio streams, and audition demo from SW CacheStorage.
	if (url.pathname.includes('/voices/') || url.pathname.includes('/audio_stream/') || url.pathname.includes('/tts_demo/')) return;
	if (url.pathname.endsWith('/') || url.pathname.endsWith('.html')) {
		event.respondWith(
			fetch(req).then((resp) => {
				if (resp && resp.ok && resp.type === 'basic') {
					const cp = resp.clone();
					caches.open(CACHE_NAME).then((c) => c.put(req, cp)).catch(() => {});
				}
				return resp;
			}).catch(() => caches.match(req))
		);
		return;
	}
	if (/\.(wasm|pck|js|png|jpg|webp|svg|webmanifest)$/.test(url.pathname)) {
		// Cache-First for content-hashed build assets (index.wasm?v=hash, index.pck?v=hash, index.js?v=hash, sword_arts.pck?v=ver).
		event.respondWith(
			caches.open(CACHE_NAME).then((c) => c.match(req).then((hit) => {
				if (hit) return hit;
				return fetch(req).then((resp) => {
					if (resp && resp.ok && resp.type === 'basic') {
						c.put(req, resp.clone()).catch(() => {});
					}
					return resp;
				});
			}))
		);
	}
});
