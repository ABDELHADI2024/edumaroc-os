const fs=require('fs'),vm=require('vm'),assert=require('assert'),els={},document={body:{style:{setProperty(){}}},getElementById:id=>els[id]??={},addEventListener(){}},location={hash:'#/parent/0/accueil'},window={addEventListener(){}},localStorage={getItem(){},setItem(){}}
let js=fs.readFileSync('EduMaroc-Assiduite.html','utf8').split('<script>')[1].split('</script>')[0],ctx=vm.createContext({document,location,window,localStorage,confirm:()=>true,setTimeout:()=>1,clearTimeout(){},assert,console})
vm.runInContext(js,ctx)
vm.runInContext(`(async()=>{
let n=0
function visit(r,i,s){location.hash='#/'+r+'/'+i+'/'+s;render();let text=['screen','tabs','head'].map(id=>$(id).innerHTML).join('');assert(!text.includes('undefined'),s);for(let x of text.matchAll(/onclick="([^"]*)"/g)){try{new Function(x[1].replaceAll('&quot;','"'))}catch(err){console.log(s,x[1]);throw err}}return text}
for(let r in catalog)for(let i of [0,1]){
for(let v of catalog[r]){visit(r,i,v.slug);assert(key==v.key);n++}
for(let [g] of menu[r])visit(r,i,g=='Messages'?'echanges':g.toLowerCase())
}
assert(visit('eleve',0,'r%C3%A9sultats').includes('Mes notes'));console.log(n+' pages contrôlées')
visit('parent',0,'absences/A01/justifier');await handle('justify',{text:'motif',reason:0});assert(visit('eleve',0,'absences/A01').includes('En attente de traitement'));assert(!document.getElementById('screen').innerHTML.includes('motif'));assert(!visit('parent',1,'absences/A01').includes('En attente de traitement'));assert(!visit('eleve',1,'absences/A01').includes('motif'))
visit('eleve',0,'remise/0');await handle('sendWork',{text:'test rendu'});assert(visit('parent',0,'devoirs').includes('test rendu'))
visit('parent',0,'paiements/0');await handle('payment',{amount:200,method:0});assert.equal(total(),650);await assert.rejects(handle('payment',{amount:501,method:0}));assert(visit('parent',0,'recus').includes('R1'));assert(visit('eleve',0,'factures').includes('introuvable'))
visit('parent',0,'autorisations');respond(1);assert(visit('eleve',0,'evenements').includes('Autorisée'))
visit('parent',0,'messages/1');await handle('message',{text:'privé'});assert(!visit('eleve',0,'messages/1').includes('privé'))
visit('eleve',0,'demandes');await handle('request',{text:'attestation',choice:0});assert(visit('eleve',0,'demandes').includes('#1'))
console.log('Scénarios partagés et séparation des dossiers OK')
for(let i of [0,1])for(let [r,p] of [['enseignant','appel'],['surveillance','controle'],['direction','bilan']])visit(r,i,p)
visit('enseignant',0,'appel')
let sheet={s0:'1',s1:'2',s2:'3',m1:'8',mode:'0',v:'0'}
await assert.rejects(handle('roll',sheet))
await handle('roll',{...sheet,mode:'1'})
assert.equal(eventsOf().length,2)
sheet.s2='0';sheet.v='1'
await assert.rejects(handle('roll',{...sheet,m1:'60'}))
await handle('roll',sheet)
await assert.rejects(handle('roll',sheet))
assert.equal(eventsOf().length,4)
assert(!visit('parent',0,'absences/S3').includes('Absence · 04/01/2027 · 10 h'))
visit('surveillance',0,'controle/S3')
await handle('decision',{v:'1',action:0,reply:''})
await assert.rejects(handle('decision',{v:'1',action:0,reply:''}))
assert(visit('parent',0,'absences/S3').includes('Justifier'))
visit('parent',0,'absences/S3/justifier')
await handle('justify',{v:'2',text:'texte confidentiel',reason:2})
await handle('justify',{v:'3',text:'texte confidentiel modifié',reason:1})
assert(visit('surveillance',0,'controle/S3').includes('texte confidentiel'))
await assert.rejects(handle('decision',{v:3,action:0,reply:''}))
await assert.rejects(handle('decision',{v:4,action:1,reply:''}))
await handle('decision',{v:4,action:1,reply:'Joindre une explication'})
assert(visit('parent',0,'absences/S3').includes('Joindre une explication'))
assert(!visit('eleve',0,'absences/S3').includes('texte confidentiel'))
visit('parent',0,'absences/S3/justifier')
await handle('justify',{v:5,text:'Complément',reason:1})
visit('surveillance',0,'controle/S3')
await handle('decision',{v:6,action:2,reply:'Information incomplète'})
assert(visit('parent',0,'absences/S3').includes('Refusé'))
visit('parent',0,'absences/S3/justifier')
await handle('justify',{v:7,text:'Nouveau dépôt',reason:1})
visit('surveillance',0,'controle/S3')
await handle('decision',{v:8,action:0,reply:'Merci'})
assert.equal(findEvent('S3').proofs.length,4)
assert(visit('eleve',0,'absences/S3').includes('Justifié'))
assert(!visit('direction',0,'bilan').includes('texte confidentiel'))
assert(visit('direction',0,'bilan').includes('2 h'))
visit('enseignant',0,'appel')
await handle('correct',{person:0,v:d.school.calls['2027-01-04-10'].v,text:'Erreur de saisie'})
visit('surveillance',0,'controle/S3')
await handle('decision',{action:0,v:findEvent('S3').v,reply:'Présence vérifiée'})
assert.equal(findEvent('S3').state,'void')
assert(visit('parent',0,'absences/S3').includes('Annulé'))
assert(visit('direction',0,'bilan').includes('1 h'))
assert(!visit('parent',1,'absences/S3').includes('Présence vérifiée'))
console.log('Appel, doublons, restriction, complément, refus, acceptation, annulation et statistiques OK')
})()`,ctx).catch(e=>{console.error(e);process.exitCode=1})

