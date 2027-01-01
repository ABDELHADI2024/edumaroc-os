// EduMaroc OS · Service Worker V14 · PWA limité (pas de cache de dossiers sensibles)
const CACHE='edumaroc-v14'
const ASSETS=['/','manifest.json','icon-192.png','icon-512.png']
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(ASSETS)))})
self.addEventListener('fetch',e=>{
  const url=new URL(e.request.url)
  if(url.origin!==location.origin)return
  e.respondWith(caches.match(e.request).then(r=>r||fetch(e.request).catch(()=>new Response('Hors ligne · EduMaroc OS',{status:503}))))
})
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k!==CACHE).map(k=>caches.delete(k)))))})
// Pas de push, pas de synchronisation de dossiers médicaux/financiers hors ligne.
