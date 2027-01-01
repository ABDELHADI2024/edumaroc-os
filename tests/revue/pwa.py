from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
from threading import Thread
from pathlib import Path
from playwright.sync_api import sync_playwright
from tempfile import TemporaryDirectory
from functools import partial
import shutil,os
with TemporaryDirectory() as temp:
 root=Path(temp)/'test'
 root.mkdir()
 for f in ('EduMaroc-Connecte.html','service-worker.js','manifest.json','edu-icon.svg'):shutil.copy(f,root)
 server=ThreadingHTTPServer(('127.0.0.1',0),partial(SimpleHTTPRequestHandler,directory=temp))
 Thread(target=server.serve_forever,daemon=True).start()
 try:
  with sync_playwright() as pw:
   b=pw.chromium.launch(executable_path=os.getenv('CHROME'))
   ctx=b.new_context()
   p=ctx.new_page()
   p.goto('http://127.0.0.1:%s/test/EduMaroc-Connecte.html'%server.server_port)
   p.wait_for_function('navigator.serviceWorker.controller!==null',timeout=10000)
   print(b.version,p.evaluate("async()=> (await (await caches.open((await caches.keys())[0])).keys()).map(x=>new URL(x.url).pathname)"))
   ctx.set_offline(True)
   p.reload()
   p.locator('#login').wait_for()
   assert not p.locator('article').count()
   print('PASS coque hors ligne sans dossier')
   b.close()
 finally:server.shutdown()
