import online as api
import json,sys,concurrent.futures
with concurrent.futures.ThreadPoolExecutor(4) as pool:
 api.tokens=dict(pool.map(api.login,json.load(open(sys.argv[1])).items()))
 rpc=api.rpc
 t,s,p='enseignant.agdal','surveillance.agdal','parent.agdal'
 sale=[k for k in api.tokens if k.endswith('.sale')]
 before=list(pool.map(rpc,sale))
 used={x['jour'] for x in rpc(t)['lignes']}
 day=next('2027-03-%02d'%d for d in [1,2,3,4,5,8,9,10,11,12] if '2027-03-%02d'%d not in used)
 args=dict(jour=day,heure=8,lignes={'1':12,'2':0,'3':0})
 r=rpc(t,'appel',**args)
 assert not any(x['jour']==day for x in rpc(p)['lignes'])
 code,res=api.post('/rest/v1/rpc/edu_assiduite',dict(op='appel',payload=args),api.tokens[t])
 assert code==400 and res['message']=='Appel déjà transmis'
 print('Doublon refusé',flush=True)
 x=next(x for x in r['lignes'] if x['jour']==day and x['numero']==1)
 rpc(s,'confirmer',id=x['id'],version=1)
 rpc(s,'annuler',id=x['id'],version=2,texte='Séance fictive annulée')
 assert any(y['id']==x['id'] and y['etat']=='annule' for y in rpc(p)['lignes'])
 assert before==list(pool.map(rpc,sale))
 print(day,'annulation visible, Salé inchangé')
