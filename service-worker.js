// Cache propre au chemin de cette installation. Jamais de requête Auth ou RPC.
const prefix='edumaroc-'+self.registration.scope+'-'
const cacheName=prefix+'revue-1'
const shell=['EduMaroc-Connecte.html','manifest.json','edu-icon.svg'].map(x=>new URL(x,self.registration.scope).href)
self.addEventListener('install',e=>e.waitUntil(caches.open(cacheName).then(c=>c.addAll(shell))))
self.addEventListener('activate',e=>e.waitUntil((async()=>{
 for(const k of await caches.keys())if(k.startsWith(prefix)&&k!==cacheName)await caches.delete(k)
 await self.clients.claim()
})()))
self.addEventListener('fetch',e=>{
 const req=e.request
 if(req.method!=='GET'||!shell.includes(req.url)||req.headers.has('authorization'))return
 e.respondWith((async()=>{
  const cache=await caches.open(cacheName)
  try{
   const res=await fetch(req)
   if(res.ok&&res.type==='basic'&&!res.redirected&&!/no-store|private/i.test(res.headers.get('cache-control')||''))await cache.put(req,res.clone())
   return res
  }catch{
   return await cache.match(req)||new Response('Connexion nécessaire',{status:503})
  }
 })())
})
