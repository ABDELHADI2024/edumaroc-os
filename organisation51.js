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
 return run(async()=>{
  const r=await rpc(op,o)
  if(s!==session)return
  view='organisation';draw51(r)
 })
}
function draw51(r){
 $('tabs').innerHTML=nav51()
 $('screen').innerHTML='<h1>Organisation scolaire · '+esc(r.site)+'</h1>'+
  section('Calendriers',(r.calendriers||[]).map(c=>'<article>'+line(c.nom,c.annee+' · '+c.fuseau)+
   (c.debut?'<small>'+date51(c.debut)+' → '+date51(c.fin)+'</small>':'')+
   '<div class="scroll41">'+[1,2,3,4,5,6,7].map(j=>{
    const x=(r.jours_ouvres||[]).find(y=>y.calendrier===c.id&&y.jour_semaine===j)
    const nom=['','Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'][j]
    return formOrg51(hidden421('ref',c.id)+hidden421('calendrier',c.id)+hidden421('jour',j)+
     (x?.ouvert?'<input type=hidden name=ouvert value=on>':'')+motif51,
     '<button class="'+(x?.ouvert?'primary':'')+'" value="jour_ouvre">'+nom+'</button>')
   }).join('')+'</div></article>').join('')||
   formOrg51('<label>Nom<input required maxlength=80 name=nom></label><label>Année<input required pattern="[0-9]{4}/[0-9]{4}" name=annee placeholder="2026/2027"></label><label>Fuseau<input name=fuseau value="Africa/Casablanca"></label><label>Début<input type=date name=debut></label><label>Fin<input type=date name=fin></label><label><input type=checkbox name=courant> Calendrier courant</label>'+motif51,action31('Créer un calendrier','calendrier')))
  +section('Classes · source unique des places',(r.classes||[]).map(c=>
   '<article>'+line(c.nom+' · '+c.niveau,c.annee)+line('Places occupées',c.places+' / '+c.capacite)+
   (c.places>=c.capacite?'<i class=wait>Classe pleine</i>':'')+'</article>').join('')||'<p>Aucune classe.</p>')
  +Object.entries(listes51).map(([cle,titre])=>{
   const rows=(r.referentiels||[]).filter(x=>x.liste===cle)
   return section(titre+' · '+rows.length,rows.map(x=>'<article>'+line(x.libelle,x.code)+
    formOrg51(hidden421('liste',cle)+hidden421('ref',x.id)+motif51,action31('Renommer','renommer',false)+action31('Ordonner','ordonner',false)+action31('Archiver','archiver',false))+
    '<details><summary>Modifier</summary>'+formOrg51(hidden421('liste',cle)+hidden421('ref',x.id)+
     '<label>Libellé<input required maxlength=120 name=libelle value="'+esc(x.libelle)+'"></label>'+
     '<label>Ordre<input type=number name=ordre value="'+x.ordre+'"></label>'+motif51,
     action31('Enregistrer le libellé','renommer')+action31('Enregistrer l’ordre','ordonner',false))+'</details></article>').join('')||'<p>Aucun élément.</p>')+
    formOrg51(hidden421('liste',cle)+
     '<label>Code<input required maxlength=40 name=code></label><label>Libellé<input required maxlength=120 name=libelle></label>'+
     '<label>Ordre<input type=number name=ordre></label>'+motif51,action31('Ajouter','ajouter'))
  }).join('')
  +section('Historique',(r.journal||[]).slice(0,20).map(j=>line(j.liste+' · '+j.action,date51(j.instant))).join('')||'<p>Aucune modification.</p>')
}
const date51=v=>String(v??'').slice(0,10).split('-').reverse().join('/')
function nav51(){
 let pages=[['accueil','Accueil'],['dossiers','Registre']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['bilan','Par élève'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
