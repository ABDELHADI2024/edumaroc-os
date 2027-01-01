function home12(){
 return ['direction'].includes(data.role)?section('Paramétrage et délégations','<p>Rôles, permissions, modules et identité visuelle du site.</p>'+btn('Ouvrir','run(()=>page12())','primary')):''
}
function page12(op='lire',o={}){
 const s=session
 return (async()=>{
  epoch++;dirty=false
  const r=await send('/rest/v1/rpc/edu_config12',{op,payload:o})
  if(s!==session)return
  view='config';draw12(r);complete15(r)
 })()
}
function draw12(r){
 $('tabs').innerHTML=nav12()
 let h='<h1>Paramétrage et délégations · '+esc(r.site||'')+'</h1><p>La portée établissement limite les actions V5 à V11 dès la date de début. Prévoyez le droit consulter. Une suspension ou expiration bloque les actions sans autre délégation active. Les portées classe et enfant limitent les lectures de Planning, Cours et Notes. Certaines créations et la saisie de notes sont disponibles. Les autres opérations restent bloquées pour ces mandats.</p>'+
  section('Modules du site',(r.modules||[]).map(m=>'<div class="row line"><span>'+m.pole+' · '+m.module+(m.sous_module?' · '+m.sous_module:'')+'</span><b>'+m.fonctionnalite+' · v'+m.version+' · '+(m.actif?'Actif':'Inactif')+'</b></div>').join('')||'<p>Aucun module.</p>')+
  section('Rôles locaux',(r.roles||[]).map(role=>
   '<article>'+row15(role.nom,role.base_role+' · '+(role.date_fin?'jusqu\'au '+date51(role.date_fin):'actif')+(role.actif?'':' · Suspendu'))+
   '<div class="scroll41">'+(role.permissions||[]).map(a=>'<span class=tag42>'+esc(a)+'</span>').join('')+'</div></article>').join('')||'<p>Aucun rôle.</p>')+
  section('Créer un rôle',formOrg51(
   '<label>Nom<input required maxlength=80 name=nom></label><label>Rôle de base<select name=base_role><option>direction</option><option>secretariat</option><option>enseignant</option><option>surveillance</option><option>parent</option><option>eleve</option></select></label>'+motif51,action31('Créer','creer_role')))+
  section('Ajouter une permission',formOrg51(
   '<label>Rôle n°<input required type=number name=ref></label><label>Action<select name=action><option>consulter</option><option>creer</option><option>modifier</option><option>valider</option><option>publier</option><option>exporter</option><option>annuler</option><option>supprimer</option><option>deleguer</option></select></label>'+
   '<label>Portée<select name=portee><option>etablissement</option><option>classe</option><option>matiere</option><option>enfant</option><option>equipe</option><option>annee</option><option>periode</option></select></label>'+motif51,action31('Ajouter','ajouter_permission')))+
  section('Attribuer un rôle',formOrg51(
   '<label>Rôle n°<input required type=number name=ref></label><label>Profil local<input required name=profil></label>'+
   '<label>Portée<select name=portee><option>etablissement</option><option>classe</option><option>matiere</option><option>enfant</option><option>equipe</option><option>annee</option><option>periode</option></select></label>'+
   '<label>Valeur<input required name=valeur></label>'+motif51,action31('Attribuer','attribuer_role')))+
  section('Identité visuelle',formOrg51(
   '<label>URL du logo<input name=logo_url></label><label>Couleur primaire<input type=color name=couleur_primaire></label>'+
   '<label>Couleur secondaire<input type=color name=couleur_secondaire></label><label>Langue<select name=langue><option>fr</option><option>ar</option></select></label>'+
   '<label>Format matricule<input name=format_matricule></label><label>Numérotation facture<input name=numerotacao_facture></label>'+motif51,action31('Enregistrer','maj_identite')))
 $('screen').innerHTML=h
}
function nav12(){
 let pages=[['accueil','Accueil'],['dossiers','Registre'],['config','Paramétrage'],['communication','Messages']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'],['bilan','Par élève'])
 else if(data.role==='enseignant')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['appel','Faire l’appel'])
 else if(data.role==='parent'||data.role==='eleve')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
