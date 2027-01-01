let selected44=0
const form44=(op,body)=>'<form class="ins health44" data-op="'+op+'">'+body+'</form>'
const long44=(k,t,v='')=>'<label>'+t+'<textarea required rows=2 maxlength=900 name="'+k+'">'+esc(v)+'</textarea></label>'
function declarations44(x){
 const d=x.declaration
 let decisions=x.decisions.map(a=>'<article>'+line(esc(a.objet),a.choix==='retrait'?'Retiré':a.expire?'Expiré':a.choix==='accord'?'Accord déclaré':'Refus')+'<small>'+date33(a.instant)+(a.choix!=='retrait'?' · fin '+esc(a.fin):'')+'</small>'+
 (health44.parent&&a.choix==='accord'&&!a.expire?form44('decision',hidden421('objet',a.objet)+hidden421('precedent',a.id)+hidden421('choix','retrait')+submit('Retirer cet accord')):'')+'</article>').join('')
 return section('Déclaration · '+esc(x.nom),(d?'<small>Déclaré le '+date33(d.instant)+'</small>'+line('Allergies',esc(d.allergies))+line('Traitements signalés',esc(d.traitements))+line('Précautions',esc(d.precautions)):'Aucune déclaration disponible.')+
 (health44.parent?'<details><summary>'+ (d?'Mettre à jour':'Remplir la fiche')+'</summary>'+form44('declarer',(d?hidden421('precedent',d.id):'')+long44('allergies','Allergies déclarées',d?.allergies)+long44('traitements','Traitements signalés',d?.traitements)+long44('precautions','Précautions communiquées à l’établissement',d?.precautions)+submit('Transmettre la fiche'))+'</details>':''))+
 section('Autorisations · '+esc(x.nom),(decisions||'Aucune décision enregistrée.')+
 (health44.parent?'<details><summary>Déclarer une décision</summary>'+form44('decision',input31('objet','Objet précis de la demande de l’école','',true)+'<label>Décision<select required name=choix><option value="">Choisir</option><option value=accord>Donner mon accord</option><option value=refus>Refuser</option></select></label><label>Date de fin<input required name=fin type=date min="'+health44.jour+'"></label><label class=check42><input required type=checkbox name=confirme value=oui>Je confirme cette décision pour cet enfant et cet objet.</label>'+submit('Enregistrer ma décision'))+'</details>':''))
}
function panel44(r){
 let html=''
 if(r.urgence){
  const contacts=r.contacts.filter(l=>l.priorite)
  html+=section('Contacts prioritaires',contacts.map(l=>'<article><b>'+l.priorite+' · '+esc(l.nom)+'</b><p>'+esc(l.relation)+'</p><a href="tel:'+esc(l.tel)+'">Appeler '+esc(l.tel)+'</a>'+form44('appel',hidden421('lien',l.id)+'<label>Résultat de l’appel<select required name=resultat><option value="">Choisir</option><option>Joint</option><option>Sans réponse</option><option>À rappeler</option></select></label>'+submit('Consigner le résultat'))+'</article>').join('')||'Aucun contact actif. Voir les consignes de l’établissement.')
  if(r.appels.length)html+=section('Journal des appels',r.appels.map(a=>line(date33(a.instant)+' · contact '+a.lien,esc(a.resultat))).join(''))
 }
 if(r.admin){
  html+=section('Accès des responsables légaux',r.contacts.filter(l=>l.legal).map(l=>'<article>'+line(esc(l.nom),l.autorise?'Autorisé':'Sans accès')+(l.compte?form44(l.autorise?'revoquer':'autoriser',hidden421('lien',l.id)+submit(l.autorise?'Retirer l’accès':'Autoriser la déclaration')):'Compte parent du site requis.')+'</article>').join('')||'Dans Familles et sorties, vérifiez d’abord le lien légal et le compte du parent.')
 }
 if(r.parent||r.medical){
  html+=section('Données communiquées par la famille','Les déclarations sont distinctes pour chaque responsable. Un accord ne déclenche aucun acte. En cas de désaccord, suivre la procédure de l’établissement.')
  html+=r.fiches.map(declarations44).join('')||section('Aucune fiche active','Aucun responsable habilité sur cet élève.')
 }
 if(r.incident){
  html+=section('Incidents','<details><summary>Consigner un incident</summary>'+form44('incident',input31('lieu','Lieu','',true)+long44('faits','Faits constatés')+long44('actions','Actions déjà réalisées')+submit('Enregistrer l’incident'))+'</details>'+
   r.incidents.map(i=>'<article>'+line(esc(i.lieu),i.cloture?'Clos':'Ouvert')+'<small>'+date33(i.instant)+' · '+esc(i.auteur)+'</small>'+line('Faits',esc(i.faits))+line('Actions',esc(i.actions))+(i.cloture?line('Bilan',esc(i.bilan))+'<small>'+date33(i.cloture)+'</small>':form44('clore',hidden421('id',i.id)+long44('bilan','Bilan de clôture')+submit('Clore l’incident')))+'</article>').join(''))
 }
 if(r.admin)html+=section('Traçabilité','<details><summary>30 dernières opérations</summary>'+r.audit.map(a=>line(date33(a.instant),esc(a.acteur)+' · '+esc(a.action))).join('')+'</details>')
 return html
}
async function open44(op='lire',payload={},id=view==='health'?selected44:0){
 let s=session
 if(id)payload.enfant=id
 let r
 try{r=await send('/rest/v1/rpc/edu_sante',{op,payload})}
 catch(e){if(view==='health'&&s===session){health44=null;selected44=0;go('accueil')}throw e}
 if(s!==session)return
 selected44=id;health44=r;start421('health','Santé')
 const x=r.rows.find(a=>a.id===id)
 $('screen').innerHTML='<h1>Santé et urgences</h1>'+section('Espace confidentiel','Environnement de test · données fictives uniquement. Aucun appel ni message automatique.','hero')+
 (x?btn('← Liste','run(()=>open44("lire",{},0))'.replaceAll('"',"'"))+section(esc(x.nom),line('Matricule',esc(x.matricule))+line('Classe',esc(x.classe||'À affecter')))+panel44(r):
 '<label>Rechercher un élève<input type=search id=q44></label><div id=results44></div>')
 if(!x){
  $('q44').oninput=()=>{$('results44').innerHTML=r.rows.filter(a=>norm41([a.nom,a.matricule,a.classe].join(' ')).includes(norm41($('q44').value))).map(a=>'<article>'+line(esc(a.nom),esc(a.matricule))+'<p>'+esc(a.classe||'À affecter')+'</p>'+btn('Ouvrir',"run(()=>open44('lire',{},"+a.id+"))",'primary')+'</article>').join('')||section('Aucun élève accessible',r.parent?'La direction doit activer votre accès pour chaque enfant après vérification du lien légal.':'Vérifiez la sélection.')}
  $('q44').oninput()
 }
 if(op!=='lire')notify('Enregistrement effectué')
}
function submit44(f,o){
 if(confirm('Confirmer pour cet élève ?'))return open44(f.dataset.op,o)
}
