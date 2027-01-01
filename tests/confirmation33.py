"""Connexion du compte de recette confirmé, sans affectation à une école."""
import asyncio,json,sys,os
from pathlib import Path
from browser22 import relay,url
from playwright.async_api import async_playwright
async def main():
 async with async_playwright() as pw:
  b=await pw.chromium.launch(executable_path=os.getenv('CHROME'))
  t=await b.new_page(viewport={'width':390,'height':844})
  await t.route(url+'/**',relay)
  await t.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
  creds=json.loads(Path(sys.argv[1]).read_text())
  for key in ['email','password']:
   await t.fill('#login [name='+key+']',creds[key])
  await t.click('#login button')
  await t.get_by_text('Adresse confirmée',exact=True).wait_for(timeout=60000)
  assert not await t.locator('article').count()
  assert await t.locator('[value=activer]').is_visible()
  print('Compte confirmé sans profil scolaire OK',flush=True)
  async with t.expect_response('**/logout?scope=local') as res:
   await t.get_by_text('Déconnexion').click()
  assert (await res.value).ok
  await b.close()
asyncio.run(main())
