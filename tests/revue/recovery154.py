import asyncio, os
from pathlib import Path
from playwright.async_api import async_playwright
async def main():
 async with async_playwright() as pw:
  b=await pw.chromium.launch(executable_path=os.getenv('CHROME'))
  for width in [360,1440]:
   t=await b.new_page(viewport=dict(width=width,height=850),service_workers='block')
   calls=[]
   async def handle(route):
    r=route.request
    if r.resource_type=='document':return await route.fulfill(body=Path('EduMaroc-Connecte.html').read_text(),content_type='text/html')
    if r.method!='OPTIONS':calls.append((r.method,r.url.split('?')[0]))
    await route.fulfill(json={},headers={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Methods':'POST,PUT,OPTIONS','Access-Control-Allow-Headers':'apikey,authorization,content-type'})
   await t.route('**/*',handle)
   await t.goto('https://test.invalid/app')
   await t.get_by_text('Mot de passe oublié ?').click()
   await t.fill('#recover154 input','qa@example.invalid')
   await t.click('#recover154 button')
   await t.get_by_text('Si ce compte existe',exact=False).wait_for(timeout=3000)
   assert any(x.endswith('/recover') for _,x in calls)
   await t.goto('https://test.invalid/reset#type=recovery&access_token=fictif')
   assert '#' not in t.url
   await t.fill('#reset154 [name=password]','exemple-fictif-154')
   await t.fill('#reset154 [name=confirm]','incorrect')
   await t.click('#reset154 button')
   assert not any(m=='PUT' for m,x in calls)
   await t.fill('#reset154 [name=confirm]','exemple-fictif-154')
   await t.click('#reset154 button')
   await t.get_by_text('Mot de passe modifié',exact=False).wait_for(timeout=3000)
   assert any(m=='PUT' and x.endswith('/user') for m,x in calls) and any(x.endswith('/logout') for m,x in calls)
   print('PASS recovery simulated',width)
   await t.close()
  await b.close()
asyncio.run(main())
