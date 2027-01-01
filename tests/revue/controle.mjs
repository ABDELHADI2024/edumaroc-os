import {init,db} from './db.mjs'
import assert from 'node:assert/strict'
import readline from 'node:readline'
const sql=async(q,params)=>(await db.query(q,params)).rows
let passed=0,failed=0
async function rpc(id,fn,op='lire',payload={}){
 if(!/^edu_[a-z0-9_]+$/.test(fn))throw Error('RPC invalide')
 return db.transaction(async tx=>{
  const u=(await tx.query("select auth_id from edu_demo.profils where id=$1 union all select auth_id from edu_saas13.administrateurs where id=$1",[id])).rows[0]
  if(!u)throw Error('Profil de test inconnu')
  await tx.query("select set_config('request.jwt.claim.sub',$1,true)",[u.auth_id])
  await tx.query('set local role authenticated')
  if(fn==="edu_dossiers")return (await tx.query("select public.edu_dossiers($1,$2,$3) result",[payload.mode,op,JSON.stringify(payload.x)])).rows[0].result
  return (await tx.query('select public.'+fn+(fn==='edu_contexte'?'() result':'($1::text,$2::jsonb) result'),fn==='edu_contexte'?[]:[op,JSON.stringify(payload)])).rows[0].result
 })
}
try{
await init()
await db.exec(`insert into auth.users(email,email_confirmed_at) values('sa@example.invalid',now()),('dir.riad@example.invalid',now());
insert into edu_saas13.administrateurs(id,auth_id) select 'plateforme',id from auth.users where email='sa@example.invalid';
insert into edu_demo.profils select 'riad-direction',email,'direction','riad',id from auth.users where email='dir.riad@example.invalid';`)
const D='agdal-direction',S='sale-direction',P='agdal-parent',E='agdal-eleve',T='agdal-enseignant',A='plateforme'
async function test(name,fn){
 try{await fn();passed++;console.log('PASS',name)}
 catch(e){failed++;console.log('FAIL',name,e.message,e.where?.slice(0,185))}
}
const call=(fn,op,x={},id=D)=>rpc(id,'edu_'+fn,op,{motif:'Contrôle QA',...x})
const denied=async(...args)=>assert.rejects(()=>call(...args),e=>['P0001','P0002','42501'].includes(e.code))
const {identite:i,classe:c,annee,niveau}= (await sql("select * from edu_demo.parcours41 where eleve='agdal-eleve'"))[0]
const l=(await sql("select l.id from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte where enfant=$1 and a.profil='agdal-parent'",[i]))[0].id
for(let fn of ['organisation','affectations','planning','cours','notes','finance','communication','services','rh','config12','saas']){
 await test(fn+' lecture',async()=>{const r=await call(fn,'lire',{},fn==='saas'?A:D);assert(r.site==='agdal'||r.admin)})
}
await test('audit Auth + documents + mandats',async()=>{for(let op of ['audit_auth_profils','audit_documents','detail_enfant'])await call('audit48',op,{identite:i})})
await test('audit refus Salé et Riad',async()=>{for(let id of [S,'riad-direction'])await denied('audit48','detail_enfant',{identite:i},id)})
await test('suspension et reprise',async()=>{for(let op of ['revoquer_mandat_enfant','reactiver_mandat_enfant']) await call('audit48',op,{lien:l})})
await test("contexte",async()=>{assert.equal((await call("contexte","lire",{},A)).role,"super_admin");assert((await call("contexte","lire",{},P)).eleves.length>0)})
const base={annee,niveau,classe:c,matiere_code:'MATH',enseignant:T}
await test('référentiels',async()=>{for(let [liste,code] of [['matiere','MATH'],['salle','S1']])await call('organisation','ajouter',{liste,code,libelle:code,capacite:30})})
await test('affectation',async()=>{await call('affectations','ajouter',{...base,volume_horaire:5,duree_minutes:60,salles:'S1'})})
const plan={...base,affectation:1,jour:1,debut:'08:00',fin:'09:00',salle_code:'S1'}
await test('séance conflit publication',async()=>{await call('planning','creer',plan);assert.equal((await call('planning','creer',plan)).cree,false);await call('planning','publier',{ref:1,version:1});assert.equal((await call('planning','lire',{enfant:i},P)).seances.length,1)})
await test('devoir et doublon de remise',async()=>{await call('cours','creer_devoir',{...base,echeance:'2030-01-01',bareme:20},T);await call('cours','publier_devoir',{ref:1,version:1},T)
 const x={ref:1,enfant:i,cle:'remise-qa',texte:'Réponse'};await call('cours','remettre',x,E);assert((await call('cours','remettre',x,E)).deja)})
await test('correction privée',async()=>{await call('cours','corriger',{ref:1,public:'Bien',diffuser:'on',note:14},T);let r=await call('cours','lire',{enfant:i},P);assert.equal(r.remises[0].commentaire_public,'Bien');assert(!JSON.stringify(r.remises).includes('commentaire_prive'))})
const ev={...base,periode:'T1',enfant:i}
await test('notes 13,33 et bulletin',async()=>{for(let ref of [1,2]){
 await call('notes','creer_evaluation',{...ev,coefficient:ref,bareme:10*ref})
 await call('notes','saisir',{...ev,ref,statut:'note',valeur:ref===1?8:12},T)
 for(let [op,version] of [['valider',1],['verrouiller',2],['publier_evaluation',3]])await call('notes',op,{ref,version})
 }await call('notes','publier_bulletin',ev);assert.equal((await call('notes','lire',ev,P)).moyenne,13.33)})
let bill={annee,identite:i,payeur:P,objet:'Scolarité',base_cents:100000,remise_cents:10000,reference:'QA-F'}
await test('facture 1000 - 100 - 300 - 600 MAD et rejeu',async()=>{await call('finance','emettre',bill);for(let montant_cents of [30000,30000,60000])await call('finance','encaisser',{ref:1,montant_cents,reference:'Q'+montant_cents});assert.equal((await call('finance','lire',{},P)).factures[0].solde_cents,0)})
await test('annonce classe et lecture parent',async()=>{let r=await call('communication','composer',{classe:c,objet:'Sortie',corps:'Sortie lundi'});await call('communication','publier',{ref:r.message});assert.equal((await call('communication','lire',{},P)).messages.length,1)})
const svc={module:'cantine',enfant:i,cle:'cantine-qa',autorise:'on',ref:1}
await test('cantine et réinscription',async()=>{await call('services','activer_module',{...svc,actif:'on'});await call('services','creer_offre',{...svc,code:'C1',libelle:'Midi',capacite:1});await call('services','inscrire',svc,P);assert((await call('services','inscrire',svc,P)).deja)})
await test('RH contrat suspension',async()=>{await call('rh','creer_personne',{nom:'QA Test',matricule_interne:'EMP1',profil:T});await call('rh','creer_contrat',{ref:1,fonction:'enseignant',debut:'2027-01-01',volume_horaire:24});await call('rh','suspendre_contrat',{ref:1})})
await test('rôle délégation suspension',async()=>{await call('config12','creer_role',{nom:'QA Test'});await call('config12','ajouter_permission',{ref:1,action:'consulter',portee:'classe'});await call('config12','attribuer_role',{ref:1,profil:T,portee:'classe',valeur:String(c)});await call('config12','suspendre_role',{ref:1})})
await test('console client site abonnement suspension activation',async()=>{for(let op of ['creer_client','creer_site','creer_abonnement','suspendre_site','activer_site'])await call('saas',op,{nom:'Test QA',type_client:'ecole',client:1,code:'test',ref:1,plan:'standard'},A)})
for(let [fn,op,x] of [['organisation','archiver',{liste:'matiere',ref:1}],['affectations','ajouter',base],['planning','creer',plan],['cours','corriger',{ref:1}],['notes','creer_evaluation',ev],['finance','emettre',bill],['communication','composer',{classe:c,objet:'Essai',corps:'QA'}],['services','inscrire',svc],['rh','creer_contrat',{ref:1}],['config12','attribuer_role',{ref:1,profil:T}],['saas','lire',{}]]){
 await test(fn+' refus deux sites',async()=>{for(let id of [S,'riad-direction'])await denied(fn,op,x,id)})
}
await test('super admin hors métier',async()=>{for(let fn of ['finance','notes','cours','rh','services','config12'])await denied(fn,'lire',{},A)})
await test('refus de modification après publication',()=>denied('notes','saisir',{...ev,ref:1,statut:'note',valeur:1},T))
await test('révocation immédiate famille et réactivation',async()=>{
 await call('audit48','revoquer_mandat_enfant',{lien:l})
 try{assert.equal((await call("communication","lire",{},P)).messages.length,1,"fratrie dans la même classe");for(const [f,k] of [['planning','seances'],['cours','remises'],['notes','notes'],['finance','factures'],['services','inscriptions']])assert.equal((await call(f,'lire',{enfant:i},P))[k].length,0,f)}
 finally{await call('audit48','reactiver_mandat_enfant',{lien:l})}
})
await test('dernier mandat retiré, annonce et notification masquées',async()=>{
 const links=await sql("select l.id from edu_demo.liens42 l join edu_demo.adultes42 a on a.id=l.adulte where a.profil=$1 and edu_demo.actif42(l)",[P])
 assert.equal(links.length,2)
 try{
  for(const {id} of links)await call('audit48','revoquer_mandat_enfant',{lien:id})
  const r=await call('communication','lire',{},P)
  assert.equal(r.messages.length,0)
  assert.equal(r.notifications.length,0)
 }finally{for(const {id} of links)await call('audit48','reactiver_mandat_enfant',{lien:id})}
})
if(!process.argv.includes('--bridge')){
 const sa=(op,x)=>call('saas',op,x,A)
 const refus=(f,op='lire',id=D)=>assert.rejects(()=>call(f,op,{},id),e=>e.code==='42501')
 const sub={client:1,plan:'standard',modules:' Notes, planning '}
 await test('site sans activation puis direction hors site',async()=>{
  await sa('creer_site',{client:1,code:'agdal',nom:'Agdal'})
  await refus('notes')
  await denied('saas','creer_responsable',{ref:2,responsable_initial:S},A)
  await sa('creer_responsable',{ref:2,responsable_initial:D})
  await sa('activer_site',{ref:2})
  await refus('notes')
 })
 await test('abonnements futurs et expirés',async()=>{
  await sa('creer_abonnement',{...sub,date_debut:'2099-01-01'})
  await sa('creer_abonnement',{...sub,date_debut:'2000-01-01',date_fin:'2001-01-01'})
  await refus('notes')
 })
 await test('abonnement sélectif et autre école indépendante',async()=>{
  await sa('creer_abonnement',sub)
  await call('notes','lire')
  const ctx=await call('contexte')
  assert.deepEqual(ctx.disponibles,['planning','notes'])
  assert(ctx.eleves.length>0&&ctx.eleves.every(x=>!('payeur' in x)))
  await refus('finance')
  await call('finance','lire',{},S)
  await denied('saas','creer_abonnement',{...sub,modules:'inconnu'},A)
 })
 await test('suspension sur dix RPC puis réactivation',async()=>{
  await sa('suspendre_site',{ref:2})
  await refus('contexte')
  for(const m of ['organisation','affectations','planning','cours','notes','finance','communication','services','rh','config12'])await refus(m)
  await sa('activer_site',{ref:2})
  await call('planning','lire',{},T)
 })
 await test('délégation de consultation puis suspension',async()=>{
  await call('config12','creer_role',{nom:'Lecture',base_role:'enseignant'})
  const x={ref:2,portee:'etablissement',valeur:'agdal',profil:T}
  await call('config12','ajouter_permission',{...x,action:'consulter'})
  await call('config12','attribuer_role',x)
  await call('notes','lire',{},T)
  await refus('notes','saisir',T)
  await call('config12','suspendre_role',x)
  await refus('notes','lire',T)
  await call('notes','lire')
 })
 await test('point interne sans accès direct',async()=>assert.equal((await sql("select has_function_privilege('authenticated','edu_interne7.notes(text,jsonb)','execute') ok"))[0].ok,false))
}
if(!process.argv.includes('--bridge')){
 await test('provisionnement et confirmation vérifiée',async()=>{
  const sa=(op,x)=>call('provisionner152',op,x,A)
  const client=await sa('creer_client',{nom:'Groupe test',type_client:'groupe'})
  const site=await sa('creer_site',{client:client.client,nom:'École test',code:'ecole-test'})
  const inv=await sa('preparer_invitation',{site:site.site,email:'direction-test@example.invalid'})
  await denied('provisionner152','preparer_invitation',{site:site.site,email:'x@example.invalid'},D)
  await db.exec("insert into auth.users(email) values('direction-test@example.invalid')")
  const uid=(await sql("select id from auth.users where email='direction-test@example.invalid'"))[0].id
  async function accept(){
   return db.transaction(async tx=>{
    await tx.query("select set_config('request.jwt.claim.sub',$1,true)",[uid])
    await tx.query('set local role authenticated')
    return tx.query("select public.edu_provisionner152('accepter',$1::jsonb)",[JSON.stringify({id:inv.id})])
   })
  }
  await assert.rejects(accept,e=>e.code==='42501')
  await sql("update auth.users set email_confirmed_at=now() where id=$1",[uid])
  await accept()
  await sa('activer_site',{site:site.site})
  assert.equal((await sql("select fonction from edu_demo.profils where auth_id=$1",[uid]))[0].fonction,'direction')
 })
}
if(!process.argv.includes('--bridge')){
 await test('portée fine non prise en charge refusée',async()=>{
  await db.exec("delete from edu_cfg12.role_assignments where profil='agdal-enseignant'")
  await call('config12','creer_role',{nom:'Classe limitée',base_role:'enseignant'})
  await call('config12','attribuer_role',{ref:3,profil:T,portee:'classe',valeur:String(c)})
  assert.equal((await call('notes','lire',{},T)).notes.length,0)
  await assert.rejects(()=>call('notes','saisir',{},T),e=>e.code==='42501')
  await call('config12','ajouter_permission',{ref:3,action:'consulter',portee:'classe'})
  const result=await call('notes','lire',{},T)
  assert(result.notes.every(n=>String(n.identite)===String(i)))
  await assert.rejects(()=>call('finance','lire',{},T),e=>e.code==='42501')
 })
}
if(!process.argv.includes('--bridge')){
 await test('saisie limitée à un enfant et contexte filtré',async()=>{
  await db.exec("delete from edu_cfg12.role_assignments where profil='agdal-enseignant'")
  await call('config12','creer_role',{nom:'Suivi enfant',base_role:'enseignant'})
  const role=(await sql("select id from edu_cfg12.roles where nom='Suivi enfant'"))[0].id
  for(const action of ['consulter','modifier'])await call('config12','ajouter_permission',{ref:role,action,portee:'enfant'})
  await call('config12','attribuer_role',{ref:role,profil:T,portee:'enfant',valeur:String(i)})
  const other=(await sql("select identite from edu_demo.parcours41 where classe=$1 and identite<>$2 and sortie is null limit 1",[c,i]))[0].identite
  await call('notes','creer_evaluation',{classe:c,matiere_code:'MATH',periode:'QA153',bareme:20,coefficient:1})
  const ref=(await sql("select id from edu_notes7.evaluations where periode='QA153'"))[0].id
  await call('notes','saisir',{ref, enfant:i,statut:'note',valeur:12},T)
  await assert.rejects(()=>call('notes','saisir',{ref,enfant:other,statut:'note',valeur:12},T),e=>e.code==='42501')
  const ctx=await call('contexte','lire',{},T)
  assert(ctx.eleves.every(e=>String(e.id)===String(i)))
  assert((await call('notes','lire',{},T)).notes.every(n=>String(n.identite)===String(i)))
 })
}
console.log('RESULT',passed,failed)
if(process.argv.includes('--bridge')){
 console.log('READY')
 for await (let line of readline.createInterface({input:process.stdin})){
 let {id,fn,op,payload}=JSON.parse(line)
 try{console.log(JSON.stringify({result:await rpc(id,fn,op,payload)}))}
 catch(e){console.log(JSON.stringify({error:e.message,code:e.code}))}
 }
}
await db.close()
if(failed)process.exitCode=1
}catch(e){console.log('FATAL',e.message,e.where);process.exitCode=1}
