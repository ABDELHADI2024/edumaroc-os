function home9(){
 return section('Messages et notifications','<p>Messages autorisés et centre de notifications interne.</p>'+btn('Ouvrir','run(()=>page9())','primary'))
}
function page9(op='lire',o={}){
 const s=session
 return (async()=>{
  epoch++;dirty=false
  const r=await send('/rest/v1/rpc/edu_communication',{op,payload:o})
  if(s!==session)return
  view='communication';draw9(r);complete15(r)
 })()
}
function draw9(r){
 $('tabs').innerHTML=nav9()
 const staff=['direction','secretariat','enseignant'].includes(data.role)
 let h='<h1>Communication · '+esc(r.site||'')+'</h1>'+
  section('Notifications · '+(r.non_lues??0)+' non lues',(r.notifications||[]).map(n=>
   '<article>'+row15(n.titre,n.etat)+'<small>'+esc(n.corps)+'</small>'+
   formOrg51(hidden421('cle',n.cle_evenement),action31('Marquer lu','marquer_lu',false))+'</article>').join('')||'<p>Aucune notification.</p>')+
  section('Boîte de réception',(r.messages||[]).map(m=>'<article>'+row15(m.objet,m.type)+'<p>'+esc(m.corps)+'</p></article>').join('')||'<p>Aucun message.</p>')
 if(staff)h+=section('Composer un message',formOrg51(
  '<label>Type<select name=type><option>annonce</option><option>circulaire</option><option>conversation</option></select></label>'+
  '<label>Objet<input required maxlength=180 name=objet></label><label>Corps<textarea required maxlength=4000 name=corps></textarea></label>'+
  '<label>Classe (facultatif)<input type=number name=classe></label><label>Fonction cible (facultatif)<input name=fonction></label>'+
  motif51,action31('Enregistrer le brouillon','composer'))+
  section('Publier un message',formOrg51('<label>Message n°<input required type=number name=ref></label>'+motif51,action31('Publier','publier'))))
 $('screen').innerHTML=h
}
function nav9(){
 let pages=[['accueil','Accueil'],['dossiers','Registre'],['communication','Messages']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'],['bilan','Par élève'])
 else if(data.role==='enseignant')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['appel','Faire l’appel'])
 else if(data.role==='parent'||data.role==='eleve')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['finance','Finance'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