// --- V4.8 · cohérence des catalogs, migration d'audit et fonctions frontend (hors VM) ---
for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  const j=JSON.parse(fs.readFileSync(f,'utf8'))
  const d48=j.find(x=>x.id==='DIR48')
  assert(d48,'DIR48 absent de '+f)
  if(d48.role||d48.profil||d48.destinataire)assert((d48.role||d48.profil||d48.destinataire)==='direction','DIR48 pas direction dans '+f)
  if(d48.validationServeur!==undefined)assert(d48.validationServeur===true,'DIR48 sans contrôle serveur')
}
assert(fs.existsSync('supabase/migrations/20270101210015_audit_liens_mandats_documents_v48.sql'),'migration V4.8 absente')
const sql=fs.readFileSync('supabase/migrations/20270101210015_audit_liens_mandats_documents_v48.sql','utf8')
for(const fn of ['audit_auth_profils','audit_mandats_enfant','audit_documents','detail_enfant','revoquer_mandat_enfant','reactiver_mandat_enfant','revoquer_lien_document']){
  assert(sql.includes('edu_audit48.'+fn),'fonction '+fn+' absente de la migration')
}
assert(fs.existsSync('dossiers47.js'),'dossiers47.js absent')
const d47=fs.readFileSync('dossiers47.js','utf8')
for(const fn of ['audit47','page48','detailEnfant48','renderAnomalies48']){
  assert(d47.includes('function '+fn),'fonction '+fn+' absente de dossiers47.js')
}
assert(!d47.includes('prompt('),'prompt natif interdit dans dossiers47.js')
console.log('V4.8 · catalogs, migration et fonctions audit OK')

// --- V5.1 · référentiels d'organisation ---
for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  const d51=JSON.parse(fs.readFileSync(f,'utf8')).find(x=>x.id==='DIR51')
  assert(d51,'DIR51 absent de '+f)
  if(d51.role||d51.profil||d51.destinataire)assert((d51.role||d51.profil||d51.destinataire)==='direction','DIR51 pas direction dans '+f)
}
assert(fs.existsSync('supabase/migrations/20270101210016_organisation_v51.sql'),'migration V5.1 absente')
const sql51=fs.readFileSync('supabase/migrations/20270101210016_organisation_v51.sql','utf8')
for(const t of ['edu_org51.calendriers','edu_org51.referentiels','edu_org51.journal51','public.edu_organisation','edu_demo.classes32','edu_demo.cycle32']){
  assert(sql51.includes(t),'référence '+t+' absente de la migration V5.1')
}
const org51=fs.readFileSync('organisation51.js','utf8')
for(const fn of ['home51','page51','draw51','nav51']){
  assert(org51.includes('function '+fn),'fonction '+fn+' absente de organisation51.js')
}
assert(fs.readFileSync('build_connected.py','utf8').includes("'organisation51'"),'organisation51.js non intégré au HTML connecté')
console.log('V5.1 · référentiels, catalogue et module OK')

// --- V5.2 · affectations ---
for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  const d52=JSON.parse(fs.readFileSync(f,'utf8')).find(x=>x.id==='DIR52')
  assert(d52,'DIR52 absent de '+f)
  if(d52.role||d52.profil||d52.destinataire)assert((d52.role||d52.profil||d52.destinataire)==='direction','DIR52 pas direction dans '+f)
}
assert(fs.existsSync('supabase/migrations/20270101210017_affectations_v52.sql'),'migration V5.2 absente')
const sql52=fs.readFileSync('supabase/migrations/20270101210017_affectations_v52.sql','utf8')
for(const t of ['edu_org51.affectations','public.edu_affectations','edu_demo.classes32','edu_demo.profils']){
  assert(sql52.includes(t),'référence '+t+' absente de la migration V5.2')
}
for(const fn of ['page52','draw52'])assert(org51.includes('function '+fn),'fonction '+fn+' absente de organisation51.js')
console.log('V5.2 · affectations et catalogue OK')

