from browser22 import relay,url
from playwright.async_api import async_playwright
import os,asyncio,sys,json,uuid
from pathlib import Path
async def main():
 async with async_playwright() as pw:
  b=await pw.chromium.launch(executable_path=os.getenv('CHROME'))
  async def enter(email,pwd):
   t=await b.new_page(viewport={'width':390,'height':844})
   await t.route(url+'/**',relay)
   t.on('dialog',lambda d:d.accept())
   await t.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
   await t.fill('[name=email]',email)
   await t.fill('[name=password]',pwd)
   await t.click('form button')
   await t.get_by_text('Préinscriptions',exact=True).click()
   await t.locator('h1').wait_for()
   return email.split('@')[0],t
  pages=dict(await asyncio.gather(*(enter(k,v) for k,v in json.load(open(sys.argv[1])).items() if k.split('@')[0] in ['parent.agdal','direction.agdal','direction.sale'])))
  p,d,s=[pages[k] for k in ['parent.agdal','direction.agdal','direction.sale']]
  name='Nour Test '+uuid.uuid4().hex[:5]
  def card(t):return t.locator('article').filter(has_text=name)
  async def refresh(t):
   async with t.expect_response('**/rpc/edu_candidature') as res:await t.get_by_text('Actualiser').click()
   await (await res.value).finished()
   await t.wait_for_function("!document.querySelector('button:disabled')")
  if not await p.locator('details[open]').count():await p.click('summary')
  await p.fill('details [name=enfant]',name)
  await p.fill('details [name=naissance]','2015-04-15')
  await p.select_option('details select','6e')
  await p.click('details button[value=brouillon]')
  await card(p).get_by_text('Brouillon',exact=True).wait_for()
  await refresh(d)
  assert not await card(d).count()
  print('Brouillon privé OK',flush=True)
  for op in ['complement','admis']:
   if op=='admis':await card(p).locator('select').select_option('1AC')
   await card(p).locator('button[value=envoye]').click()
   await card(p).get_by_text('En examen').wait_for()
   await refresh(d)
   await card(d).locator('select').select_option(op)
   await card(d).locator('textarea').fill('Vérifiez le niveau' if op=='complement' else 'Bienvenue')
   await card(d).locator('button').click()
   status='Admis' if op=='admis' else 'À compléter'
   await card(d).get_by_text(status).wait_for()
   await refresh(p)
   await card(p).get_by_text(status).wait_for()
   print(status,'OK',flush=True)
  await refresh(s)
  assert not await card(s).count()
  assert await p.evaluate('document.documentElement.scrollWidth<=innerWidth')
  Path('evidence').mkdir(exist_ok=True)
  await p.screenshot(path='evidence/admission.png',full_page=True)
  print('Salé séparé OK')
  await b.close()
asyncio.run(main())
