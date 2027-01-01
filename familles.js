// V4.2 · Familles. Les autorisations effectives sont toujours revérifiées par le serveur.
const grants42={assiduite:'Assiduité publiée',legal:'Responsable légal déclaré',finance:'Frais et solde',scolarite:'Classe et scolarité',documents:'Pièces d’inscription',sortie:'Retrait de l’enfant',gestion:'Gestion complète du dossier initial'}
const labels42={historique:'Registre rattaché',ajouter:'Nouveau responsable',modifier:'Modification',situation:'Situation et consignes',alerte:'Blocage des sorties',suspendre:'Suspension',retablir:'Rétablissement',inviter:'Invitation générée',lier:'Compte associé',remise:'Sortie enregistrée',appel:'Suivi d’appel'}
let families42,child42=0,search42=''
function reset42(){families42=null;child42=0;search42=''}
function f42(op,body,lien=0){return '<form class="ins form42" data-op="'+op+'" data-lien="'+lien+'">'+body+'</form>'}
const reason42=(t='Motif ou référence')=>'<label>'+t+'<textarea name=motif maxlength=400 required placeholder="Ne saisissez aucun numéro de pièce d’identité"></textarea></label>'
const rights42=l=>l.droits.map(k=>'<span class=tag42>'+esc(grants42[k])+'</span>').join(' ')||'<small>Aucun accès numérique</small>'
const check42=(k,t,checked=false)=>'<label class=check42><input type=checkbox name="'+k+'" '+(checked?'checked':'')+'>'+t+'</label>'
const role42=()=>data.role==='parent'?'Ma famille':'Familles et sorties'
function familyAccess42(){
 return section('Autre responsable','<details><summary>Associer une invitation familiale</summary><p>Pour un parent, un tuteur ou un payeur supplémentaire. Utilisez le code familial remis en privé par l’école.</p>'+f42('associer',input31('email','Adresse invitée','',true,'email')+'<label>Mot de passe<input required name=password type=password minlength=10 autocomplete=current-password></label>'+input31('code','Code familial','',true)+action31('Créer mon compte','creation')+action31('Associer mon compte confirmé','association',false))+'</details>')
}
async function family42(op='lire',payload={},target){
 const s=session,r=await send('/rest/v1/rpc/edu_famille',{op,payload})
 if(s!==session)return
 if(view!=='familles')reset42()
 if(target!==undefined)child42=target
 families42=r;view='familles';epoch++;dirty=false
 if(!r.rows.some(x=>x.id===child42))child42=0
 draw42()
 if(op!=='lire')notify('Décision enregistrée')
}
function choose42(id){child42=id;families42.cle=null;draw42()}
function draw42(){
 const parent=families42.parent
 $('head').innerHTML='<div class=row><div class=logo>'+esc(parent?'Espace famille':data.nom)+'</div>'+btn('Déconnexion','logout()')+'</div><div class="profile row"><b>'+names[data.role]+'</b>'+btn('Actualiser','refresh()')+'</div>'
 $('tabs').innerHTML=btn('Accueil',"go('accueil')")+btn(role42(),'choose42(0)','primary')
 const x=families42.rows.find(v=>v.id===child42)
 if(x&&!parent)$('screen').innerHTML=btn('← Tous les élèves','choose42(0)')+staff42(x)
 else{
  $('screen').innerHTML='<h1>'+role42()+'</h1>'+section(parent?'Mes enfants':'Suivi des élèves',parent?'Chaque établissement définit vos autorisations par enfant. Les autres contacts restent confidentiels.':'Vérifiez les consignes en ligne avant chaque sortie. Une fiche de contact seule ne suffit pas.','hero')+
   (parent?'<details class=guide><summary>Ajouter une école ou un enfant</summary>'+f42('lier',input31('code','Code familial individuel','',true)+submit('Associer ce dossier'))+'</details>':'')+
   '<label>Rechercher<input type=search id=find42 value="'+esc(search42)+'" placeholder="Nom, école, matricule ou classe"></label><div id=rows42></div>'
  $('find42').oninput=e=>{search42=e.target.value;list42()};list42()
 }
 window.scrollTo(0,0)
}
function list42(){
 let rows=families42.rows.filter(x=>norm41([x.nom,x.ecole,x.matricule,x.classe].join(' ')).includes(norm41(search42)))
 $('rows42').innerHTML=rows.map(x=>families42.parent?parent42(x):'<article><div class=row><b>'+esc(x.nom)+'</b><i class="'+(x.blocage?'wait':'')+'">'+(x.blocage?'Sorties bloquées':x.sorti?'Sortie enregistrée':x.liens.length+' contact(s)')+'</i></div><small>'+esc(x.matricule)+' · '+esc(x.classe||'À affecter')+'</small><p>'+btn('Ouvrir la famille','choose42('+x.id+')','primary')+'</p></article>').join('')||section('Aucun enfant visible','Vérifiez la recherche, les droits et le rattachement au compte.')
}
function parent42(x){
 return '<article style="border-top:5px solid '+esc(x.couleur)+'"><small>'+esc(x.ecole)+'</small><h2>'+esc(x.nom)+'</h2>'+line('Mon lien',esc(x.relation))+rights42(x)+
 (x.annee?line('Scolarité',esc([x.annee,x.niveau,x.classe].filter(Boolean).join(' · ')))+line('Matricule',esc(x.matricule)):'')+
 (x.assiduite?'<details><summary>Présences · 2026 / 2027</summary>'+(x.assiduite.map(z=>line(esc(z.jour)+' · '+z.heure+' h',esc(state[z.etat])+' · '+z.minutes+' min')).join('')||'Aucun événement publié.')+'</details>':'')+
 (x.frais!=null?line('Frais',mad32(x.frais))+line('Reste à régler',mad32(x.frais-x.verse)):'')+
 (x.pieces||[]).map((t,i)=>line(esc(t),x.docs?.[i+1]?btn('Télécharger','download42('+x.id+','+(i+1)+')'):'Manquant')).join('')+
 (x.urgence?line('Urgence','Contact n° '+x.urgence):'')+line('Retrait',x.retrait?'Autorisé sous contrôle':'Non autorisé')+
 (x.fin?line('Droits jusqu’au',esc(x.fin)):'')+'</article>'
}
function download42(id,i){run(async()=>{
 const path=families42.rows.find(x=>x.id===id).docs[i],a=document.createElement('a')
 a.href=URL.createObjectURL(await docRequest(path));a.download='Document-'+id+'-'+i+'.'+path.split('.').pop();a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000)
})}
function rightsForm42(l={},reuse=false){

 let person=reuse?'<label>Adulte du même établissement<select name=adulte required><option value="">Choisir</option>'+families42.adultes.map(a=>option41(a.id,a.nom+' · '+(a.tel||'Fiche '+a.id))).join('')+'</select></label>':
 input31('nom','Nom complet',l.nom,true)+input31('tel','Téléphone',l.tel,false,'tel')+(l.id?'<small>Le nom et le téléphone sont communs aux enfants de cette personne dans l’école.</small>':input31('email','E-mail pour un accès numérique facultatif','',false,'email'))
 return f42(l.id?'modifier':'ajouter',person+'<label>Lien avec cet enfant<input required maxlength=55 name=relation list=types42 value="'+esc(l.relation)+'" placeholder="Père, mère, tuteur ou autre"></label>'+
 '<fieldset><legend>Autorisations pour cet enfant</legend>'+Object.entries(grants42).filter(([k])=>k!=='gestion'||l.titulaire).map(([k,t])=>check42(k,t,l.droits?.includes(k))).join('')+'</fieldset>'+
 (l.titulaire?'<p>La gestion complète nécessite les trois accès aux frais, à la scolarité et aux documents. Décochez-la pour limiter le titulaire au portail familial.</p>':'')+
 '<label>Priorité en cas d’urgence<input type=number name=urgence min=1 max=9 placeholder="Vide si non concerné" value="'+esc(l.urgence)+'"></label><div class=grid>'+input31('debut','Du',l.debut,false,'date')+input31('fin','Au',l.fin,false,'date')+'</div><small>Dates incluses, heure du Maroc. Sans date, les droits restent actifs jusqu’à modification.</small>'+reason42()+submit(l.id?'Enregistrer les droits':'Ajouter ce responsable'),l.id)
}
function contact42(x,l){
 const active=l.actif&&!l.suspendu
 let label=l.suspendu?'Suspendu':!active?'Hors période':l.connecte?'Compte lié':'Sans compte'
 let html='<article><div class=row><b>'+esc(l.nom)+'</b><i class="'+(active?'':'wait')+'">'+label+'</i></div><small>'+esc(l.relation)+' · Fiche '+l.id+'</small><p>'+rights42(l)+'</p>'+
 (l.tel?line('Téléphone',esc(l.tel)):'')+(l.email?line('E-mail',esc(l.email)):'')+(l.urgence?line('Priorité urgence',l.urgence):'')+
 (l.debut||l.fin?line('Période',esc(l.debut||'Sans début')+' → '+esc(l.fin||'Sans fin')):'')+
 (l.autres?.length?line('Autres enfants du site',esc(l.autres.join(', '))):'')
 if(active&&l.droits.includes('sortie')&&!x.blocage&&!x.sorti)html+='<details class=guide><summary>Enregistrer la remise de l’enfant</summary>'+f42('remise','<label class=check42><input type=checkbox name=controle value=oui required>J’ai vérifié l’identité et les consignes actuelles.</label>'+reason42('Point de sortie ou observation')+submit('Confirmer la remise'),l.id)+'</details>'
 else html+=line('Retrait',x.sorti?'Déjà enregistré':'Non autorisé')
 if(families42.admin){
  html+='<details><summary>Modifier le lien et les droits</summary>'+rightsForm42(l)+'</details>'
  if(l.email&&!l.connecte&&!l.suspendu)html+='<details><summary>Inviter au portail familial</summary>'+f42('inviter',reason42()+submit('Créer le code familial'),l.id)+'</details>'
  html+='<details><summary>'+(l.suspendu?'Rétablir':'Suspendre')+' ce lien</summary>'+f42(l.suspendu?'retablir':'suspendre',reason42()+submit('Confirmer'),l.id)+'</details>'
 }
 return html+'</article>'
}
function staff42(x){
 const urgent=x.liens.filter(l=>l.actif&&l.urgence)
 let body=section(esc(x.nom),'<small>'+esc(x.matricule)+' · '+esc(x.classe||'À affecter')+'</small><p>'+(x.blocage?'SORTIES BLOQUÉES':x.sorti?'Sortie déjà enregistrée aujourd’hui':'Contrôle de sortie obligatoire')+'</p>','hero')
 if(families42.cle)body+=section('Code familial · 72 heures','<code>'+esc(families42.cle)+'</code><p>À remettre en privé à l’adresse vérifiée. Le code est à usage unique. La personne verra ses autorisations sur tous les enfants reliés à sa fiche dans ce site.</p>')
 body+=section('Consignes du secrétariat','<p class=note>'+esc(x.consigne||'Aucune consigne particulière enregistrée.')+'</p>'+(x.blocage?'<b>Seule la direction peut lever le blocage.</b>':'<details><summary>Bloquer immédiatement les sorties</summary>'+f42('alerte',reason42()+submit('Bloquer les sorties'),0)+'</details>'))
 if(families42.admin)body+=section('Situation familiale','<details><summary>'+esc(x.situation||'Préciser la situation')+'</summary>'+f42('situation','<label>Situation<input name=situation required list=situations42 maxlength=80 value="'+esc(x.situation)+'" placeholder="Choisir ou préciser"></label><datalist id=situations42>'+['Parents ensemble','Parents séparés','Parents divorcés','Garde alternée','Famille monoparentale','Tutelle','Autre situation'].map(t=>option41(t,t)).join('')+'</datalist><label>Consignes visibles par le secrétariat<textarea name=consigne maxlength=500>'+esc(x.consigne)+'</textarea></label>'+check42('blocage','Bloquer toutes les sorties',x.blocage)+'<p>La situation déclarée ne modifie aucun droit. Vérifiez les justificatifs avant de décider.</p>'+reason42()+submit('Valider les consignes'))+'</details>')
 body+=section('Urgences · ordre d’appel',urgent.map(l=>'<details><summary>'+l.urgence+' · '+esc(l.nom)+' · '+esc(l.tel)+'</summary><p><a href="tel:'+esc(l.tel)+'">Appeler</a></p>'+f42('appel',reason42('Résultat de l’appel')+submit('Noter le résultat'),l.id)+'</details>').join('')||'Aucun contact d’urgence actif.')
 if(families42.admin)body+=section('Ajouter un responsable','<datalist id=types42>'+['Père','Mère','Tuteur','Tutrice','Grand-parent','Proche','Payeur','Accompagnateur'].map(t=>option41(t,t)).join('')+'</datalist><details><summary>Coordonnées déclarées à l’inscription</summary><p>À vérifier avant de créer un lien. Aucune autorisation automatique.</p>'+Object.entries(x.source||{}).filter(([,v])=>v).map(([k,v])=>line(esc(labels[k]),esc(v))).join('')+'</details><details><summary>Nouvelle personne</summary>'+rightsForm42()+'</details><details><summary>Réutiliser un responsable de la fratrie</summary>'+rightsForm42({},true)+'</details>')
 body+='<h2>Responsables et contacts</h2>'+x.liens.map(l=>contact42(x,l)).join('')
 if(families42.admin){
  const old=(families42.anciens||[]).find(y=>y.enfant===x.id)
  body+=section('Assiduité · 2026 / 2027',old?line('Fiche reliée',esc(old.nom+' · '+old.classe)):'<details><summary>Rattacher un ancien dossier</summary><p>Uniquement après vérification de l’identité. Aucun rapprochement automatique. La liaison est définitive dans cette version. Après liaison, seuls les responsables autorisés à consulter l’assiduité la verront dans Ma famille. La justification reste réservée au titulaire du registre initial avec gestion complète et assiduité.</p>'+f42('historique','<label>Registre antérieur<select name=numero required><option value="">Choisir</option>'+(families42.anciens||[]).filter(y=>!y.enfant).map(y=>option41(y.numero,y.nom+' · '+y.classe)).join('')+'</select></label>'+reason42('Référence de la vérification')+submit('Rattacher définitivement'))+'</details>')
 }
 if(families42.admin)body+=section('Historique familial','<details><summary>Consulter les interventions</summary>'+(x.journal||[]).map(j=>'<p><b>'+esc(labels42[j.action])+(j.lien?' · Fiche '+j.lien:'')+'</b><small>'+date33(j.instant)+' · '+esc(j.acteur)+'</small>'+esc(j.motif)+Object.entries(j.detail||{}).map(([k,v])=>v!=null?line(esc(k),esc(Array.isArray(v)?v.join(', '):v)):'').join('')+'</p>').join('')+'</details>')
 return body
}
async function submit42(form,o,choice){
 const op=form.dataset.op
 if(op==='associer'){
  const auth=await send(choice==='creation'?'/auth/v1/signup':'/auth/v1/token?grant_type=password',{email:o.email.trim(),password:o.password},'')
  if(!auth.access_token){notify('Confirmez votre e-mail puis choisissez Associer mon compte confirmé.');return}
  await send('/rest/v1/rpc/edu_famille',{op:'lier',payload:{code:o.code.trim()}},auth.access_token)
  token=auth.access_token;userId=auth.user.id;await sync();return family42()
 }
 if(op==='lier'){await send('/rest/v1/rpc/edu_famille',{op,payload:{code:o.code.trim()}});return family42()}
 const x=families42.rows.find(z=>z.id===child42)
 const payload={...o,enfant:x.id,version:x.version,lien:+form.dataset.lien}
 if(op==='situation')payload.blocage=!!o.blocage
 if(['ajouter','modifier'].includes(op)){
  payload.droits=Object.keys(grants42).filter(k=>o[k])
  if(o.debut&&o.fin&&o.fin<o.debut)throw Error('La fin doit suivre le début.')
  if(o.gestion&&!(o.finance&&o.scolarite&&o.documents))throw Error('Retirez aussi la gestion complète pour limiter ces accès.')
 }
 if(!confirm(op==='remise'?'Confirmer la sortie avec cette personne maintenant ?':'Enregistrer cette décision pour '+x.nom+' ?'))return
 await family42(op,payload)
}
