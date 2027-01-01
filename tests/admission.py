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
  name='Nour Test '+uuid.uuid4().hex[:6]
  def card(t):return t.locator('article').filter(has_text=name)
  async def refresh(t):
   async with t.expect_response('**/rpc/edu_inscription') as res:await t.get_by_text('Actualiser').click()
   assert (await res.value).ok
   await t.wait_for_function("!document.querySelector('button:disabled')")
  async def check(t,status):
   await card(t).locator('i').filter(has_text=status).wait_for(timeout=30000)
   print(status,flush=True)
  f=p.locator('section').filter(has_text='Ajouter un enfant')
  if not await f.locator('details[open]').count():await f.locator('summary').click()
  for k,v in dict(enfant=name,naissance='2016-06-04',niveau='6e',mere='Mère fictive',tel='0600000000').items():await f.locator('[name='+k+']').fill(v)
  await f.locator('[value=brouillon]').click()
  await check(p,'Brouillon')
  await refresh(d)
  assert not await card(d).count()
  await card(p).locator('input[type=file]').first.set_input_files(dict(name='test.pdf',mimeType='application/pdf',buffer=await p.pdf()))
  await card(p).get_by_text('Déposer',exact=True).first.click()
  await card(p).get_by_text('Télécharger',exact=True).first.wait_for()
  print('Pièce déposée',flush=True)
  await card(p).locator('details[open] button[value=envoye]').click()
  await check(p,'À contrôler')
  await refresh(d)
  for op,status in [('verifie','Vérifié'),('admis','Admis'),('inscrit','Inscrit')]:
   await card(d).locator('[name=decision]').select_option(op)
   await card(d).get_by_text('Valider la décision').click()
   await check(d,status)
   if op=='admis':
    for tab,actor,expected in [(p,'Parent fictif','Signé par le parent'),(d,'Direction fictive','Signé des deux côtés')]:
     await refresh(tab)
     await card(tab).locator('summary').filter(has_text='Contrat ·').click()
     await card(tab).locator('[name=signataire]').fill(actor)
     await card(tab).locator('[name=accord]').check()
     await card(tab).locator('form:has([name=signataire]) button').click()
     await card(tab).locator('summary').filter(has_text=expected).wait_for()
     print(expected,flush=True)
  await refresh(p)
  await check(p,'Inscrit')
  await card(p).get_by_text('Matricule',exact=True).wait_for()
  for label in ['Contrat','Certificat']:
   async with p.expect_popup() as pop:await card(p).get_by_text(label,exact=True).click()
   doc=await pop.value
   assert name in await doc.locator('body').inner_text()
   if label=='Contrat':assert 'Direction fictive' in await doc.locator('body').inner_text()
   await doc.close()
  print('Matricule, contrat et certificat OK',flush=True)
  await p.fill('#search31',name)
  assert await p.locator('article:visible').count()==1
  await p.select_option('#state31','inscrit')
  assert await p.locator('article:visible').count()==1
  await card(p).locator('form[data-action=renouveler] input').fill('1AC')
  await card(p).get_by_text('Préparer la réinscription').click()
  await card(p).filter(has_text='2028/2029').first.wait_for()
  await refresh(s)
  assert not await card(s).count()
  print('Réinscription et séparation OK',flush=True)
  for t in [d,p]:
   for w in [390,768,1440]:
    await t.set_viewport_size({'width':w,'height':844})
    assert await t.evaluate('document.documentElement.scrollWidth<=innerWidth')
  await b.close()
asyncio.run(main())
