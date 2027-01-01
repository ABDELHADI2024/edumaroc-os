"""Recette DEV. Utiliser seulement le compte fictif Lina."""
from browser22 import relay,url
from pathlib import Path
from playwright.async_api import async_playwright
import sys,os,json,asyncio,uuid,datetime
async def main():
 async with async_playwright() as pw:
  b=await pw.chromium.launch(executable_path=os.getenv('CHROME'))
  async def enter(email,pwd):
   page=await b.new_page(viewport={'width':390,'height':844})
   page.set_default_timeout(60000)
   await page.route(url+'/**',relay)
   page.on('dialog',lambda d:d.accept())
   page.on('pageerror',lambda err:print(str(err)[:130],flush=True))
   await page.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
   await page.fill('[name=email]',email)
   await page.fill('[name=password]',pwd)
   await page.click('form button')
   await page.get_by_text('Déconnexion',exact=True).wait_for()
   return email.split('@')[0],page
  names=['direction.agdal','parent.agdal','eleve.agdal','direction.sale']
  accounts=json.load(open(sys.argv[1]))
  pages=dict(await asyncio.gather(*(enter(k,v) for k,v in accounts.items() if k.split('@')[0] in names)))
  d,p,e,s=[pages[k] for k in names]
  async def click(t,a):
   await t.get_by_text(a,exact=True).first.click()
  async def docs(t):
   await click(t,{p:'Documents de mes enfants',e:'Mes documents'}.get(t,'Documents et archivage'))
   await t.locator('h1').filter(has_text='Documents').wait_for()
  async def child(t):
   opt=t.locator('[name=enfant] option').filter(has_text='Lina Amrani').first
   await t.select_option('[name=enfant]',await opt.get_attribute('value'))
  async def widths(t):
   for w in [390,768,1440,390]:
    await t.set_viewport_size({'width':w,'height':844})
    assert await t.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
  Path('evidence').mkdir(exist_ok=True)
  try:
   await docs(d)
   await child(d)
   tag='Attestation '+uuid.uuid4().hex[:6]
   await d.fill('[name=titre]',tag)
   sample={'name':'Test.pdf','mimeType':'application/pdf','buffer':b'%PDF-1.4\n% Document de test\n%%EOF'}
   await d.locator('[name=fichier]').first.set_input_files(sample)
   await click(d,'Déposer en brouillon')
   card=d.locator('article').filter(has_text=tag)
   await click(card,'Ajouter une version')
   await card.locator('[name=fichier]').set_input_files(sample)
   await click(card,'Déposer la version')
   await card.get_by_text('Télécharger v2',exact=False).wait_for()
   print('Dépôt et v2 OK',flush=True)
   await click(card,'Publier')
   await card.get_by_text('Publié',exact=True).wait_for()
   await asyncio.gather(*(docs(t) for t in [p,e,s]))
   assert not await s.get_by_text(tag).count()
   for t in [p,e]:
    c=t.locator('article').filter(has_text=tag)
    await c.wait_for()
    assert await c.locator('button').count()==1
    async with t.expect_download() as down:await c.locator('button').first.click()
    assert (await (await down.value).path()).read_bytes()==sample['buffer']
    await widths(t)
   await p.screenshot(path='evidence/parent47.png',full_page=True)
   print('P24 E32 téléchargement et isolation OK',flush=True)
   for act,etat in [('Archiver','Archivé'),('Mettre à la corbeille','Corbeille'),('Restaurer en brouillon','Brouillon')]:
    await click(card,act)
    await card.get_by_text(etat,exact=True).wait_for()
   await click(e,'Actualiser')
   await e.get_by_text(tag).wait_for(state='detached')
   print('Archive, corbeille et restauration OK',flush=True)
   await click(d,'Accueil')
   await click(d,'Doublons et fusion')
   await d.get_by_text('Comparaison des dossiers').wait_for()
   await widths(d)
   async def trans(t):
    await click(t,'Accueil')
    await click(t,'Transferts')
    await t.get_by_text('Suivi et notifications').wait_for()
   await asyncio.gather(*(trans(t) for t in [d,p,s,e]))
   await child(p)
   await p.select_option('[name=destination]','sale')
   await p.fill('[name=depart]',(datetime.date.today()+datetime.timedelta(days=1)).isoformat())
   await p.fill('form:has([name=accord]) [name=motif]',tag)
   await p.check('[name=accord]')
   await click(p,'Envoyer la demande')
   await p.locator('article').filter(has_text=tag).wait_for()
   for t,act,status in [(d,'Transmettre','transmis'),(s,'Accepter','accepté'),(d,'Valider la sortie','validé'),(p,'Annuler','annulé')]:
    await click(t,'Actualiser')
    c=t.locator('article').filter(has_text=tag)
    if t==p and await t.locator('h1').inner_text()=='Transferts':await c.get_by_text('validé',exact=True).first.wait_for()
    await c.get_by_text(act,exact=True).wait_for()
    await c.locator('[name=motif]').fill('Recette')
    await click(c,act)
    await c.get_by_text(status,exact=True).first.wait_for()
    await widths(t)
    if t==s:await t.screenshot(path='evidence/trans47.png',full_page=True)
   await click(e,'Actualiser')
   await e.get_by_text('annulé',exact=True).first.wait_for()
   print('Transfert Agdal Salé et suivi OK',flush=True)
  except Exception:
   for t in [d,p,e,s]:print('Écran',await t.locator('#toast').inner_text(),(await t.locator('#screen').inner_text())[:70],flush=True)
   raise
  finally:await b.close()
asyncio.run(main())
