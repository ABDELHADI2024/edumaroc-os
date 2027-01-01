// V4.1 · Les données sont déjà limitées au périmètre du profil par la procédure SQL.
let annuaire,focus41=0,pane41='Vue générale',criteria41
function clear41(){annuaire=null;focus41=0;criteria41={search:'',status:'normal',group:''}}
const role41=()=>data.role==='eleve'?'Mon dossier':data.role==='parent'?'Dossiers de mes enfants':'Dossiers élèves'
const norm41=v=>String(v||'').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').trim()
const current41=()=>annuaire.rows.find(x=>x.id===focus41)
const first41=x=>x.annees[0]
const pending41=x=>x.journal.filter(j=>j.action==='demander'&&!x.journal.some(k=>k.demande===j.id))
const status41=x=>x.archive?'Archivé':first41(x).sortie?'Sorti':first41(x).classe?'Inscrit':'À affecter'
const form41=(action,html)=>'<form class="ins ref41" data-op="'+action+'">'+html+'</form>'
const option41=(v,t)=>'<option value="'+esc(v)+'">'+esc(t)+'</option>'
const chip41=(k,t)=>btn(esc(t),'pane41=panels41()['+k+'];render41()',pane41===t?'primary':'')
const photo41=x=>'<div class=badge41>'+esc(x.fiche.enfant.split(/\s+/).slice(0,2).map(n=>n[0]).join('').toUpperCase())+'</div>'
function panels41(){
 const x=current41(),a=first41(x)
 return ['Vue générale','Identité',...(a.pieces?['Famille']:[]),'Scolarité',...(a.pieces?['Documents','Finances']:[]),...(annuaire.bureau||['parent','eleve'].includes(data.role)?['Corrections','Historique']:[])]
}
async function directory41(op='lire',payload={}){
 const s=session,r=await send('/rest/v1/rpc/edu_referentiel',{op,payload})
 if(s!==session)return
 if(view!=='directory'){clear41();pane41='Vue générale'}
 annuaire=r;view='directory';epoch++;dirty=false
 if(!current41())focus41=0
 if(op==='archiver'||op==='restaurer'){criteria41.status=op==='archiver'?'archive':'normal';focus41=0}
 render41()
 if(op!=='lire')notify('Modification enregistrée')
}
function open41(id){focus41=id;pane41='Vue générale';render41()}
function duplicates41(){
 const buckets=new Map(),ids=new Set()
 for(const x of annuaire.rows){
  let f=x.fiche
  for(let k of [f.massar&&'M'+norm41(f.massar),f.naissance&&'N'+norm41(f.enfant)+'|'+f.naissance]){
   if(!k)continue
   if(buckets.has(k)){ids.add(buckets.get(k));ids.add(x.id)}
   buckets.set(k,x.id)
  }
 }
 return ids
}
function matched41(){
 const {search,status,group}=criteria41,dupes=duplicates41()
 return annuaire.rows.filter(x=>{
  const a=first41(x)
  return norm41([x.fiche.enfant,x.fiche.massar,x.matricule,a.annee,a.niveau,a.classe].join(' ')).includes(norm41(search))&&(!group||group===a.classe)&&
  (status==='archive'?x.archive:status==='duplicate'?dupes.has(x.id):!x.archive&&(status==='normal'||status==='pending'&&pending41(x).length||status==='missing'&&!a.classe&&!a.sortie))
 })
}
function list41(){
 const rows=matched41()
 $('count41').textContent=rows.length+(rows.length===1?' dossier affiché':' dossiers affichés')
 $('results41').innerHTML=rows.map(x=>{
  const a=first41(x)
  return '<article><div class=row>'+photo41(x)+'<div style="flex:1"><b>'+esc(x.fiche.enfant)+'</b><small>'+esc(x.matricule)+'</small></div><i>'+status41(x)+'</i></div><p>'+esc([a.annee,a.niveau,a.classe||'Sans classe'].join(' · '))+'</p>'+btn('Ouvrir la fiche','open41('+x.id+')','primary')+(pending41(x).length?' <i class=wait>Correction en attente</i>':'')+'</article>'
 }).join('')||section('Aucun dossier','Aucun élève ne correspond à cette sélection dans votre périmètre.')
}
function admin41(){
 if(!annuaire.admin)return ''
 return section('Champs personnalisés','<details><summary>Ajouter un champ aux fiches du site</summary>'+form41('champ',input31('champ','Libellé visible par les parents','',true)+submit('Créer le champ'))+(annuaire.champs41||[]).map(esc).join(' · ')+'</details>')+section('Enseignants et classes','<details><summary>Affecter ou retirer un enseignant</summary>'+form41('prof','<label>Classe<select required name=classe>'+annuaire.classes.map(c=>option41(c.id,c.annee+' · '+c.niveau+' · '+c.nom)).join('')+'</select></label><label>Enseignant<select required name=prof>'+annuaire.profs.map(p=>option41(p,p)).join('')+'</select></label><label>Accès<select name=actif><option value=oui>Accorder</option><option value=non>Retirer</option></select></label>'+submit('Enregistrer les accès'))+annuaire.classes.map(c=>line(esc(c.nom),esc(c.profs.join(', ')||'Non attribuée'))).join('')+'</details>')
}
function render41(){
 epoch++;dirty=false;window.scrollTo(0,0)
 $('head').innerHTML='<div class=row><div class=logo>'+esc(data.nom)+'</div>'+btn('Déconnexion','logout()')+'</div><div class="profile row"><b>'+names[data.role]+'</b>'+btn('Actualiser','refresh()')+'</div>'
 $('tabs').innerHTML=btn('Accueil',"go('accueil')")+btn(role41(),'open41(0)','primary')
 let x=current41()
 if(x){
  if(!panels41().includes(pane41))pane41='Vue générale'
  $('screen').innerHTML=btn('← Liste','open41(0)')+section(esc(x.fiche.enfant),'<p>'+esc(x.matricule)+' · '+status41(x)+'</p>'+btn('Imprimer la fiche','print41(false)')+' '+(first41(x).classe&&!x.archive&&!first41(x).sortie?btn('Carte scolaire','print41(true)'):''),'hero')+'<div class=scroll41>'+panels41().map((t,i)=>chip41(i,t)).join('')+'</div>'+details41(x)
  return
 }
 let tags=[['normal','Tous'],['missing','À affecter'],['pending','À corriger']]
 if(annuaire.bureau)tags.push(['duplicate','Doublons possibles'],['archive','Archives'])
 let classes=[...new Set(annuaire.rows.map(x=>first41(x).classe).filter(Boolean))]
 $('screen').innerHTML='<h1>'+role41()+'</h1>'+section('Rechercher un élève','<label>Nom, matricule ou année<input id=q41 type=search></label><div class=grid><label>État<select id=s41>'+tags.map(([v,t])=>option41(v,t)).join('')+'</select></label><label>Classe<select id=g41><option value="">Toutes</option>'+classes.map(t=>option41(t,t)).join('')+'</select></label></div><small id=count41></small>'+(annuaire.bureau?'<p>'+btn('Ajouter ou importer via les inscriptions','run(()=>admissions())')+btn('Exporter la sélection','export41()')+'</p><small>Les doublons sont signalés pour contrôle, sans fusion automatique.</small>':''))+admin41()+'<div id=results41></div>'
 for(let [id,k] of [['q41','search'],['s41','status'],['g41','group']]){
  $(id).value=criteria41[k];$(id).oninput=()=>{criteria41[k]=$(id).value;list41()}
 }
 list41()
}
function details41(x){
 const a=first41(x),f=x.fiche
 const fields=keys=>keys.filter(k=>Object.hasOwn(f,k)).map(k=>line(esc(labels[k]||k),esc(f[k]||'—'))).join('')
 const why='<label>Motif<textarea required name=motif maxlength=500></textarea></label>'
 const editable=!x.archive&&!a.sortie
 if(pane41==='Vue générale')return section('Dernière inscription',line('Année',esc(a.annee))+line('Niveau',esc(a.niveau))+line('Classe',esc(a.classe||'À affecter'))+line('Années enregistrées',x.annees.length)+line('Demandes en attente',pending41(x).length))+
  (annuaire.admin?section('Gestion du dossier','<details><summary>'+(x.archive?'Restaurer':'Archiver')+'</summary><p>Archiver masque la fiche du référentiel aux familles et enseignants. Les inscriptions et les places sont conservées.</p>'+form41(x.archive?'restaurer':'archiver',why+submit(x.archive?'Restaurer la fiche':'Archiver la fiche'))+'</details>'):'')
 if(pane41==='Identité')return section('Informations personnelles',fields(['enfant','naissance','lieu','nationalite','massar','ancienne','adresse'])+(x.champs||[]).map((t,i)=>line(esc(t),esc(f['extra'+i]||'—'))).join(''))+
 (annuaire.champs41?.length?section('Compléments de l’établissement',annuaire.champs41.map(k=>line(esc(k),esc(x.complements?.[k]||'—'))).join('')+(annuaire.bureau&&editable?form41('complement','<label>Champ<select name=champ>'+annuaire.champs41.map(k=>option41(k,k)).join('')+'</select></label>'+input31('valeur','Valeur','',true)+why+submit('Enregistrer le complément')):'')):'')
 if(pane41==='Famille')return section('Responsables et contacts',btn(role42(),'run(()=>family42(undefined,{},'+x.id+'))','primary')+fields(Object.keys(groups[1][1])))
 if(pane41==='Scolarité')return x.annees.map(y=>section(esc(y.annee),line('Dossier','INS-'+y.dossier)+line('Niveau',esc(y.niveau))+line('Classe',esc(y.classe||'À affecter'))+line('État',y.sortie?esc(clos33[y.fermeture]||'Transfert'):'Inscrit')+
 (annuaire.admin&&!x.archive&&!y.sortie?'<details><summary>Changer de classe ou de niveau</summary>'+form41('affecter','<input type=hidden name=dossier value="'+y.dossier+'"><label>Destination<select required name=classe><option value="">Choisir</option>'+annuaire.classes.filter(c=>c.annee===y.annee).map(c=>option41(c.id,c.niveau+' · '+c.nom)).join('')+'</select></label>'+why+submit('Confirmer l’affectation'))+'</details>':''))).join('')
 if(pane41==='Documents')return x.annees.map((y,j)=>section(esc(y.annee),(y.pieces||[]).map((t,i)=>line(esc(t),y.docs?.[i+1]?btn('Télécharger','download41('+j+','+(i+1)+')'):'Manquant')).join('')||'Aucune pièce demandée')).join('')
 if(pane41==='Finances')return x.annees.map(y=>section('Inscription · '+esc(y.annee),line('Frais',mad32(y.frais))+line('Réglé',mad32(y.verse))+line('Solde',mad32(y.frais-y.verse)))).join('')
 if(pane41==='Historique')return section('Interventions sur la fiche',x.journal.map(j=>'<article><b>'+esc(j.action)+' · '+esc(labels[j.champ]||j.champ)+'</b><small>'+date33(j.date)+' '+esc(j.acteur)+'</small><p>'+esc(j.valeur)+'</p>'+esc(j.motif)+'</article>').join('')||'Aucune modification de la fiche.')
 let fields41=['enfant','naissance','lieu','nationalite']
 if(data.role!=='eleve')fields41.push('adresse','tel','email','urgence')
 let options=fields41.map(k=>option41(k,labels[k])).join('')
 return section(annuaire.bureau?'Modifier la fiche':'Demander une correction',editable?form41(annuaire.bureau?'modifier':'demander','<label>Champ<select name=champ>'+options+'</select></label>'+input31('valeur','Nouvelle valeur','',true)+why+submit(annuaire.bureau?'Enregistrer la modification':'Transmettre la demande')):'Dossier en lecture seule')+
 pending41(x).map(j=>section('Correction · '+esc(labels[j.champ]||j.champ),line('Proposition',esc(j.valeur))+'<p>'+esc(j.motif)+'</p>'+(annuaire.bureau&&editable?form41('decision','<input type=hidden name=demande value="'+j.id+'">'+why+action31('Accepter','accepter')+action31('Refuser','refuser',false)):'En attente de traitement'))).join('')
}
async function submit41(form,o,choice){
 const op=form.dataset.op==='decision'?choice:form.dataset.op,x=current41()
 if(x)Object.assign(o,{id:x.id,version:x.version})
 if(['affecter','archiver','restaurer'].includes(op)&&!confirm('Confirmer cette modification ?'))return
 await directory41(op,o)
}
function export41(){
 let rows=matched41()
 if(!rows.length)return notify('Aucun dossier à exporter')
 download(workbook([['Matricule','Nom complet','Code Massar','Date de naissance','Année','Niveau','Classe','État'],...rows.map(x=>[x.matricule,x.fiche.enfant,x.fiche.massar||'',x.fiche.naissance,first41(x).annee,first41(x).niveau,first41(x).classe||'',status41(x)])]),'Eleves-'+data.site)
}
function download41(j,i){run(async()=>{
 let y=current41().annees[j],path=y.docs[i],a=document.createElement('a')
 a.href=URL.createObjectURL(await docRequest(path));a.download='INS-'+y.dossier+'-'+i+'.'+path.split('.').pop()
 a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000)
})}
function print41(card){
 const x=current41(),a=first41(x),c=annuaire.charte,w=window.open('','_blank')
 if(!w)return notify('Autorisez la fenêtre d’impression')
 const title=card?'Carte scolaire':'Fiche élève'
 w.document.write('<!doctype html><html lang=fr><meta charset=utf-8><title>'+title+'</title><style>body{font:15px/1.5 system-ui;color:#102443}main{max-width:'+(card?'92mm':'170mm')+';margin:10mm auto;border-top:8px solid '+c.couleur+';padding:14px;box-shadow:0 0 0 1px #cad6df;border-radius:12px}img{max-width:80px;max-height:40px;float:right}h2{color:'+c.couleur+'}</style><main>'+(c.logo?'<img alt="Logo" src="'+esc(c.logo)+'">':'')+'<b>'+esc(data.nom)+'</b><br>'+title+' · '+esc(a.annee)+'<h2>'+esc(x.fiche.enfant)+'</h2>'+esc(x.matricule)+' · '+esc(a.niveau)+' · '+esc(a.classe||'Sans classe')+(!card?'<p>'+esc(x.fiche.naissance)+' '+esc(x.fiche.massar)+'</p>'+x.annees.map(y=>'<p>'+esc(y.annee)+' · '+esc(y.niveau)+' · '+esc(y.classe)+'</p>').join(''):'')+'<p>Document de démonstration</p></main></html>')
 w.document.close();let img=w.document.querySelector('img');if(img)img.decode().then(()=>w.print(),()=>w.print());else w.print()
}
