let planningChoices=[]
const listes51={
 periode:'Périodes',cycle:'Cycles',niveau:'Niveaux',filiere:'Filières',option:'Options',
 batiment:'Bâtiments',salle:'Salles',matiere:'Matières',creneau:'Créneaux',
 jour_ferie:'Jours fériés et exceptions',groupe:'Groupes',sous_groupe:'Sous-groupes'
}
const motif51='<label>Motif de la modification<input required maxlength="300" name="motif"></label>'
const formOrg51=(champs,bouton)=>'<form class="org51">'+champs+bouton+'</form>'
function home51(){
 return data.role==='direction'?section('Organisation scolaire','<p>Calendriers, référentiels, classes et capacités du site '+esc(data.nom)+'.</p>'+btn('Ouvrir l’organisation','run(()=>page51())','primary')):''
}
function page51(op='lire',o={}){
 const s=session
 const rpc=(action,payload)=>send('/rest/v1/rpc/edu_organisation',{op:action,payload})
 return (async()=>{
  epoch++;dirty=false
  const ctx=await send('/rest/v1/rpc/edu_contexte',{})
  if(s!==session)return
  contexte15=ctx
  if(['parent','eleve'].includes(data.role)&&['cours','notes','planning'].includes('planning')){
   if(!ctx.eleves.some(x=>String(x.id)===enfant15))enfant15=String(ctx.eleves[0]?.id||'')
   if(enfant15)o.enfant=enfant15
  }
  const r=await rpc(op,o)
  if(s!==session)return
  view='organisation';draw51(r);complete15(r)
 })()
}
function draw51(r){
 $('tabs').innerHTML=nav51()
 $('screen').innerHTML='<h1>Organisation scolaire · '+esc(r.site)+'</h1>'+
  section('Calendriers',(r.calendriers||[]).map(c=>'<article>'+row15(c.nom,c.annee+' · '+c.fuseau)+
   (c.debut?'<small>'+date51(c.debut)+' → '+date51(c.fin)+'</small>':'')+
   '<div class="scroll41">'+[1,2,3,4,5,6,7].map(j=>{
    const x=(r.jours_ouvres||[]).find(y=>y.calendrier===c.id&&y.jour_semaine===j)
    const nom=['','Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'][j]
    return formOrg51(hidden421('ref',c.id)+hidden421('calendrier',c.id)+hidden421('jour',j)+
     (!x?.ouvert?'<input type=hidden name=ouvert value=on>':'')+motif51,
     '<button class="'+(!x?.ouvert?'primary':'')+'" value="jour_ouvre">'+nom+'</button>')
   }).join('')+'</div></article>').join('')||
   formOrg51('<label>Nom<input required maxlength=80 name=nom></label><label>Année<input required pattern="[0-9]{4}/[0-9]{4}" name=annee placeholder="2026/2027"></label><label>Fuseau<input name=fuseau value="Africa/Casablanca"></label><label>Début<input type=date name=debut></label><label>Fin<input type=date name=fin></label><label><input type=checkbox name=courant> Calendrier courant</label>'+motif51,action31('Créer un calendrier','calendrier')))
  +section('Classes · source unique des places',(r.classes||[]).map(c=>
   '<article>'+row15(c.nom+' · '+c.niveau,c.annee)+row15('Places occupées',c.places+' / '+c.capacite)+
   (c.places>=c.capacite?'<i class=wait>Classe pleine</i>':'')+'</article>').join('')||'<p>Aucune classe.</p>')
  +Object.entries(listes51).map(([cle,titre])=>{
   const rows=(r.referentiels||[]).filter(x=>x.liste===cle)
   return section(titre+' · '+rows.length,rows.map(x=>'<article>'+row15(x.libelle,x.code)+
    formOrg51(hidden421('liste',cle)+hidden421('ref',x.id)+motif51,action31('Archiver','archiver',false))+
    '<details><summary>Modifier</summary>'+formOrg51(hidden421('liste',cle)+hidden421('ref',x.id)+
     '<label>Libellé<input required maxlength=120 name=libelle value="'+esc(x.libelle)+'"></label>'+
     '<label>Ordre<input type=number name=ordre value="'+x.ordre+'"></label>'+motif51,
     action31('Enregistrer le libellé','renommer')+action31('Enregistrer l’ordre','ordonner',false))+'</details></article>').join('')||'<p>Aucun élément.</p>')+
    formOrg51(hidden421('liste',cle)+
     '<label>Code<input required maxlength=40 name=code></label><label>Libellé<input required maxlength=120 name=libelle></label>'+
     '<label>Ordre<input type=number name=ordre value=0></label>'+motif51,action31('Ajouter','ajouter'))
  }).join('')
  +section('Historique',(r.journal||[]).slice(0,20).map(j=>row15(j.liste+' · '+j.action,date51(j.instant))).join('')||'<p>Aucune modification.</p>')
}
const date51=v=>String(v??'').slice(0,10).split('-').reverse().join('/')
function nav51(){
 let pages=[['accueil','Accueil'],['dossiers','Registre']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['bilan','Par élève'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
function page53(op='lire',o={}){
 const s=session
 return (async()=>{
  epoch++;dirty=false
  const ctx=await send('/rest/v1/rpc/edu_contexte',{})
  if(s!==session)return
  contexte15=ctx
  if(['parent','eleve'].includes(data.role)&&['cours','notes','planning'].includes('planning')){
   if(!ctx.eleves.some(x=>String(x.id)===enfant15))enfant15=String(ctx.eleves[0]?.id||'')
   if(enfant15)o.enfant=enfant15
  }
  const r=await send('/rest/v1/rpc/edu_planning',{op,payload:o})
  if(s!==session)return
  if(r.conflits?.length){notify(r.conflits.join(' · '));return}
  if(data.role==='direction')planningChoices=(await send('/rest/v1/rpc/edu_affectations',{op:'lire',payload:{}})).affectations
  if(s!==session)return
  view='planning';draw53(r);complete15(r)
 })()
}
function draw53(r){
 $('tabs').innerHTML=nav51()
 const admin=data.role==='direction'
 const jours=['','Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche']
 let h='<h1>Planning · '+esc(r.site||'')+'</h1>'
 if(r.conflits&&r.conflits.length)h+=section('Conflits bloquants',r.conflits.map(c=>'<p>'+esc(c)+'</p>').join(''))
 h+=section('Séances · '+(r.seances||[]).length,(r.seances||[]).map(x=>'<article>'+
  row15(jours[x.jour_semaine]+' '+x.debut+'–'+x.fin+' · '+x.semaine,x.matiere_code)+
  row15('État',x.etat)+' <small>'+esc(x.salle_code||'Salle non fixée')+'</small>'+
  (admin?formOrg51(hidden421('ref',x.id)+hidden421('version',x.version)+motif51,
   action31('Publier','publier',false)+action31('Annuler','annuler',false)):'')+'</article>').join('')||'<p>Aucune séance.</p>')
 if(admin)h+=section('Nouvelle séance',formOrg51(
  select15('affectation','Classe · matière · enseignant',planningChoices,a=>a.annee+' · '+(contexte15.classes.find(c=>c.id===a.classe)?.nom||a.classe)+' · '+a.matiere_code+' · '+a.enseignant)+
  '<label>Salle<input name=salle_code></label><label>Jour<select required name=jour>'+jours.map((j,i)=>i?'<option value="'+i+'">'+j+'</option>':'').join('')+'</select></label>'+
  '<label>Début<input required type=time name=debut value="08:00"></label><label>Fin<input required type=time name=fin value="09:00"></label>'+
  '<label>Semaine<select name=semaine><option>T</option><option>A</option><option>B</option></select></label>'+
  '<label>Type<select name=type><option>cours</option><option>soutien</option><option>examen</option><option>remplacement</option><option>distance</option></select></label>'+
  motif51,action31('Contrôler et créer','creer')))
 $('screen').innerHTML=h
}
function page52(op='lire',o={}){
 const s=session
 return (async()=>{
  epoch++;dirty=false
  const ctx=await send('/rest/v1/rpc/edu_contexte',{})
  if(s!==session)return
  contexte15=ctx
  if(['parent','eleve'].includes(data.role)&&['cours','notes','planning'].includes('planning')){
   if(!ctx.eleves.some(x=>String(x.id)===enfant15))enfant15=String(ctx.eleves[0]?.id||'')
   if(enfant15)o.enfant=enfant15
  }
  const r=await send('/rest/v1/rpc/edu_affectations',{op,payload:o})
  if(s!==session)return
  view='affectations';draw52(r);complete15(r)
 })()
}
function draw52(r){
 const ref=t=>(r.referentiels||[]).filter(x=>x.liste===t)
 $('tabs').innerHTML=nav51()
 $('screen').innerHTML='<h1>Affectations · '+esc(r.site)+'</h1>'+
  section('Affectations actives · '+(r.affectations||[]).length,(r.affectations||[]).map(a=>'<article>'+
   row15(a.annee+' · '+a.niveau+' · '+esc(a.groupe_code||'Classe entière'),a.matiere_code)+
   row15('Classe',esc((r.classes||[]).find(c=>c.id===a.classe)?.nom||a.classe))+
   row15('Volume',a.volume_horaire+' h · '+a.duree_minutes+' min')+
   row15('Salles',(a.salles||[]).join(', ')||'Non fixées')+
   formOrg51(hidden421('ref',a.id)+hidden421('version',a.version)+motif51,action31('Archiver','archiver',false))+
   '<details><summary>Modifier le volume</summary>'+formOrg51(hidden421('ref',a.id)+hidden421('version',a.version)+
    '<label>Volume horaire<input required type=number min=1 max=40 name=volume_horaire value="'+a.volume_horaire+'"></label>'+
    '<label>Durée<input required type=number min=15 max=240 name=duree_minutes value="'+a.duree_minutes+'"></label>'+motif51,
    action31('Enregistrer','modifier'))+'</details></article>').join('')||'<p>Aucune affectation.</p>')+
  section('Nouvelle affectation',formOrg51(
   '<label>Année<input required pattern="[0-9]{4}/[0-9]{4}" name=annee placeholder="2027/2028"></label>'+
   '<label>Classe<select required name=classe>'+(r.classes||[]).map(c=>'<option value="'+c.id+'">'+esc(c.annee)+' · '+esc(c.niveau)+' · '+esc(c.nom)+'</option>').join('')+'</select></label>'+
   '<label>Niveau<input required name=niveau placeholder="2AC"></label>'+
   '<label>Matière<select required name=matiere_code>'+ref('matiere').map(x=>'<option value="'+esc(x.code)+'">'+esc(x.libelle)+'</option>').join('')+'</select></label>'+
   '<label>Enseignant<select required name=enseignant>'+(r.enseignants||[]).map(x=>'<option value="'+esc(x.id)+'">'+esc(x.email)+'</option>').join('')+'</select></label>'+
   '<label>Groupe<select name=groupe_code><option value="">Classe entière</option>'+ref('groupe').map(x=>'<option value="'+esc(x.code)+'">'+esc(x.libelle)+'</option>').join('')+'</select></label>'+
   '<label>Volume horaire<input required type=number min=1 max=40 name=volume_horaire value="2"></label>'+
   '<label>Durée en minutes<input required type=number min=15 max=240 name=duree_minutes value="60"></label>'+
   '<label>Salles (codes séparés par des virgules)<input name=salles></label>'+
   '<label>Contraintes<input maxlength=300 name=contraintes></label>'+motif51,action31('Créer l’affectation','ajouter')))
}
