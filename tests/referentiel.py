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
   await t.locator('button[onclick*="directory41"]').first.click(timeout=60000)
   await t.wait_for_selector('#results41',timeout=60000)
   return email.split('@')[0],t
  accounts=json.load(open(sys.argv[1]))
  pages=dict(await asyncio.gather(*(enter(k,v) for k,v in accounts.items() if k.split('@')[0] in ['direction.sale','parent.agdal','direction.agdal','eleve.agdal','enseignant.agdal'])))
  p,d,s=[pages[k] for k in ('parent.agdal','direction.agdal','direction.sale')]
  for key,t in pages.items():
   for w in [390,768,1440,390]:
    await t.set_viewport_size({'width':w,'height':844})
    assert await t.evaluate('document.documentElement.scrollWidth<=innerWidth'),(key,w)
   print(key,await t.locator('#results41 article').count(),flush=True)
  Path('evidence').mkdir(exist_ok=True)
  await p.screenshot(path='evidence/parent41.png')
  first=p.locator('#results41 article').filter(has_text='6e A').first
  matricule=(await first.locator('small').inner_text()).strip()
  assert not await s.locator('#results41').get_by_text(matricule,exact=True).count()
  await first.locator('button').click()
  for title in ['Identité','Famille','Scolarité','Documents','Finances','Historique','Vue générale']:
   await p.locator('.scroll41').get_by_text(title,exact=True).click()
   assert await p.evaluate('document.documentElement.scrollWidth<=innerWidth'),title
  await p.screenshot(path='evidence/fiche41.png')
  async with p.expect_popup() as pop:await p.get_by_text('Carte scolaire',exact=True).click()
  doc=await pop.value
  assert matricule in await doc.locator('body').inner_text()
  await doc.close()
  print('Fiche, carte et onglets OK',flush=True)
  await p.locator('.scroll41').get_by_text('Corrections').click()
  tag='Recette '+uuid.uuid4().hex[:6]
  await p.select_option('select[name=champ]','lieu')
  await p.fill('[name=valeur]','Rabat')
  await p.fill('[name=motif]',tag)
  await p.get_by_text('Transmettre la demande').click()
  await p.get_by_text(tag,exact=True).wait_for(timeout=45000)
  await d.get_by_text('Actualiser',exact=True).click()
  await d.locator('#results41 article').filter(has_text=matricule).get_by_text('Correction en attente').wait_for(timeout=45000)
  await d.fill('#q41',matricule)
  async with d.expect_download() as dl:await d.get_by_text('Exporter la sélection').click()
  import zipfile
  assert matricule.encode() in zipfile.ZipFile(await (await dl.value).path()).read('xl/worksheets/sheet1.xml')
  await d.locator('#results41 article').filter(has_text=matricule).first.locator('button').click()
  await d.locator('.scroll41').get_by_text('Corrections').click()
  req=d.locator('section').filter(has_text=tag).last
  await req.locator('textarea').fill('Lieu vérifié sur dossier fictif')
  await req.get_by_text('Accepter').click()
  await req.wait_for(state='detached',timeout=45000)
  await p.get_by_text('Actualiser').click()
  await p.get_by_text(tag,exact=True).wait_for(state='detached',timeout=45000)
  await p.locator('.scroll41').get_by_text('Identité').click()
  await p.get_by_text('Rabat',exact=True).first.wait_for()
  print('Export et correction parent vers direction OK')
  await b.close()
asyncio.run(main())
