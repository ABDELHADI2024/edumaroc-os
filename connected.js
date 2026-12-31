const $=id=>document.getElementById(id),esc=v=>String(v??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;'),names={parent:'Parent',eleve:'Élève',enseignant:'Enseignant',direction:'Direction',surveillance:'Vie scolaire'},state={present:'Présent',controle:'À contrôler',attente:'À justifier',depose:'En cours d’examen',refuse:'Refusé',complement:'Complément demandé',accepte:'Justifié',annule:'Annulé'}
let token='',data,locked=false,view='accueil',filter='',last=0,session=0
const section=(t,b,cls='')=>'<section class="'+cls+'"><h2>'+t+'</h2>'+b+'</section>',btn=(t,a,cls='')=>'<button type=button class="'+cls+'" onclick="'+a+'">'+t+'</button>',line=(t,v)=>'<div class="line row"><span>'+t+'</span><b>'+v+'</b></div>',submit=t=>'<button class=primary>'+t+'</button>',go=v=>{view=v;filter='';draw();window.scrollTo(0,0)}
function notify(t){$('toast').textContent=t;clearTimeout(last);last=setTimeout(()=>$('toast').textContent='',5000)}
function login(){
token='';data=null;session++;view='accueil';filter=''
document.body.removeAttribute('style');$('head').innerHTML='<div class=logo>◈ EduMaroc OS</div><small>Mobile V2.1 · Assiduité</small>';$('tabs').innerHTML=''
$('screen').innerHTML='<div style="max-width:480px;margin:32px auto">'+section('Mon établissement','<p>Utilisez votre compte de test personnel. Votre école et vos droits seront déterminés à la connexion.</p><form id=login><label>Adresse de test<input name=email type=email autocomplete=username required></label><label>Mot de passe<input name=password type=password autocomplete=current-password required></label>'+submit('Se connecter')+'</form>')+section('Environnement de développement','Données fictives uniquement. Une connexion Internet est nécessaire. Fermer ou recharger cette page efface la session locale.')+'</div>'
}
async function send(path,body,key=token){
let headers={'Content-Type':'application/json',apikey:cfg.key}
if(key)headers.Authorization='Bearer '+key
let res=await fetch(cfg.url+path,{method:'POST',headers,body:JSON.stringify(body),cache:'no-store'})
if(res.status===204)return
let val=await res.json()
if(!res.ok){if(res.status==401&&key){login();throw Error('Session terminée. Reconnectez-vous.')}throw Error(path.includes('/token')?'Connexion refusée. Vérifiez les identifiants.':val.code=='P0001'?val.message:'Requête refusée. Actualisez le dossier.')}
return val}
async function run(f){
if(locked)return
locked=true;document.querySelectorAll('button').forEach(b=>b.disabled=true)
try{await f()}catch(err){notify(err instanceof TypeError?'Connexion impossible. Contrôlez le réseau et actualisez avant de réessayer.':err.message)}
finally{locked=false;document.querySelectorAll('button').forEach(b=>b.disabled=false)}
}
async function sync(op='lire',payload={}){
let s=session,result=await send('/rest/v1/rpc/edu_assiduite',{op,payload})
if(s!==session)return
data=result;if(op!='lire'){view='dossiers';filter='';notify('Enregistré dans Supabase')}draw()
}
function refresh(){run(()=>sync())}
function logout(){let old=token;login();send('/auth/v1/logout?scope=local',{},old).catch(()=>notify('Session locale fermée. Déconnexion distante non confirmée.'))}
function draw(){
const {nom,site,role,eleves,lignes}=data
if(site=='sale'){document.body.style.setProperty('--a','#6551a6');document.body.style.setProperty('--n','#202146')}
let active=lignes.filter(x=>!['annule','present','controle'].includes(x.etat)),todo=lignes.filter(needsWork)
$('head').innerHTML='<div class=row><div class=logo>◈ '+esc(nom)+'</div>'+btn('Déconnexion','logout()')+'</div><div class="profile row"><div><b>'+names[role]+' · '+esc(eleves[0]?.classe)+'</b><small>'+(['parent','eleve'].includes(role)?esc(eleves[0]?.nom):'Année scolaire 2026 / 2027')+'</small></div>'+btn('Actualiser','refresh()')+'</div>'
let pages=[['accueil','Accueil'],['dossiers','Registre']]
if(role=='enseignant')pages.push(['appel','Faire l’appel'])
if(['parent','surveillance'].includes(role))pages.push(['actions','À traiter ('+todo.length+')'])
if(role=='direction')pages.push(['bilan','Par élève'])
$('tabs').innerHTML=pages.map(([v,t])=>btn(t,"go('"+v+"')",view==v?'primary':'')).join('')
let body=''
if(view=='accueil'){
body=section('Suivi des présences','<small>SUPABASE · DONNÉES DE TEST</small><p>'+({enseignant:'Choisissez une séance et renseignez chaque élève.',surveillance:'Contrôlez les signalements, puis examinez les justificatifs.',parent:'Consultez et justifiez les absences de votre enfant.',eleve:'Retrouvez vos absences et retards confirmés.',direction:'Suivez les événements confirmés de la classe.'})[role]+'</p>'+btn(pages[2]?.[1]||'Voir le registre',"go('"+(pages[2]?.[0]||'dossiers')+"')"),'hero')+stats(active)+section('Derniers événements',lignes.slice(0,4).map(display).join('')||'Aucun événement pour le moment.')
}else if(view=='appel')body=roll()
else if(view=='bilan')body='<h1>Par élève</h1>'+eleves.map(x=>stats(active.filter(y=>y.numero==x.numero),esc(x.nom))).join('')+btn('Imprimer','window.print()')
else{
let rows=view=='actions'?todo:lignes
body='<h1>'+(view=='actions'?'À traiter':'Registre')+'</h1><label>État<select onchange="filter=this.value;draw()"><option value="">Tous</option>'+[...new Set(rows.map(x=>x.etat))].map(s=>'<option value="'+s+'" '+(filter==s?'selected':'')+'>'+state[s]+'</option>').join('')+'</select></label>'+(rows.filter(x=>!filter||x.etat==filter).map(display).join('')||section('Aucun dossier','Aucune ligne dans cette sélection.'))
}
$('screen').innerHTML=body+'<p class=note>Synchronisé à '+new Date().toLocaleTimeString('fr-FR')+' · Actualisez pour consulter les nouvelles décisions.</p>'
}
function stats(a,t='Événements confirmés'){return section(t,line('Absences',a.filter(x=>x.minutes==60).length+' h')+line('Retards',a.filter(x=>x.minutes<60).reduce((n,x)=>n+x.minutes,0)+' min')+line('Justifiés',a.filter(x=>x.etat=='accepte').length))}
function needsWork(x){return data.role=='parent'?['attente','refuse','complement'].includes(x.etat):data.role=='surveillance'&&['controle','depose'].includes(x.etat)}
function display(x){
let ops=[]
if(data.role=='parent'&&['attente','refuse','complement','depose'].includes(x.etat))ops=[['justifier',x.etat=='depose'?'Modifier ma réponse':'Justifier']]
if(data.role=='surveillance'){
if(x.etat=='controle')ops=[['confirmer','Informer la famille']]
if(x.etat=='depose')ops=[['accepter','Accepter'],['completer','Demander un complément'],['refuser','Refuser']]
if(x.etat!='annule')ops.push(['annuler','Annuler le signalement'])
}
let title=esc(data.eleves.find(y=>y.numero==x.numero)?.nom)
return '<article><div class=row><b>'+title+'</b><i class="'+(needsWork(x)?'wait':'')+'">'+state[x.etat]+'</i></div><small>'+x.jour.split('-').reverse().join('/')+' · '+x.heure+' h · '+(x.minutes==60?'Absence':x.minutes?x.minutes+' min de retard':'Présence')+' · N° '+x.id+'</small>'+(x.texte?line('Parent',esc(x.texte)):'')+(x.reponse?line('Vie scolaire',esc(x.reponse)):'')+(ops.length?'<form data-id="'+x.id+'" data-v="'+x.version+'"><label>Action<select name=op>'+ops.map(([v,t])=>'<option value="'+v+'">'+t+'</option>').join('')+'</select></label><label>Motif ou message<textarea maxlength=700 name=texte placeholder="Sans donnée personnelle">'+(data.role=='parent'?esc(x.texte):'')+'</textarea></label>'+submit('Valider')+'</form>':'')+'</article>'}
function roll(){
return section('Nouvel appel','<form id=roll><div class=grid><label>Date<input required name=jour type=date min=2026-09-01 max=2027-07-31 value="2027-01-05"></label><label>Heure<select name=heure>'+[10,8,11,14,15].map(h=>'<option value="'+h+'">'+h+' h</option>').join('')+'</select></label></div>'+data.eleves.map(x=>'<label>'+esc(x.nom)+'<select required name="s'+x.numero+'" onchange="this.nextElementSibling.hidden=this.value!=1;this.nextElementSibling.disabled=this.value!=1"><option value="">Choisir</option><option value="0">Présent</option><option value="60">Absent</option><option value="1">Retard</option></select><input hidden disabled required type=number min=1 max=59 placeholder="Minutes" name="m'+x.numero+'"></label>').join('')+'<p>Une seule transmission par séance. Vérifiez les trois lignes.</p>'+submit('Transmettre à la vie scolaire')+'</form>')}
document.addEventListener('submit',ev=>{
ev.preventDefault();let f=ev.target,o=Object.fromEntries(new FormData(f))
run(async()=>{
if(f.id=='login'){
let v=await send('/auth/v1/token?grant_type=password',{email:o.email.trim(),password:o.password},'')
token=v.access_token;f.reset();await sync();return
}
if(f.id=='roll'){
let lignes={};for(let x of data.eleves){let s=o['s'+x.numero];lignes[x.numero]=+(s=='1'?o['m'+x.numero]:s)}
await sync('appel',{jour:o.jour,heure:+o.heure,lignes});return}
if(o.op=='annuler'&&!confirm('Annuler ce signalement ?'))return
await sync(o.op,{id:+f.dataset.id,version:+f.dataset.v,texte:o.texte.trim()})
})
})
login()
