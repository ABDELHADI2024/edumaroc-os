const titles47={docs:'Documents',trans:'Transferts',fusion:'Doublons et fusion'}
function home47(){
 const role=data.role
 const items=role==='direction'?['docs','trans','fusion']:role==='surveillance'?['fusion']:['parent','eleve'].includes(role)?['docs','trans']:[]
 return items.length?section('Dossiers et démarches',items.map(m=>btn(m==='docs'?({parent:'Documents de mes enfants',eleve:'Mes documents'}[role]||'Documents et archivage'):titles47[m],"run(()=>page47('"+m+"'))")).join(' ')):''
}
const form47=(fields,body)=>'<form class="ins case47">'+Object.entries(fields).filter(([,v])=>v!=null).map(([k,v])=>hidden421(k,v)).join('')+body+'</form>'
const choose47=(name,title,list)=>'<label>'+title+'<select required name="'+name+'"><option value="">Choisir</option>'+opts421(list,a=>a.nom)+'</select></label>'
const reason47='<label>Motif partagé avec les parties<input required maxlength="300" name="motif"></label>'
const file47='<label>Fichier PDF, JPG ou PNG · 15 Mo maximum<input name="fichier" type="file" accept="application/pdf,image/png,image/jpeg" required></label>'
function docs47(r,admin){
 let html=admin?section('Nouveau document',form47({},choose47('enfant','Élève',r.enfants)+input31('titre','Titre','',true)+check42('interne','Réservé à la direction')+file47+action31('Déposer en brouillon','creer'))):'<p>Seuls les documents publiés pour votre compte apparaissent ici.</p>'
 const labels={draft:'Brouillon',published:'Publié',archived:'Archivé',deleted:'Corbeille'}
 for(const [title,states] of [['Documents actifs',['draft','published']],['Archives',['archived']],['Corbeille',['deleted']]]){
  if(!admin&&states.length===1)continue
  const cards=r.rows.filter(a=>states.includes(a.etat)).map(a=>{
   let fields={ref:a.id,precedent:a.courant,etat:a.etat},edit=states.length===2
   let actions=(edit&&a.etat==='draft'&&a.courant&&!a.prive?action31('Publier','publier'):'')+(edit?action31('Archiver','archiver',false):action31('Restaurer en brouillon','restaurer'))+(a.etat!=='deleted'?action31('Mettre à la corbeille','corbeille',false):'')
   return '<article>'+line(esc(a.nom),labels[a.etat])+'<h3>'+esc(a.titre)+'</h3>'+(a.prive?'<small>Direction uniquement</small>':'')+
    a.versions.map(v=>form47({ref:a.id,version:v.id},action31('Télécharger v'+v.n+' · '+esc(v.nom),'ouvrir',false))).join('')+
    (admin?form47(fields,actions)+(edit?'<details><summary>Ajouter une version</summary>'+form47(fields,file47+action31('Déposer la version','version'))+'</details>':'')+
    '<details><summary>Historique</summary>'+a.journal.map(e=>esc(({created:'Création',version_added:'Nouvelle version',published:'Publication',downloaded:'Demande de téléchargement',archived:'Archivage',restored:'Restauration',deleted:'Corbeille'})[e]||e)).join(' · ')+'</details>':'')+'</article>'
  })
  html+=section(title+' · '+cards.length,cards.join('')||'Aucun document.')
 }
 return html
}
function trans47(r,admin){
 let html=data.role==='parent'?section('Demander un transfert',r.enfants.length?form47({},choose47('enfant','Enfant sous votre responsabilité légale',r.enfants)+choose47('destination','Établissement destinataire',r.sites||[])+'<label>Départ souhaité<input type=date required name=depart></label>'+reason47+check42('accord','J’autorise la transmission de l’identité, du niveau et des coordonnées du responsable à cette école. Aucun document médical ne sera envoyé.')+action31('Envoyer la demande','demander')):'Aucun mandat légal actif.'):''
 return html+section('Suivi et notifications',r.rows.map(a=>{
  let local=r.site===a.origine,live=['demandé','transmis','accepté','validé'].includes(a.etat)
  let act=admin?(local?{'demandé':'transmettre','accepté':'valider'}:{'transmis':'accepter','validé':'confirmer'})[a.etat]:null
  let buttons=(act?action31(({transmettre:'Transmettre',accepter:'Accepter',valider:'Valider la sortie',confirmer:'Confirmer l’arrivée'})[act],act):'')+(admin&&(local||a.etat==='transmis')?action31('Refuser','refuser',false):'')+(local&&data.role!=='eleve'?action31('Annuler','annuler',false):'')
  let cl=act==='confirmer'?choose47('classe','Classe d’accueil',r.classes.filter(c=>c.niveau===a.niveau&&c.annee===a.annee)):''
  return '<article>'+line(esc(a.nom),esc(a.etat))+'<p>'+esc(a.origine)+' → '+esc(a.destination)+' · '+esc(a.depart)+'<br>'+esc(a.niveau)+' · '+esc(a.annee)+'</p>'+
   a.journal.map(j=>line(esc(j.etat)+' · '+date33(j.date),esc(j.motif))).join('')+
   (live&&buttons?form47({ref:a.id,version:a.version},cl+reason47+buttons):'')+'</article>'
 }).join('')||'Aucun transfert.')
}
function fusion47(r,admin){
 const card=a=>'<div><b>'+esc(a.nom)+'</b><p>'+esc(a.matricule)+'<br>'+esc(a.naissance)+'<br>'+esc(a.annee)+' · '+esc(a.groupe||a.niveau)+'</p></div>'
 return section('Comparaison des dossiers',r.rows.map(({a,b,score})=>'<article><small>Correspondance indicative · '+score+' / 100</small><div class="row">'+card(a)+card(b)+'</div>'+
 (admin&&score===100?'<p>La fiche secondaire sera archivée et liée à la principale. Les droits, pièces, paiements et inscriptions restent distincts.</p>'+form47({a:a.id,b:b.id,va:a.version,vb:b.version},choose47('garder','Matricule à conserver',[a,b].map(i=>({id:i.id,nom:i.matricule})))+reason47+action31('Fusionner les fiches','fusionner')):'Vérification manuelle nécessaire.')+'</article>').join('')||'Aucun rapprochement proposé.')+
 section('Historique des fusions',r.historique.map(m=>'<article>'+line('Fiche '+m.secondaire+' → '+m.principal,m.annule?'Annulée':'Liée')+m.journal.map(j=>line(esc(j.acteur)+' · '+date33(j.instant),esc(j.motif))).join('')+(admin&&!m.annule&&Date.now()-Date.parse(m.cree)<604800000?form47({ref:m.id},reason47+action31('Annuler la fusion','defaire')):'')+'</article>').join('')||'Aucune fusion.')
}
async function page47(mode,op='lire',x={}){
 const s=session,key=token
 const rpc=(op,x)=>send('/rest/v1/rpc/edu_dossiers',{mode,op,x},key)
 let r
 const file=x.fichier
 delete x.fichier
 if(op==='fusionner'&&x.garder===x.b){[x.a,x.b]=[x.b,x.a];[x.va,x.vb]=[x.vb,x.va]}
 if(['fusionner','confirmer','corbeille','annuler','refuser','publier'].includes(op)&&!confirm('Confirmer cette opération ?'))return
 if(op==='demander'&&!x.accord)throw Error('Autorisation requise.')
 const storage=(path,file)=>fetch(cfg.url+'/storage/v1/object/'+(file?'':'authenticated/')+'edu-documents/'+path,{method:file?'POST':'GET',headers:{apikey:cfg.key,Authorization:'Bearer '+key,...(file?{'Content-Type':file.type}:{})},body:file,cache:'no-store'})
 try{
  if(op==='creer'||op==='version'){
   if(!file?.size||file.size>15728640||!['application/pdf','image/jpeg','image/png'].includes(file.type))throw Error('Vérifiez le fichier et sa taille.')
   if(op==='creer'){r=await rpc(op,x);x.ref=r.ref}
   if(s!==session)return
   x.path=(r?.site||data.site)+'/'+x.ref+'/'+crypto.randomUUID()
   x.nom=file.name
   const upload=await storage(x.path,file)
   if(!upload.ok)throw Error('Dépôt refusé. Retrouvez le brouillon pour réessayer.')
   op='version'
  }
  r=await rpc(op,x)
  if(s!==session)return
  if(r.deja)r=await rpc('lire',{})
  if(op==='ouvrir'){
   let v=r.rows.find(a=>a.id===x.ref).versions.find(a=>a.id===x.version)
   const res=await storage(v.path)
   if(!res.ok)throw Error('Téléchargement refusé.')
   const link=document.createElement('a')
   link.href=URL.createObjectURL(await res.blob())
   link.download=v.nom.replace(/[^a-zA-Z0-9_ -]/g,'_')+({'application/pdf':'.pdf','image/jpeg':'.jpg','image/png':'.png'}[res.headers.get('Content-Type')?.split(';')[0]]||'.bin')
   if(s===session)link.click()
   setTimeout(()=>URL.revokeObjectURL(link.href),30000)
   return
  }
 }catch(e){if(s===session&&view===mode&&op==='lire')go('accueil');throw e}
 if(s!==session)return
 start421(mode,titles47[mode])
 $('screen').innerHTML='<h1>'+titles47[mode]+'</h1>'+({docs:docs47,trans:trans47,fusion:fusion47})[mode](r,data.role==='direction')
 if(op!=='lire')notify('Opération enregistrée')
}
let alerte47=null,veille47=false
async function surveiller47(){
 if(!data||document.hidden||locked||veille47||!['direction','eleve','parent'].includes(data.role))return
 const s=session
 veille47=true
 try{
  const r=await send('/rest/v1/rpc/edu_alerte46',{})
  if(s!==session)return
  if(alerte47!==null&&r.dernier>alerte47)notify('Transfert mis à jour · Ouvrez Transferts ou actualisez le suivi.')
  alerte47=r.dernier
 }catch{ /* Le suivi reste disponible manuellement. */ }
 finally{veille47=false}
}
if(typeof setInterval==='function')setInterval(surveiller47,30000)
