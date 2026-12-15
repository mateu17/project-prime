const PREFIX='prime62-'+self.registration.scope+'-', CACHE=PREFIX+'v1'
const ASSETS=['./','./index.html','./manifest.json','./icon-180.png','./icon-192.png','./icon-512.png']
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(ASSETS)).then(()=>self.skipWaiting())))
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith(PREFIX)&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())))
self.addEventListener('fetch',e=>{
 if(e.request.method!=='GET'||!e.request.url.startsWith(self.registration.scope))return
 e.respondWith(caches.open(CACHE).then(async c=>{
  try{const r=await fetch(e.request)
   if(r.ok&&e.request.mode==='navigate'&&r.headers.get('content-type')?.includes('text/html')&&['./','./index.html'].some(p=>new URL(p,self.registration.scope).pathname===new URL(e.request.url).pathname))await c.put('./index.html',r.clone())
   return r
  }catch{return (await c.match(e.request.mode==='navigate'?'./index.html':e.request))||Response.error()}
 }))
})
