"""Playwright, données fictives uniquement. Relais HTTPS pour environnement à proxy."""
import asyncio, json,sys,urllib.request as u,urllib.error,os
from pathlib import Path
from playwright.async_api import async_playwright
url=json.loads(Path('supabase/config.json').read_text())['url']
def forward(path,method,body,headers):
 req=u.Request(path,method=method,data=body,headers={k:v for k,v in headers.items() if k in ['apikey','authorization','content-type']})
 try:r=u.urlopen(req,timeout=35)
 except urllib.error.HTTPError as e:r=e
 with r:return r.status,r.read(),r.headers.get_content_type()
async def relay(route):
 r=route.request
 if r.method=='OPTIONS':code,body,mime=204,b'','text/plain'
 else:code,body,mime=await asyncio.to_thread(forward,r.url,r.method,r.post_data_buffer,await r.all_headers())
 if code>=400:print(r.method,r.url.split('/')[3],code,flush=True)
 await route.fulfill(status=code,body=body,content_type=mime,headers={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Headers':'* , authorization, apikey, content-type','Access-Control-Allow-Methods':'GET,POST,OPTIONS'})
async def main():
 Path('evidence').mkdir(exist_ok=True)
 async with async_playwright() as pw:
  browser=await pw.chromium.launch(executable_path=os.getenv('CHROME'))
  async def enter(email,password):
   key=email.split('@')[0]
   t=await browser.new_page(viewport={'width':390,'height':844})
   await t.route(url+'/**',relay)
   t.on('pageerror',lambda e:print(str(e)[:100]))
   await t.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
   await t.fill('[name=email]',email)
   await t.fill('[name=password]',password)
   await t.click('form button')
   await t.wait_for_selector('text=Déconnexion',timeout=45000)
   for w in [390,768,1440,390]:
    await t.set_viewport_size({'width':w,'height':844})
    assert await t.evaluate('document.documentElement.scrollWidth<=innerWidth'),(w,key)
   print(key,'OK',flush=True)
   return key,t
  pages=dict(await asyncio.gather(*(enter(k,v) for k,v in json.load(open(sys.argv[1])).items())))
  p,s,t=[pages[k+'.agdal'] for k in ['parent','surveillance','enseignant']]
  for page in pages.values():
   if page not in (p,s,t):await page.close()
  async def click(page,name):await page.get_by_text(name,exact=True).first.click()
  await click(t,'Faire l’appel')
  import datetime
  day=str(datetime.date(2027,2,1)+datetime.timedelta(days=int(sys.argv[2])))
  await t.fill('[name=jour]',day)
  for i,v in enumerate(['60','0','0'],1):await t.select_option('[name=s%d]'%i,v)
  await click(t,'Transmettre à la vie scolaire')
  await t.wait_for_selector('h1:text("Registre")')
  date=day[8:]+'/'+day[5:7]+'/'+day[:4]
  async def act(page,op,msg,expected,file=False):
   await click(page,'Registre')
   a=page.locator('article').filter(has_text=date).first
   if op=='justifier':await a.locator('i').filter(has_text='À justifier' if file else ('Complément demandé' if msg=='Trajet école' else 'Refusé')).wait_for(timeout=40000)
   await a.locator('option[value='+op+']').wait_for(state='attached',timeout=40000)
   await a.locator('select').select_option(op)
   await a.locator('textarea').fill(msg)
   if op=='rectifier':await a.locator('[name=minutes]').fill('15')
   if file:await a.locator('input[type=file]').set_input_files(dict(name='test.pdf',mimeType='application/pdf',buffer=pdf))
   await a.locator('form button').click()
   await a.get_by_text(expected,exact=True).wait_for(timeout=40000)
   print(op,'OK',flush=True)
  await act(t,'corriger','Retard fictif','Correction demandée')
  await act(s,'rectifier','Correction validée','Décision')
  await act(s,'confirmer','','À justifier')
  pdf=await t.pdf()
  await act(p,'justifier','Transport fictif','En cours d’examen',True)
  await p.screenshot(path='evidence/parent.png')
  await click(s,'Registre')
  async with s.expect_download(timeout=40000) as dl:
   await s.locator('article').filter(has_text=date).get_by_text('Télécharger le justificatif').click(timeout=40000)
  assert (await (await dl.value).path()).read_bytes()==pdf
  print('PDF identique',flush=True)
  await act(s,'completer','Précisez le motif','Complément demandé')
  await act(p,'justifier','Trajet école','En cours d’examen')
  await act(s,'refuser','Précision insuffisante','Refusé')
  await act(p,'justifier','Bus fictif en retard','En cours d’examen')
  await act(s,'accepter','','Justifié')
  await click(p,'Registre')
  await p.locator('article').filter(has_text=date).get_by_text('Justifié').wait_for()
  await p.screenshot(path='evidence/decision.png')
  await browser.close()
if __name__=='__main__':asyncio.run(main())
