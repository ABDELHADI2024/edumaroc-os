function home13(){
 return ['super_admin'].includes(data.role)?section('Console Super Admin','<p>Clients, établissements, abonnements et responsables initiaux.</p>'+btn('Ouvrir','run(()=>page13())','primary')):''
}
function page13(op='lire',o={}){
 const s=session
 return run(async()=>{
  const r=await send('/rest/v1/rpc/edu_saas',{op,payload:o})
  if(s!==session)return
  view='saas';draw13(r)
 })
}
function draw13(r){
 $('tabs').innerHTML=nav13()
 let h='<h1>Console Super Admin · EduMaroc OS</h1>'+
  section('Clients',(r.clients||[]).map(c=>'<article>'+line(c.nom,c.type_client+' · '+(c.actif?'Actif':'Inactif')+(c.couleur_primaire?' · couleur '+c.couleur_primaire:''))+'</article>').join('')||'<p>Aucun client.</p>')+
  section('Créer un client',formOrg51(
   '<label>Nom<input required maxlength=120 name=nom></label><label>Type<select name=type_client><option>ecole</option><option>groupe</option></select></label>'+
   '<label>Logo<input name=logo_url></label><label>Couleur primaire<input type=color name=couleur_primaire></label>'+motif51,action31('Créer le client','creer_client')))+
  section('Établissements',(r.sites||[]).map(s=>'<article>'+line(s.nom,s.code+' · client '+s.client_nom+(s.responsable_initial?' · responsable '+s.responsable_initial:''))+'</article>').join('')||'<p>Aucun établissement.</p>')+
  section('Créer un établissement',formOrg51(
   '<label>Client n°<input required type=number name=client></label><label>Nom<input required maxlength=120 name=nom></label><label>Code<input required name=code></label>'+
   '<label>Responsable initial (identité)<input type=number name=responsable_initial></label>'+motif51,action31('Créer le site','creer_site')))+
  section('Abonnements',(r.abonnements||[]).map(a=>'<article>'+line('Client '+a.client,a.plan+' · '+(a.modules||[]).join(', ')+' · '+a.etat)+'<small>'+date51(a.date_debut)+' → '+date51(a.date_fin)+'</small></article>').join('')||'<p>Aucun abonnement.</p>')+
  section('Créer un abonnement',formOrg51(
   '<label>Client n°<input required type=number name=client></label><label>Plan<select name=plan><option>decouverte</option><option>standard</option><option>premium</option></select></label>'+
   '<label>Modules (séparés par des virgules)<input name=modules></label><label>Date début<input type=date name=date_debut></label><label>Date fin<input type=date name=date_fin></label>'+motif51,action31('Créer l\'abonnement','creer_abonnement')))+
  section('Facturation SaaS (simulée)',(r.facturation_saas||[]).map(f=>'<article>'+line(f.reference,f.periode+' · '+f.montant_cents/100+' MAD · '+f.etat)+'<small>'+date51(f.echeance)+' · '+(f.note||'')+'</small></article>').join('')||'<p>Aucune facture SaaS.</p>')+
  section('Activation des sites',(r.activation||[]).map(a=>'<article>'+line('Site '+a.site,a.actif?'Activé':'Inactif')+' · '+date51(a.actif_le)+'</article>').join('')||'<p>Aucun site activé.</p>')
 $('screen').innerHTML=h
}
function nav13(){
 let pages=[['accueil','Accueil'],['dossiers','Registre'],['saas','Console Super Admin'],['communication','Messages']]
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
