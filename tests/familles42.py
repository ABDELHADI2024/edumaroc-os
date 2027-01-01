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
   await t.locator('button[onclick*="family42"]').first.click(timeout=60000)
   await t.wait_for_selector('#rows42',timeout=60000)
   return email.split('@')[0],t
  accounts=json.load(open(sys.argv[1]))
  pages=dict(await asyncio.gather(*(enter(k,v) for k,v in accounts.items() if k.split('@')[0] in ['direction.sale','parent.agdal','direction.agdal'])))
  p,d,s=[pages[k] for k in ('parent.agdal','direction.agdal','direction.sale')]
  for key,t in pages.items():
   for w in [390,768,1440,390]:
    await t.set_viewport_size({'width':w,'height':844})
    assert await t.evaluate('document.documentElement.scrollWidth<=innerWidth'),(key,w)
   print(key,await t.locator('#rows42 article').count(),flush=True)
  Path('evidence').mkdir(exist_ok=True)
  await p.screenshot(path='evidence/famille42.png')
  assert not await p.locator('form[data-op=modifier]').count()
  name=await p.locator('article h2').first.inner_text()
  assert not await s.locator('article').filter(has_text=name).count()
  await d.locator('article').filter(has_text=name).first.locator('button').click()
  await d.get_by_text('Nouvelle personne',exact=True).click()
  f=d.locator('form[data-op=ajouter]').first
  person='Contact fictif '+uuid.uuid4().hex[:5]
  for k,v in dict(nom=person,tel='0600000000',relation='Proche',urgence='2',motif='Recette contact urgence').items():
   await f.locator('[name='+k+']').fill(v)
  await f.locator('button').click()
  card=d.locator('article').filter(has_text=person).last
  await card.get_by_text('Non autorisé',exact=True).wait_for(timeout=45000)
  assert not await card.locator('form[data-op=remise]').count()
  print('Contact urgence sans autorisation de sortie OK',flush=True)
  await d.evaluate('window.scrollTo(0,0)')
  await d.screenshot(path='evidence/direction42.png')
  await card.get_by_text('Suspendre ce lien').click()
  sf=card.locator('[data-op=suspendre]')
  await sf.locator('textarea').fill('Fin de recette')
  await sf.locator('button').click()
  await card.get_by_text('Suspendu',exact=True).wait_for(timeout=45000)
  print('Suspension OK',flush=True)
  await p.get_by_text('Actualiser',exact=True).click()
  await p.wait_for_function("!document.querySelector('button:disabled')")
  assert person not in await p.locator('body').inner_text()
  print('Confidentialité de l’autre contact OK')
  await b.close()
asyncio.run(main())
