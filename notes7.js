function home7(){
 return ['direction','enseignant','eleve','parent'].includes(data.role)?section('Notes et bulletins','<p>Évaluations publiées, moyenne et bulletins selon vos droits.</p>'+btn('Ouvrir','run(()=>page7())','primary')):''
}
function page7(op='lire',o={}){
 const s=session
 return (async()=>{
  epoch++;dirty=false
  const ctx=await send('/rest/v1/rpc/edu_contexte',{})
  if(s!==session)return
  contexte15=ctx
  if(['parent','eleve'].includes(data.role)&&['cours','notes','planning'].includes('notes')){
   if(!ctx.eleves.some(x=>String(x.id)===enfant15))enfant15=String(ctx.eleves[0]?.id||'')
   if(enfant15)o.enfant=enfant15
  }
  const r=await send('/rest/v1/rpc/edu_notes',{op,payload:o})
  if(s!==session)return
  view='notes';draw7(r);complete15(r)
 })()
}
function draw7(r){
 $('tabs').innerHTML=nav7()
 const admin=['direction','enseignant'].includes(data.role)
 let h='<h1>Notes et bulletins · '+esc(r.site||'')+'</h1>'
 h+=section('Moyenne publiée',row15('Moyenne /20',r.moyenne==null?'Non calculée':r.moyenne))
 h+=section('Évaluations · '+(r.evaluations||[]).length,(r.evaluations||[]).map(e=>
  '<article>'+row15('N° '+e.id+' · '+e.matiere_code+' · '+e.periode,'/'+e.bareme+' · coeff '+e.coefficient)+
  row15('État',(e.publie?'Publiée':'Brouillon')+' · '+e.etat)+'</article>').join('')||'<p>Aucune évaluation.</p>')
 h+=section('Notes '+(admin?'(toutes)':'(publiées de l’enfant)'),(r.notes||[]).map(n=>
  '<article>'+row15('Évaluation n° '+n.evaluation,n.statut==='note'?n.valeur+' → '+(n.normalise20??'')+'/20':n.statut)+
  (admin?'<p>'+esc(n.commentaire||'')+'</p>':'')+'</article>').join('')||'<p>Aucune note.</p>')
 if(admin)h+=section('Saisie',formOrg51(
  '<label>Évaluation n°<input required type=number name=ref></label><label>Identité élève<input required type=number name=enfant></label>'+
  '<label>Statut<select name=statut><option>note</option><option>non_note</option><option>absent</option><option>dispense</option><option>attente</option></select></label>'+
  '<label>Valeur<input type=number step=0.01 name=valeur></label><label>Commentaire<input maxlength=300 name=commentaire></label>'+motif51,action31('Enregistrer','saisir')))
 h+=section('Bulletins',(r.bulletins||[]).map(b=>'<article>'+row15(b.periode+' · '+b.annee,b.moyenne==null?'—':b.moyenne+'/20')+
  row15('État',b.etat)+(b.appreciation?'<p>'+esc(b.appreciation)+'</p>':'')+'</article>').join('')||'<p>Aucun bulletin.</p>')
 if(data.role==='direction')h+=section('Publier un bulletin',formOrg51(
  '<label>Année<input required pattern="[0-9]{4}/[0-9]{4}" name=annee placeholder="2027/2028"></label><label>Période<input required name=periode></label>'+
  '<label>Identité élève<input required type=number name=enfant></label><label>Appréciation<input maxlength=500 name=appreciation></label>'+
  motif51,action31('Publier','publier_bulletin')))
 $('screen').innerHTML=h
}
function nav7(){
 let pages=[['accueil','Accueil'],['dossiers','Registre']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['cours','Cours et devoirs'],['notes','Notes'],['bilan','Par élève'])
 else if(data.role==='enseignant')pages.push(['cours','Cours et devoirs'],['notes','Notes'],['appel','Faire l’appel'])
 else pages.push(['cours','Cours et devoirs'],['notes','Notes'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
