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
   await t.get_by_text('Déconnexion',exact=True).wait_for(timeout=60000)
   t.set_default_timeout(45000)
   return email.split('@')[0],t
  accounts=json.load(open(sys.argv[1]))
  pages=dict(await asyncio.gather(*(enter(k,v) for k,v in accounts.items() if k.split('@')[0] in ['direction.sale','parent.agdal','direction.agdal','surveillance.agdal'])))
  p,d,s,a=[pages[k] for k in ['parent.agdal','direction.agdal','direction.sale','surveillance.agdal']]
  Path('evidence').mkdir(exist_ok=True)
  assert not await s.locator('button[onclick*="open44"]').count()
  await d.get_by_text('Modules et personnalisation').click()
  await d.get_by_text('Options de l’abonnement').click()
  await d.screenshot(path='evidence/modules.png',full_page=True)
  print('Modules et séparation OK',flush=True)
  async def health(t):
   await t.locator('button[onclick*="open44"]').first.click()
   await t.locator('article').filter(has_text='Inès Démo Santé').first.locator('button').first.click()
   await t.get_by_text('← Liste').wait_for()
  await d.get_by_text('Accueil',exact=True).first.click()
  await asyncio.gather(*(health(t) for t in (d,p,a)))
  assert not await d.get_by_text('Allergies',exact=True).count()
  await p.locator('summary').filter(has_text='Remplir la fiche').or_(p.locator('summary').filter(has_text='Mettre à jour')).first.click()
  tag='Essai '+uuid.uuid4().hex[:5]
  for k in ['allergies','traitements','precautions']:await p.fill('[name='+k+']',tag+' '+k)
  await p.get_by_text('Transmettre la fiche').click()
  await p.locator('b').filter(has_text=tag+' allergies').wait_for()
  print('Déclaration OK',flush=True)
  await p.get_by_text('Déclarer une décision').click()
  await p.fill('[name=objet]',tag)
  await p.select_option('[name=choix]','accord')
  import datetime
  await p.fill('[name=fin]',(datetime.date.today()+datetime.timedelta(days=10)).isoformat())
  await p.check('[name=confirme]')
  await p.get_by_text('Enregistrer ma décision').click()
  await p.get_by_text('Retirer cet accord').first.wait_for()
  await p.screenshot(path='evidence/sante.png',full_page=True)
  req=p.locator('article').filter(has_text=tag).filter(has_text='Retirer cet accord').first
  await req.get_by_text('Retirer cet accord').click()
  await p.locator('article').filter(has_text=tag).get_by_text('Retiré',exact=True).first.wait_for()
  print('Accord puis retrait OK',flush=True)
  await a.get_by_text('Actualiser').click()
  await a.get_by_text(tag+' allergies',exact=True).wait_for()
  await a.get_by_text('Consigner un incident').click()
  for k in ['lieu','faits','actions']:await a.fill('[name='+k+']',tag+' '+k)
  await a.get_by_text('Enregistrer l’incident').click()
  evt=a.locator('article').filter(has_text=tag+' faits').last
  await evt.locator('textarea').fill('Fin de la simulation')
  await evt.get_by_text('Clore l’incident').click()
  await evt.get_by_text('Clos',exact=True).wait_for()
  print('Incident clos OK',flush=True)
  for t in [d,p,a]:
   for w in [390,768,1440]:
    await t.set_viewport_size({'width':w,'height':844})
    assert await t.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
  for t in (p,a):
   await t.get_by_text('Accueil',exact=True).first.click()
   await t.get_by_text('Demandes personnalisées',exact=True).first.click()
   await t.locator('h1').wait_for()
  await p.get_by_text('Demande de document',exact=True).first.click()
  await p.select_option('[name=r0]','Attestation')
  await p.fill('[name=r1]',tag)
  await p.get_by_text('Envoyer',exact=True).first.click()
  await p.get_by_text(tag,exact=True).first.wait_for()
  await a.get_by_text('Actualiser').click()
  card=a.locator('article').filter(has_text=tag).last
  await card.locator('[name=motif]').fill('Vérifié')
  await card.get_by_text('Valider',exact=True).click()
  await card.wait_for(state='detached')
  await p.get_by_text('Actualiser').click()
  await p.locator('article').filter(has_text=tag).get_by_text('validée',exact=True).wait_for()
  print('Demande et validation OK',flush=True)
  await b.close()
asyncio.run(main())
