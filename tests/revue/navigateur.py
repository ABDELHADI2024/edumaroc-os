"""Chromium réel, Auth et transport HTTP simulés, RPC exécutées sur PostgreSQL natif ou WASM."""
from pathlib import Path
import asyncio,os,json,subprocess
from playwright.async_api import async_playwright
db=subprocess.Popen(['node','tests/revue/controle.mjs','--bridge'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
for s in db.stdout:
 print(s.strip(),flush=True)
 if s.strip()=='READY':break
else:raise Exception('base indisponible')
base=json.loads(Path('supabase/config.json').read_text())['url']
errors=[]
async def bridge(route):
 req=route.request
 if not req.url.startswith(base+'/'):return await route.abort()
 headers={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Methods':'POST,GET,OPTIONS','Access-Control-Allow-Headers':'authorization,apikey,content-type'}
 status=200
 if req.method=='OPTIONS':out={}
 elif '/auth/v1/token' in req.url:
  id=req.post_data_json['email'].split('@')[0]
  out={'access_token':id,'user':{'id':id}}
 elif '/rest/v1/rpc/' in req.url:
  x=req.post_data_json
  id=req.headers['authorization'].split()[-1]
  fn=req.url.split('/')[-1]
  db.stdin.write(json.dumps(dict(id=id,fn=fn,op=x.get('op','lire'),payload=x if fn=='edu_dossiers' else x.get('payload',{})))+'\n')
  db.stdin.flush()
  r=json.loads(db.stdout.readline())
  if 'error' in r:
   print('RPC ERROR',id,fn,r,flush=True);errors.append(fn);status=400;out={'code':r['code'],'message':r['error']}
  else:out=r['result']
 else:out={}
 await route.fulfill(json=out,status=status,headers=headers)
async def main():
 Path('evidence').mkdir(exist_ok=True)
 async with async_playwright() as pw:
  b=await pw.chromium.launch(executable_path=os.getenv('CHROME'))
  for profile,steps in [('agdal-direction',['audit','organisation','affectations','planning','cours','notes','finance','communication','services','rh','config']),('agdal-parent',['planning','cours','notes','finance','communication','services']),('agdal-eleve',['planning','cours','notes','communication','services']),('agdal-enseignant',['planning','cours','notes']),('sale-direction',['planning','finance']),('plateforme',['saas'])]:
   t=await b.new_page(viewport={'width':390,'height':844})
   t.set_default_timeout(3500)
   await t.route('https://**/*',bridge)
   t.on('pageerror',lambda err:errors.append(str(err)))
   await t.goto(Path('EduMaroc-Connecte.html').resolve().as_uri())
   await t.fill('[name=email]',profile+'@example.invalid')
   await t.fill('[name=password]','fictif-local')
   await t.click('#login button')
   await t.wait_for_function('!locked')
   for mode in steps:
    try:
     if mode!='saas':
      await t.get_by_text('Accueil',exact=True).first.click()
      x={'organisation':51,'affectations':52,'planning':53,'cours':6,'notes':7,'finance':8,'communication':9,'services':10,'rh':11,'config':12}
      sel='button[onclick*="page'+str(x[mode])+'()"]' if mode!='audit' else 'button[onclick*="audit"]'
      await t.locator(sel).first.click()
     await t.wait_for_function('!locked')
     assert await t.evaluate('view')==mode,(mode,await t.evaluate('view'),await t.locator('#toast').inner_text())
     if mode=='audit':
      await t.select_option('[name=identite]',index=1)
      await t.click('button[value=detail]')
      await t.wait_for_function('!locked')
      await t.get_by_text('Mandats par enfant').wait_for()
     if mode=='organisation':
      f=t.locator('form:has(input[name=liste][value=matiere]):has(button[value=ajouter])').first
      for k,v in [('code','FR'),('libelle','Français'),('motif','Essai navigateur')]:await f.locator('[name='+k+']').fill(v)
      await f.locator('button[value=ajouter]').click()
      await t.wait_for_function('!locked')
      assert 'Français' in await t.locator('#screen').inner_text()
     if mode=='planning':
      assert ('MATH' in await t.locator('#screen').inner_text())==(profile!='sale-direction')
     for w in [360,390,768,1440,390]:
      await t.set_viewport_size({'width':w,'height':844})
      assert await t.evaluate('document.documentElement.scrollWidth<=innerWidth'),w
     if (profile,mode) in [('agdal-parent','planning'),('agdal-eleve','notes'),('agdal-direction','audit'),('plateforme','saas')]:await t.screenshot(path='evidence/'+mode+'15.png',full_page=True)
     print('WEB OK',profile,mode,flush=True)
    except Exception as e:
     errors.append((profile,mode,str(e)[:120]));print('WEB FAIL',errors[-1],flush=True)
   await t.close()
  await b.close()
try:asyncio.run(main())
finally:
 db.stdin.close()
 print('ERREURS',errors,flush=True)
assert db.wait()==0 and not errors
