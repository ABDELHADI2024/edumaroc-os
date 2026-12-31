"""Recette de développement. Crée une séance fictive sur Agdal."""
import concurrent.futures as futures, json,sys,urllib.request as u,urllib.error,datetime
from pathlib import Path
config=json.loads(Path("supabase/config.json").read_text())
def post(path,body,token=None):
 h={'apikey':config['key'],'Content-Type':'application/json'}
 if token:h['Authorization']='Bearer '+token
 try:
  with u.urlopen(u.Request(config['url']+path,data=json.dumps(body).encode(),headers=h),timeout=45) as r:return (r.status,json.loads(r.read()))
 except urllib.error.HTTPError as ex:return ex.code,json.loads(ex.read())
def login(pair):
 email,password=pair
 code,d=post('/auth/v1/token?grant_type=password',{'email':email,'password':password})
 assert code==200,(email,code,d.get('error_code'))
 return email.split('@')[0],d['access_token']
def rpc(key,op='lire',**kw):
 code,x=post('/rest/v1/rpc/edu_assiduite',{'op':op,'payload':kw},tokens[key])
 assert code==200,(code,x.get('message'),key,op)
 assert x['role']+'.'+x['site']==key
 return x
if __name__=='__main__':
 with futures.ThreadPoolExecutor(4) as pool:
  tokens=dict(pool.map(login,json.load(open(sys.argv[1])).items()))
  print('Sessions',len(tokens),flush=True)
  start=dict(zip(tokens,pool.map(rpc,tokens)))
  assert len(start)==10
  for k,x in start.items(): assert len(x['eleves'])==(1 if x['role'] in ['parent','eleve'] else 3)
  print('10 profils et périmètres OK',flush=True)
  used={(x['jour'],x['heure']) for x in start['enseignant.agdal']['lignes']}
  day,h=next((str(datetime.date(2027,1,4)+datetime.timedelta(days=n)),h) for n in range(140) if n%7<5 for h in (10,11,14,15,8) if (str(datetime.date(2027,1,4)+datetime.timedelta(days=n)),h) not in used)
  def find(x):return next((a for a in x['lignes'] if a['jour']==day and a['heure']==h and a['numero']==1),None)
  s='surveillance.agdal';p='parent.agdal'
  rpc('enseignant.agdal','appel',jour=day,heure=h,lignes={'1':60,'2':0,'3':0})
  assert not find(rpc(p))
  row=find(rpc(s))
  assert row['etat']=='controle'
  print('Appel et contrôle avant publication OK',day,h,flush=True)
  a=find(rpc(s,'confirmer',id=row['id'],version=row['version']))
  assert find(rpc(p))['etat']=='attente'
  b=find(rpc(p,'justifier',id=a['id'],version=a['version'],texte='Transport fictif — recette V2.1'))
  assert find(rpc(s))['texte']==b['texte'] and b['etat']=='depose'
  c=find(rpc(s,'accepter',id=b['id'],version=b['version']))
  assert c['etat']=='accepte'
  final=dict(zip(tokens,pool.map(rpc,tokens)))
  for k,x in final.items():
   if k.endswith('.sale'): assert x==start[k]
   else:
    r=find(x);assert r['etat']=='accepte'
    if x['role'] not in ('parent','surveillance'):assert 'texte' not in r and 'reponse' not in r
  print('Dossier',c['id'],'validé. 5 vues Agdal et 5 vues Salé OK',flush=True)