// --- V5.3–V5.5 · planning, conflits, publication ---
for(const id of ['DIR53','P53','E53'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql53=fs.readFileSync('supabase/migrations/20270101210018_planning_v53.sql','utf8')
for(const t of ['edu_interne51.conflits53','public.edu_planning','edu_org51.seance_exceptions','edu_org51.publications']){
  assert(sql53.includes(t),'référence '+t+' absente de la migration planning')
}
for(const fn of ['page53','draw53'])assert(org51.includes('function '+fn),'fonction '+fn+' absente de organisation51.js')
console.log('V5.3–V5.5 · planning, conflits et publication OK')

// --- V6 · cours, devoirs, remises ---
for(const id of ['DIR61','ENS61','E61','P61'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql6=fs.readFileSync('supabase/migrations/20270101210019_cours_v6.sql','utf8')
for(const t of ['edu_cours6.remises','edu_cours6.corrections','cle_idempotence','public.edu_cours']){
  assert(sql6.includes(t),'référence '+t+' absente de la migration V6')
}
assert(fs.readFileSync('cours6.js','utf8').includes('function page6'),'page6 absente')
console.log('V6 · cours, devoirs et remises OK')

// --- V7 · évaluations, notes et bulletins ---
for(const id of ['DIR71','ENS71','E71','P71'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql7=fs.readFileSync('supabase/migrations/20270101210020_notes_v7.sql','utf8')
for(const t of ['edu_notes7.moyenne_identite','public.edu_notes','statut in (','round(sum((n.valeur*20/e.bareme)*e.coefficient)/sum(e.coefficient),2)']){
  assert(sql7.includes(t),'référence '+t+' absente de la migration V7')
}
assert(fs.readFileSync('notes7.js','utf8').includes('function page7'),'page7 absente')
console.log('V7 · évaluations, notes et bulletins OK')

// --- V8 · finance ---
for(const id of ['DIR81','P81'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql8=fs.readFileSync('supabase/migrations/20270101210021_finance_v8.sql','utf8')
for(const t of ['edu_interne8.solde_cents','public.edu_finance','edu_fin8.reconciliation32','montant_cents bigint not null check(montant_cents>0)']){
  assert(sql8.includes(t),'référence '+t+' absente de la migration V8')
}
assert(fs.readFileSync('finance8.js','utf8').includes('function page8'),'page8 absente')
console.log('V8 · finance, centimes et idempotence OK')

// --- V9 · communication ---
for(const id of ['DIR91','P91','E91'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql9=fs.readFileSync('supabase/migrations/20270101210022_communication_v9.sql','utf8')
for(const t of ['edu_comm9.notifications','edu_interne9.destinataires_autorises','unique(destinataire,cle_evenement)','public.edu_communication']){
  assert(sql9.includes(t),'référence '+t+' absente de la migration V9')
}
assert(fs.readFileSync('communication9.js','utf8').includes('function page9'),'page9 absente')
console.log('V9 · communication et notifications OK')

// --- V10 · services ---
for(const id of ['DIR101','P101','E101'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql10=fs.readFileSync('supabase/migrations/20270101210023_services_v10.sql','utf8')
for(const t of ['edu_serv10.parametres','edu_serv10.inscriptions','public.edu_services','Aucune inscription automatique']){
  assert(sql10.includes(t),'référence '+t+' absente de la migration V10')
}
assert(fs.readFileSync('services10.js','utf8').includes('function page10'),'page10 absente')
console.log('V10 · services activables et capacité OK')

// --- V11 · RH ---
for(const id of ['DIR11'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql11=fs.readFileSync('supabase/migrations/20270101210024_rh_v11.sql','utf8')
for(const t of ['edu_rh11.personnes','edu_rh11.contrats','public.edu_rh']){
  assert(sql11.includes(t),'référence '+t+' absente de la migration V11')
}
assert(fs.readFileSync('rh11.js','utf8').includes('function page11'),'page11 absente')
console.log('V11 · personnel et RH OK')

// --- V12 · paramétrage et délégations ---
for(const id of ['DIR12'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql12=fs.readFileSync('supabase/migrations/20270101210025_config_v12.sql','utf8')
for(const t of ['edu_cfg12.roles','edu_cfg12.role_permissions','public.edu_config12']){
  assert(sql12.includes(t),'référence '+t+' absente de la migration V12')
}
assert(fs.readFileSync('config12.js','utf8').includes('function page12'),'page12 absente')
console.log('V12 · paramétrage et délégations OK')

// --- V13 · Super Admin ---
for(const id of ['SA13'])for(const f of ['ROUTES.json','PERMISSIONS.json','DATA-MAPPING.json','WORKFLOWS.json']){
  assert(JSON.parse(fs.readFileSync(f,'utf8')).some(x=>x.id===id),id+' absent de '+f)
}
const sql13=fs.readFileSync('supabase/migrations/20270101210026_saas_v13.sql','utf8')
for(const t of ['edu_saas13.clients','edu_saas13.sites','public.edu_saas','edu_saas13.est_super_admin']){
  assert(sql13.includes(t),'référence '+t+' absente de la migration V13')
}
assert(fs.readFileSync('saas13.js','utf8').includes('function page13'),'page13 absente')
console.log('V13 · Super Admin et abonnements OK')
