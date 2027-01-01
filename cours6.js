const cleRemise6=()=>crypto.randomUUID()
function home6(){
 return ['enseignant','eleve','parent'].includes(data.role)?section('Cours et devoirs','<p>Devoirs publiés, remises et corrections selon votre rôle.</p>'+btn('Ouvrir','run(()=>page6())','primary')):''
}
function page6(op='lire',o={}){
 const s=session
 return run(async()=>{
  const r=await send('/rest/v1/rpc/edu_cours',{op,payload:o})
  if(s!==session)return
  view='cours';draw6(r)
 })
}
function draw6(r){
 $('tabs').innerHTML=nav6()
 const enseignant=['enseignant','direction'].includes(data.role)
 const h='<h1>Cours, devoirs et remises · '+esc(r.site||'')+'</h1>'+
  section('Devoirs publiés · '+(r.devoirs||[]).length,(r.devoirs||[]).map(d=>'<article>'+
   line(d.matiere_code+' · échéance '+date51(d.echeance),d.etat)+
   '<p>'+esc(d.consigne)+'</p>'+
   (data.role==='eleve'?formOrg51(hidden421('ref',d.id)+hidden421('cle',cleRemise6())+
    '<label>Votre réponse<textarea maxlength=2000 name=texte></textarea></label>'+motif51,action31('Remettre','remettre')):'')+
   (enseignant?formOrg51(hidden421('ref',d.id)+hidden421('version',d.version)+motif51,action31('Publier','publier_devoir',false)):'')+
   '</article>').join('')||'<p>Aucun devoir publié.</p>')+
  (enseignant?section('Nouveau devoir',formOrg51(
   '<label>Classe<select required name=classe>'+(r.classes||[]).map(c=>'<option value="'+c.id+'">'+esc(c.nom)+'</option>').join('')+'</select></label>'+
   '<label>Matière<input required name=matiere_code></label><label>Échéance<input required type=datetime-local name=echeance></label>'+
   '<label>Tolérance (min)<input type=number name=tolerance value=0></label><label>Barème<input type=number step=0.01 name=bareme></label>'+
   '<label>Tentatives<input type=number min=1 max=10 name=tentatives value=1></label>'+
   '<label><input type=checkbox name=retard> Retard accepté</label><label><input type=checkbox name=hors_ligne> Hors ligne</label>'+
   '<label>Consigne<textarea required maxlength=4000 name=motif></textarea></label>',action31('Créer en brouillon','creer_devoir')))+
   section('Corriger une remise',formOrg51(hidden421('ref',r.remises?.[0]?.id||'')+
    '<label>Remise n°<input required type=number name=ref></label><label>Commentaire privé<textarea required name=motif></textarea></label>'+
    '<label>Commentaire public<input name=public></label><label>Note<input type=number step=0.01 name=note></label>'+
    '<label><input type=checkbox name=diffuser> Diffuser au parent et à l’élève</label>',action31('Enregistrer la correction','corriger'))) : '')+
  (['eleve','parent'].includes(data.role)?section('Mes remises',(r.remises||[]).map(x=>
   '<article>'+line('Devoir n° '+x.devoir,x.etat)+'<small>'+date51(x.horodatage)+'</small>'+
   (r.corriges_visibles&&x.commentaire_public?'<p>'+esc(x.commentaire_public)+'</p>':'')+'</article>').join('')||'<p>Aucune remise.</p>'):'')
 $('screen').innerHTML=h
}
function nav6(){
 let pages=[['accueil','Accueil'],['dossiers','Registre']]
 if(data.role==='direction')pages.push(['organisation','Organisation'],['affectations','Affectations'],['planning','Planning'],['cours','Cours et devoirs'],['bilan','Par élève'])
 else if(data.role==='enseignant')pages.push(['cours','Cours et devoirs'],['appel','Faire l’appel'])
 else pages.push(['cours','Cours et devoirs'])
 return pages.map(([v,t])=>btn(t,"go('"+v+"')",view===v?'primary':'')).join('')
}
