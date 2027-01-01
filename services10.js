const modules10={transport:'Transport',cantine:'Cantine',garderie:'Garderie',activites:'Activités'}
function home10(){
 return ['direction','secretariat','enseignant','surveillance','parent','eleve'].includes(data.role)?section('Services','<p>Transport, cantine, garderie et activités activables séparément.</p>'+btn('Ouvrir','run(()=>page10())','primary')):''
}
function page10(op='lire',o={}){
 const s=session
 return (async()=>{
  epoch++;dirty=false
  const ctx=await send('/rest/v1/rpc/edu_contexte',{})
  if(s!==session)return
  contexte15=ctx
  if(['parent','eleve'].includes(data.role)&&['cours','notes','planning'].includes('autre')){
   if(!ctx.eleves.some(x=>String(x.id)===enfant15))enfant15=String(ctx.eleves[0]?.id||'')
   if(enfant15)o.enfant=enfant15
  }
  const r=await send('/rest/v1/rpc/edu_services',{op,payload:o})
  if(s!==session)return
  if(r.deja){notify('Déjà inscrit : '+r.etat);return}
  view='services';draw10(r);complete15(r)
 })()
}
function draw10(r){
 $('tabs').innerHTML=nav10()
 const admin=data.role==='direction'
 let h='<h1>Services · '+esc(r.site||'')+'</h1>'
 h+=section('Modules activés',Object.entries(modules10).map(([m,n])=>
  '<div class="row line"><span>'+n+'</span><b>'+((r.parametres||[]).find(x=>x.module===m)?.actif?'Actif':'Inactif')+'</b></div>').join(''))
 h+=section('Offres',(r.offres||[]).map(o=>'<article>'+row15(o.libelle,o.module+' · '+o.capacite+' places · '+(o.tarif_cents/100)+' MAD')+
  '<form class="org51">'+hidden421('ref',o.id)+hidden421('module',o.module)+hidden421('cle',crypto.randomUUID())+
  '<label>Enfant (identité)<input required type=number name=enfant></label>'+
  (data.role==='parent'?'<label><input type=checkbox name=autorise> J’autorise cette prestation payante</label>':'')+
  action31('Demander une place','inscrire')+'</form></article>').join('')||'<p>Aucune offre active.</p>')
 h+=section('Inscriptions · '+(r.inscriptions||[]).length,(r.inscriptions||[]).map(i=>
  '<article>'+row15(i.module+' · offre '+i.offre,i.etat)+'<small>'+esc(String(i.id))+'</small>'+
  (admin?'<form class="org51">'+hidden421('ref',i.id)+'<label>Jour<input required type=date name=jour></label>'+
   '<label>Pointage<select name=type><option>montee</option><option>descente</option><option>repas</option><option>arrivee</option><option>depart</option><option>seance</option></select></label>'+
   '<label>Lien de sortie pour la garderie<input type=number name=lien></label>'+check42('autorise','Identité de la personne vérifiée')+action31('Pointer','pointer',false)+'</form>':'')+'</article>').join('')||'<p>Aucune inscription.</p>')
 if(admin)h+=section('Activer ou désactiver un module',Object.entries(modules10).map(([m,n])=>
  '<form class="org51">'+hidden421('module',m)+'<label><input type=checkbox name=actif> '+n+'</label>'+action31('Enregistrer','activer_module',false)+'</form>').join(''))
 $('screen').innerHTML=h
}
function nav10(){
 let pages=[['accueil','Accueil'],['dossiers','Registre'],['services','Services'],['communication','Messages']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'],['bilan','Par élève'])
 if(data.role==='enseignant')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['appel','Faire l’appel'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
