const $=id=>document.getElementById(id),esc=v=>String(v??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;'),names={parent:'Parent',eleve:'Élève',enseignant:'Enseignant',secretariat:'Secrétariat',direction:'Direction',surveillance:'Vie scolaire'},state={present:'Présent',controle:'À contrôler',attente:'À justifier',depose:'En cours d’examen',refuse:'Refusé',complement:'Complément demandé',accepte:'Justifié',annule:'Annulé'}
let dirty=false,pending=false,epoch=0
let token='',data,locked=false,view='accueil',filter='',last=0,session=0
const section=(t,b,cls='')=>'<section class="'+cls+'"><h2>'+t+'</h2>'+b+'</section>',btn=(t,a,cls='')=>'<button type=button class="'+cls+'" onclick="'+a+'">'+t+'</button>',line=(t,v)=>'<div class="line row"><span>'+t+'</span><b>'+v+'</b></div>',submit=t=>'<button class=primary>'+t+'</button>',go=v=>{if(Object.hasOwn(routes15,v))return run(()=>routes15[v]());health44=null;settings421=null;tickets421=null;view=v;filter='';draw();window.scrollTo(0,0)}
function notify(t){$('toast').textContent=t;clearTimeout(last);last=setTimeout(()=>$('toast').textContent='',5000)}
let invitation152=typeof location!=='undefined'?new URLSearchParams(location.search).get('invitation'):null
async function activate152(o){
 const headers={'Content-Type':'application/json',apikey:cfg.key}
 const hash=new URLSearchParams(location.hash.slice(1))
 const access=hash.get('access_token')
 if(!access||!invitation152)throw Error('Lien expiré. Demandez une nouvelle invitation.')
 const check=await fetch(cfg.url+'/auth/v1/user',{headers:{...headers,Authorization:'Bearer '+access}})
 if(!check.ok)throw Error('Lien expiré. Demandez une nouvelle invitation.')
 await send('/rest/v1/rpc/edu_provisionner152',{op:'accepter',payload:{id:invitation152}},access)
 const res=await fetch(cfg.url+'/auth/v1/user',{method:'PUT',headers:{...headers,Authorization:'Bearer '+access},body:JSON.stringify({password:o.password})})
 if(!res.ok)throw Error('Mot de passe refusé. Recommencez depuis le lien.')
 history.replaceState(null,'',location.pathname)
 invitation152=null;login();notify('Compte activé. Connectez-vous avec votre mot de passe.')
}
let recovery154=''
if(typeof location!=='undefined'&&location.hash){
 const params=new URLSearchParams(location.hash.slice(1))
 if(params.get('type')==='recovery'){
  recovery154=params.get('access_token')||''
  history.replaceState(null,'',location.pathname)
 }
}
function resetPanel154(){
 if(recovery154)return section('Choisir un nouveau mot de passe','<form id="reset154"><label>Nouveau mot de passe<input type=password autocomplete=new-password minlength=12 required name=password></label><label>Confirmation<input type=password autocomplete=new-password required name=confirm></label>'+submit('Enregistrer le mot de passe')+'</form>')
 return '<details><summary>Mot de passe oublié ?</summary><form id="recover154"><label>Adresse du compte<input name=email type=email autocomplete=email required></label>'+submit('Recevoir le lien')+'</form></details>'
}
async function recover154(o){
 if(location.protocol!=='https:'&&!['localhost','127.0.0.1'].includes(location.hostname))throw Error('Ouvrez la page hébergée pour recevoir le lien.')
 await send('/auth/v1/recover?redirect_to='+encodeURIComponent(location.origin+location.pathname),{email:o.email.trim()},'')
 notify('Si ce compte existe, consultez votre messagerie.')
}
async function reset154(o){
 if(!recovery154||o.password!==o.confirm||o.password.length<12)throw Error('Vérifiez la confirmation et les 12 caractères minimum.')
 const key=recovery154
 const r=await fetch(cfg.url+'/auth/v1/user',{method:'PUT',headers:{apikey:cfg.key,Authorization:'Bearer '+key,'Content-Type':'application/json'},body:JSON.stringify({password:o.password})})
 if(!r.ok)throw Error('Lien expiré ou mot de passe refusé. Demandez un nouveau lien.')
 recovery154=''
 const closed=await send('/auth/v1/logout?scope=global',{},key).then(()=>true,()=>false)
 login();notify(closed?'Mot de passe modifié. Reconnectez-vous.':'Mot de passe modifié. Fermeture distante à vérifier.')
}
function login(){
contexte15={eleves:[],classes:[]};enfant15=''
token='';data=null;alerte47=null;settings421=tickets421=health44=null;session++;clear41();reset42();resetIns();view='accueil';filter=''
document.body.removeAttribute('style');$('head').innerHTML='<div class=logo>◈ EduMaroc OS</div><small>Revue V15 · Espace scolaire</small>';$('tabs').innerHTML=''
$('screen').innerHTML='<div style="max-width:480px;margin:32px auto">'+section('Mon établissement','<p>Utilisez votre compte de test personnel. Votre école et vos droits seront déterminés à la connexion.</p><form id=login><label>Adresse de test<input name=email type=email autocomplete=username required></label><label>Mot de passe<input name=password type=password autocomplete=current-password required></label>'+submit('Se connecter')+'</form>')+resetPanel154()+(invitation152&&location.hash.includes('access_token=')?section('Activer votre compte','<form id=activation152><label>Nouveau mot de passe<input name=password type=password minlength=12 autocomplete=new-password required></label>'+submit('Activer le compte')+'</form>'):'')+activationForm()+familyAccess42()+section('Première inscription','<form class=ins data-action=ouvrir><label>Code fourni par l’école<input required name=code maxlength=36 placeholder="Code d’invitation"></label>'+submit('Ouvrir le formulaire')+'</form>')+section('Environnement de développement','Données fictives uniquement. Une connexion Internet est nécessaire. Fermer ou recharger cette page efface la session locale.')+'</div>'
}
async function send(path,body,key=token){
let headers={'Content-Type':'application/json',apikey:cfg.key}
if(key)headers.Authorization='Bearer '+key
let res=await fetch(cfg.url+path,{method:'POST',headers,body:JSON.stringify(body),cache:'no-store'})
if(res.status===204)return
let val=await res.json()
if(!res.ok){if(res.status==401&&key&&token===key){login();throw Error('Session terminée. Reconnectez-vous.')}throw Error(res.status>=500?'Service momentanément indisponible. Réessayez plus tard.':val.error_code=='email_not_confirmed'?'Confirmez votre adresse depuis l’e-mail reçu avant de vous connecter.':path.includes('/token')?'Connexion refusée. Vérifiez les identifiants.':val.code=='P0001'?val.message:'Requête refusée. Actualisez le dossier.')}
return val}
async function run(f){
if(locked)return
locked=true;document.querySelectorAll('form.case47,form.org51').forEach(f=>f.inert=true);document.querySelectorAll('button').forEach(b=>b.disabled=true)
try{await f()}catch(err){notify(err instanceof TypeError?'Connexion impossible. Contrôlez le réseau et actualisez avant de réessayer.':err.message)}
finally{locked=false;document.querySelectorAll('form.case47,form.org51').forEach(f=>f.inert=false);document.querySelectorAll('button').forEach(b=>b.disabled=false)}
}
async function sync(op='lire',payload={}){
let s=session,result=await send('/rest/v1/rpc/edu_assiduite',{op,payload})
if(s!==session)return
data=result;if(op!='lire'){view='dossiers';filter='';notify('Enregistré dans Supabase')}draw()
}
function refresh(){run(()=>Object.hasOwn(titles47,view)?page47(view):view==='organisation'?page51():view==='affectations'?page52():view==='planning'?page53():view==='cours'?page6():view==='notes'?page7():view==='finance'?page8():view==='communication'?page9():view==='services'?page10():view==='rh'?page11():view==='config'?page12():view==='saas'?page13():view==='options'?options421():view==='tickets'?requests421():view==='health'?open44():view=='familles'?family42():view=='directory'?directory41():view=='inscriptions'?admissions():sync())}
function logout(){let old=token;login();send('/auth/v1/logout?scope=local',{},old).catch(()=>notify('Session locale fermée. Déconnexion distante non confirmée.'))}
function draw(){
dirty=false;epoch++
const {nom,site,role,eleves,lignes}=data
if(site=='sale'){document.body.style.setProperty('--a','#6551a6');document.body.style.setProperty('--n','#202146')}
let active=lignes.filter(x=>!['annule','present','controle'].includes(x.etat)),todo=lignes.filter(needsWork)
$('head').innerHTML='<div class=row><div class=logo>◈ '+esc(nom)+'</div>'+btn('Déconnexion','logout()')+'</div><div class="profile row"><div><b>'+names[role]+' · '+esc(eleves[0]?.classe)+'</b><small>'+(['parent','eleve'].includes(role)?esc(eleves[0]?.nom):'Espace scolaire')+'</small></div>'+btn('Actualiser','refresh()')+'</div>'
let pages=[['accueil','Accueil'],['dossiers','Registre']]
if(role=='enseignant')pages.push(['appel','Faire l’appel'])
if(['parent','surveillance'].includes(role))pages.push(['actions','À traiter ('+todo.length+')'])
if(role=='direction')pages.push(['organisation','Organisation'],['bilan','Par élève'])
if(data.modules?.assiduite===false){pages=[['accueil','Accueil']];view='accueil'}
$('tabs').innerHTML=pages.map(([v,t])=>btn(t,"go('"+v+"')",view==v?'primary':'')).join('')
let body=''
if(view=='organisation'){page51();return}
if(view=='affectations'){page52();return}
if(view=='planning'){page53();return}
if(view=='cours'){page6();return}
if(view=='notes'){page7();return}
if(view=='finance'){page8();return}
if(view=='communication'){page9();return}
if(view=='services'){page10();return}
if(view=='rh'){page11();return}
if(view=='accueil'){
body=planningHome15()+(!contexte15.disponibles||contexte15.disponibles.includes('organisation')?home51():'')+(!contexte15.disponibles||contexte15.disponibles.includes('cours')?home6():'')+(!contexte15.disponibles||contexte15.disponibles.includes('notes')?home7():'')+(!contexte15.disponibles||contexte15.disponibles.includes('finance')?home8():'')+(!contexte15.disponibles||contexte15.disponibles.includes('communication')?home9():'')+(!contexte15.disponibles||contexte15.disponibles.includes('services')?home10():'')+(!contexte15.disponibles||contexte15.disponibles.includes('rh')?home11():'')+home12()+home13()+home47()+home421()+(data.modules?.assiduite===false?'':section('Suivi des présences','<small>SUPABASE · DONNÉES DE TEST</small><p>'+({secretariat:'Consultez le registre de votre établissement.',enseignant:'Choisissez une séance et renseignez chaque élève.',surveillance:'Contrôlez les signalements, puis examinez les justificatifs.',parent:'Consultez et justifiez les absences de votre enfant.',eleve:'Retrouvez vos absences et retards confirmés.',direction:'Suivez les événements confirmés de la classe.'})[role]+'</p>'+btn(pages[2]?.[1]||'Voir le registre',"go('"+(pages[2]?.[0]||'dossiers')+"')"),'hero'))+(role=='eleve'?section('Scolarité',btn('Mes inscriptions','run(()=>admissions())','primary')):section('Inscriptions · 2027 / 2028',btn(['enseignant','surveillance'].includes(role)?'Secrétariat sur délégation':'Préinscriptions','run(()=>admissions())','primary')))+(data.modules?.assiduite===false?'':stats(active)+section('Derniers événements',lignes.slice(0,4).map(display).join('')||'Aucun événement pour le moment.'))
}else if(view=='appel')body=roll()
else if(view=='bilan')body='<h1>Par élève</h1>'+eleves.map(x=>stats(active.filter(y=>y.numero==x.numero),esc(x.nom))).join('')+btn('Imprimer','window.print()')
else{
let rows=view=='actions'?todo:lignes
body='<h1>'+(view=='actions'?'À traiter':'Registre')+'</h1><label>État<select onchange="filter=this.value;draw()"><option value="">Tous</option>'+[...new Set(rows.map(x=>x.etat))].map(s=>'<option value="'+s+'" '+(filter==s?'selected':'')+'>'+state[s]+'</option>').join('')+'</select></label>'+(rows.filter(x=>!filter||x.etat==filter).map(display).join('')||section('Aucun dossier','Aucune ligne dans cette sélection.'))
}
$('screen').innerHTML=body+'<p class=note>Synchronisé à '+new Date().toLocaleTimeString('fr-FR')+' · Vérification toutes les 10 s, suspendue pendant la saisie.</p>'
}
function stats(a,t='Événements confirmés'){return section(t,line('Absences',a.filter(x=>x.minutes==60).length+' h')+line('Retards',a.filter(x=>x.minutes<60).reduce((n,x)=>n+x.minutes,0)+' min')+line('Justifiés',a.filter(x=>x.etat=='accepte').length))}
function needsWork(x){return data.role=='parent'?['attente','refuse','complement'].includes(x.etat):data.role=='surveillance'&&(x.demande||['controle','depose'].includes(x.etat))}
function display(x){
let ops=[]
if(data.role=='parent'&&['attente','refuse','complement','depose'].includes(x.etat))ops=[['justifier',x.etat=='depose'?'Modifier ma réponse':'Justifier']]
if(data.role=='surveillance'){
if(x.etat=='controle')ops=[['confirmer','Informer la famille']]
if(x.etat=='depose')ops=[['accepter','Accepter'],['completer','Demander un complément'],['refuser','Refuser']]
if(x.demande)ops=[['rectifier','Corriger la durée'],['rejeter','Rejeter la demande']]
if(x.etat!='annule')ops.push(['annuler','Annuler le signalement'])
}
if(data.role=='enseignant'&&x.minutes&&x.etat!='annule'&&!x.demande)ops=[['corriger','Demander une correction']]
let extra=(x.demande?line('Correction demandée',esc(x.demande)):'')+(x.suite?line('Décision',esc(x.suite)):'')+(x.piece?btn('Télécharger le justificatif','downloadProof('+x.id+')'):'')
let fields=data.role=='parent'?'<label>Justificatif facultatif · PDF, JPG, PNG · 5 Mo<input type=file name=piece accept="application/pdf,image/jpeg,image/png"></label><small>Un nouveau fichier remplace le précédent. Sans fichier, la pièce existante est conservée.</small>':data.role=='surveillance'&&x.demande?'<label>Nouvelle durée si correction · 60 pour une absence<input type=number min=1 max=60 name=minutes></label>':''
let title=esc(data.eleves.find(y=>y.numero==x.numero)?.nom)
return '<article><div class=row><b>'+title+'</b><i class="'+(needsWork(x)?'wait':'')+'">'+state[x.etat]+'</i></div><small>'+x.jour.split('-').reverse().join('/')+' · '+x.heure+' h · '+(x.minutes==60?'Absence':x.minutes?x.minutes+' min de retard':'Présence')+' · N° '+x.id+'</small>'+(x.texte?line('Parent',esc(x.texte)):'')+(x.reponse?line('Vie scolaire',esc(x.reponse)):'')+extra+(ops.length?'<form data-id="'+x.id+'" data-v="'+x.version+'"><label>Action<select name=op>'+ops.map(([v,t])=>'<option value="'+v+'">'+t+'</option>').join('')+'</select></label><label>Motif ou message<textarea maxlength=700 name=texte placeholder="Sans donnée personnelle">'+(data.role=='parent'?esc(x.texte):'')+'</textarea></label>'+fields+submit('Valider')+'</form>':'')+'</article>'}
function roll(){
return section('Nouvel appel','<form id=roll><div class=grid><label>Date<input required name=jour type=date min=2026-09-01 max=2027-07-31 value="2027-01-05"></label><label>Heure<select name=heure>'+[10,8,11,14,15].map(h=>'<option value="'+h+'">'+h+' h</option>').join('')+'</select></label></div>'+data.eleves.map(x=>'<label>'+esc(x.nom)+'<select required name="s'+x.numero+'" onchange="this.nextElementSibling.hidden=this.value!=1;this.nextElementSibling.disabled=this.value!=1"><option value="">Choisir</option><option value="0">Présent</option><option value="60">Absent</option><option value="1">Retard</option></select><input hidden disabled required type=number min=1 max=59 placeholder="Minutes" name="m'+x.numero+'"></label>').join('')+'<p>Une seule transmission par séance. Vérifiez les trois lignes.</p>'+submit('Transmettre à la vie scolaire')+'</form>')}
document.addEventListener('submit',ev=>{
ev.preventDefault();let f=ev.target,o=Object.fromEntries(new FormData(f))
run(async()=>{
if(f.classList.contains('case47'))return page47(view,ev.submitter.value,o)
if(f.classList.contains('org51')){
 const action=ev.submitter.value
 if(action==='inviter152'||(view==='saas'&&['creer_client','creer_site'].includes(action))){
  await provision152(action,o);return page13()
 }
 if(['suspendre_site','suspendre_role','suspendre_contrat','avoir','annuler','archiver','publier_bulletin'].includes(action)&&!confirm('Confirmer cette opération ?'))return
 if(view==='planning'&&action==='creer'){
  const a=planningChoices.find(a=>String(a.id)===o.affectation)
  if(!a)throw Error('Affectation requise')
  Object.assign(o,{classe:a.classe,annee:a.annee,matiere_code:a.matiere_code,enseignant:a.enseignant})
 }
 return routes15[view](action,o)
}
if(f.id==='recover154')return recover154(o)
if(f.id==='reset154')return reset154(o)
if(f.id==='activation152')return activate152(o)
if(f.classList.contains('config421'))return submit421(f,o,ev.submitter?.value)
if(f.classList.contains('health44'))return submit44(f,o,ev.submitter?.value)
if(f.classList.contains('form42'))return submit42(f,o,ev.submitter?.value)
if(f.classList.contains('ref41'))return submit41(f,o,ev.submitter?.value)
if(f.classList.contains('ins'))return submitIns(f,o,ev.submitter?.value)
if(f.id=='login'){
let v=await send('/auth/v1/token?grant_type=password',{email:o.email.trim(),password:o.password},'')
userId=v.user.id;token=v.access_token;f.reset()
const context=await send('/rest/v1/rpc/edu_contexte',{})
if(context.role==='super_admin'){
 data={role:'super_admin',site:null,eleves:[],lignes:[]}
 $('head').innerHTML='<div class=row>EduMaroc · Plateforme '+btn('Déconnexion','logout()')+'</div>'
 return page13()
}
contexte15=context
try{await sync()}catch(e){
 if(e.message!=='Profil non affecté')throw e
 $('screen').innerHTML=section('Adresse confirmée','<p>Votre compte est créé. Pour protéger les dossiers, votre école doit encore vous attribuer un accès Parent ou Élève.</p><p>Demandez à la direction le code individuel correspondant à cette adresse, puis ouvrez « Activer le compte confirmé » ci-dessous.</p>'+btn('Déconnexion','logout()'))+activationForm()
 $('screen').querySelector('details').open=true
 $('screen').querySelector('[name=email]').value=v.user.email
 $('screen').querySelector('[value=creer]').remove()
}
return
}
if(f.id=='roll'){
let lignes={};for(let x of data.eleves){let s=o['s'+x.numero];lignes[x.numero]=+(s=='1'?o['m'+x.numero]:s)}
await sync('appel',{jour:o.jour,heure:+o.heure,lignes});return}
if(o.op=='annuler'&&!confirm('Annuler ce signalement ?'))return
let payload={id:+f.dataset.id,version:+f.dataset.v,texte:o.texte.trim(),minutes:o.minutes||null}
if(o.op=='justifier'&&o.piece?.name){
 if(!payload.texte)throw Error('Motif obligatoire')
 let ext={'image/jpeg':'jpg','image/png':'png','application/pdf':'pdf'}[o.piece.type]
 if(!ext||!o.piece.size||o.piece.size>5242880)throw Error('Choisissez un PDF, JPG ou PNG de 5 Mo maximum.')
 payload.piece=[userId,payload.id,payload.version,crypto.randomUUID()+'.'+ext].join('/')
 await proof(payload.piece,o.piece)
}
await sync(o.op,payload)
})
})

let userId=''
async function proof(path,file){
 const r=await fetch(cfg.url+'/storage/v1/object/'+(file?'':'authenticated/')+'edu-preuves/'+path,{method:file?'POST':'GET',headers:{apikey:cfg.key,Authorization:'Bearer '+token,...(file?{'Content-Type':file.type}:{})},body:file,cache:'no-store'})
 if(!r.ok)throw Error('Document indisponible. Actualisez puis réessayez.')
 return r
}
function downloadProof(id){run(async()=>{
 let path=data.lignes.find(x=>x.id==id).piece
 let a=document.createElement('a')
 a.href=URL.createObjectURL(await (await proof(path)).blob())
 a.download='Justificatif-'+id+'.'+path.split('.').pop()
 a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000)
})}
document.addEventListener('input',e=>{if(e.target.form)dirty=true})
async function poll(){
 if(data?.role==="super_admin"||Object.hasOwn(titles47,view)||view==='organisation'||view==='affectations'||view==='planning'||view==='cours'||view==='notes'||view==='finance'||view==='communication'||view==='services'||view==='rh'||view==='config'||view==='saas'||["options","tickets","health"].includes(view)||view=="familles"||view=="directory"||view=="inscriptions"||!data||dirty||locked||pending||document.hidden)return
 let stamp=epoch,s=session
 pending=true
 try{
 const next=await send('/rest/v1/rpc/edu_assiduite',{op:'lire'})
 if(stamp!==epoch||session!==s||dirty||locked)return
 if(JSON.stringify(next)!==JSON.stringify(data)){
 let changes=next.lignes.filter(x=>!data.lignes.some(y=>y.id===x.id&&y.version===x.version))
 data=next;draw();notify(changes.length?'Registre mis à jour · '+changes.length+' changement(s)':'Registre mis à jour')
 }else document.querySelector('.note').textContent='Vérifié à '+new Date().toLocaleTimeString('fr-FR')+' · Vérification toutes les 10 s'
 }catch(e){if(data)notify('Synchronisation interrompue. Nouvelle tentative dans 10 s.')}
 finally{pending=false}
}
if(typeof setInterval==='function')setInterval(poll,10000)
