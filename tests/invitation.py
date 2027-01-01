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
   return email,t
  mail,pwd=next((k,v) for k,v in json.load(open(sys.argv[1])).items() if k.startswith('direction.sale'))
  _,d=await enter(mail,pwd)
  await d.get_by_text('Créer un code',exact=False).click()
  code=await d.locator('code').inner_text()
  t=await b.new_page(viewport={'width':390,'height':844})
  await t.route(url+'/**',relay)
  await t.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
  await t.fill('[name=code]',code)
  await t.click('[data-action=ouvrir] button')
  name='Test invitation '+uuid.uuid4().hex[:6]
  for k,v in dict(enfant=name,naissance='2016-06-04',niveau='6e',pere='Exemple',tel='0600000000').items():await t.fill('[name='+k+']',v)
  await t.click('[value=envoye]')
  await t.get_by_text('Demande reçue',exact=False).wait_for()
  print('Invitation envoyée',flush=True)
  await d.get_by_text('Actualiser').click()
  await d.get_by_text(name,exact=True).first.wait_for()
  await d.get_by_text('Excel · Importer',exact=False).click()
  async with d.expect_download() as x:await d.get_by_text('Exporter les dossiers').click()
  path=await (await x.value).path()
  await d.get_by_label('Ouvrir un classeur').set_input_files(path)
  await d.get_by_text('Vérifier les lignes').click()
  await d.locator('#review').get_by_text(name,exact=False).first.wait_for()
  print('Export et aperçu XLSX OK',flush=True)
  await b.close()
asyncio.run(main())
