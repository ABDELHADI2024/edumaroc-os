function home11(){
 return ['direction'].includes(data.role)?section('Ressources humaines','<p>Personnel, contrats, congés et remplacements du site.</p>'+btn('Ouvrir','run(()=>page11())','primary')):''
}
function page11(op='lire',o={}){
 const s=session
 return (async()=>{
  epoch++;dirty=false
  const r=await send('/rest/v1/rpc/edu_rh',{op,payload:o})
  if(s!==session)return
  view='rh';draw11(r);complete15(r)
 })()
}
function draw11(r){
 $('tabs').innerHTML=nav11()
 let h='<h1>Ressources humaines · '+esc(r.site||'')+'</h1>'+
  section('Personnel · '+(r.personnes||[]).length,(r.personnes||[]).map(p=>'<article>'+
   row15(p.nom,p.matricule_interne+' · '+esc(p.email||'')+(p.profil?' · Compte lié':''))+
   '</article>').join('')||'<p>Aucun personnel.</p>')+
  section('Contrats · '+(r.contrats||[]).length,(r.contrats||[]).map(c=>
   '<article>'+row15(c.fonction,c.debut+' → '+(c.fin||'En cours')+' · '+c.volume_horaire+' h'+
   (c.effectif?'':' · '+c.etat))+'</article>').join('')||'<p>Aucun contrat.</p>')+
  section('Congés',(r.conges||[]).map(g=>'<article>'+row15(g.debut+' → '+g.fin,g.etat)+'<p>'+esc(g.motif||'')+'</p></article>').join('')||'<p>Aucun congé.</p>')+
  section('Remplacements',(r.remplacements||[]).map(x=>'<article>'+row15(x.debut+' → '+x.fin,x.revoque_le?'Révoqué':'Actif')+'</article>').join('')||'<p>Aucun remplacement.</p>')
 $('screen').innerHTML=h
}
function nav11(){
 let pages=[['accueil','Accueil'],['dossiers','Registre'],['rh','Ressources humaines'],['communication','Messages']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'],['bilan','Par élève'])
 else if(data.role==='enseignant')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['appel','Faire l’appel'])
 else if(data.role==='parent'||data.role==='eleve')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
