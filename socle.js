let settings421,tickets421,health44
const rights421={traiter:'Traiter les demandes',sante_lire:'Consulter les fiches santé',sante_evenement:'Journal des incidents',urgence:'Contacts d’urgence'}
const box421=(op,body)=>'<form data-op="'+op+'" class="ins config421">'+body+'</form>'
const hidden421=(k,v)=>'<input type=hidden name="'+k+'" value="'+esc(v)+'">'
const opts421=(rows,label)=>rows.map(x=>option41(x.id,label(x))).join('')
function home421(){
 let {role,modules:m={},droits:r=[]}=data
 return section('Élèves et scolarité',btn(role41(),'run(()=>directory41())','primary')+(role==='eleve'?'':' '+btn(role42(),'run(()=>family42())')))+
 ((role==='parent'||r.includes('traiter'))&&m.demandes?section('Démarches',btn('Demandes personnalisées','run(()=>requests421())','primary')):'')+
 (typeof open44==='function'&&m.sante&&(role==='parent'||role==='direction'||r.some(t=>t!=='traiter'))?section('Santé et urgences',btn('Ouvrir l’espace santé','run(()=>open44())','primary')):'')+
 (role==='direction'?section('Mon établissement',btn('Modules et personnalisation','run(()=>options421())')):'')
}
function start421(v,title){
 view=v;epoch++;dirty=false
 $('tabs').innerHTML=btn('Accueil',"go('accueil')")+btn(title,'refresh()','primary')
 window.scrollTo(0,0)
}
function row421(step=false){
 let item=document.createElement('fieldset')
 item.innerHTML=step?'<legend>Étape de validation</legend>'+input31('statut','Statut affiché à la famille','',true)+'<label>Rôle chargé de la décision<select name=role required><option value="">Choisir</option>'+opts421(settings421.roles.filter(r=>r.droits.includes('traiter')),x=>x.nom)+'</select></label>':
 '<legend>Champ</legend>'+input31('libelle','Libellé','',true)+'<label>Type<select name=type><option value=texte>Texte</option><option value=nombre>Nombre</option><option value=date>Date</option><option value=liste>Liste</option><option value=case>Case à cocher</option></select></label>'+input31('choix','Pour une liste, séparer par des virgules')+check42('requis','Obligatoire')
 item.innerHTML+=btn('Supprimer','this.parentElement.remove()')
 $(step?'stages421':'fields421').append(item)
}
async function options421(op='lire',payload={}){
 let s=session,r=await send('/rest/v1/rpc/edu_options',{op,payload})
 if(s!==session)return
 settings421=r;start421('options','Paramètres')
 let blocks=''
 for(let pole of new Set(r.modules.map(m=>m.pole))){
  blocks+='<h3>'+esc(pole)+'</h3>'+r.modules.filter(m=>m.pole===pole).map(m=>'<article>'+line(esc(m.nom)+' · '+m.version,m.actif?'Actif':'Inactif')+(m.requis.length?'<small>Requiert '+m.requis.map(esc).join(', ')+'</small>':'')+(m.socle?'Socle permanent':!m.inclus?'Hors abonnement':box421('module',hidden421('code',m.code)+hidden421('actif',!m.actif)+submit(m.actif?'Désactiver':'Activer')))+'</article>').join('')
  for(let m of r.modules)data.modules[m.code]=m.actif
 }
 const roles=r.roles.map(a=>'<article><b>'+esc(a.nom)+'</b><p>'+a.droits.map(k=>esc(rights421[k])).join(' · ')+'</p>'+a.profils.map(p=>box421('retirer',hidden421('role',a.id)+hidden421('profil',p)+submit('Retirer · '+esc(p)))).join('')+box421('attribuer',hidden421('role',a.id)+'<label>Personnel<select name=profil required><option value="">Choisir</option>'+opts421(r.personnel,x=>x.id)+'</select></label>'+submit('Attribuer le rôle'))+'</article>').join('')
 $('screen').innerHTML='<h1>Personnalisation</h1>'+section(esc(data.nom),'Les réglages concernent uniquement ce site. Un changement de rôle prend effet à la prochaine requête.','hero')+
 section('Modules','<details><summary>Options de l’abonnement</summary>'+blocks+'</details>')+
 section('Rôles et accès','<details><summary>Créer et attribuer un rôle</summary>'+box421('role',input31('nom','Nom du rôle','',true)+Object.entries(rights421).map(([k,v])=>check42(k,v)).join('')+submit('Créer le rôle'))+roles+'</details>')+
 (data.modules.demandes?section('Formulaires et procédures','<details><summary>Créer un formulaire</summary><p>Utilisez un rôle de traitement déjà attribué. Chaque étape définit un statut. Reprendre le même nom crée une nouvelle version sans modifier les demandes en cours.</p>'+box421('modele',input31('nom','Nom du formulaire','',true)+'<div id=fields421></div>'+btn('+ Champ','row421()')+'<div id=stages421></div>'+btn('+ Étape','row421(true)')+submit('Publier le formulaire'))+'</details>'+r.modeles.map(t=>'<article>'+line(esc(t.nom),'v'+t.revision)+'<p>'+t.etapes.map(x=>esc(x.nom)).join(' → ')+'</p>'+box421('publier',hidden421('id',t.id)+hidden421('actif',!t.actif)+submit(t.actif?'Suspendre':'Republier cette version'))+'</article>').join('')):'')+
 section('Journal','<details><summary>30 dernières opérations</summary>'+r.journal.map(j=>line(esc(j.acteur)+' · '+esc(j.action),date33(j.instant))).join('')+'</details>')
 if(data.modules.demandes){row421();row421(true)}
 if(op!=='lire'){data.droits=r.roles.filter(t=>t.profils.includes(data.site+'-'+data.role)).flatMap(t=>t.droits);notify('Paramètres enregistrés')}
}
function fields421(t){
 return t.champs.map((f,k)=>{
  const attrs=' name="r'+k+'" '+(f.requis?'required':'')
  return '<label>'+esc(f.nom)+(f.requis?' *':'')+(f.type==='liste'?'<select '+attrs+'><option value="">Choisir</option>'+f.choix.map(z=>option41(z,z)).join('')+'</select>':'<input '+attrs+' maxlength=600 type="'+({nombre:'number',date:'date',case:'checkbox'}[f.type]||'text')+'" '+(f.type==='nombre'?'step=any':'')+'>')+'</label>'
 }).join('')
}
async function requests421(op='lire',payload={}){
 let s=session,r=await send('/rest/v1/rpc/edu_demandes',{op,payload})
 if(s!==session)return
 tickets421=r;start421('tickets','Demandes')
 $('screen').innerHTML='<h1>Demandes personnalisées</h1>'+(r.parent?section('Nouvelle demande',r.modeles.map(t=>'<details><summary>'+esc(t.nom)+'</summary>'+box421('envoyer',hidden421('modele',t.id)+'<label>Enfant<select required name=eleve>'+opts421(r.eleves,x=>x.nom)+'</select></label>'+fields421(t)+submit('Envoyer'))+'</details>').join('')||'Aucun formulaire publié.'):'')+section(r.parent?'Mes demandes':'À traiter',r.rows.map(x=>'<article>'+line(esc(x.titre)+' · '+esc(x.nom),esc(x.etat==='ouverte'?x.statut:x.etat))+'<small>N° '+x.id+' · modèle v'+x.revision+'</small>'+x.champs.map((k,i)=>line(esc(k.nom),esc(x.reponses[i]))).join('')+x.trace.map(z=>line(esc(z.statut)+' · '+esc(z.action),esc(z.motif))).join('')+(!r.parent?box421('decision421',hidden421('id',x.id)+hidden421('version',x.version)+input31('motif','Message à la famille','',true)+action31('Valider','valider')+action31('Refuser','refuser',false)):'')+'</article>').join('')||'Aucune demande.')
 if(op!=='lire')notify('Demande enregistrée')
}
function submit421(f,o,choice){
 let op=f.dataset.op
 if(op==='modele'){
  let items=id=>[...$(id).children]
  o.champs=items('fields421').map(x=>({nom:x.querySelector('[name=libelle]').value,type:x.querySelector('select').value,choix:x.querySelector('[name=choix]').value.split(',').map(a=>a.trim()).filter(Boolean),requis:x.querySelector('[name=requis]').checked}))
  o.etapes=items('stages421').map(x=>({nom:x.querySelector('input').value,role:+x.querySelector('select').value}))
 }
 if(op==='role')o.droits=Object.keys(rights421).filter(k=>o[k])
 if(op==='envoyer'){
  const m=tickets421.modeles.find(x=>x.id==o.modele)
  return requests421(op,{modele:m.id,eleve:+o.eleve,reponses:m.champs.map((x,k)=>x.type==='case'?(o['r'+k]?'oui':'non'):o['r'+k])})
 }
 if(op==='decision421')return requests421(choice,o)
 if(confirm('Enregistrer ce réglage pour '+data.nom+' ?'))return options421(op,o)
}
